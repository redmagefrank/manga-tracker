// The English list: every series MangaUpdates marks as licensed in English, so the catalog
// lane can add every manga printed in English, not only AniList's most popular. Each title is
// listed (search pages, one year at a time), screened (its English publishers: printed, or
// digital only), and matched to its AniList entry, which the catalogue is built on. Pure
// helpers, tested on their own; the job itself is in volume-alerts.

import { buildTitleEntries, type TitleEntry } from './titles.ts';
import { DIGITAL_ONLY, matchKey } from './volume-parse.ts';

/**
 * MangaUpdates types that count, with the countries their AniList entry may be from. Korean
 * and Chinese books count like Japanese ones: only with a printed English edition (as every
 * title on the list must have).
 */
export const ENGLISH_INDEX_TYPES: Record<string, string[]> = {
  Manga: ['JP'],
  Manhwa: ['KR'],
  Manhua: ['CN', 'TW', 'HK'],
};
/** Left out: adult titles (the app's catalogue has none). */
export const ENGLISH_INDEX_EXCLUDED_GENRES = ['Adult', 'Hentai'];
/** The first year listed. Earlier English manga are listed under their own years too. */
export const ENGLISH_INDEX_FIRST_YEAR = 1950;

export type MuPublisher = { publisher_name?: string; type?: string; notes?: string };

/** English publishers that only sell digital books (their entries often have no notes). */
const DIGITAL_PUBLISHERS =
  /\b(?:renta|coolmic|comikey|lezhin|tapas|tappytoon|pocket comics|inkr|futekiya|emaqi|toomics|manta|manga up|mangamo|azuki|j-novel|cmoa|manga\.club|honto|ebookjapan|kodansha us(?:a)? digital|line manga|piccoma|mangaplaza|medibang|sb creative|digital manga guild|dmg)\b/i;

/**
 * Names to search AniList by, best first: the series' own, then its other Latin-script names
 * (an English title often finds what a long romaji one doesn't). At most three.
 */
export function searchNames(title: string, names: string[]): string[] {
  const latin = /^[\p{Script=Latin}\p{N}\p{P}\p{S}\s]+$/u;
  const out = [title, ...names.filter((n) => latin.test(n))].map((n) => n.trim()).filter(Boolean);
  return [...new Map(out.map((n) => [n.toLowerCase(), n])).values()].slice(0, 3);
}

/**
 * Whether a series has a printed English edition, from its MangaUpdates publishers: an
 * English publisher whose notes don't say digital only ("Digital", "Webtoon Version").
 * Notes that name print ("Print & Digital") count as printed; no notes at all count too
 * (most print entries just say "27 Vols - Complete").
 */
export function printedInEnglish(publishers: MuPublisher[] | undefined): boolean {
  return (publishers ?? []).some((p) => {
    if (!/english/i.test(p.type ?? '')) return false;
    const text = `${p.publisher_name ?? ''} ${p.notes ?? ''}`;
    if (/\bprint/i.test(text)) return true;
    return !DIGITAL_ONLY.test(text) && !DIGITAL_PUBLISHERS.test(p.publisher_name ?? '');
  });
}

export type AniListCandidate = {
  id: number;
  popularity?: number | null;
  isAdult?: boolean | null;
  format?: string | null;
  countryOfOrigin?: string | null;
  startDate?: { year?: number | null } | null;
  title: { english?: string | null; romaji?: string | null; native?: string | null };
  synonyms?: (string | null)[] | null;
};

/**
 * The AniList entry for a MangaUpdates series, or null when none fits for sure. A candidate
 * fits when one of its names is one of the series' names (spelling, spaces and punctuation
 * aside), it's a manga or one-shot from a country the type allows, and, when both give a year, it
 * started within two years of it. Two fits that can't be told apart: null (a person looks).
 */
export function pickAniListMatch(
  series: { names: string[]; year?: number | null; countries?: string[] },
  candidates: AniListCandidate[],
): AniListCandidate | null {
  // MangaUpdates marks some names: "アシッド タウン (Original)".
  const clean = (n: string) => n.replace(/\s*\((?:original|official|english|alternative)[^)]*\)\s*$/i, '');
  const wanted = new Set(series.names.map((n) => matchKey(clean(n))).filter((k) => k.length >= 2));
  const fits = candidates.filter((c) => {
    if (c.isAdult) return false;
    if (c.format && c.format !== 'MANGA' && c.format !== 'ONE_SHOT') return false;
    if (series.countries?.length && c.countryOfOrigin && !series.countries.includes(c.countryOfOrigin)) return false;
    const start = c.startDate?.year;
    if (series.year && start && Math.abs(start - series.year) > 2) return false;
    const names = [c.title.english, c.title.romaji, c.title.native, ...(c.synonyms ?? [])];
    return names.some((n) => n && wanted.has(matchKey(n)));
  });
  if (fits.length <= 1) return fits[0] ?? null;
  // Several with the same name (a remake, a sequel under the same title): settled only by the
  // one whose name is written exactly like the series' own ("@Full Moon", not "Full Moon"),
  // or else the one from the same year.
  const own = series.names[0]?.trim().toLowerCase();
  const exact = fits.filter((c) =>
    [c.title.english, c.title.romaji, c.title.native].some((n) => n?.trim().toLowerCase() === own),
  );
  if (exact.length === 1) return exact[0];
  const sameYear = series.year ? fits.filter((c) => c.startDate?.year === series.year) : [];
  return sameYear.length === 1 ? sameYear[0] : null;
}

/** A MangaUpdates year ("2001", "2001-2005", "") as a number, or null. */
export function muYear(year: string | null | undefined): number | null {
  const m = (year ?? '').match(/\b(19|20)\d{2}\b/);
  return m ? Number(m[0]) : null;
}

/**
 * The series row and stored names for a MangaUpdates series no AniList entry fits, so it can be
 * added and looked up by its names like any other (the catalogue holds series with no AniList
 * entry already). Null for a series with no usable name.
 */
export function muSeries(r: {
  mu_id: number;
  title: string;
  type: string;
  names?: string[] | null;
  genres?: string[] | null;
}): { row: Record<string, unknown>; titles: TitleEntry[] } | null {
  const display = r.title.trim();
  if (!display || display.length > 300) return null;
  const others = (r.names ?? []).filter((n) => n && n.length <= 300 && n.trim() !== display);
  return {
    row: {
      anilist_id: null,
      mangaupdates_id: r.mu_id,
      title_display: display,
      title_romaji: display,
      format: 'MANGA',
      country: ENGLISH_INDEX_TYPES[r.type]?.[0] ?? null,
      genres: r.genres?.length ? r.genres.filter((g) => g.length <= 40).slice(0, 20) : null,
    },
    titles: buildTitleEntries({ romaji: display, synonyms: others }).slice(0, 40),
  };
}
