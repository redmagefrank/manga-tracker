-- A copy of every series the next change merges, removes or corrects, as it was: the series, its
-- books, names and ISBN checks. Readers' marks are not in it: they move to the series that is kept,
-- and the daily backup (docs/backups.md) has them as they were.
create table if not exists admin.merged_series_20261231 (
  id uuid primary key,
  kept_id uuid, -- the series it went into; null when it was only removed or corrected
  series_row jsonb not null,
  volumes jsonb,
  titles jsonb,
  isbn_checks jsonb,
  saved_at timestamptz not null default now()
);
alter table admin.merged_series_20261231 enable row level security;
