-- Before the full catalogue run continues:
-- 1. A switch for it (admin.settings catalog_backfill): 'on' adds series, 'hold' only checks the
--    English list and the series already here, 'off' stops it. It starts on hold.
-- 2. The English list keeps each title's publishers, and every title marked printed is checked
--    again: ebook stores with no notes (Harlequin K.K., SoftBank Creative, chapter apps) had
--    counted as printed editions.
-- 3. Other printings of a volume: the same volume from another publisher, with its own ISBN.
-- Safe to run more than once.

insert into admin.settings (key, value) values ('catalog_backfill', 'hold') on conflict (key) do nothing;

create or replace function public.catalog_backfill_state() returns jsonb
language sql stable security definer set search_path = public, admin as $$
  select jsonb_build_object(
    'setting', (select value from admin.settings where key = 'catalog_backfill'),
    'database_bytes', pg_database_size(current_database())
  )
$$;
revoke all on function public.catalog_backfill_state() from public, anon, authenticated;
grant execute on function public.catalog_backfill_state() to service_role;

alter table public.english_index add column if not exists publishers jsonb;
update public.english_index set print = null where print and publishers is null;

-- One volume, printed in English more than once. volumes holds the book the app lists; the
-- others are here until the app shows them.
create table if not exists public.volume_printings (
  id               uuid primary key default gen_random_uuid(),
  volume_id        uuid not null references public.volumes (id) on delete cascade,
  isbn             text not null unique,
  publisher        text,
  release_date     date,
  date_approximate boolean not null default false,
  cover_link       text,
  created_at       timestamptz not null default now()
);
create index if not exists volume_printings_volume on public.volume_printings (volume_id);
alter table public.volume_printings enable row level security;
drop policy if exists volume_printings_read on public.volume_printings;
create policy volume_printings_read on public.volume_printings for select to authenticated using (true);
revoke all on public.volume_printings from anon, authenticated;
grant select on public.volume_printings to authenticated;
grant all on public.volume_printings to service_role;
