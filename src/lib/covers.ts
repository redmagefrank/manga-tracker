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
