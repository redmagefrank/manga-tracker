-- A way to take everything from ISBNdb out again, in one step, should it ever ask (docs/isbndb.md):
--   select admin.isbndb_remove_all();
-- Every ISBN from ISBNdb goes in through isbndb_save, which notes it in admin.isbndb_isbns with
-- what was there before. Nothing calls it yet: the test only writes to isbndb_test.
-- Safe to run more than once.

-- No foreign key: a deleted volume's ISBN can still be in the change log.
create table if not exists admin.isbndb_isbns (
  volume_id    uuid not null,
  series_id    uuid not null,
  isbn         text not null,
  -- The volume wasn't in the catalogue: added with this ISBN.
  created      boolean not null default false,
  cover_before  text,
  source_before text,
  saved_at     timestamptz not null default now(),
  -- When another source gave the same ISBN for the volume, found by its title: no longer only theirs.
  confirmed_at timestamptz,
  -- When the other sources were last asked for the series.
  tried_at     timestamptz,
  primary key (volume_id, isbn)
);
alter table admin.isbndb_isbns enable row level security;
revoke all on admin.isbndb_isbns from public, anon, authenticated, service_role;

/* The only way an ISBN from ISBNdb gets into the catalogue. Fills a volume that has none, or adds
   the volume. Never replaces an ISBN, touches a hand-entered volume, or puts one ISBN on two
   volumes of a series. Returns whether it was saved. Works only while the setting is 'on'. */
create or replace function public.isbndb_save(p_series_id uuid, p_number integer, p_edition text, p_isbn text)
returns boolean language plpgsql security definer set search_path = public, admin as $$
declare
  setting text;
  v public.volumes;
  had boolean;
begin
  -- Held until this is saved, so a removal waits for it, and then takes it out too.
  select value into setting from admin.settings where key = 'isbndb' for share;
  if setting is distinct from 'on' then return false; end if;
  if not coalesce(public.isbn13_ok(p_isbn), false) or public.is_ebook_isbn(p_isbn) then return false; end if;
  if exists (select 1 from public.volumes where series_id = p_series_id and isbn = p_isbn) then return false; end if;
  select * into v from public.volumes
  where series_id = p_series_id and number = p_number and edition = p_edition for update;
  had := found;
  if had then
    if v.isbn is not null or v.source = 'manual' then return false; end if;
    update public.volumes set isbn = p_isbn where id = v.id;
  else
    insert into public.volumes (series_id, number, edition, isbn, source)
    values (p_series_id, p_number, p_edition, p_isbn, 'imported')
    on conflict (series_id, number, edition) do nothing
    returning * into v;
    if v.id is null then return false; end if;
  end if;
  insert into admin.isbndb_isbns (volume_id, series_id, isbn, created, cover_before, source_before)
  values (v.id, p_series_id, p_isbn, not had, case when had then v.cover_url end, case when had then v.source end)
  on conflict (volume_id, isbn) do nothing;
  return true;
end;
$$;
revoke all on function public.isbndb_save(uuid, integer, text, text) from public, anon, authenticated;
grant execute on function public.isbndb_save(uuid, integer, text, text) to service_role;

-- The series' ISBNs that so far only ISBNdb gave.
create or replace function public.isbndb_only(p_series_id uuid) returns text[]
language sql stable security definer set search_path = public, admin as $$
  select coalesce(array_agg(i.isbn), '{}') from admin.isbndb_isbns i join public.volumes v on v.id = i.volume_id
  where i.series_id = p_series_id and i.confirmed_at is null and v.isbn = i.isbn and v.source is distinct from 'manual';
$$;
revoke all on function public.isbndb_only(uuid) from public, anon, authenticated;
grant execute on function public.isbndb_only(uuid) to service_role;

/* Notes the ISBNs another source gave for the same volumes, [{number, edition, isbn}]. Only for ones
   found without searching by ISBNdb's ISBN: a page found that way proves nothing about the ISBN. */
create or replace function public.isbndb_confirm(p_series_id uuid, p_found jsonb) returns void
language sql security definer set search_path = public, admin as $$
  update admin.isbndb_isbns i set confirmed_at = now()
  from public.volumes v, jsonb_to_recordset(p_found) f(number integer, edition text, isbn text)
  where i.series_id = p_series_id and i.confirmed_at is null and v.id = i.volume_id and v.isbn = i.isbn
    and f.isbn = i.isbn and f.number = v.number and f.edition = v.edition;
$$;
revoke all on function public.isbndb_confirm(uuid, jsonb) from public, anon, authenticated;
grant execute on function public.isbndb_confirm(uuid, jsonb) to service_role;

-- The next series to ask the other sources about, each at most once a week.
create or replace function public.isbndb_recheck_next() returns uuid
language sql security definer set search_path = public, admin as $$
  with pick as (
    select i.series_id from admin.isbndb_isbns i join public.volumes v on v.id = i.volume_id
    where i.confirmed_at is null and v.isbn = i.isbn and v.source is distinct from 'manual'
      and (i.tried_at is null or i.tried_at < now() - interval '7 days')
    order by i.tried_at nulls first, i.saved_at limit 1
  ), noted as (
    update admin.isbndb_isbns i set tried_at = now() from pick where i.series_id = pick.series_id
  )
  select series_id from pick;
$$;
revoke all on function public.isbndb_recheck_next() from public, anon, authenticated;
grant execute on function public.isbndb_recheck_next() to service_role;

-- A test run under way during a removal saves nothing after it.
create or replace function public.isbndb_test_allowed() returns trigger
language plpgsql security definer set search_path = public, admin as $$
declare setting text;
begin
  select value into setting from admin.settings where key = 'isbndb' for share;
  if setting is not distinct from 'removed' then return null; end if;
  return new;
end;
$$;
revoke all on function public.isbndb_test_allowed() from public, anon, authenticated;
drop trigger if exists isbndb_test_allowed on public.isbndb_test;
create trigger isbndb_test_allowed before insert or update on public.isbndb_test
  for each row execute function public.isbndb_test_allowed();

/* Stops ISBNdb for good and takes out all that came from it: the test's results, each ISBN still
   on its volume with the cover found by it, volumes added with one, and the ISBNs in the change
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
begin
  insert into admin.settings (key, value) values ('isbndb', 'removed')
  on conflict (key) do update set value = 'removed';
  if exists (select 1 from pg_namespace where nspname = 'cron') then
    execute 'select cron.unschedule(jobid) from cron.job where jobname = $1' using 'volume-alerts-isbndb';
  end if;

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
    'left_from_other_sources', kept, 'test_results_removed', tested, 'log_entries_removed', logged);
end;
$$;
revoke all on function admin.isbndb_remove_all() from public, anon, authenticated, service_role;
