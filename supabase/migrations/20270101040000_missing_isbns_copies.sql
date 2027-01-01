-- A copy of every series the next change fills, as it was: its books and ISBN checks.
create table if not exists admin.missing_isbns_20270101 (
  id uuid primary key,
  volumes jsonb,
  isbn_checks jsonb,
  saved_at timestamptz not null default now()
);
alter table admin.missing_isbns_20270101 enable row level security;
