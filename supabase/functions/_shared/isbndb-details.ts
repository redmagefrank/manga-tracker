// ISBNdb's dates, descriptions and covers for the books we already have, asked for by ISBN. They
// are kept apart from the catalogue (table isbndb_books, bucket isbndb-covers), so all of it can
// be taken out again, and the app shows a date or cover of theirs only where there is no other.
// Its terms: kept only while subscribed (docs/isbndb.md). Server only.

import { namesOne, type Creators } from './creators.ts';
import { bookDoubt, fullTitle, ISBNDB_GAP_MS, isbndbMatches, IsbndbRefused, type Doubt, type IsbndbBook } from './isbndb.ts';
import { mangaPublisherFits, nameKey, toIsoDate } from './volume-parse.ts';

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

/**
 * Why the book under a volume's saved ISBN is not that volume; null when it is. Saved ISBNs can be
 * wrong: the first covers fetched by ISBN showed a 1969 novel for Helter Skelter. The title must name the series
 * and the volume, and the author (or, when none is given, the publisher) must be the series'.
 */
export function wrongBook(
  b: IsbndbBook,
  volume: { number: number; edition: string },
  names: string[],
  series: { publishers: readonly string[]; creators: Creators | null },
): Doubt | 'another title' | null {
  const { title, subtitle } = fullTitle(b);
  const whole = `${title} ${subtitle ?? ''}`;
  const single = volume.edition === 'standard';
  const listing = [{ title, subtitle, isbn13: b.isbn13, language: 'en' }];
  const same = single && isbndbMatches(listing, names).find((m) => m.edition === 'standard' && m.number === volume.number);
  const key = nameKey(whole);
  const named = names.some((n) => nameKey(n).length >= 4 && key.includes(nameKey(n)));
  const numbered = new RegExp(`(?:^|\\D)0*${volume.number}(?:\\D|$)`).test(whole);
  const doubt = bookDoubt(b, series, Boolean(same && same.unnumbered));
  const maker = namesOne(b.authors ?? [], series.creators?.artists ?? []);
  // A title written another way, or a collected book: only with the artist's name on it.
  if (!same && !(named && maker && (numbered || !single))) {
    return doubt && doubt !== 'no author given' && doubt !== 'series details missing' ? doubt : 'another title';
  }
  if (doubt === 'another publisher' || doubt === 'no publisher given') return maker ? null : doubt; // a library binding
  if (doubt === 'no author given' || doubt === 'series details missing') {
    const sure = same && !same.unnumbered && b.publisher && mangaPublisherFits(b.publisher, series.publishers);
    return sure ? null : doubt;
  }
  return doubt;
}

/**
 * What still counts against a book whose ISBN another source has confirmed (`sure`): that ISBNdb
 * knows it as a novel or as another book. It often leaves out the volume number, or spells the author otherwise.
 */
export function doubtLeft(doubt: string | null, sure: boolean): string | null {
  return sure && /^another (?:title|author|publisher)$/.test(doubt ?? '') ? null : doubt;
}

/**
 * ISBNdb's stand-in for a missing cover ("Note: This is not the actual book cover"): the title on a
 * plain band over a plain block of another colour. Checked on 55 real answers.
 */
export function looksMadeUp(rgba: Uint8Array | Uint8ClampedArray, width: number, height: number): boolean {
  const at = (x: number, y: number) => 4 * (Math.floor(y) * width + Math.floor(x));
  const counts = new Map<number, number>();
  let seen = 0;
  for (let y = height * 0.44; y < height * 0.66; y += height / 150)
    for (let x = width * 0.03; x < width * 0.97; x += width / 100) {
      const i = at(x, y);
      const shade = (Math.floor(rgba[i] / 24) << 8) | (Math.floor(rgba[i + 1] / 24) << 4) | Math.floor(rgba[i + 2] / 24);
      counts.set(shade, (counts.get(shade) ?? 0) + 1);
      seen++;
    }
  if (Math.max(...counts.values()) / seen < 0.6) return false;
  const row = (y: number) => {
    const sum = [0, 0, 0];
    for (let n = 0; n < 100; n++) for (let c = 0; c < 3; c++) sum[c] += rgba[at((n * width) / 100, y) + c] / 100;
    return sum;
  };
  for (let y = 0.33; y < 0.48; y += 1 / 150) {
    const [a, b] = [row(height * y), row(height * (y + 0.02))];
    if (a.reduce((n, v, c) => n + Math.abs(v - b[c]), 0) > 250) return true;
  }
  return false;
}
