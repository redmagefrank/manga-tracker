// Turns book listings (Google Books) into a clean list of English volumes for one series.
// Pure functions with no imports beyond titles.ts helpers duplicated here, so Node tests run them directly.

export type BookListing = {
  title: string;
  subtitle?: string | null;
  language?: string | null;
  publisher?: string | null;
  publishedDate?: string | null; // "2024", "2024-05" or "2024-05-14"
  isbn13?: string | null;
  thumbnail?: string | null;
};

export type ParsedVolume = {
  number: number;
  releaseDate: string | null; // full ISO date, or null when only "released" is known
  approximateDate: boolean; // true when the source gave only a year or month
  isbn: string | null;
  coverUrl: string | null;
  inferred: boolean; // true when the volume was missing from the listings but lies below a known released volume
};

const SPECIAL_EDITION = /\b(box ?set|omnibus|\d+-in-\d+|collector'?s|deluxe|complete collection|light novel|novel|artbook|art book|fanbook|guidebook|coloring|anthology|official guide)\b/i;
const VOLUME_RE = /(?:\b(?:vol(?:ume)?)\.?\s*|#)(\d{1,3})(?!\d)/i;

function norm(s: string): string {
  return s
    .normalize('NFKC')
    .normalize('NFD')
    .replace(/[̀-ͯ]/g, '')
    .toLowerCase()
    .replace(/['’‘`]/g, '')
    .replace(/&/g, ' and ')
    .replace(/[^\p{L}\p{N}]+/gu, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

/** "2024" -> "2024-12-31" is wrong for upcoming checks; use the first day and flag it approximate. */
export function toIsoDate(d: string | null | undefined): { date: string | null; approximate: boolean } {
  if (!d) return { date: null, approximate: false };
  if (/^\d{4}-\d{2}-\d{2}$/.test(d)) return { date: d, approximate: false };
  if (/^\d{4}-\d{2}$/.test(d)) return { date: `${d}-01`, approximate: true };
  if (/^\d{4}$/.test(d)) return { date: `${d}-01-01`, approximate: true };
  return { date: null, approximate: false };
}

/** Pulls the volume number out of "Frieren: Beyond Journey's End, Vol. 3" and returns the title part before it. */
export function splitVolume(fullTitle: string): { base: string; number: number } | null {
  const m = fullTitle.match(VOLUME_RE);
  if (!m || m.index === undefined) return null;
  const number = Number(m[1]);
  if (!Number.isFinite(number) || number <= 0 || number > 300) return null;
  return { base: fullTitle.slice(0, m.index), number };
}

/**
 * Keeps listings whose title (minus the volume part) is exactly the series' English title,
 * so spin-offs ("Frieren -Prelude-"), novels and box sets are left out.
 * Several listings per volume (print, ebook, reprints) collapse to one, keeping the
 * earliest date and the first ISBN and cover. English volumes are numbered without gaps,
 * so volumes missing from the listings but numbered below a known volume are filled in
 * (marked inferred) and treated as released with no date.
 */
export function parseVolumes(listings: BookListing[], seriesTitles: string[]): ParsedVolume[] {
  const wanted = new Set(seriesTitles.filter(Boolean).map(norm));
  const byNumber = new Map<number, ParsedVolume>();

  for (const l of listings) {
    if (l.language && l.language !== 'en') continue;
    const full = [l.title, l.subtitle].filter(Boolean).join(', ');
    if (SPECIAL_EDITION.test(full)) continue;
    const split = splitVolume(full);
    if (!split) continue;
    if (!wanted.has(norm(split.base))) continue;

    const { date, approximate } = toIsoDate(l.publishedDate);
    const prev = byNumber.get(split.number);
    if (!prev) {
      byNumber.set(split.number, {
        number: split.number,
        releaseDate: date,
        approximateDate: approximate,
        isbn: l.isbn13 ?? null,
        coverUrl: l.thumbnail ?? null,
        inferred: false,
      });
      continue;
    }
    // Prefer an exact date over an approximate one, then the earliest date.
    const better =
      date &&
      (!prev.releaseDate || (prev.approximateDate && !approximate) || (prev.approximateDate === approximate && date < prev.releaseDate));
    if (better) {
      prev.releaseDate = date;
      prev.approximateDate = approximate;
    }
    prev.isbn ??= l.isbn13 ?? null;
    prev.coverUrl ??= l.thumbnail ?? null;
  }

  const highestKnown = Math.max(0, ...byNumber.keys());
  for (let n = 1; n < highestKnown; n++) {
    if (!byNumber.has(n)) {
      byNumber.set(n, { number: n, releaseDate: null, approximateDate: false, isbn: null, coverUrl: null, inferred: true });
    }
  }
  return [...byNumber.values()].sort((a, b) => a.number - b.number);
}
