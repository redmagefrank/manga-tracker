// Finds a missing book by its neighbours' ISBNs. Publishers number a run of books in order
// (VIZ's One Piece 3-in-1s 7, 8 and 10 are 978-1-4215-5500-3, -5501-0 and -5504-1), so the
// missing 9 is one of the few ISBNs in between. Each one is looked up, and only a book whose
// title names the series and the missing number is taken. This finds books the catalogues
// file under a plain name: One Piece 3-in-1 no. 9 is listed as "One Piece, Vol. 9", which a
// search for "One Piece Omnibus 9" never matches.

import {
  type BookListing,
  isbnPublisher,
  isDigitalIsbn,
  type ParsedVolume,
  parseOmnibuses,
  parseVolumes,
  singleVolume,
  splitVolume,
} from './volume-parse.ts';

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

/** ISBNs looked up at most past the first or last known book of a run. */
export const EDGE_MAX_STEPS = 6;

/**
 * ISBNs that may be a book before the first known one or after the last (a missing volume 1 has
 * no book below it, so neighbourIsbns gives nothing). The two known books nearest the gap give
 * the run's step: Yen Press leaves one for the ebook, so No Longer Heroine 2 and 3 are
 * 978-1-9753-4650-8 and -4652-2, and volume 1 is two back, -4648-5. The likeliest comes first.
 */
export function edgeIsbns(line: LineBook[], slot: number, used: ReadonlySet<string | null>): string[] {
  const known = line.filter((b) => b.isbn && ISBN13.test(b.isbn)).sort((x, y) => x.number - y.number);
  if (known.length < 2) return [];
  const before = slot < known[0].number;
  if (!before && slot < known[known.length - 1].number) return [];
  const [near, next] = before ? [known[0], known[1]] : [known[known.length - 1], known[known.length - 2]];
  if (Math.abs(near.number - next.number) !== 1 || near.isbn!.slice(0, 9) !== next.isbn!.slice(0, 9)) return [];
  const body = (i: string) => Number(i.slice(3, 12));
  const step = Math.abs(body(near.isbn!) - body(next.isbn!));
  // Numbers run the same way as the volumes, or this isn't a run.
  if (!step || body(near.isbn!) < body(next.isbn!) !== before) return [];
  const far = step * Math.abs(near.number - slot);
  if (far > EDGE_MAX_STEPS) return [];
  const out: string[] = [];
  for (let d = far; d >= 1; d--) {
    const n = String(body(near.isbn!) + (before ? -d : d)).padStart(9, '0');
    const b = near.isbn!.slice(0, 3) + n;
    if (b.slice(0, 9) === near.isbn!.slice(0, 9)) out.push(b + isbn13CheckDigit(b));
  }
  return out.filter((i) => !used.has(i) && !isDigitalIsbn(i));
}

/**
 * A book at the ISBN the run points to, filed under an earlier English name ("Heroine No More,
 * Vol. 1" for No Longer Heroine): taken only when it has the right number and the same author.
 */
export function renamedVolume(listing: BookListing, slot: number, authors: readonly string[]): ParsedVolume | null {
  const split = splitVolume(listing.title);
  if (split?.number !== slot || !listing.isbn13 || (listing.language && listing.language !== 'en')) return null;
  const words = new Set((listing.authors ?? []).flatMap((a) => normWords(a)));
  // Every word of the family name AniList gives, so "Koda" doesn't match by part of a word.
  const same = authors.some((a) => normWords(a).length > 0 && normWords(a).every((w) => words.has(w)));
  if (!same) return null;
  // Read as the series' own book: the rest of the checks (kind of book, date) stay the same.
  return parseVolumes([listing], [split.base]).find((v) => !v.inferred && v.isbn && v.number === slot) ?? null;
}

const normWords = (s: string) =>
  s
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .split(/[^\p{L}\p{N}]+/u)
    .filter(Boolean);

/**
 * Volume 1 filed under the bare series name, with no number ("Black torch", VIZ 2018): taken
 * when its ISBN is from volume 2's publisher and comes before volume 2's, and it isn't dated
 * after volume 2.
 */
export function plainFirstVolume(
  listings: BookListing[],
  names: string[],
  singles: readonly { number: number; isbn: string | null; release_date?: string | null }[],
  used: ReadonlySet<string | null>,
): ParsedVolume | null {
  const second = singles.find((s) => s.number === 2 && s.isbn && ISBN13.test(s.isbn));
  if (!second) return null;
  const year = Number(second.release_date?.slice(0, 4)) || null;
  const fits = listings.filter((l) => {
    if (!l.isbn13 || used.has(l.isbn13) || isDigitalIsbn(l.isbn13)) return false;
    if (isbnPublisher(l.isbn13) !== isbnPublisher(second.isbn!) || l.isbn13.slice(0, 12) >= second.isbn!.slice(0, 12))
      return false;
    const y = Number(l.publishedDate?.slice(0, 4)) || null;
    return !year || !y || (y <= year && year - y <= 2);
  });
  // Two different books by that name: neither is certain.
  if (new Set(fits.filter((l) => singleVolume([l], names)).map((l) => l.isbn13)).size !== 1) return null;
  return singleVolume(fits, names);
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
