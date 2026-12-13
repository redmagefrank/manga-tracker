-- The Monster & The Ghost picked up the volumes of a different series, Monster, from
-- Wikipedia's "List of Monster chapters". Matching is fixed; this clears the wrong volumes
-- (not ones entered by hand) and queues the series for a fresh lookup. Safe to run again.
delete from public.volumes
where source is distinct from 'manual'
  and series_id in (select id from public.series where anilist_id = 166719);

update public.series
set volumes_synced_at = null, volumes_sync_note = null
where anilist_id = 166719;
