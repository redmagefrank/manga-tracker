import { toVolumeInputs } from '@/components/series-card';
import { todayIso } from '@/lib/collection';
import type { LibraryEntry } from '@/lib/data';
import { collectionStats } from '@/lib/stats';

/** Collection stats for the library as loaded by the app. */
export function libraryStats(library: LibraryEntry[]) {
  return collectionStats(
    library.map((e) => ({
      id: e.series_id,
      title: e.series.title_display,
      volumes: toVolumeInputs(e),
      status: e.series.status,
      genres: e.series.genres,
      tags: e.series.tags,
    })),
    todayIso(),
  );
}
