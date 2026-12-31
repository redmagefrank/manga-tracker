-- A copy of every series the next change fills, renames or removes, as it was: the series, its books,
-- names and ISBN checks.
create table if not exists admin.publisher_gaps_20261231 (
  id uuid primary key,
  series_row jsonb not null,
  volumes jsonb,
  titles jsonb,
  isbn_checks jsonb,
  saved_at timestamptz not null default now()
);
alter table admin.publisher_gaps_20261231 enable row level security;
