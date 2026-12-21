-- A health check cut short by a catalogue outage ("retry later") waits until this time before
-- the sweep tries the series again, so a lasting outage doesn't take one of the hourly places
-- every run. Cleared by the next check that saves. The function works without it (it checks
-- for the column first), so this can run before or after the function is deployed.
alter table public.series add column if not exists health_retry_after timestamptz;

-- Bookkeeping like the other health columns: a change to only it isn't logged for undo.
create or replace function admin.bookkeeping_columns(t text) returns text[]
language sql immutable as $$
  select case t
    when 'series' then array['updated_at', 'volumes_synced_at', 'volumes_sync_note', 'health_problems',
                             'health_checked_at', 'health_requested_at', 'status_checked_at',
                             'completeness', 'health_misses', 'health_retry_after']
    when 'volumes' then array['cover_checked_at']
    else array[]::text[]
  end
$$;
