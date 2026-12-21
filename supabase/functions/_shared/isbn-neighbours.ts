// Finds a missing book by its neighbours' ISBNs. Publishers number a run of books in order
// (VIZ's One Piece 3-in-1s 7, 8 and 10 are 978-1-4215-5500-3, -5501-0 and -5504-1), so the
// missing 9 is one of the few ISBNs in between. Each one is looked up, and only a book whose
// title names the series and the missing number is taken. This finds books the catalogues
// file under a plain name: One Piece 3-in-1 no. 9 is listed as "One Piece, Vol. 9", which a
// search for "One Piece Omnibus 9" never matches.

import { type BookListing, isDigitalIsbn, type ParsedVolume, parseOmnibuses, parseVolumes } from './volume-parse.ts';

/** ISBNs looked up at most between two neighbours: a wider gap isn't one run of books. */
export const NEIGHBOUR_MAX_STEPS = 12;

/** The check digit of a 12-digit ISBN-13 body. */
export function isbn13CheckDigit(body: string): string {
  let sum = 0;
  for (let i = 0; i < 12; i++) sum += Number(body[i]) * (i % 2 ? 3 : 1);
  return String((10 - (sum % 10)) % 10);
}

const ISBN13 = /^97[89]\d{10}$/;

/**
 * The ISBNs strictly between two ISBN-13s, when they are close (at most maxSteps apart)
 * and in the same publisher's block. Empty otherwise.
 */
export function isbnsBetween(low: string, high: string, maxSteps = NEIGHBOUR_MAX_STEPS): string[] {
  if (!ISBN13.test(low) || !ISBN13.test(high)) return [];
  // Same registration group and publisher: the first 9 digits cover both for most publishers,
  // and a gap of at most maxSteps never crosses a publisher's block in practice.
  if (low.slice(0, 9) !== high.slice(0, 9)) return [];
  const a = Number(low.slice(3, 12));
  const b = Number(high.slice(3, 12));
  if (!(b > a + 1) || b - a > maxSteps) return [];
  const out: string[] = [];
  for (let n = a + 1; n < b; n++) {
    const body = low.slice(0, 3) + String(n).padStart(9, '0');
    out.push(body + isbn13CheckDigit(body));
  }
  return out;
}

export type LineBook = { number: number; isbn: string | null };

/**
 * ISBNs that may be book `slot` of a line (singles, or one edition such as the 3-in-1s): the
 * ones between the nearest known books below and above it. There must be at least one ISBN
 * for each missing number between them. ISBNs already used by the series are left out.
 */
export function neighbourIsbns(
  line: LineBook[],
  slot: number,
  used: ReadonlySet<string | null>,
  maxSteps = NEIGHBOUR_MAX_STEPS,
): string[] {
  const known = line.filter((b) => b.isbn && ISBN13.test(b.isbn)).sort((x, y) => x.number - y.number);
  const below = known.filter((b) => b.number < slot).at(-1);
  const above = known.find((b) => b.number > slot);
  if (!below || !above) return [];
  const between = isbnsBetween(below.isbn!, above.isbn!, maxSteps);
  if (between.length < above.number - below.number - 1) return [];
  // An ebook's ISBN can sit between two print ones (see isDigitalIsbn): never a shelf copy.
  return between.filter((i) => !used.has(i) && !isDigitalIsbn(i));
}

/**
 * The book a listing found by ISBN is, if it is book `slot` of this series: its title must
 * name the series and that number (or, for a collected book, the volumes it holds).
 */
export function listingFitsSlot(
  listing: BookListing,
  names: string[],
  slot: number,
  collected: { from: number; to: number } | null,
): ParsedVolume | null {
  const single = parseVolumes([listing], names).find((v) => !v.inferred && v.isbn && v.number === slot);
  if (single) return single;
  if (!collected) return null;
  const o = parseOmnibuses([listing], names).find(
    (b) =>
      b.isbn &&
      (b.coversFrom !== null ? b.coversFrom === collected.from && b.coversTo === collected.to : b.number === slot),
  );
  return o
    ? {
        number: slot,
        releaseDate: o.releaseDate,
        approximateDate: o.approximateDate,
        isbn: o.isbn,
        coverUrl: o.coverUrl,
        inferred: false,
      }
    : null;
}
