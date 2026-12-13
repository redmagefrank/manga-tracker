// Quiet usage notes for the app's owner: opens, series added and volumes marked owned.
// Fire and forget: a failed note (offline, or before the migration has run) changes nothing.

import { supabase } from '@/lib/supabase';

type Kind = 'open' | 'series_added' | 'volumes_marked';

const OPEN_GAP_MS = 30 * 60 * 1000;
let lastOpen = 0;

export function logUsage(kind: Kind, count = 1) {
  if (count < 1) return;
  if (kind === 'open') {
    // Coming back to the app within half an hour is the same visit.
    if (Date.now() - lastOpen < OPEN_GAP_MS) return;
    lastOpen = Date.now();
  }
  void Promise.resolve(supabase.from('usage_events').insert({ kind, count: Math.min(count, 10000) })).catch(() => {});
}
