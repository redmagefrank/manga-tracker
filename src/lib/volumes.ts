// The app's side of the English volume lookup. The lookup itself runs on the server
// (supabase/functions/sync-series, sharing supabase/functions/_shared/volume-lookup.ts), which
// saves what it finds to the shared catalog: phones only read the catalog.

import type { Series } from './data';
import { supabase } from './supabase';
import { LIST_RULES_UPDATED_AT, type SyncResult } from '@shared/volume-lookup.ts';

export type { SyncResult };

const STALE_AFTER_DAYS = 7;

export function needsVolumeSync(series: Series & { volumes_synced_at?: string | null }): boolean {
  if (!series.volumes_synced_at) return true;
  if (Date.parse(series.volumes_synced_at) < LIST_RULES_UPDATED_AT) return true;
  const age = Date.now() - Date.parse(series.volumes_synced_at);
  return age > STALE_AFTER_DAYS * 24 * 60 * 60 * 1000;
}

/**
 * Has the server look up and save the found single volumes and omnibus editions. Volumes
 * entered by hand keep their values; only empty fields are filled in.
 */
export async function syncEnglishVolumes(series: Pick<Series, 'id'>): Promise<SyncResult> {
  const { data, error } = await supabase.functions.invoke('sync-series', { body: { seriesId: series.id } });
  if (error) {
    // The server's own message ("Add this series to your library first.") is in the response.
    const body = await (error as { context?: Response }).context?.json?.().catch(() => null);
    throw new Error(body?.error ?? 'Could not look up volumes right now. Try again later.');
  }
  return data as SyncResult;
}
