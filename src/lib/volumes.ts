// The app's side of the English volume lookup (shared code in supabase/functions/_shared).

import type { Series } from './data';
import { supabase } from './supabase';
import { syncEnglishVolumes as syncShared, type SyncResult } from '@shared/volume-lookup.ts';

export type { SyncResult };

const STALE_AFTER_DAYS = 7;
// Lists checked before the matching rules last improved are refreshed on next open.
const RULES_UPDATED_AT = Date.parse('2026-12-12T04:00:00Z');

export const googleBooksKey = process.env.EXPO_PUBLIC_GOOGLE_BOOKS_API_KEY ?? '';

export function needsVolumeSync(series: Series & { volumes_synced_at?: string | null }): boolean {
  if (!series.volumes_synced_at) return true;
  if (Date.parse(series.volumes_synced_at) < RULES_UPDATED_AT) return true;
  const age = Date.now() - Date.parse(series.volumes_synced_at);
  return age > STALE_AFTER_DAYS * 24 * 60 * 60 * 1000;
}

/**
 * Saves the found single volumes and omnibus editions. Volumes entered by hand keep
 * their values; only empty fields are filled in. Imported volumes are refreshed.
 */
export function syncEnglishVolumes(series: Series, otherNames: string[] = []): Promise<SyncResult> {
  return syncShared(supabase, series, otherNames, { googleKey: googleBooksKey });
}
