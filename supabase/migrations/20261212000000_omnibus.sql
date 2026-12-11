-- Omnibus editions (e.g. 2-in-1 and 3-in-1 releases) are stored as volumes with
-- edition = 'omnibus', numbered in their own sequence. These columns say which
-- single volumes each one collects, so owning it counts those volumes as owned.

alter table public.volumes
  add column if not exists covers_from integer,
  add column if not exists covers_to integer;
