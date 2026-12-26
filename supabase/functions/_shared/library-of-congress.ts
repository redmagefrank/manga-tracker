// The Library of Congress catalogue: free, no key, and it lists many English books Open Library
// doesn't. One record usually covers a whole series, with every volume's ISBN and its binding
// ("9781975383466 (v. 1 ; pbk.)"), and says whether the book is a comic. Server only.

import {
  ENGLISH_ISBN,
  isDigitalIsbn,
  mangaPublisherFits,
  nameKey,
  notMangaBook,
  publisherGroup,
  type BookListing,
} from './volume-parse.ts';

const API = 'https://lx2.loc.gov/sru/lcdb';
/**
 * The Library asks for at most 10 requests a minute (loc.gov/legal). Each catalogue job keeps
 * this far between its own, and the two that ask look up at most 4 and 2 series a run.
 */
export const LIBRARY_GAP_MS = 7000;
const TIMEOUT_MS = 15000;
const MAX_RECORDS = 50;

type Field = { tag: string; subs: [string, string][] };

const ENTITIES: Record<string, string> = { amp: '&', lt: '<', gt: '>', quot: '"', apos: "'" };
const decode = (s: string) =>
  s.replace(/&(?:#x([0-9a-f]+)|#(\d+)|(\w+));/gi, (all, hex, dec, name) => {
    if (name) return ENTITIES[name] ?? all;
    const code = parseInt(hex ?? dec, hex ? 16 : 10);
    return code <= 0x10ffff ? String.fromCodePoint(code) : all;
  });

/** Ends of catalogue punctuation: "A business proposal /" is "A business proposal". */
const tidy = (s: string) => s.replace(/\s+/g, ' ').replace(/[\s/:;,=]+$/, '').trim();

const VOLUME = /\b(?:v|vol|volume|book|bk|no)\b\.?\s*0*(\d{1,3})\b/i;
const EBOOK = /\be-?(?:book|pub|bk)\b|\belectronic\b|\bdigital\b|\bkindle\b|\bpdf\b|\bonline\b/i;
/** Bindings made for libraries, box sets and audio: not the book on a shop's shelf. */
const OTHER_BINDING =
  /\blib(?:rary|\.)|\breinforced\b|follett|\bbound to stay\b|\bturtleback\b|\bpaw prints\b|\bperma|\bset\b|\baudio/i;
const HARDCOVER = /\bhard(?:cover|back)|\bhbk|\bhc\b|\bcloth\b/i;
const COMIC = /\bcomics?\b|\bgraphic novels?\b|\bmanga\b|\bmanhwa\b|\bmanhua\b|\bwebtoons?\b/i;
/**
 * Imprints that print only comics (their novels come out as Yen On and Scholastic Press; before
 * 2015 Yen Press printed both). Their records are often filed before the book is out, by the
 * publisher, and don't say yet what kind of book it is (Out of the Cocoon, The 13th Footprint).
 */
const COMIC_IMPRINT = /^(?:yen press|ize press|graphix)\b/i;
const COMIC_IMPRINT_SINCE = 2015;
const NOVEL = /\blight novels?\b/i;

/**
 * Whether a book's publisher is one of the series' English publishers. Many comics share a short
 * name (DC's The Demon), so when the publishers are known it has to be one of them. A name of
 * four words or more is telling enough for any manga publisher: MangaUpdates often misses one (A
 * Snow Fox at the Northern Fort is Scholastic's in print).
 */
function publisherIsOneOf(publisher: string, expected: readonly string[], title: string): boolean {
  if (!expected.length || nameKey(title).split(' ').length >= 4) return mangaPublisherFits(publisher, []);
  const key = nameKey(publisher);
  const group = publisherGroup(publisher);
  return expected.some((e) => {
    const k = nameKey(e);
    if (group && publisherGroup(e) === group) return true;
    // LINE Webtoon's print imprint is Webtoon Unscrolled.
    if (/\bwebtoon\b/i.test(e) && /\bwebtoon\b/i.test(publisher)) return true;
    return k.length >= 3 && key.length >= 3 && (key.includes(k) || k.includes(key));
  });
}

type LibraryOptions = {
  publishers?: readonly string[];
  startYear?: number | null;
  /** Volumes out in English by another source's count (MangaUpdates). */
  releasedCount?: number | null;
  today?: string;
};

/** "2610", the month a book not yet out is planned for: its last day, October 31, 2026. */
function plannedMonth(raw: string | undefined): string | null {
  const m = raw?.match(/^(\d{2})(0[1-9]|1[0-2])/);
  if (!m) return null;
  return new Date(Date.UTC(2000 + Number(m[1]), Number(m[2]), 0)).toISOString().slice(0, 10);
}

/**
 * When a volume came out, going by the record, or null when it can't be told whether it's out. The
 * Library lists volumes months ahead and dates only the first, and the app counts a book with no
 * date as released, so one that may still be to come is left out until something says it's out. A
 * first volume planned for a coming month keeps that date and is shown as upcoming.
 */
function volumeDate(
  number: number,
  record: { type: string; began: string | null; ended: string | null; planned: string | null },
  o: { today: string; releasedCount: number },
): Pick<BookListing, 'publishedDate' | 'approximateDate'> | null {
  const thisYear = o.today.slice(0, 4);
  const first = number === 1;
  if (first && record.planned) return { publishedDate: record.planned, approximateDate: true };
  if (first && record.began && record.began < thisYear) return { publishedDate: record.began };
  // The whole run ended in an earlier year ("2019-2023"), or another source counts this volume.
  const last = record.type === 's' ? record.began : record.ended;
  const out = Boolean(last && last < thisYear) || number <= o.releasedCount;
  if (!out || (record.began && record.began > thisYear)) return null;
  return { publishedDate: first ? record.began : null };
}

/**
 * The printed English comics in a search answer (MARC XML), one listing per volume. Left out: a
 * record that doesn't say it's a comic (the light novel or novel of the same name), one from a
 * publisher that isn't the series', ebooks and library bindings. A volume in both paperback and
 * hardcover is listed once, as the paperback, and one that may not be out yet isn't listed (see
 * volumeDate).
 */
export function libraryListings(
  xml: string,
  opts: LibraryOptions = {},
): BookListing[] {
  const out: BookListing[] = [];
  const today = opts.today ?? new Date().toISOString().slice(0, 10);
  for (const [, record] of xml.matchAll(/<record\b[^>]*>([\s\S]*?)<\/record>/g)) {
    const about = record.match(/<controlfield tag="008">([^<]*)</)?.[1] ?? '';
    if (about.slice(35, 38) !== 'eng') continue;
    const fields: Field[] = [...record.matchAll(/<datafield tag="(\d{3})"[^>]*>([\s\S]*?)<\/datafield>/g)].map(
      ([, tag, body]) => ({
        tag,
        subs: [...body.matchAll(/<subfield code="(.)">([^<]*)</g)].map(([, c, v]) => [c, decode(v)]),
      }),
    );
    const values = (tags: string[], codes: string) =>
      fields.filter((f) => tags.includes(f.tag)).flatMap((f) => f.subs.filter(([c]) => codes.includes(c)).map(([, v]) => v));

    // Form of item o, q or s is electronic.
    const kinds = values(['650', '655'], 'av');
    if (/[oqs]/.test(about[23] ?? '') || kinds.some((k) => NOVEL.test(k))) continue;

    const main = values(['245'], 'a').map(tidy)[0];
    if (!main) continue;
    const publisher = values(['260', '264'], 'b').map(tidy).filter(Boolean).join('; ');
    if (!publisher || notMangaBook({ publisher }) || !publisherIsOneOf(publisher, opts.publishers ?? [], main)) continue;

    const year = about.slice(7, 11);
    const began = /^\d{4}$/.test(year) ? year : null;
    const end = about.slice(11, 15);
    const run = {
      type: about[6] ?? '',
      began,
      ended: /^\d{4}$/.test(end) && end !== '9999' ? end : null,
      planned: plannedMonth(values(['263'], 'a')[0]),
    };
    // Position 24-27 lists what the book holds; 6 is comics.
    const comic =
      about.slice(24, 28).includes('6') ||
      kinds.some((k) => COMIC.test(k)) ||
      (COMIC_IMPRINT.test(publisher) &&
        Number(began) >= COMIC_IMPRINT_SINCE &&
        !values(['520'], 'a').some((text) => NOVEL.test(text)));
    if (!comic) continue;
    // Older than the series: another book with its name.
    if (began && opts.startYear && Number(began) < opts.startYear) continue;

    // "I shall master this family : the comic" is the series' name and what kind of book it is.
    const rest = values(['245'], 'b').map(tidy).filter((b) => b && !/^(?:the )?(?:comic|manga|graphic novel)$/i.test(b));
    const part = values(['245'], 'np').map(tidy).filter(Boolean);
    const title = [[main, ...rest].join(': '), ...part].join(', ');

    const volumes = new Map<number | null, { isbn: string; hardcover: boolean }>();
    for (const f of fields.filter((x) => x.tag === '020')) {
      const raw = f.subs.find(([c]) => c === 'a')?.[1] ?? '';
      const isbn = raw.replace(/-/g, '').match(/^\d{13}/)?.[0];
      // Older records put the binding after the number: "9781421582696 (v. 1 : pbk.)".
      const note = `${raw.replace(/^[\d-]+/, '')} ${f.subs.filter(([c]) => c === 'q').map(([, v]) => v).join(' ')}`;
      if (!isbn || !ENGLISH_ISBN.test(isbn) || isDigitalIsbn(isbn)) continue;
      if (EBOOK.test(note) || OTHER_BINDING.test(note)) continue;
      const number = Number(note.match(VOLUME)?.[1]) || null;
      const hardcover = HARDCOVER.test(note);
      const had = volumes.get(number);
      if (!had || (had.hardcover && !hardcover)) volumes.set(number, { isbn, hardcover });
    }
    // Several numbered volumes: an ISBN that doesn't say which one it is can't be placed.
    if (volumes.size > 1) volumes.delete(null);
    for (const [number, { isbn }] of volumes) {
      // A record for one volume may number it in the title only ("No longer human. Volume 2").
      const inTitle = Number(part.join(' ').match(VOLUME)?.[1] ?? title.match(VOLUME)?.[1]) || null;
      const date = volumeDate(number ?? inTitle ?? 1, run, { today, releasedCount: opts.releasedCount ?? 0 });
      if (!date) continue;
      out.push({
        title: number && !inTitle ? `${title}, Vol. ${number}` : title,
        language: 'en',
        publisher,
        ...date,
        isbn13: isbn,
      });
    }
  }
  return out;
}

let nextAt = 0;

/** Waits for this job's turn, so its requests stay LIBRARY_GAP_MS apart. */
async function turn(gap: number) {
  const at = Math.max(Date.now(), nextAt);
  nextAt = at + gap;
  if (at > Date.now()) await new Promise((ok) => setTimeout(ok, at - Date.now()));
}

/**
 * One title search. An extra source: when it's down or busy the answer is just empty, as the
 * series is looked up again later anyway.
 */
export async function fetchLibraryOfCongress(
  name: string,
  opts: LibraryOptions & { gapMs?: number } = {},
): Promise<BookListing[]> {
  // Words only: quotes and other signs mean something in its search language.
  const words = name
    .normalize('NFKD')
    .replace(/[\u0300-\u036f'’‘`]/g, '')
    .replace(/[^\p{L}\p{N}]+/gu, ' ')
    .trim();
  if (!words) return [];
  await turn(opts.gapMs ?? LIBRARY_GAP_MS);
  const params = new URLSearchParams({
    version: '1.1',
    operation: 'searchRetrieve',
    recordSchema: 'marcxml',
    maximumRecords: String(MAX_RECORDS),
    query: `bath.title="${words.toLowerCase()}"`,
  });
  try {
    const res = await fetch(`${API}?${params}`, { signal: AbortSignal.timeout(TIMEOUT_MS) });
    if (!res.ok) {
      await res.body?.cancel();
      return [];
    }
    return libraryListings(await res.text(), opts);
  } catch {
    return [];
  }
}
