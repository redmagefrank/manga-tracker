// Cover image sources for a volume, best first. The tile tries each in turn and skips
// any that fails to load or turns out to be a "no cover" placeholder.

import { coverCandidates } from '@shared/cover-sources.ts';

export { cleanGoogleCover, isPlaceholderCover } from '@shared/cover-sources.ts';

const SUPABASE_URL = process.env.EXPO_PUBLIC_SUPABASE_URL ?? '';
// Covers saved before Dec 12 reused one file name per volume, so a phone could keep showing
// an older copy (such as a grey "no image" box) from its image cache. A new query string
// makes every device load those afresh once; newer saves get a new file name each time.
const SAVED_COVER_VERSION = 'v=2';

/** The copy saved in Supabase Storage by the alert job, then the original sources. */
export function volumeCoverSources(v: {
  cover_url: string | null;
  isbn: string | null;
  cover_path?: string | null;
}): string[] {
  const saved =
    v.cover_path && SUPABASE_URL
      ? [`${SUPABASE_URL}/storage/v1/object/public/covers/${v.cover_path}?${SAVED_COVER_VERSION}`]
      : [];
  return [...saved, ...coverCandidates(v)];
}

/**
 * A picture for a series: its own cover (from AniList), or else the first volume's cover,
 * for series AniList doesn't have.
 */
export function seriesCoverUrl(
  series: { cover_url: string | null },
  volumes: {
    number: number;
    edition: string;
    cover_url: string | null;
    isbn: string | null;
    cover_path?: string | null;
  }[],
): string | null {
  if (series.cover_url) return series.cover_url;
  const first = volumes
    .filter((v) => v.isbn || v.cover_url || v.cover_path)
    .sort((a, b) => Number(a.edition !== 'standard') - Number(b.edition !== 'standard') || a.number - b.number)[0];
  return first ? (volumeCoverSources(first)[0] ?? null) : null;
}
