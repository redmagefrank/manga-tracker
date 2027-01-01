-- A copy of every series the next change fills or removes, as it was: the series, its books, names
-- and ISBN checks.
create table if not exists admin.no_english_volumes_20270101 (
  id uuid primary key,
  series_row jsonb not null,
  volumes jsonb,
  titles jsonb,
  isbn_checks jsonb,
  saved_at timestamptz not null default now()
);
alter table admin.no_english_volumes_20270101 enable row level security;
