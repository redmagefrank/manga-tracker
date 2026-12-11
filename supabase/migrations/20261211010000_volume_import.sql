-- Automatic English volume lists (Google Books import).

alter table public.series
  add column if not exists volumes_synced_at timestamptz,
  add column if not exists volumes_sync_note text;

alter table public.volumes
  add column if not exists source text not null default 'manual',   -- manual, google_books, inferred
  add column if not exists date_approximate boolean not null default false;
