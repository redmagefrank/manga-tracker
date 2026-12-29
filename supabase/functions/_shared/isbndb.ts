// ISBNdb (isbndb.com), a paid catalogue asked for ISBNs only. Its terms let us keep bare ISBNs
// and nothing else, so its titles, publishers and dates are read here to tell which volume of
// which series a book is, and then dropped: a match is a volume number and an ISBN. Dates and
// covers come from the other sources. Server only.

import {
  ENGLISH_ISBN,
  isDigitalIsbn,
  mangaPublisherFits,
  notMangaBook,
  oddPublisherIsbn,
  parseOmnibuses,
  parseVolumes,
  searchNames,
  singleVolume,
  strayIsbns,
  type BookListing,
} from './volume-parse.ts';

const API = 'https://api2.isbndb.com/search/books';
const PAGE = 100;
const MAX_PAGES = 3;
const TIMEOUT_MS = 20000;
/** Between two requests: the smallest plan is said to allow one a second. */
export const ISBNDB_GAP_MS = 1100;

export type IsbndbBook = {
  isbn13?: string;
  title?: string;
  title_long?: string;
  publisher?: string;
  language?: string;
  date_published?: string | number;
  binding?: string;
  subjects?: string[];
};

/** The key was refused or its limit is used up: nothing more is worth asking this run. */
export class IsbndbRefused extends Error {}

const NOT_A_SHELF_BOOK =
  /\be-?book|\bkindle\b|\bepub\b|\bpdf\b|\belectronic\b|\bdigital\b|\baudio|\bmp3\b|\bcd\b|\bcassette\b|\blibrary binding\b|\bturtleback\b|\bcalendar\b|\bcards?\b/i;

/**
 * The printed English books in an answer that may be the series': one that names no publisher, or
 * one no manga of the series could be from, is left out, and so are ebooks, audiobooks, novels,
 * books older than the series and books not out yet. Paperbacks come first, as the first ISBN
 * found for a volume is the one kept.
 */
export function isbndbListings(
  books: readonly IsbndbBook[],
  opts: { publishers?: readonly string[]; startYear?: number | null; today?: string } = {},
): BookListing[] {
  const today = opts.today ?? new Date().toISOString().slice(0, 10);
  const kept = books.filter((b) => {
    const isbn = b.isbn13 ?? '';
    if (!/^\d{13}$/.test(isbn) || !ENGLISH_ISBN.test(isbn) || isDigitalIsbn(isbn)) return false;
    if (b.language && !/^en/i.test(b.language)) return false;
    if (NOT_A_SHELF_BOOK.test(b.binding ?? '')) return false;
    if (!b.publisher || !mangaPublisherFits(b.publisher, opts.publishers ?? [])) return false;
    if (notMangaBook({ publisher: b.publisher, subject: b.subjects })) return false;
    const date = String(b.date_published ?? '').slice(0, 10);
    if (date && date > today) return false;
    return !(opts.startYear && /^\d{4}/.test(date) && Number(date.slice(0, 4)) < opts.startYear);
  });
  const hardcover = (b: IsbndbBook) => Number(/hard/i.test(b.binding ?? ''));
  return kept
    .sort((a, b) => hardcover(a) - hardcover(b))
    .map((b) => ({
      ...fullTitle(b),
      language: 'en',
      publisher: b.publisher,
      isbn13: b.isbn13,
    }));
}

/**
 * The long title often holds the volume number the short one lacks ("Darwin's Game" and
 * "Darwin's Game Vol. 2"), so it is the one read when it only adds to the short one.
 */
function fullTitle(b: IsbndbBook): { title: string; subtitle: string | null } {
  const short = b.title?.trim() ?? '';
  const long = b.title_long?.trim() ?? '';
  if (!short || long.toLowerCase().startsWith(short.toLowerCase())) return { title: long || short, subtitle: null };
  return { title: short, subtitle: long || null };
}

/** `unnumbered`: the listing named no volume, so it counts as a series' one book. */
export type IsbndbMatch = { edition: string; number: number; isbn: string; unnumbered?: boolean };

/** How many ISBNs are read for one volume: its paperback, ebook and other printings. */
const MAX_PER_VOLUME = 4;

/**
 * Which volume each book is, by the same rules as every other source: numbers and ISBNs only. A
 * volume can come back with several ISBNs, likeliest first: ISBNdb lists ebooks beside print books
 * and often doesn't say which is which (of 124 known volumes, 30 had the ebook first).
 */
export function isbndbMatches(
  listings: BookListing[],
  names: string[],
  opts: { multiVolume?: boolean } = {},
): IsbndbMatch[] {
  const out: IsbndbMatch[] = [];
  let left = listings;
  // The same books read again without the ISBNs already taken, for each volume's next one.
  const next = (found: IsbndbMatch[]) => {
    out.push(...found);
    const taken = new Set(found.map((f) => f.isbn));
    left = left.filter((l) => !l.isbn13 || !taken.has(l.isbn13));
    return found.length > 0;
  };
  for (let round = 0; round < MAX_PER_VOLUME; round++) {
    const found = [
      ...parseVolumes(left, names).map((v) => ({ edition: 'standard', number: v.number, isbn: v.isbn })),
      ...parseOmnibuses(left, names).map((o) => ({ edition: String(o.line), number: o.number, isbn: o.isbn })),
    ].filter((v): v is IsbndbMatch => Boolean(v.isbn));
    if (!next(found)) break;
  }
  if (out.length || opts.multiVolume) return out;
  for (let round = 0; round < MAX_PER_VOLUME; round++) {
    const one = singleVolume(left, names);
    if (!one?.isbn || !next([{ edition: 'standard', number: 1, isbn: one.isbn, unnumbered: true }])) break;
  }
  return out;
}

let nextAt = 0;
async function turn(gap: number) {
  const at = Math.max(Date.now(), nextAt);
  nextAt = at + gap;
  if (at > Date.now()) await new Promise((ok) => setTimeout(ok, at - Date.now()));
}

/** One text search, all its pages up to MAX_PAGES. Throws when ISBNdb doesn't answer properly. */
export async function searchIsbndb(
  name: string,
  key: string,
  gapMs = ISBNDB_GAP_MS,
  pages = MAX_PAGES,
): Promise<{ books: IsbndbBook[]; requests: number }> {
  const books: IsbndbBook[] = [];
  let requests = 0;
  for (let page = 1; page <= pages; page++) {
    await turn(gapMs);
    requests++;
    const params = new URLSearchParams({ text: name.slice(0, 150), page: String(page), pageSize: String(PAGE) });
    const res = await fetch(`${API}?${params}`, {
      headers: { Authorization: key, Accept: 'application/json' },
      signal: AbortSignal.timeout(TIMEOUT_MS),
    });
    if (res.status === 404) {
      await res.body?.cancel();
      break; // no books
    }
    if (!res.ok) {
      const said = (await res.text().catch(() => '')).slice(0, 200);
      const message = `ISBNdb said ${res.status}: ${said}`;
      if ([401, 402, 403, 429].includes(res.status)) throw new IsbndbRefused(message);
      throw new Error(message);
    }
    const json = await res.json();
    // "data" in the current documentation, "books" in older ones.
    const got = (json.data ?? json.books) as IsbndbBook[] | undefined;
    if (!Array.isArray(got)) throw new Error(`ISBNdb's answer had no list of books (${Object.keys(json).join(', ')})`);
    books.push(...got);
    if (got.length < PAGE || page * PAGE >= Number(json.total ?? 0)) break;
  }
  return { books, requests };
}

/** The volumes ISBNdb has for a series: its first name is searched, then its second if that finds none. */
export async function isbndbVolumes(
  names: string[],
  key: string,
  opts: { publishers?: readonly string[]; startYear?: number | null; multiVolume?: boolean; gapMs?: number } = {},
): Promise<{ found: IsbndbMatch[]; books: number; requests: number }> {
  let books = 0;
  let requests = 0;
  for (const name of searchNames(names).slice(0, 2)) {
    const answer = await searchIsbndb(name, key, opts.gapMs);
    books += answer.books.length;
    requests += answer.requests;
    const found = isbndbMatches(isbndbListings(answer.books, opts), names, opts);
    if (found.length) return { found, books, requests };
  }
  return { found: [], books, requests };
}

/** One volume looked for by its number, when the search for the series didn't show it. */
export async function isbndbVolume(
  names: string[],
  number: number,
  key: string,
  opts: { publishers?: readonly string[]; startYear?: number | null; gapMs?: number } = {},
): Promise<{ found: IsbndbMatch[]; requests: number }> {
  const name = searchNames(names)[0];
  if (!name) return { found: [], requests: 0 };
  const { books, requests } = await searchIsbndb(`${name} ${number}`, key, opts.gapMs, 1);
  const found = isbndbMatches(isbndbListings(books, opts), names, { multiVolume: true });
  return { found: found.filter((f) => f.edition === 'standard' && f.number === number), requests };
}

type SavedBook = { number: number; edition: string; isbn: string | null; release_date: string | null };

/**
 * The books to save out of what ISBNdb has for a series: one print ISBN for each volume without one.
 * `isPrint` says whether an ISBN is a printed book's (see printVerdict).
 */
export async function isbndbPicks(
  found: IsbndbMatch[],
  saved: readonly SavedBook[],
  isPrint: (isbn: string) => Promise<boolean>,
  /** Volumes the English edition has, when known: no volume past it is added. */
  count?: number | null,
): Promise<{ number: number; edition: string; isbn: string }[]> {
  const row = (m: { edition: string; number: number }) =>
    saved.find((s) => s.edition === m.edition && s.number === m.number);
  const used = new Set(saved.map((s) => s.isbn).filter(Boolean));
  const wanted = found.filter((m) => {
    if (used.has(m.isbn) || row(m)?.isbn) return false;
    // A collected book isn't added: which volumes it holds isn't known here.
    return row(m) || (m.edition === 'standard' && m.number > 0 && (!count || m.number <= count));
  });
  const volumes = new Map<string, IsbndbMatch[]>();
  for (const m of wanted) {
    const key = `${m.edition}:${m.number}`;
    volumes.set(key, [...(volumes.get(key) ?? []), m]);
  }
  const picks: { number: number; edition: string; isbn: string }[] = [];
  const queue = [...volumes.values()];
  const worker = async () => {
    for (let options = queue.shift(); options; options = queue.shift()) {
      const print: string[] = [];
      for (const m of options) {
        if (await isPrint(m.isbn)) print.push(m.isbn);
        if (print.length && !m.unnumbered) break;
      }
      // Two printed books by the bare name: one may be the novel (I Want to Eat Your Pancreas).
      if (!print.length || (options[0].unnumbered && print.length > 1)) continue;
      picks.push({ number: options[0].number, edition: options[0].edition, isbn: print[0] });
    }
  };
  await Promise.all([worker(), worker(), worker()]); // a few at a time, to stay polite to the cover sites
  // Another book with the same name, going by the volumes around it.
  const singles = [
    ...saved.filter((s) => s.edition === 'standard' && s.isbn).map((s) => ({ ...s, releaseDate: s.release_date })),
    ...picks.filter((p) => p.edition === 'standard').map((p) => ({ ...p, releaseDate: null })),
  ];
  const stray = strayIsbns(singles);
  const once = new Set<string>();
  return picks
    .sort((a, b) => a.number - b.number)
    .filter((p) => {
      if (once.has(p.isbn)) return false;
      once.add(p.isbn);
      return p.edition !== 'standard' || !(stray.has(p.number) || oddPublisherIsbn(singles, p.number, p.isbn));
    });
}
