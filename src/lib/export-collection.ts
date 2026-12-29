import { toVolumeInputs } from '@/components/series-card';

import { todayIso } from './collection';
import { loadLibrary } from './data';
import { libraryCsv } from './export-csv';
import { shareTextFile } from './share-file';

/** Saves or shares the collection as a CSV. Returns a note to show, or null. */
export async function exportCollection(): Promise<string | null> {
  const library = await loadLibrary();
  const csv = libraryCsv(
    library.map((e) => ({
      title: e.series.title_display,
      status: e.series.status,
      volumes: toVolumeInputs(e).map((v, i) => ({ ...v, isbn: e.volumes[i].isbn, isbndbDate: e.volumes[i].isbndb_date })),
    })),
    todayIso(),
  );
  const name = `manga-collection-${todayIso()}.csv`;
  const result = await shareTextFile(name, csv, 'text/csv');
  return result === 'saved' ? `Saved ${name}.` : null;
}
