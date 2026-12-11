// Cover image sources for a volume, best first. The tile tries each in turn and skips
// any that fails to load or turns out to be a "no cover" placeholder.

import { coverCandidates } from '@shared/cover-sources.ts';

export { cleanGoogleCover, isPlaceholderCover } from '@shared/cover-sources.ts';

const SUPABASE_URL = process.env.EXPO_PUBLIC_SUPABASE_URL ?? '';

/** The copy saved in Supabase Storage by the alert job, then the original sources. */
export function volumeCoverSources(v: {
  cover_url: string | null;
  isbn: string | null;
  cover_path?: string | null;
}): string[] {
  const saved = v.cover_path && SUPABASE_URL ? [`${SUPABASE_URL}/storage/v1/object/public/covers/${v.cover_path}`] : [];
  return [...saved, ...coverCandidates(v)];
}
