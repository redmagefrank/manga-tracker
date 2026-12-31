-- A daily copy of what readers entered (the free plan has no backups): follows, owned and read
-- marks, wishlist, settings, alerts, bug reports, and the full rows of every series and book
-- those point at, so a copy can be read without the catalog it came from. The job "backup"
-- (volume-alerts) saves it as a file in a private bucket. See docs/backups.md.
-- Safe to run more than once.

-- Private, and no policy names it: only the server can list, read or change the copies.
insert into storage.buckets (id, name, public) values ('reader-backups', 'reader-backups', false)
on conflict (id) do update set public = false;

-- One row a day: whether that day's copy was saved and checked. Server only.
create table if not exists public.backup_log (
  day         date primary key,
  marks       integer not null default 0, -- owned/read marks in the copy
  follows     integer not null default 0,
  bytes       integer not null default 0,
  second_copy text,                       -- 'saved', 'not set up', or why it failed
  error       text,                       -- null = saved, read back and checked
  saved_at    timestamptz not null default now()
);
alter table public.backup_log enable row level security;
revoke all on public.backup_log from public, anon, authenticated;
grant select, insert, update, delete on public.backup_log to service_role;

-- Everything in one statement, so the parts always fit together.
create or replace function public.reader_backup() returns jsonb
language sql stable security definer set search_path = '' as $$
  with vol as (
    select v.* from public.volumes v
    where v.id in (select volume_id from public.user_volumes union select volume_id from public.volume_alerts)
  ),
  ser as (
    select s.* from public.series s
    where s.id in (select series_id from public.user_series union select series_id from vol)
  )
  select jsonb_build_object(
    'version', 1,
    'taken_at', now(),
    'users', (select coalesce(jsonb_agg(jsonb_build_object('id', u.id, 'email', u.email, 'created_at', u.created_at)), '[]') from auth.users u),
    'user_series', (select coalesce(jsonb_agg(to_jsonb(t)), '[]') from public.user_series t),
    'user_volumes', (select coalesce(jsonb_agg(to_jsonb(t)), '[]') from public.user_volumes t),
    'user_settings', (select coalesce(jsonb_agg(to_jsonb(t)), '[]') from public.user_settings t),
    'user_roles', (select coalesce(jsonb_agg(to_jsonb(t)), '[]') from public.user_roles t),
    'volume_alerts', (select coalesce(jsonb_agg(to_jsonb(t)), '[]') from public.volume_alerts t),
    'bug_reports', (select coalesce(jsonb_agg(to_jsonb(t)), '[]') from public.bug_reports t),
    'series', (select coalesce(jsonb_agg(to_jsonb(t)), '[]') from ser t),
    'volumes', (select coalesce(jsonb_agg(to_jsonb(t)), '[]') from vol t)
  );
$$;
revoke all on function public.reader_backup() from public, anon, authenticated;
grant execute on function public.reader_backup() to service_role;

-- Adds rows from a copy to a table, leaving any that are there. Columns the copy doesn't have
-- (added since) get their defaults; ones the table no longer has are ignored.
create or replace function public.reader_restore_rows(p_table text, p_rows jsonb) returns integer
language plpgsql security definer set search_path = '' as $$
declare cols text; added integer;
begin
  select string_agg(quote_ident(c.column_name), ', ') into cols
  from information_schema.columns c
  where c.table_schema = 'public' and c.table_name = p_table and p_rows -> 0 ? c.column_name::text;
  if cols is null then return 0; end if;
  execute format('insert into public.%1$I (%2$s) select %2$s from jsonb_populate_recordset(null::public.%1$I, $1) on conflict do nothing',
    p_table, cols) using p_rows;
  get diagnostics added = row_count;
  return added;
end $$;
revoke all on function public.reader_restore_rows(text, jsonb) from public, anon, authenticated, service_role;

-- Puts back what a copy has and the database lacks. It never changes or removes a row that is
-- there. People are found by id, else by email; series by id, else AniList or MangaUpdates id;
-- books by id, else ISBN, else edition and number in the same series. A series or book that is
-- gone from the catalog is left out and counted, unless p_add_books says to put it back too
-- (it may have been removed because it was wrong). Without p_apply it only counts.
-- Admin roles and bug reports are in the copy but are never put back by this.
create or replace function public.reader_restore(
  p_copy jsonb, p_email text default null, p_add_books boolean default false, p_apply boolean default false
) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  people jsonb; ser jsonb; vol jsonb;
  follows jsonb; marks jsonb; settings jsonb; alerts jsonb;
  n_follows integer; n_marks integer; n_settings integer; n_alerts integer;
begin
  if (p_copy ->> 'version') is distinct from '1' then raise exception 'not a copy this can read'; end if;

  select coalesce(jsonb_object_agg(x ->> 'id', u.id), '{}') into people
  from jsonb_array_elements(p_copy -> 'users') x
  cross join lateral (
    select a.id from auth.users a
    where a.id = (x ->> 'id')::uuid or lower(a.email) = lower(x ->> 'email')
    order by (a.id = (x ->> 'id')::uuid) desc limit 1
  ) u
  where p_email is null or lower(x ->> 'email') = lower(p_email);

  if p_add_books and p_apply then
    -- created_by may name someone who is gone. Only what the chosen people's rows need.
    perform public.reader_restore_rows('series', (
      select coalesce(jsonb_agg(s || '{"created_by": null}'), '[]') from jsonb_array_elements(p_copy -> 'series') s
      where s ->> 'id' in (
        select t ->> 'series_id' from jsonb_array_elements(p_copy -> 'user_series') t where people ? (t ->> 'user_id')
        union
        select v ->> 'series_id' from jsonb_array_elements(p_copy -> 'volumes') v
        where v ->> 'id' in (select t ->> 'volume_id' from jsonb_array_elements(p_copy -> 'user_volumes') t where people ? (t ->> 'user_id')))));
  end if;

  select coalesce(jsonb_object_agg(x ->> 'id', s.id), '{}') into ser
  from jsonb_array_elements(p_copy -> 'series') x
  cross join lateral (
    select a.id from public.series a
    where a.id = (x ->> 'id')::uuid or a.anilist_id = (x ->> 'anilist_id')::integer
       or a.mangaupdates_id = (x ->> 'mangaupdates_id')::bigint
    order by (a.id = (x ->> 'id')::uuid) desc, (a.anilist_id = (x ->> 'anilist_id')::integer) desc nulls last limit 1
  ) s;

  for i in 1..2 loop
    select coalesce(jsonb_object_agg(x ->> 'id', v.id), '{}') into vol
    from jsonb_array_elements(p_copy -> 'volumes') x
    cross join lateral (
      select a.id, 1 as rank from public.volumes a where a.id = (x ->> 'id')::uuid
      union all
      -- One ISBN can sit on two books: then only the one with the same edition and number counts.
      (select a.id, 2 from public.volumes a
       where a.isbn = x ->> 'isbn' and a.edition = x ->> 'edition'
         and (a.number = (x ->> 'number')::integer
              or (select count(*) from public.volumes b where b.isbn = x ->> 'isbn') = 1)
       order by (a.series_id = (ser ->> (x ->> 'series_id'))::uuid) desc nulls last, a.id limit 1)
      union all
      -- By number only when the ISBNs don't say it is another book.
      select a.id, 3 from public.volumes a
      where a.series_id = (ser ->> (x ->> 'series_id'))::uuid and a.edition = x ->> 'edition'
        and a.number = (x ->> 'number')::integer
        and (a.isbn is null or x ->> 'isbn' is null or a.isbn = x ->> 'isbn')
      order by rank limit 1
    ) v;
    exit when i = 2 or not (p_add_books and p_apply);
    perform public.reader_restore_rows('volumes', (
      select coalesce(jsonb_agg(v || jsonb_build_object('series_id', ser ->> (v ->> 'series_id'))), '[]')
      from jsonb_array_elements(p_copy -> 'volumes') v
      where not vol ? (v ->> 'id') and ser ? (v ->> 'series_id')
        and v ->> 'id' in (select t ->> 'volume_id' from jsonb_array_elements(p_copy -> 'user_volumes') t where people ? (t ->> 'user_id'))));
  end loop;

  -- The rows to add, under today's ids; those already there are taken out so a trial count is true.
  select coalesce(jsonb_agg(r), '[]') into follows from (
    select distinct on (r ->> 'user_id', r ->> 'series_id') r from (
      select t || jsonb_build_object('user_id', people ->> (t ->> 'user_id'), 'series_id', ser ->> (t ->> 'series_id')) r
      from jsonb_array_elements(p_copy -> 'user_series') t where people ? (t ->> 'user_id') and ser ? (t ->> 'series_id')) a
    where not exists (select 1 from public.user_series h where h.user_id = (r ->> 'user_id')::uuid and h.series_id = (r ->> 'series_id')::uuid)) b;
  select coalesce(jsonb_agg(r), '[]') into marks from (
    select distinct on (r ->> 'user_id', r ->> 'volume_id') r from (
      select t || jsonb_build_object('user_id', people ->> (t ->> 'user_id'), 'volume_id', vol ->> (t ->> 'volume_id')) r
      from jsonb_array_elements(p_copy -> 'user_volumes') t where people ? (t ->> 'user_id') and vol ? (t ->> 'volume_id')) a
    where not exists (select 1 from public.user_volumes h where h.user_id = (r ->> 'user_id')::uuid and h.volume_id = (r ->> 'volume_id')::uuid)) b;
  select coalesce(jsonb_agg(r), '[]') into alerts from (
    select distinct on (r ->> 'user_id', r ->> 'volume_id', r ->> 'kind') r from (
      select t || jsonb_build_object('user_id', people ->> (t ->> 'user_id'), 'volume_id', vol ->> (t ->> 'volume_id')) r
      from jsonb_array_elements(p_copy -> 'volume_alerts') t where people ? (t ->> 'user_id') and vol ? (t ->> 'volume_id')) a
    where not exists (select 1 from public.volume_alerts h where h.user_id = (r ->> 'user_id')::uuid
      and h.volume_id = (r ->> 'volume_id')::uuid and h.kind = r ->> 'kind')) b;
  select coalesce(jsonb_agg(t || jsonb_build_object('user_id', people ->> (t ->> 'user_id'))), '[]') into settings
  from jsonb_array_elements(p_copy -> 'user_settings') t where people ? (t ->> 'user_id')
    and not exists (select 1 from public.user_settings h where h.user_id = (people ->> (t ->> 'user_id'))::uuid);

  if p_apply then
    n_follows := public.reader_restore_rows('user_series', follows);
    n_marks := public.reader_restore_rows('user_volumes', marks);
    n_settings := public.reader_restore_rows('user_settings', settings);
    -- What was already announced, so nobody is told about old books again.
    n_alerts := public.reader_restore_rows('volume_alerts', alerts);
  else
    n_follows := jsonb_array_length(follows); n_marks := jsonb_array_length(marks);
    n_settings := jsonb_array_length(settings); n_alerts := jsonb_array_length(alerts);
  end if;

  return jsonb_build_object(
    'applied', p_apply, 'taken_at', p_copy ->> 'taken_at',
    'people_found', (select count(*) from jsonb_object_keys(people)),
    'people_missing', (select count(*) from jsonb_array_elements(p_copy -> 'users') x
      where not people ? (x ->> 'id') and (p_email is null or lower(x ->> 'email') = lower(p_email))),
    'follows', n_follows, 'marks', n_marks, 'settings', n_settings, 'alerts', n_alerts,
    'follows_without_series', (select count(*) from jsonb_array_elements(p_copy -> 'user_series') t
      where people ? (t ->> 'user_id') and not ser ? (t ->> 'series_id')),
    'marks_without_book', (select count(*) from jsonb_array_elements(p_copy -> 'user_volumes') t
      where people ? (t ->> 'user_id') and not vol ? (t ->> 'volume_id')));
end $$;
revoke all on function public.reader_restore(jsonb, text, boolean, boolean) from public, anon, authenticated;
grant execute on function public.reader_restore(jsonb, text, boolean, boolean) to service_role;

-- Every hour at :24, clear of the other jobs. The first run of the day (UTC) that works saves the
-- copy; the rest find it there and stop, so a failed one is tried again within the hour.
do $$
declare cmd text;
begin
  if exists (select 1 from pg_namespace where nspname = 'cron') then
    execute 'select command from cron.job where jobname = $1' into cmd using 'volume-alerts-refresh';
    if cmd is not null and position('"mode": "refresh"' in cmd) > 0 then
      perform cron.schedule('volume-alerts-backup', '24 * * * *', replace(cmd, '"mode": "refresh"', '"mode": "backup"'));
    end if;
  end if;
end $$;
