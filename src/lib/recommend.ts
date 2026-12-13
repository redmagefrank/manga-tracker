// Recommendations from the person's own collection: series that AniList readers recommend
// for the ones they collect, ranked by how many of their series point to the same one.
// Pure, so it can be unit tested; the AniList request is in anilist.ts.

import type { AniListManga } from './anilist';

/** The same test as hasEnglishRelease in anilist.ts (kept here so this file has no imports to run). */
const hasEnglishRelease = (m: Pick<AniListManga, 'title' | 'externalLinks'>) =>
  Boolean(m.title.english) || Boolean(m.externalLinks?.some((l) => l.language === 'English'));

export type SourceMedia = {
  id: number;
  title: string;
  genres: string[];
  recommendations: { rating: number; media: (AniListManga & { genres?: string[] }) | null }[];
};

export type Recommendation = {
  media: AniListManga & { genres?: string[] };
  /** Titles of the person's series that led to it. */
  because: string[];
  score: number;
};

export function recommend(
  sources: SourceMedia[],
  owned: Set<number>,
  options: { hideAdult?: boolean; limit?: number; ownedTitles?: string[] } = {},
): Recommendation[] {
  const found = new Map<number, Recommendation>();
  // Series in the library without an AniList id (added by name) are matched by title.
  const key = (t: string | null | undefined) => (t ?? '').toLowerCase().replace(/[^\p{L}\p{N}]+/gu, '');
  const ownedKeys = new Set((options.ownedTitles ?? []).map(key).filter(Boolean));
  for (const s of sources) {
    for (const r of s.recommendations) {
      const m = r.media;
      if (!m || owned.has(m.id) || r.rating <= 0) continue;
      if ([m.title.english, m.title.romaji].some((t) => t && ownedKeys.has(key(t)))) continue;
      if (m.format && !['MANGA', 'ONE_SHOT'].includes(m.format)) continue;
      if (options.hideAdult && m.isAdult) continue;
      if (!hasEnglishRelease(m)) continue; // only what can be bought in English
      const rec = found.get(m.id) ?? { media: m, because: [], score: 0 };
      if (!rec.because.includes(s.title)) rec.because.push(s.title);
      // Several of your series agreeing counts most; readers' votes break ties.
      rec.score += 100 + Math.min(r.rating, 99);
      found.set(m.id, rec);
    }
  }
  return [...found.values()]
    .sort((a, b) => b.because.length - a.because.length || b.score - a.score)
    .slice(0, options.limit ?? 30);
}

/** The person's most common genres, most first. */
export function topGenres(sources: Pick<SourceMedia, 'genres'>[], limit = 5): string[] {
  const count = new Map<string, number>();
  for (const s of sources) for (const g of s.genres) count.set(g, (count.get(g) ?? 0) + 1);
  return [...count]
    .sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0]))
    .slice(0, limit)
    .map(([g]) => g);
}

/** "Because you have Air Gear", "… Air Gear and Blue Lock", "… Air Gear, Blue Lock and 2 more" */
export function becauseLine(titles: string[]): string {
  if (titles.length <= 1) return `Because you have ${titles[0] ?? ''}`;
  if (titles.length === 2) return `Because you have ${titles[0]} and ${titles[1]}`;
  return `Because you have ${titles[0]}, ${titles[1]} and ${titles.length - 2} more`;
}
