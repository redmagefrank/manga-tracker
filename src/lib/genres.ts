// The choices for the genre filter: AniList's genres, plus the audiences (Shounen, Seinen, ...)
// and themes (Isekai, Martial Arts, ...) that AniList keeps as tags. Each shows how many of
// the listed series have it, and the ones none of them have come last.

export const AUDIENCES = ['Shounen', 'Seinen', 'Shoujo', 'Josei', 'Kids'];

// AniList's full genre list, without its adult-only one.
export const GENRES = [
  'Action',
  'Adventure',
  'Comedy',
  'Drama',
  'Ecchi',
  'Fantasy',
  'Horror',
  'Mahou Shoujo',
  'Mecha',
  'Music',
  'Mystery',
  'Psychological',
  'Romance',
  'Sci-Fi',
  'Slice of Life',
  'Sports',
  'Supernatural',
  'Thriller',
];

// Popular AniList tags for what a story is about.
export const THEMES = [
  'Isekai',
  'Martial Arts',
  'School',
  'Historical',
  'Military',
  'Super Power',
  'Magic',
  'Demons',
  'Survival',
  'Time Travel',
  'Reincarnation',
  'Revenge',
  'Post-Apocalyptic',
  'Detective',
  'Samurai',
  'Ninja',
  'Cooking',
  'Workplace',
  'Video Games',
  'Coming of Age',
  'Found Family',
  'Tragedy',
];

type Tagged = { series: { genres?: string[] | null; tags?: string[] | null } };

/** True when the series has this genre, audience or theme (or the filter is "any"). */
export function hasGenre(e: Tagged, key: string): boolean {
  return key === 'any' || (e.series.genres ?? []).includes(key) || (e.series.tags ?? []).includes(key);
}

/**
 * The genre filter: with audiences picked, the series must have one of them; with genres or
 * themes picked, it must have at least one of those. "Seinen" + "Action" + "Isekai" means a
 * Seinen series that's Action or Isekai (or both).
 */
export function matchesGenres(e: Tagged, audiences: string[], topics: string[]): boolean {
  if (audiences.length && !audiences.some((a) => hasGenre(e, a))) return false;
  if (topics.length && !topics.some((t) => hasGenre(e, t))) return false;
  return true;
}

/** Options for one group, "Action (12)", the ones with series first. */
export function genreOptions(entries: Tagged[], names: string[]): { key: string; label: string }[] {
  const count = (n: string) => entries.filter((e) => hasGenre(e, n)).length;
  return names
    .map((n, i) => ({ n, i, c: count(n) }))
    .sort((a, b) => Number(b.c > 0) - Number(a.c > 0) || a.i - b.i)
    .map(({ n, c }) => ({ key: n, label: c ? `${n} (${c})` : n }));
}
