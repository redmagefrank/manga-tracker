// The collection as a spreadsheet (CSV): one row per volume, with what you own.
// Pure functions with no imports beyond collection logic, so they can be unit tested.

import { classifyVolumes, editionLabel, shortDate, type VolumeInput, type VolumeState } from './collection.ts';

export type ExportSeries = {
  title: string;
  status: string | null;
  /** isbndbDate: its date is only ISBNdb's, which may be shown in the app but not handed out in a file. */
  volumes: (VolumeInput & { isbn?: string | null; isbndbDate?: boolean })[];
};

const STATE_LABEL: Record<VolumeState, string> = {
  owned: 'Owned',
  'missing-gap': 'Missing',
  missing: 'Missing',
  upcoming: 'Not out yet',
  unknown: 'Release date unknown',
  optional: 'Not owned (optional)',
};

const SERIES_STATUS: Record<string, string> = {
  FINISHED: 'Finished',
  RELEASING: 'Ongoing',
  HIATUS: 'On hiatus',
  NOT_YET_RELEASED: 'Not yet released',
  CANCELLED: 'Cancelled',
};

/** Quotes a cell when it holds a comma, quote or line break. */
function cell(value: string | number | null | undefined): string {
  const s = value == null ? '' : String(value);
  return /[",\r\n]/.test(s) ? `"${s.replace(/"/g, '""')}"` : s;
}

export function libraryCsv(series: ExportSeries[], today: string): string {
  const rows: (string | number | null | undefined)[][] = [
    ['Series', 'Series status', 'Edition', 'Volume', 'Collects', 'Release date', 'Status', 'Read', 'ISBN'],
  ];
  const sorted = [...series].sort((a, b) => a.title.localeCompare(b.title));
  for (const s of sorted) {
    for (const v of classifyVolumes(s.volumes, today)) {
      rows.push([
        s.title,
        s.status ? (SERIES_STATUS[s.status] ?? s.status) : '',
        !v.edition || v.edition === 'standard' ? 'Standard' : (editionLabel(v.edition) ?? v.edition),
        v.number,
        v.coversFrom != null && v.coversTo != null ? `Vols. ${v.coversFrom}-${v.coversTo}` : '',
        v.releaseDate && !(v as { isbndbDate?: boolean }).isbndbDate
          ? (v.dateApproximate ? shortDate(v.releaseDate, true) : v.releaseDate)
          : '',
        STATE_LABEL[v.state] + (v.state === 'owned' && v.viaOmnibus ? ' (in an omnibus)' : ''),
        // Read as itself, or in the collected book that holds it (as the series page shows).
        v.read || v.readViaOmnibus || v.readViaVolumes ? 'Yes' : '',
        (v as { isbn?: string | null }).isbn ?? '',
      ]);
    }
  }
  // A byte-order mark so Excel reads accented and Japanese titles correctly.
  return '﻿' + rows.map((r) => r.map(cell).join(',')).join('\r\n') + '\r\n';
}
