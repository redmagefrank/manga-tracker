// Cover image sources for a volume, best first. The tile tries each in turn and skips
// any that fails to load or turns out to be a "no cover" placeholder.

import { Platform } from 'react-native';

import { coverCandidates, isCurrentSavedCover, isGoogleCover } from '@shared/cover-sources.ts';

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
  cover_checked_at?: string | null;
}): string[] {
  // A copy saved under older rules is skipped until the server checks it again.
  const fresh = v.cover_path ? isCurrentSavedCover(v.cover_path) : false;
  const saved =
    v.cover_path && fresh && SUPABASE_URL
      ? [`${SUPABASE_URL}/storage/v1/object/public/covers/${v.cover_path}?${SAVED_COVER_VERSION}`]
      : [];
  // Google Books sometimes sends a title page, back cover or contents page instead of the
  // cover, which only the server can spot. So the app uses Google's picture only until the
  // server has checked the volume: after that, a good one is the saved copy above.
  const checked = Boolean(v.cover_checked_at);
  return [...saved, ...coverCandidates(v).filter((u) => !(checked && isGoogleCover(u)))];
}

/**
 * Pictures for a series, best first: the English first volume's saved cover, its own cover
 * (from AniList or the catalogue), then the covers of its first few volumes. The picture shown skips
 * any that fails to load or is a "Cover Coming Soon" stand-in.
 */
export function seriesCoverSources(
  series: { cover_url: string | null },
  volumes: {
    number: number;
    edition: string;
    cover_url: string | null;
    isbn: string | null;
    cover_path?: string | null;
    cover_checked_at?: string | null;
    source?: string;
  }[],
): string[] {
  const first = volumes
    .filter((v) => v.isbn || v.cover_url || v.cover_path)
    .sort((a, b) => Number(a.edition !== 'standard') - Number(b.edition !== 'standard') || a.number - b.number)
    .slice(0, 3);
  // The English first volume's cover always comes first: its saved copy, then the publisher
  // pictures (Amazon, Penguin Random House). AniList's picture, usually the Japanese cover,
  // is only a fallback when none of those loads.
  const lead = first[0];
  const english = lead ? volumeCoverSources(lead) : [];
  return [
    ...new Set([
      ...english,
      // Not a Google Books or Open Library picture: those can be photos or blank cards.
      ...(series.cover_url && !/books\.google|googleusercontent|openlibrary\.org/.test(series.cover_url)
        ? [series.cover_url]
        : []),
      ...first.flatMap(volumeCoverSources),
    ]),
  ];
}

// Some cover services turn away requests without a browser-like User-Agent.
const BROWSER_UA =
  'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Mobile Safari/537.36';
export const coverSource = (uri: string) =>
  Platform.OS === 'web' ? uri : { uri, headers: { 'User-Agent': BROWSER_UA } };

/**
 * True for the cover services whose "no cover" stand-ins are told apart by their exact size:
 * those pictures are decoded at full size so the size check sees it. Every other cover is
 * decoded at the size it's shown at, which keeps long lists smooth on sharp, high-resolution
 * screens.
 */
export const needsFullSizeDecode = (uri: string) =>
  uri.includes('images.penguinrandomhouse.com') || uri.includes('books.google.com/books/content');
