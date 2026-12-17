// Volume 1's English ISBN for a series in the search index, so search can show its English
// cover before anyone adds it. Server only (MangaUpdates turns browsers away).
//
// Order, cheapest first, each tried only when the ones before found nothing:
//   1. Open Library, by AniList's names (English, romaji).
//   2. Open Library, by the names MangaUpdates lists (often the name the English books use,
//      when AniList has none or a different one).
//   3. Wikipedia's volume lists, which give each English volume's ISBN.
//   4. Google Books (when a key and allowance are given), keeping only books from the English
//      publishers MangaUpdates lists.

import { firstVolumeIsbn } from './catalog-search.ts';
import { mangaUpdatesInfo } from './mangaupdates.ts';
import { ENGLISH_ISBN } from './volume-parse.ts';
import { wikipediaVolumes } from './wikipedia.ts';

export type FirstVolume = { isbn: string; source: 'open-library' | 'mangaupdates-name' | 'wikipedia' | 'google-books' };

export async function findFirstVolume(
  titles: (string | null | undefined)[],
  opts: { googleKey?: string; onGoogle?: () => void } = {},
): Promise<FirstVolume | null> {
  const names = titles.filter((t): t is string => Boolean(t?.trim()));
  if (!names.length) return null;

  const first = await firstVolumeIsbn(names);
  if (first) return { isbn: first, source: 'open-library' };

  const mu = await mangaUpdatesInfo(names);
  const more = mu.names.slice(0, 3);
  if (more.length) {
    const isbn = await firstVolumeIsbn(more);
    if (isbn) return { isbn, source: 'mangaupdates-name' };
  }

  const wiki = await wikipediaVolumes([...names, ...more]);
  const v1 = wiki.volumes.find((v) => v.number === 1 && v.isbn && ENGLISH_ISBN.test(v.isbn));
  if (v1?.isbn) return { isbn: v1.isbn, source: 'wikipedia' };

  if (opts.googleKey) {
    const isbn = await firstVolumeIsbn([...names, ...more], {
      googleKey: opts.googleKey,
      onGoogle: opts.onGoogle,
      publishers: mu.englishPublishers,
      googleOnly: true,
    });
    if (isbn) return { isbn, source: 'google-books' };
  }
  return null;
}
