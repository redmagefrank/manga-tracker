// The catalog sweep's slow lane: the most popular manga nobody follows yet get a series row
// and their English volumes (ISBNs and cover links only; cover files are copied only for
// followed series), so the catalogue is filled in ahead of anyone adding them. Pure helpers,
// tested on their own; the job itself is in volume-alerts.

import { buildTitleEntries, type TitleEntry } from './titles.ts';

export type LaneMedia = {
  id: number;
  title: { romaji?: string | null; english?: string | null; native?: string | null };
  synonyms?: (string | null)[] | null;
  coverImage?: { extraLarge?: string | null; large?: string | null; color?: string | null } | null;
  status?: string | null;
  format?: string | null;
  countryOfOrigin?: string | null;
  genres?: string[] | null;
  isAdult?: boolean | null;
};

export const LANE_MEDIA_QUERY = `query ($ids: [Int]) { Page(perPage: 50) { media(id_in: $ids, type: MANGA) {
  id title { romaji english native } synonyms coverImage { extraLarge large color }
  status(version: 2) format countryOfOrigin genres isAdult } } }`;

const STATUSES = new Set(['FINISHED', 'RELEASING', 'NOT_YET_RELEASED', 'CANCELLED', 'HIATUS']);

/**
 * The series row and stored names for an AniList entry, checked the way the app's
 * add_series_from_anilist checks them; null for entries the lane leaves out (light novels,
 * adult titles, entries with no name).
 */
export function laneSeries(m: LaneMedia): { row: Record<string, unknown>; titles: TitleEntry[] } | null {
  if (m.isAdult || (m.format !== 'MANGA' && m.format !== 'ONE_SHOT')) return null;
  const display = (m.title.english ?? m.title.romaji ?? m.title.native ?? '').trim();
  if (!display || display.length > 300) return null;
  const cut = (s?: string | null) => (s && s.length <= 300 ? s : null);
  const cover = m.coverImage?.extraLarge ?? m.coverImage?.large ?? null;
  const color = m.coverImage?.color ?? null;
  return {
    row: {
      anilist_id: m.id,
      title_display: display,
      title_romaji: cut(m.title.romaji),
      title_english: cut(m.title.english),
      title_native: cut(m.title.native),
      cover_url: cover && /^https:\/\/s4\.anilist\.co\//i.test(cover) && cover.length <= 500 ? cover : null,
      cover_color: color && /^#[0-9a-f]{6}$/i.test(color) ? color : null,
      status: m.status && STATUSES.has(m.status) ? m.status : null,
      format: m.format,
      country: m.countryOfOrigin && /^[A-Z]{2}$/.test(m.countryOfOrigin) ? m.countryOfOrigin : null,
      genres: m.genres?.length && m.genres.length <= 20 ? m.genres.filter((g) => g.length <= 40) : null,
    },
    titles: buildTitleEntries({
      romaji: m.title.romaji,
      english: m.title.english,
      native: m.title.native,
      synonyms: m.synonyms,
    }).slice(0, 40),
  };
}
