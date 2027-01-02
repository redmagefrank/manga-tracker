// ISBNdb (isbndb.com), a paid catalogue asked for ISBNs only. Its terms let us keep bare ISBNs
// and nothing else, so its titles, publishers and dates are read here to tell which volume of
// which series a book is, and then dropped: a match is a volume number and an ISBN. Dates and
// covers come from the other sources. Server only.

import { bookIdentity, type BookFacts, type SeriesIdentity } from './book-identity.ts';
import { namesOne, samePerson, type Creators } from './creators.ts';
import {
  ENGLISH_ISBN,
  isDigitalIsbn,
  mangaPublisherFits,
  notMangaBook,
  oddPublisherIsbn,
  parseOmnibuses,
  parseVolumes,
  publisherGroup,
  nameKey,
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
  authors?: string[];
};

/** The key was refused or its limit is used up: nothing more is worth asking this run. */
export class IsbndbRefused extends Error {}

const NOT_A_SHELF_BOOK =
  /\be-?book|\bkindle\b|\bepub\b|\bpdf\b|\belectronic\b|\bdigital\b|\baudio|\bmp3\b|\bcd\b|\bcassette\b|\blibrary binding\b|\bturtleback\b|\bcalendar\b|\bcards?\b/i;

const AUDIO_PUBLISHER =
  /\baudio|\baudible\b|^(?:tantor|recorded books|dreamscape|podium|blackstone|brilliance|listening library)\b/i;

/**
 * The printed English books in an answer that may be the series'. Ebooks, audiobooks, books older
 * than the series and books not out yet are left out. A novel's label or an unknown publisher only
 * moves a book back: bookDoubt weighs those. Paperbacks come before hardcovers.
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
    if (NOT_A_SHELF_BOOK.test(b.binding ?? '') || AUDIO_PUBLISHER.test(b.publisher?.trim() ?? '')) return false;
    const date = String(b.date_published ?? '').slice(0, 10);
    if (date && date > today) return false;
    return !(opts.startYear && /^\d{4}/.test(date) && Number(date.slice(0, 4)) < opts.startYear);
  });
  const unlikely = (b: IsbndbBook) =>
    Number(!mangaPublisherFits(b.publisher, opts.publishers ?? []) || notMangaBook({ publisher: b.publisher, subject: b.subjects }));
  const hardcover = (b: IsbndbBook) => Number(/hard/i.test(b.binding ?? ''));
  return kept
    .sort((a, b) => unlikely(a) - unlikely(b) || hardcover(a) - hardcover(b))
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
export function fullTitle(b: IsbndbBook): { title: string; subtitle: string | null } {
  const short = b.title?.trim() ?? '';
  const long = b.title_long?.trim() ?? '';
  if (!short || long.toLowerCase().startsWith(short.toLowerCase())) return { title: long || short, subtitle: null };
  return { title: short, subtitle: long || null };
}

/** Why a book that seems to be the series' isn't saved. */
export type Doubt =
  // Refused: clearly something else.
  | 'ebook'
  | 'a novel'
  | 'another book'
  | "another series' book"
  // To look at: another source couldn't settle it either.
  | 'no author given'
  | 'another author'
  | 'no publisher given'
  | 'another publisher'
  | 'series details missing'
  | 'may be the novel'
  | 'no volume number'
  | 'past the last known volume'
  | 'two books fit'
  | 'numbered unlike its neighbours'
  | 'another title'
  | 'the checks disagree'
  | 'not proven to be in print';
export const REFUSED: ReadonlySet<Doubt> = new Set<Doubt>(['ebook', 'a novel', 'another book', "another series' book"]);

/**
 * `unnumbered`: the listing named no volume, so it counts as a series' one book.
 * `doubt`: what about the book doesn't fit the series. `book`: as ISBNdb has it, never saved.
 */
export type IsbndbMatch = {
  edition: string;
  number: number;
  isbn: string;
  unnumbered?: boolean;
  doubt?: Doubt;
  book?: IsbndbBook;
};

const COMIC = /\bmanga\b|\bmanhwa\b|\bmanhua\b|\bcomics?\b|\bgraphic novels?\b/i;

/**
 * What about a book doesn't fit the series; null when nothing does. The manga's own artist is the
 * best proof: a novel names only its writer and illustrator, whatever its tags say (Open Library
 * tags the novel I Want to Eat Your Pancreas "Manga"). So a novel's label, or a publisher the
 * series isn't known to have, never rules a book out by itself when the artist is named.
 */
export function bookDoubt(
  b: IsbndbBook,
  series: { publishers: readonly string[]; creators: Creators | null },
  unnumbered = false,
): Doubt | null {
  if (!series.creators?.all.length) return 'series details missing';
  const { all, artists, novel } = series.creators;
  const authors = (b.authors ?? []).filter((a) => a.trim());
  const artist = namesOne(authors, artists);
  const labelled = notMangaBook({ publisher: b.publisher, subject: b.subjects });

  const publisher = b.publisher?.trim() ?? '';
  const group = publisherGroup(publisher);
  const key = nameKey(publisher);
  const listed = series.publishers.some((p) => {
    const k = nameKey(p);
    return (group && publisherGroup(p) === group) || (k.length >= 3 && key.length >= 3 && (key.includes(k) || k.includes(key)));
  });
  // A manga publisher not listed for the series: a new licence or reissue, if the artist is right.
  const known = Boolean(publisher) && mangaPublisherFits(publisher, series.publishers);

  if (labelled && authors.length && artists.length && !artist) return 'a novel';
  if (!authors.length) return labelled ? 'may be the novel' : 'no author given';
  if (!namesOne(authors, all)) return listed || (known && !series.publishers.length) ? 'another author' : 'another book';
  if (labelled || novel || unnumbered) {
    if (!artist) return 'may be the novel';
    // One person made both: only what the book is filed under can tell.
    const alone = all.every((p) => artists.some((a) => samePerson(a, p)));
    const comic = COMIC.test([b.title, b.title_long, ...(b.subjects ?? [])].join(' | '));
    if ((labelled || novel) && alone && !comic) return 'may be the novel';
  }
  if (!publisher) return 'no publisher given';
  return listed || labelled || (known && artist) || (known && !series.publishers.length) ? null : 'another publisher';
}

/** How many ISBNs are read for one volume: its paperback, ebook and other printings. */
const MAX_PER_VOLUME = 6;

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

export type IsbndbSeries = {
  /** Its English publishers, as MangaUpdates lists them. */
  publishers: readonly string[];
  creators: Creators | null;
  startYear?: number | null;
  multiVolume?: boolean;
  gapMs?: number;
};

/** The series' volumes among the books of an answer, each with what doesn't fit, if anything. */
function judged(books: readonly IsbndbBook[], names: string[], series: IsbndbSeries): IsbndbMatch[] {
  return isbndbMatches(isbndbListings(books, series), names, series).map((m) => {
    const book = books.find((b) => b.isbn13 === m.isbn);
    const doubt = book && bookDoubt(book, series, m.unnumbered);
    return { ...m, ...(doubt ? { doubt } : {}), book };
  });
}

/** What Open Library has under an ISBN: this edition's own record. Null when none, or no answer. */
async function openLibraryBook(isbn: string): Promise<(IsbndbBook & { paper: boolean }) | null> {
  const get = async (view: string) => {
    try {
      const res = await fetch(`https://openlibrary.org/api/books?bibkeys=ISBN:${isbn}&jscmd=${view}&format=json`, {
        signal: AbortSignal.timeout(10000),
      });
      if (res.ok) return (await res.json())?.[`ISBN:${isbn}`] ?? null;
      await res.body?.cancel();
    } catch {
      // No answer counts as no record.
    }
    return null;
  };
  const [data, more] = await Promise.all([get('data'), get('details')]);
  const d = more?.details ?? {};
  if (!data?.title && !d.title) return null;
  const list = (v: unknown): string[] =>
    (Array.isArray(v) ? v : []).map((x) => (typeof x === 'string' ? x : x?.name)).filter((x) => typeof x === 'string');
  const title = data?.title ?? d.title;
  const subtitle = data?.subtitle ?? d.subtitle;
  return {
    isbn13: isbn,
    title: subtitle ? `${title}: ${subtitle}` : title,
    authors: [...new Set([...list(data?.authors), ...list(d.authors), ...list(d.contributions)])],
    publisher: list(data?.publishers)[0] ?? list(d.publishers)[0],
    // The work's tags, which can mix the manga and the novel: the edition's own only.
    subjects: list(d.subjects),
    paper: /paperback|hardcover|hardback|softcover/i.test(d.physical_format ?? ''),
  };
}

/**
 * Whether Open Library's record of a doubtful book settles it: the same volume of the series by
 * its title, and with its author or publisher in place of ISBNdb's, nothing is left that doesn't fit.
 */
export function settler(names: string[], series: IsbndbSeries) {
  return async (m: IsbndbMatch): Promise<{ doubt?: Doubt; paper: boolean; numbered: boolean } | null> => {
    const other = await openLibraryBook(m.isbn);
    if (!other) return null;
    const listing = [{ title: other.title ?? '', isbn13: m.isbn, language: 'en' }];
    const same = isbndbMatches(listing, names, { multiVolume: !m.unnumbered }).find(
      (x) => x.edition === m.edition && x.number === m.number,
    );
    if (!same) return null;
    const unnumbered = Boolean(m.unnumbered && same.unnumbered);
    const b = m.book ?? {};
    const versions = [
      other,
      { ...b, authors: other.authors },
      { ...b, publisher: other.publisher ?? b.publisher },
    ].map((v) => bookDoubt(v, series, unnumbered));
    const doubt = versions.includes(null) ? undefined : (versions.find((v) => v === 'a novel') ?? m.doubt);
    return { doubt, paper: other.paper, numbered: !unnumbered };
  };
}

/** The volumes ISBNdb has for a series: its first name is searched, then its second if that finds none. */
export async function isbndbVolumes(
  names: string[],
  key: string,
  series: IsbndbSeries,
): Promise<{ found: IsbndbMatch[]; books: number; requests: number }> {
  let books = 0;
  let requests = 0;
  for (const name of searchNames(names).slice(0, 2)) {
    const answer = await searchIsbndb(name, key, series.gapMs);
    books += answer.books.length;
    requests += answer.requests;
    const found = judged(answer.books, names, series);
    if (found.length) return { found, books, requests };
  }
  return { found: [], books, requests };
}

/** One volume looked for by its number, when the search for the series didn't show it. */
export async function isbndbVolume(
  names: string[],
  number: number,
  key: string,
  series: IsbndbSeries,
): Promise<{ found: IsbndbMatch[]; requests: number }> {
  const name = searchNames(names)[0];
  if (!name) return { found: [], requests: 0 };
  const { books, requests } = await searchIsbndb(`${name} ${number}`, key, series.gapMs, 1);
  const found = judged(books, names, { ...series, multiVolume: true });
  return { found: found.filter((f) => f.edition === 'standard' && f.number === number), requests };
}

type SavedBook = { number: number; edition: string; isbn: string | null; release_date: string | null };
export type IsbndbPick = { number: number; edition: string; isbn: string };
export type IsbndbHeld = IsbndbPick & { why: Doubt };

/**
 * What the check every other source's books go through (book-identity.ts) has against a book the
 * rules above let in. It knows the related series, whose books carry this one's name too (Battle
 * Angel Alita: Last Order). Where the two only disagree about the author, a person has to look.
 */
export function identityDoubt(b: BookFacts, volume: { edition: string; number: number }, series: SeriesIdentity): Doubt | null {
  const { verdict, why } = bookIdentity(b, volume, series);
  if (why === "another series' book") return why;
  if (why === 'another title' || why === 'another volume number') return 'another title';
  if (why === 'may be the novel') return why;
  if (why === 'an ebook') return 'ebook';
  return verdict === 'refused' ? 'the checks disagree' : null;
}

const MAX_SETTLED = 10; // doubtful books looked up elsewhere, per series

/**
 * The books to save out of what ISBNdb has for a series, one for each volume without an ISBN:
 * its author, publisher and volume number fit, and `verdict` (see printVerdict) proves it is a
 * printed book. A doubtful one is first looked up elsewhere (`settle`). A volume none of whose
 * books could be saved has them all in `held`, each with the reason.
 */
export async function isbndbPicks(
  found: IsbndbMatch[],
  saved: readonly SavedBook[],
  verdict: (isbn: string) => Promise<'print' | 'ebook' | 'unsure'>,
  opts: {
    /** Volumes the English edition has, when known, and whether that is all there will be. */
    count?: number | null;
    complete?: boolean;
    settle?: ReturnType<typeof settler>;
    /** Who the series is, and Open Library's own records, for the check every source goes through. */
    identity?: SeriesIdentity;
    /** Whether Google Books has a book as the novel or as the manga made from it; null: it doesn't tell. */
    kind?: (isbn: string, edition: string) => Promise<'novel' | 'manga' | null>;
    records?: (isbns: string[]) => Promise<ReadonlyMap<string, BookFacts | null>>;
  } = {},
): Promise<{ picks: IsbndbPick[]; held: IsbndbHeld[] }> {
  const { count, complete, settle, identity, records, kind } = opts;
  const row = (m: { edition: string; number: number }) =>
    saved.find((s) => s.edition === m.edition && s.number === m.number);
  const used = new Set(saved.map((s) => s.isbn).filter(Boolean));
  const volumes = new Map<string, IsbndbMatch[]>();
  for (const m of found) {
    if (used.has(m.isbn) || row(m)?.isbn || m.number <= 0) continue;
    // A collected book isn't added: which volumes it holds isn't known here.
    if (m.edition !== 'standard' && !row(m)) continue;
    const key = `${m.edition}:${m.number}`;
    volumes.set(key, [...(volumes.get(key) ?? []), m]);
  }
  // The publisher's count is often a few volumes behind, so the next ones in a row are believed.
  const have = new Set([...saved, ...found].filter((s) => s.edition === 'standard').map((s) => s.number));
  const past = (m: IsbndbMatch) => {
    if (m.edition !== 'standard' || !count || m.number <= count || row(m)) return false;
    if (complete) return true;
    for (let n = count + 1; n < m.number; n++) if (!have.has(n)) return true;
    return false;
  };
  const plain = ({ number, edition, isbn }: IsbndbMatch): IsbndbPick => ({ number, edition, isbn });
  let settled = 0;
  let picks: IsbndbPick[] = [];
  const held: IsbndbHeld[] = [];
  const queue = [...volumes.values()].sort((a, b) => a[0].number - b[0].number);
  const worker = async () => {
    for (let options = queue.shift(); options; options = queue.shift()) {
      const fit: IsbndbMatch[] = [];
      const doubted: { m: IsbndbMatch; why: Doubt }[] = [];
      for (const m of options) {
        const v = await verdict(m.isbn);
        const b = m.book;
        const other =
          b && identity ? identityDoubt({ ...fullTitle(b), authors: b.authors, publisher: b.publisher, isbn: m.isbn }, m, identity) : null;
        // Amazon can't be asked about 979 books, so no picture proves nothing about them.
        const rest: Doubt | undefined =
          v !== 'print'
            ? 'not proven to be in print'
            : m.unnumbered && count !== 1
              ? 'no volume number'
              : past(m)
                ? 'past the last known volume'
                : undefined;
        let why: Doubt | undefined =
          v === 'ebook' && m.isbn.startsWith('978')
            ? 'ebook'
            : ((other !== 'the checks disagree' && other !== 'may be the novel' ? other : null) ?? m.doubt ?? other ?? rest);
        // A novel has the manga's title and writer. Google Books is asked when it may be one, and when
        // the manga's artist isn't named: not every manga made from a novel is known to be.
        const drawn = identity?.creators?.artists ?? [];
        if (kind && (why === 'may be the novel' || (!why && b && drawn.length && !namesOne(b.authors ?? [], drawn)))) {
          const said = await kind(m.isbn, m.edition);
          if (said === 'novel') why = 'a novel';
          else if (said === 'manga') why = rest;
        }
        if (why) doubted.push({ m, why });
        else fit.push(m);
        if (fit.length && !m.unnumbered) break;
      }
      for (const d of fit.length ? [] : doubted) {
        if (!settle) break;
        if (REFUSED.has(d.why) || d.why === 'another title' || d.why === 'the checks disagree' || past(d.m) || settled >= MAX_SETTLED) continue;
        settled++;
        const r = await settle(d.m);
        if (!r) continue;
        if (r.doubt) {
          d.why = r.doubt;
          continue;
        }
        const print = r.paper || (await verdict(d.m.isbn)) === 'print';
        if (!print) d.why = 'not proven to be in print';
        else if (!r.numbered && count !== 1) d.why = 'no volume number';
        else {
          fit.push(d.m);
          break;
        }
      }
      if (fit.length > 1) held.push(...fit.map((m) => ({ ...plain(m), why: 'two books fit' as const })));
      else if (fit.length) picks.push(plain(fit[0]));
      else held.push(...doubted.map((d) => ({ ...plain(d.m), why: d.why })));
    }
  };
  await Promise.all([worker(), worker(), worker()]); // a few at a time, to stay polite to the cover sites
  // The ISBN's own record elsewhere may say it is another book than ISBNdb does.
  if (identity && records && picks.length) {
    const said = await records(picks.map((p) => p.isbn));
    const kept: IsbndbPick[] = [];
    for (const p of picks) {
      const record = said.get(p.isbn);
      let why = record ? identityDoubt(record, p, identity) : null;
      const known = why === 'may be the novel' && kind ? await kind(p.isbn, p.edition) : null;
      if (known) why = known === 'novel' ? 'a novel' : null;
      if (why) held.push({ ...p, why });
      else kept.push(p);
    }
    picks = kept;
  }
  // Another book with the same name, going by the volumes around it.
  const singles = [
    ...saved.filter((s) => s.edition === 'standard' && s.isbn).map((s) => ({ ...s, releaseDate: s.release_date })),
    ...picks.filter((p) => p.edition === 'standard').map((p) => ({ ...p, releaseDate: null })),
  ];
  const stray = strayIsbns(singles);
  const once = new Set<string>();
  picks = picks
    .sort((a, b) => a.number - b.number)
    .filter((p) => {
      const odd =
        once.has(p.isbn) ||
        (p.edition === 'standard' && (stray.has(p.number) || oddPublisherIsbn(singles, p.number, p.isbn)));
      once.add(p.isbn);
      if (odd) held.push({ ...p, why: 'numbered unlike its neighbours' });
      return !odd;
    });
  return { picks, held: held.sort((a, b) => a.number - b.number) };
}
