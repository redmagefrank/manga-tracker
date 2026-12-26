// ISBNdb (isbndb.com), a paid catalogue asked for ISBNs only. Its terms let us keep bare ISBNs
// and nothing else, so its titles, publishers and dates are read here to tell which volume of
// which series a book is, and then dropped: a match is a volume number and an ISBN. Dates and
// covers come from the other sources. Server only.

import {
  ENGLISH_ISBN,
  isDigitalIsbn,
  mangaPublisherFits,
  notMangaBook,
  parseOmnibuses,
  parseVolumes,
  searchNames,
  singleVolume,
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

export type IsbndbMatch = { edition: string; number: number; isbn: string };

/** Which volume each book is, by the same rules as every other source: numbers and ISBNs only. */
export function isbndbMatches(
  listings: BookListing[],
  names: string[],
  opts: { multiVolume?: boolean } = {},
): IsbndbMatch[] {
  const singles = parseVolumes(listings, names).map((v) => ({ edition: 'standard', number: v.number, isbn: v.isbn }));
  const collected = parseOmnibuses(listings, names).map((o) => ({
    edition: String(o.line),
    number: o.number,
    isbn: o.isbn,
  }));
  const found = [...singles, ...collected].filter((v): v is IsbndbMatch => Boolean(v.isbn));
  if (found.length || opts.multiVolume) return found;
  const one = singleVolume(listings, names);
  return one?.isbn ? [{ edition: 'standard', number: 1, isbn: one.isbn }] : [];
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
): Promise<{ books: IsbndbBook[]; requests: number }> {
  const books: IsbndbBook[] = [];
  let requests = 0;
  for (let page = 1; page <= MAX_PAGES; page++) {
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
