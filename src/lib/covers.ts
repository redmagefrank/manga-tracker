// Cover image sources for a volume, best first. The tile tries each in turn and skips
// any that fails to load or turns out to be a "no cover" placeholder.

import { Platform } from 'react-native';

import { coverCopyUrl } from '@shared/cover-copies.ts';
import { coverCandidates, isCurrentSavedCover, isGoogleCover } from '@shared/cover-sources.ts';

export { cleanGoogleCover, isPlaceholderCover } from '@shared/cover-sources.ts';

const SUPABASE_URL = process.env.EXPO_PUBLIC_SUPABASE_URL ?? '';
// Covers saved before Dec 12 reused one file name per volume, so a phone could keep showing
// an older copy (such as a grey "no image" box) from its image cache. A new query string
// makes every device load those afresh once; newer saves get a new file name each time.
const SAVED_COVER_VERSION = 'v=2';

/**
 * The copy saved in Supabase Storage by the alert job, then the copy saved in Cloudflare R2
 * (kept even after a publisher link breaks), then the original sources.
 */
export function volumeCoverSources(v: {
  cover_url: string | null;
  isbn: string | null;
  cover_path?: string | null;
  cover_checked_at?: string | null;
  cover_link?: string | null;
  cover_copy?: string | null;
  isbndb_cover?: string | null;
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
  const copy = v.cover_copy ? [coverCopyUrl(v.cover_copy)] : [];
  // Then the cover link the server checked (series nobody follows have no saved copy).
  const link = v.cover_link ? [v.cover_link] : [];
  // ISBNdb's picture last, only for a volume without any of its own.
  const isbndb =
    v.isbndb_cover && SUPABASE_URL ? [`${SUPABASE_URL}/storage/v1/object/public/isbndb-covers/${v.isbndb_cover}`] : [];
  return [
    ...new Set([
      ...saved,
      ...copy,
      ...link,
      ...coverCandidates(v).filter((u) => !(checked && isGoogleCover(u))),
      ...isbndb,
    ]),
  ];
}

/**
 * Pictures for a series, best first: the covers of its first few English volumes, or its own
 * cover (from AniList or the catalogue) when it has no English book yet. The picture shown skips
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
    cover_link?: string | null;
    cover_copy?: string | null;
    isbndb_cover?: string | null;
    source?: string;
  }[],
): string[] {
  const first = volumes
    .filter((v) => v.isbn || v.cover_url || v.cover_path || v.cover_copy)
    .sort((a, b) => Number(a.edition !== 'standard') - Number(b.edition !== 'standard') || a.number - b.number)
    .slice(0, 3);
  // English covers only while the series has English books: the first volume's saved copy and
  // publisher pictures, then the next volumes'. AniList's picture (usually the Japanese cover)
  // is used only for a series with no English book yet. If none of these loads (a phone that
  // can't reach Amazon, say), a plain tile shows rather than the Japanese art.
  const english = first.flatMap(volumeCoverSources);
  const aniList =
    series.cover_url && !/books\.google|googleusercontent|openlibrary\.org/.test(series.cover_url) ? [series.cover_url] : [];
  return [...new Set(english.length ? english : aniList)];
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
