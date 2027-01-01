// The English list: every series MangaUpdates marks as licensed in English, so the catalog
// lane can add every manga printed in English, not only AniList's most popular. Each title is
// listed (search pages, one year at a time), screened (its English publishers: printed, or
// digital only), and matched to its AniList entry, which the catalogue is built on. Pure
// helpers, tested on their own; the job itself is in volume-alerts.

import { buildTitleEntries, type TitleEntry } from './titles.ts';
import { COUNTS_BOOKS, DIGITAL_PUBLISHERS, matchKey, printedPublisher } from './volume-parse.ts';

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
/**
 * Left out of the licensed list, where they are thousands of ebooks. Printed ones come in from
 * the print publishers' own series lists, and AniList decides whether they are adult.
 */
export const ENGLISH_INDEX_EXCLUDED_GENRES = ['Adult', 'Hentai'];
/** Whether MangaUpdates marks a series adult. AniList has the last word (see heldBack). */
export function muAdult(genres: { genre?: string }[] | null | undefined): boolean {
  return (genres ?? []).some((g) => ENGLISH_INDEX_EXCLUDED_GENRES.includes(g.genre ?? ''));
}

/**
 * Why a printed series isn't added, or null when it is. AniList decides what counts as adult: a
 * matched entry's own mark settles it. With no sure match, one either site suggests is adult
 * waits for a person, because it would otherwise be added straight from MangaUpdates.
 */
export function heldBack(hit: AniListCandidate | null, adultFit: boolean, markedAdult: boolean): string | null {
  if (hit) return hit.isAdult ? 'adult on AniList' : null;
  if (adultFit) return 'may be an adult title on AniList';
  return markedAdult ? 'adult on MangaUpdates, no sure AniList entry' : null;
}

/** The first year listed. Earlier English manga are listed under their own years too. */
export const ENGLISH_INDEX_FIRST_YEAR = 1950;

export type MuPublisher = { publisher_name?: string; type?: string; notes?: string };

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
 * Notes of a licence that never became a book: dropped or cancelled, or only chapters (in a
 * magazine), with no count of volumes ("Dropped", "20 Chapters - Canceled", "Never released").
 * "Canceled / 4 Vols" did.
 */
function neverABook(notes: string): boolean {
  if (/\bnever (?:released|published|printed)\b/i.test(notes)) return true;
  return /\b(?:dropped|cancell?ed|chapters?)\b/i.test(notes) && !/\bvol|\bomnibus|\bbooks?\b|\bedition|\bprint|\bphysical/i.test(notes);
}

/**
 * Whether a series has a printed English edition, from its MangaUpdates publishers: an
 * English publisher entry that is a printed edition (see printedPublisher). VIZ with no notes
 * beside MANGA Plus is a series in the Shonen Jump app: its
 * books come later, if ever, and then VIZ's entry counts them. NETCOMICS printed its books until
 * about 2010 and has sold ebooks since, in the same shops as everyone: beside one of those, its
 * entry has to count volumes or say print too.
 */
export function printedInEnglish(publishers: MuPublisher[] | undefined): boolean {
  const english = (publishers ?? []).filter((p) => /english/i.test(p.type ?? ''));
  const inTheApp = english.some((p) => /\bmanga ?plus\b/i.test(p.publisher_name ?? ''));
  const inEbookShops = english.some((p) => DIGITAL_PUBLISHERS.test(p.publisher_name ?? ''));
  return english.some((p) => {
    const name = p.publisher_name ?? '';
    if (inTheApp && /^viz\b/i.test(name) && !p.notes?.trim()) return false;
    if (inEbookShops && /^net ?comics\b/i.test(name) && !COUNTS_BOOKS.test(p.notes ?? '') && !/print|physical/i.test(p.notes ?? '')) return false;
    return printedPublisher(p) && !neverABook(p.notes ?? '');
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

/** A one-chapter AniList entry against an English edition of several volumes: not the same work. */
export function oneShotOfSeries(format: string | null | undefined, englishVolumes: number | null | undefined): boolean {
  return format === 'ONE_SHOT' && (englishVolumes ?? 0) > 1;
}

type MatchSeries = { names: string[]; year?: number | null; countries?: string[]; englishVolumes?: number | null };

/**
 * The AniList entries that may be a MangaUpdates series. A candidate
 * fits when one of its names is one of the series' names (spelling, spaces and punctuation
 * aside), it's a manga or one-shot from a country the type allows, and, when both give a year, it
 * started within two years of it. A one-shot never fits a series of several volumes: it's the
 * short original the series grew from, often under the very same name (Komi Can't Communicate,
 * You and I Are Polar Opposites). Adult entries count: leaving them out made their series look
 * unknown to AniList, and it was then added straight from MangaUpdates.
 */
export function aniListFits(series: MatchSeries, candidates: AniListCandidate[]): AniListCandidate[] {
  // MangaUpdates marks some names: "アシッド タウン (Original)".
  const clean = (n: string) => n.replace(/\s*\((?:original|official|english|alternative)[^)]*\)\s*$/i, '');
  const wanted = new Set(series.names.map((n) => matchKey(clean(n))).filter((k) => k.length >= 2));
  return candidates.filter((c) => {
    if (c.format && c.format !== 'MANGA' && c.format !== 'ONE_SHOT') return false;
    if (oneShotOfSeries(c.format, series.englishVolumes)) return false;
    if (series.countries?.length && c.countryOfOrigin && !series.countries.includes(c.countryOfOrigin)) return false;
    const start = c.startDate?.year;
    if (series.year && start && Math.abs(start - series.year) > 2) return false;
    const names = [c.title.english, c.title.romaji, c.title.native, ...(c.synonyms ?? [])];
    return names.some((n) => n && wanted.has(matchKey(n)));
  });
}

/**
 * The AniList entry for a MangaUpdates series, or null when none fits for sure: two fits that
 * can't be told apart are left for a person.
 */
export function pickAniListMatch(series: MatchSeries, candidates: AniListCandidate[]): AniListCandidate | null {
  const fits = aniListFits(series, candidates);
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
