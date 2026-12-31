// Puts each series' cover in the phone's picture cache ahead of time, so the lists have their
// pictures without signal even for covers you haven't scrolled to.

import { Image } from 'expo-image';

import { coverSource, seriesCoverSources } from './covers';
import type { LibraryEntry } from './data';

const asked = new Set<string>();

export function keepCovers(entries: LibraryEntry[]) {
  for (const e of entries) {
    const url = seriesCoverSources(e.series, e.volumes)[0];
    if (!url || asked.has(url)) continue;
    asked.add(url);
    const source = coverSource(url);
    // One at a time: a list prefetched together stops at the first picture that fails.
    void Image.prefetch(url, {
      cachePolicy: 'disk',
      headers: typeof source === 'string' ? undefined : source.headers,
    }).catch(() => false);
  }
}
