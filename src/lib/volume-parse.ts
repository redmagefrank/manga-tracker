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

const SPECIAL_EDITION =
  /\b(box ?set|omnibus|\d+-in-\d+|collector'?s|deluxe|complete collection|light novel|novel|artbook|art book|fanbook|guidebook|coloring|anthology|official guide|vols?\.?\s*\d+\s*[-–&]\s*\d+)\b/i;
// "Vol. 3", "Volume 03", "Book 3", "#3"
const VOLUME_KEYWORD = /[,:;]?\s*\b(?:vol(?:ume)?\.?|book|#)\s*0*(\d{1,3})(?!\d)/i;
// "Title 07", "Title 15 (Manga)"
const TRAILING_NUMBER = /^(.*?\D)\s+0*(\d{1,3})\s*(?:\((?:manga|graphic novel|comic)\))?\s*$/i;
// Words publishers add around the series name: "(Manga)", "Manga", "The Manga"
const NAME_NOISE = /\s*\((?:manga|graphic novel|comic)\)|\s+(?:the\s+)?manga$/gi;

// English-language ISBN ranges: 978-0, 978-1 and 979-8.
const ENGLISH_ISBN = /^(?:9780|9781|9798)/;

function norm(s: string): string {
  return s
    .normalize('NFKC')
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .replace(/['’‘`]/g, '')
    .replace(/&/g, ' and ')
    .replace(/[^\p{L}\p{N}]+/gu, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

/** Normalized series-name key used for matching listings, ignoring "The" and "(Manga)". */
export function nameKey(s: string): string {
  return norm(s.replace(NAME_NOISE, ' '))
    .replace(/\bmanga$/, '')
    .replace(/^the /, '')
    .trim();
}

/**
 * Key that ignores spacing and punctuation, so "YuYu Hakusho", "Yu Yu Hakusho" and
 * "Yu-Yu Hakusho" match. Publishers and catalogues often space a name differently
 * from AniList.
 */
export function matchKey(s: string): string {
  return nameKey(s).replace(/ /g, '');
}

/** Long-vowel spellings of a series name ("Yuu Yuu" -> "Yu Yu", "Shoujo" -> "Shojo"). Used only on the series' own names. */
function longVowelKeys(s: string): string[] {
  const k = matchKey(s);
  const collapsed = k
    .replace(/ou/g, 'o')
    .replace(/uu/g, 'u')
    .replace(/oo/g, 'o')
    .replace(/aa/g, 'a')
    .replace(/ii/g, 'i');
  return collapsed === k ? [k] : [k, collapsed];
}

/** Keys a listing's series name may have to count as this series. */
export function wantedKeys(seriesTitles: string[]): Set<string> {
  return new Set(seriesTitles.filter(Boolean).flatMap(longVowelKeys).filter(Boolean));
}

const LATIN = /^[\p{Script=Latin}\p{N}\p{P}\p{S}\s]+$/u;

/**
 * The names worth searching book catalogues with: the series' Latin-script names, plus
 * each name with its runs of short words joined ("Yu Yu Hakusho" -> "YuYu Hakusho"),
 * because catalogue search is word-based and won't find one spelling from the other.
 * The first name stays first; at most `limit` names are returned.
 */
export function searchNames(names: string[], limit = 6): string[] {
  const out: string[] = [];
  const seen = new Set<string>();
  const add = (n: string) => {
    const t = n.replace(/\s+/g, ' ').trim();
    const k = norm(t);
    if (!t || !k || seen.has(k) || !LATIN.test(t)) return;
    seen.add(k);
    out.push(t);
  };
  for (const n of names) {
    add(n);
    const words = n
      .replace(/[☆★♥♡・\-]+/g, ' ')
      .split(/\s+/)
      .filter(Boolean);
    const isShort = (w: string) => /^\p{L}{1,3}$/u.test(w.replace(/[^\p{L}]/gu, ''));
    const joined: string[] = [];
    let run: string[] = [];
    const flush = () => {
      if (run.length > 1) joined.push(run[0] + run.slice(1).join('').toLowerCase());
      else joined.push(...run);
      run = [];
    };
    for (const w of words) {
      if (isShort(w)) run.push(w);
      else {
        flush();
        joined.push(w);
      }
    }
    flush();
    add(joined.join(' '));
  }
  return out.slice(0, limit);
}

/** "2024" -> "2024-12-31" is wrong for upcoming checks; use the first day and flag it approximate. */
export function toIsoDate(d: string | null | undefined): { date: string | null; approximate: boolean } {
  if (!d) return { date: null, approximate: false };
  if (/^\d{4}-\d{2}-\d{2}$/.test(d)) return { date: d, approximate: false };
  if (/^\d{4}-\d{2}$/.test(d)) return { date: `${d}-01`, approximate: true };
  if (/^\d{4}$/.test(d)) return { date: `${d}-01-01`, approximate: true };
  return { date: null, approximate: false };
}

/** Pulls the volume number out of a listing title and returns the series-name part before it. */
export function splitVolume(fullTitle: string): { base: string; number: number } | null {
  const title = fullTitle.trim();
  let base: string | null = null;
  let number = NaN;
  const kw = title.match(VOLUME_KEYWORD);
  if (kw && kw.index !== undefined) {
    base = title.slice(0, kw.index);
    number = Number(kw[1]);
  } else {
    const tr = title.match(TRAILING_NUMBER);
    if (tr) {
      base = tr[1];
      number = Number(tr[2]);
    }
  }
  if (base === null || !Number.isFinite(number) || number <= 0 || number > 300) return null;
  return { base, number };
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
  const wanted = wantedKeys(seriesTitles);
  const byNumber = new Map<number, ParsedVolume>();

  for (const l of listings) {
    if (l.language && !['en', 'eng'].includes(l.language)) continue;
    if (l.isbn13 && !ENGLISH_ISBN.test(l.isbn13)) continue; // e.g. Brazilian or Spanish editions
    // Subtitles sometimes carry the volume ("Vol. 2"); sometimes a real subtitle follows it.
    const candidates = [l.title, [l.title, l.subtitle].filter(Boolean).join(', ')];
    if (candidates.some((c) => SPECIAL_EDITION.test(c))) continue;
    let split: { base: string; number: number } | null = null;
    for (const c of candidates) {
      const sp = splitVolume(c);
      if (sp && wanted.has(matchKey(sp.base))) {
        split = sp;
        break;
      }
    }
    if (!split) continue;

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
      (!prev.releaseDate ||
        (prev.approximateDate && !approximate) ||
        (prev.approximateDate === approximate && date < prev.releaseDate));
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
      byNumber.set(n, {
        number: n,
        releaseDate: null,
        approximateDate: false,
        isbn: null,
        coverUrl: null,
        inferred: true,
      });
    }
  }
  return [...byNumber.values()].sort((a, b) => a.number - b.number);
}

export type OpenLibraryDoc = {
  title?: string;
  subtitle?: string;
  publish_date?: string[];
  isbn?: string[];
  language?: string[];
};

/** Open Library dates come as "2023-11-28", "Nov 28, 2023", "May 2004" or "2023". Keeps the earliest, preferring full dates. */
export function openLibraryDate(dates: string[] | undefined): string | null {
  let best: string | null = null;
  for (const d of dates ?? []) {
    let iso: string | null = null;
    if (/^\d{4}-\d{2}-\d{2}$/.test(d)) iso = d;
    else if (/^\d{4}$/.test(d)) iso = d;
    else if (/^[A-Za-z]+\.? \d{4}$/.test(d)) {
      const t = Date.parse(`1 ${d} UTC`);
      if (!Number.isNaN(t)) iso = new Date(t).toISOString().slice(0, 7); // month only
    } else {
      const t = Date.parse(`${d} UTC`);
      if (!Number.isNaN(t)) iso = new Date(t).toISOString().slice(0, 10);
    }
    if (!iso) continue;
    if (!best || iso.length > best.length || (iso.length === best.length && iso < best)) best = iso;
  }
  return best;
}

export function openLibraryListings(docs: OpenLibraryDoc[]): BookListing[] {
  const out: BookListing[] = [];
  for (const d of docs) {
    if (!d.title) continue;
    const isbns = (d.isbn ?? []).filter((i) => i.length === 13);
    out.push({
      title: d.title,
      subtitle: d.subtitle,
      language: d.language?.includes('eng') ? 'en' : d.language?.length ? d.language[0] : null,
      publishedDate: openLibraryDate(d.publish_date),
      isbn13: isbns.find((i) => ENGLISH_ISBN.test(i)) ?? isbns[0] ?? null,
    });
  }
  return out;
}
