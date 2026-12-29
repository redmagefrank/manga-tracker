-- ISBNdb's dates, descriptions and covers, kept apart from the catalogue: nothing here is copied
-- into volumes, so alerts and the health check never see it. The app shows a date or cover from
-- here only for a book that has none from another source. admin.isbndb_remove_all() empties it.
-- Safe to run more than once.
create table if not exists public.isbndb_books (
  isbn             text primary key,
  release_date     date,
  date_approximate boolean not null default false,
  description      text,
  -- Its cover's file in the bucket isbndb-covers, only for books without a cover of their own.
  cover_path       text,
  cover_bytes      integer not null default 0,
  cover_tried_at   timestamptz,
  asked_at         timestamptz not null default now()
);
alter table public.isbndb_books enable row level security;
revoke all on public.isbndb_books from public, anon, authenticated;
grant select (isbn, release_date, date_approximate, description, cover_path) on public.isbndb_books to authenticated;
grant select, insert, update, delete on public.isbndb_books to service_role;
drop policy if exists isbndb_books_read on public.isbndb_books;
create policy isbndb_books_read on public.isbndb_books for select to authenticated using (true);

insert into storage.buckets (id, name, public) values ('isbndb-covers', 'isbndb-covers', true)
on conflict (id) do update set public = true;

-- Files no book uses any more: the covers job deletes them.
create table if not exists public.isbndb_cover_trash (
  path       text primary key,
  trashed_at timestamptz not null default now()
);
alter table public.isbndb_cover_trash enable row level security;
revoke all on public.isbndb_cover_trash from public, anon, authenticated;
grant select, delete on public.isbndb_cover_trash to service_role;

create or replace function public.isbndb_books_trash() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if old.cover_path is not null and (tg_op = 'DELETE' or new.cover_path is distinct from old.cover_path) then
    insert into public.isbndb_cover_trash (path) values (old.cover_path) on conflict (path) do nothing;
  end if;
  return null;
end;
$$;
revoke all on function public.isbndb_books_trash() from public, anon, authenticated;
drop trigger if exists isbndb_books_trash on public.isbndb_books;
create trigger isbndb_books_trash after update or delete on public.isbndb_books
  for each row execute function public.isbndb_books_trash();

-- A run under way during a removal saves nothing after it.
drop trigger if exists isbndb_books_allowed on public.isbndb_books;
create trigger isbndb_books_allowed before insert or update on public.isbndb_books
  for each row execute function public.isbndb_test_allowed();

-- A volume the server looked for a cover for, and found none.
create or replace function public.volume_lacks_cover(v public.volumes) returns boolean
language sql immutable as $$
  select v.cover_checked_at is not null and v.cover_path is null and v.cover_link is null and v.cover_copy is null
$$;
revoke all on function public.volume_lacks_cover(public.volumes) from public, anon, authenticated;

-- The next ISBNs to ask about: [{isbn, cover}], cover: its picture is needed too. Books without a
-- cover first, then without a date, then those of followed series. Each is asked once, and once more when a
-- cover turns out to be missing.
create or replace function public.isbndb_details_next(p_limit integer) returns jsonb
language sql stable security definer set search_path = public, admin as $$
  select coalesce(jsonb_agg(jsonb_build_object('isbn', isbn, 'cover', cover)), '[]') from (
    select v.isbn, bool_or(public.volume_lacks_cover(v)) as cover
    from public.volumes v left join public.isbndb_books b on b.isbn = v.isbn
    where v.isbn is not null
      and (select value from admin.settings where key = 'isbndb') in ('test', 'batch', 'on')
      and (b.isbn is null or (b.cover_tried_at is null and public.volume_lacks_cover(v)))
    group by v.isbn
    order by bool_or(public.volume_lacks_cover(v)) desc, bool_or(v.release_date is null) desc,
      bool_or(exists (select 1 from public.user_series u where u.series_id = v.series_id)) desc, v.isbn
    limit p_limit
  ) x
$$;
revoke all on function public.isbndb_details_next(integer) from public, anon, authenticated;
grant execute on function public.isbndb_details_next(integer) to service_role;

-- Drops covers whose book has one from another source by now, and books no longer in the catalogue.
create or replace function public.isbndb_details_tidy() returns void
language sql security definer set search_path = public as $$
  update public.isbndb_books b set cover_path = null, cover_bytes = 0
  where b.cover_path is not null and not exists (
    select 1 from public.volumes v where v.isbn = b.isbn
      and v.cover_path is null and v.cover_link is null and v.cover_copy is null);
  delete from public.isbndb_books b where not exists (select 1 from public.volumes v where v.isbn = b.isbn);
$$;
revoke all on function public.isbndb_details_tidy() from public, anon, authenticated;
grant execute on function public.isbndb_details_tidy() to service_role;

create index if not exists volumes_isbn_idx on public.volumes (isbn) where isbn is not null;

/* Stops ISBNdb for good and takes out all that came from it: the test's results, each ISBN still
   on its volume with the cover found by it, its dates, descriptions and cover files, volumes added with one, and the ISBNs in the change
   log. Left alone: volumes whose ISBN another source has confirmed or replaced or a person has
   entered, readers' marks (a volume someone marked, or was alerted to, stays, without its ISBN), and release dates.
   The series are then looked up again with the other sources. Returns what it did. */
create or replace function admin.isbndb_remove_all() returns jsonb
language plpgsql security definer set search_path = public, admin as $$
declare
  tested integer;
  cleared integer;
  dropped integer;
  kept integer;
  logged integer;
  total integer;
  details integer;
begin
  insert into admin.settings (key, value) values ('isbndb', 'removed')
  on conflict (key) do update set value = 'removed';
  if exists (select 1 from pg_namespace where nspname = 'cron') then
    execute 'select cron.unschedule(jobid) from cron.job where jobname = $1' using 'volume-alerts-isbndb';
  end if;

  -- The cover files are deleted by the covers job, within minutes: a file can't be deleted from here.
  delete from public.isbndb_books;
  get diagnostics details = row_count;

  delete from public.isbndb_test;
  get diagnostics tested = row_count;
  select count(*) into total from admin.isbndb_isbns;
  select count(*) into kept from admin.isbndb_isbns i join public.volumes v on v.id = i.volume_id
  where v.isbn is distinct from i.isbn or v.source = 'manual' or i.confirmed_at is not null;

  -- Their series are due a new lookup.
  update public.series s set health_checked_at = null, health_retry_after = null
  where exists (select 1 from admin.isbndb_isbns i join public.volumes v on v.id = i.volume_id
                where i.series_id = s.id and i.confirmed_at is null and v.isbn = i.isbn and v.source is distinct from 'manual');

  delete from public.volumes v using admin.isbndb_isbns i
  where v.id = i.volume_id and v.isbn = i.isbn and i.confirmed_at is null and i.created and v.source is distinct from 'manual'
    and not exists (select 1 from public.user_volumes u where u.volume_id = v.id)
    and not exists (select 1 from public.volume_alerts a where a.volume_id = v.id);
  get diagnostics dropped = row_count;

  -- Clearing the ISBN also drops the saved copies of its cover (volumes_recheck_cover).
  update public.volumes v set isbn = null, cover_url = i.cover_before, source = coalesce(i.source_before, 'inferred')
  from admin.isbndb_isbns i
  where v.id = i.volume_id and v.isbn = i.isbn and i.confirmed_at is null and v.source is distinct from 'manual';
  get diagnostics cleared = row_count;

  -- The change log: the server's entries since (cover links hold the ISBN too), and the ISBN in
  -- people's own.
  delete from admin.catalog_changes c using admin.isbndb_isbns i
  where c.table_name = 'volumes' and c.row_key = i.volume_id::text and c.source = 'server' and c.changed_at >= i.saved_at;
  get diagnostics logged = row_count;
  update admin.catalog_changes c set
    old_row = case when c.old_row ->> 'isbn' = i.isbn
      then c.old_row - array['isbn', 'cover_url', 'cover_link', 'cover_path', 'cover_copy'] else c.old_row end,
    changes = case when c.changes ->> 'isbn' = i.isbn then c.changes - 'isbn' else c.changes end
  from admin.isbndb_isbns i
  where c.table_name = 'volumes' and c.row_key = i.volume_id::text and c.source <> 'server'
    -- Not where the person entered that ISBN themselves.
    and c.old_row ->> 'isbn' = i.isbn;

  delete from admin.isbndb_isbns;
  return jsonb_build_object('isbns_from_isbndb', total, 'cleared', cleared, 'volumes_removed', dropped,
    'left_from_other_sources', kept, 'test_results_removed', tested, 'log_entries_removed', logged,
    'details_removed', details);
end;
$$;
revoke all on function admin.isbndb_remove_all() from public, anon, authenticated, service_role;
