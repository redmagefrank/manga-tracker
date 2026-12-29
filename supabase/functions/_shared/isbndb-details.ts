// ISBNdb's dates, descriptions and covers for the books we already have, asked for by ISBN. They
// are kept apart from the catalogue (table isbndb_books, bucket isbndb-covers), so all of it can
// be taken out again, and the app shows a date or cover of theirs only where there is no other.
// Its terms: kept only while subscribed (docs/isbndb.md). Server only.

import { ISBNDB_GAP_MS, IsbndbRefused, type IsbndbBook } from './isbndb.ts';
import { toIsoDate } from './volume-parse.ts';

const API = 'https://api2.isbndb.com/books';
/** ISBNs in one request: the most the smallest plan is said to allow. */
export const ISBNDB_BULK = 100;

type DetailBook = IsbndbBook & {
  synopsis?: string | null;
  synopsys?: string | null; // spelled so in older answers
  overview?: string | null;
  image?: string | null;
  image_original?: string | null;
};

export type IsbndbDetails = {
  isbn: string;
  release_date: string | null;
  date_approximate: boolean;
  description: string | null;
  /** Where the picture can be fetched now: the sharp one's address stops working after two hours. */
  images: string[];
  /** As ISBNdb has it, to check it is the volume it's meant to be. Never saved. */
  book: IsbndbBook;
};

const ENTITIES: Record<string, string> = { amp: '&', lt: '<', gt: '>', quot: '"', apos: "'", nbsp: ' ', '#39': "'" };

/** A description as plain text, its paragraphs kept; null when there is nothing worth showing. */
export function plainDescription(html: string | null | undefined): string | null {
  const text = (html ?? '')
    .replace(/<\s*(?:br|\/p|\/div|\/li)\s*\/?>/gi, '\n')
    .replace(/<[^>]*>/g, '')
    .replace(/&(#?\w+);/g, (all, name: string) => {
      const code = /^#x?[\da-f]+$/i.test(name) ? Number(name.replace(/^#x/i, '0x').replace(/^#/, '')) : NaN;
      return ENTITIES[name.toLowerCase()] ?? (code > 31 && code < 0x110000 ? String.fromCodePoint(code) : all);
    })
    .replace(/[^\S\n]+/g, ' ')
    .replace(/ ?\n ?/g, '\n')
    .replace(/\n{3,}/g, '\n\n')
    .trim();
  if (text.length < 40) return null;
  return text.length > 2500 ? `${text.slice(0, 2500).replace(/\s+\S*$/, '')}…` : text;
}

export function isbndbDetails(b: DetailBook): IsbndbDetails | null {
  if (!b.isbn13) return null;
  const { date, approximate } = toIsoDate(String(b.date_published ?? '').slice(0, 10));
  const real = date && !Number.isNaN(Date.parse(date)) && date >= '1970' ? date : null;
  return {
    isbn: b.isbn13,
    release_date: real,
    date_approximate: Boolean(real) && approximate,
    description: plainDescription(b.synopsis ?? b.synopsys ?? b.overview),
    images: [b.image_original, b.image].filter((u): u is string => /^https:\/\//.test(u ?? '')),
    book: b,
  };
}

/** What ISBNdb has for up to ISBNDB_BULK ISBNs, by ISBN. Books it doesn't have are missing. */
export async function isbndbByIsbn(isbns: readonly string[], key: string): Promise<Map<string, IsbndbDetails>> {
  const res = await fetch(API, {
    method: 'POST',
    headers: { Authorization: key, Accept: 'application/json', 'Content-Type': 'application/json' },
    body: JSON.stringify({ isbns: isbns.slice(0, ISBNDB_BULK) }),
    signal: AbortSignal.timeout(30000),
  });
  if (res.status === 404) {
    await res.body?.cancel();
    return new Map();
  }
  if (!res.ok) {
    const message = `ISBNdb said ${res.status}: ${(await res.text().catch(() => '')).slice(0, 200)}`;
    throw [401, 402, 403, 429].includes(res.status) ? new IsbndbRefused(message) : new Error(message);
  }
  const json = await res.json();
  const books = (json.data ?? json.books) as DetailBook[] | undefined;
  if (!Array.isArray(books)) throw new Error(`ISBNdb's answer had no list of books (${Object.keys(json).join(', ')})`);
  const asked = new Set(isbns);
  const found = books.map(isbndbDetails).filter((d): d is IsbndbDetails => d !== null && asked.has(d.isbn));
  await new Promise((ok) => setTimeout(ok, ISBNDB_GAP_MS)); // its pace: one request a second
  return new Map(found.map((d) => [d.isbn, d]));
}
