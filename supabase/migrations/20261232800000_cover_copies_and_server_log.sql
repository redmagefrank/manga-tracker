-- Full catalog backfill, groundwork:
-- 1. Cover copies in Cloudflare R2. The server job saves a copy of each checked cover there
--    (volumes.cover_copy), so a publisher link that breaks later never leaves a blank. Off until
--    the owner turns it on (admin.settings cover_copies = 'on'), with caps under R2's free plan.
-- 2. The server job's catalog changes are logged too (admin.catalog_changes, source 'server'),
--    so any run can be put back with admin.undo_server_changes. Owned, read and wishlist marks
--    are never touched by it.
-- 3. admin.catalog_progress: one line saying how far the full catalog has come.
-- Safe to run more than once.

-- ---------------------------------------------------------------------------
-- 1. Cover copies
-- ---------------------------------------------------------------------------

-- The copy's object name in the bucket (the app loads it from covers.fmangatracker.com), and
-- its size, so the job can keep the bucket under its cap without listing it.
alter table public.volumes
  add column if not exists cover_copy text,
  add column if not exists cover_copy_bytes integer;

-- Copies no volume uses any more (replaced, or the volume's ISBN changed): the job deletes
-- them from the bucket, a few dozen a run. Counted against the cap until then.
create table if not exists public.cover_copy_trash (
  key        text primary key,
  bytes      integer not null default 0,
  trashed_at timestamptz not null default now()
);
alter table public.cover_copy_trash enable row level security;
revoke all on public.cover_copy_trash from anon, authenticated;

-- Uploads per month, for the monthly cap.
create table if not exists admin.cover_copy_uploads (
  month   date primary key,
  uploads integer not null default 0
);
revoke all on admin.cover_copy_uploads from public, anon, authenticated;

-- The switch: 'off' until the owner has seen a preview and says yes.
insert into admin.settings (key, value) values ('cover_copies', 'off') on conflict (key) do nothing;

-- A new ISBN means a different book: its copy goes too (to the trash, deleted by the job).
create or replace function public.volumes_recheck_cover() returns trigger
language plpgsql as $$
begin
  if new.isbn is distinct from old.isbn
     or (new.source = 'manual' and new.cover_url is distinct from old.cover_url) then
    new.cover_path := null;
    new.cover_checked_at := null;
    new.cover_link := null;
    if old.cover_copy is not null then
      insert into public.cover_copy_trash (key, bytes) values (old.cover_copy, coalesce(old.cover_copy_bytes, 0))
      on conflict (key) do nothing;
      new.cover_copy := null;
      new.cover_copy_bytes := null;
    end if;
  end if;
  return new;
end;
$$;

-- A deleted volume's copy goes to the trash as well.
create or replace function public.volumes_trash_cover_copy() returns trigger
language plpgsql as $$
begin
  if old.cover_copy is not null then
    insert into public.cover_copy_trash (key, bytes) values (old.cover_copy, coalesce(old.cover_copy_bytes, 0))
    on conflict (key) do nothing;
  end if;
  return null;
end;
$$;
drop trigger if exists volumes_trash_cover_copy on public.volumes;
create trigger volumes_trash_cover_copy after delete on public.volumes
  for each row execute function public.volumes_trash_cover_copy();

-- What the job needs before it uploads: the switch, bytes held, uploads this month.
create or replace function public.cover_copy_state() returns jsonb
language sql stable security definer set search_path = public, admin as $$
  select jsonb_build_object(
    'setting', (select value from admin.settings where key = 'cover_copies'),
    'stored_bytes',
      coalesce((select sum(cover_copy_bytes) from public.volumes where cover_copy is not null), 0)
      + coalesce((select sum(bytes) from public.cover_copy_trash), 0),
    'uploads_this_month',
      coalesce((select uploads from admin.cover_copy_uploads where month = date_trunc('month', now())::date), 0)
  )
$$;
revoke all on function public.cover_copy_state() from public, anon, authenticated;
grant execute on function public.cover_copy_state() to service_role;

-- Adds a run's uploads to this month's count.
create or replace function public.cover_copy_uploaded(p_uploads integer) returns void
language sql security definer set search_path = public, admin as $$
  insert into admin.cover_copy_uploads (month, uploads)
  values (date_trunc('month', now())::date, greatest(p_uploads, 0))
  on conflict (month) do update set uploads = admin.cover_copy_uploads.uploads + excluded.uploads
$$;
revoke all on function public.cover_copy_uploaded(integer) from public, anon, authenticated;
grant execute on function public.cover_copy_uploaded(integer) to service_role;

-- ---------------------------------------------------------------------------
-- 2. The server job's changes, logged for undo
-- ---------------------------------------------------------------------------

-- Server rows have no person; 'app' rows are the ones logged until now.
alter table admin.catalog_changes alter column changed_by drop not null;
alter table admin.catalog_changes add column if not exists source text not null default 'app';
create index if not exists catalog_changes_server_idx on admin.catalog_changes (changed_at) where source = 'server';

-- Bookkeeping the job rewrites on every check: a change to only these isn't logged.
create or replace function admin.bookkeeping_columns(t text) returns text[]
language sql immutable as $$
  select case t
    when 'series' then array['updated_at', 'volumes_synced_at', 'volumes_sync_note', 'health_problems',
                             'health_checked_at', 'health_requested_at', 'status_checked_at',
                             'completeness', 'health_misses']
    when 'volumes' then array['cover_checked_at']
    else array[]::text[]
  end
$$;

create or replace function admin.log_catalog_change() returns trigger
language plpgsql security definer set search_path = public, admin as $$
declare
  who uuid := auth.uid();
  claims jsonb := nullif(current_setting('request.jwt.claims', true), '')::jsonb;
  server boolean := who is null and coalesce(claims ->> 'role', '') = 'service_role';
  old_j jsonb := case when tg_op in ('UPDATE', 'DELETE') then to_jsonb(old) end;
  new_j jsonb := case when tg_op in ('INSERT', 'UPDATE') then to_jsonb(new) end;
  r jsonb := coalesce(new_j, old_j);
  diff jsonb;
  before jsonb := old_j;
begin
  -- Migrations and the SQL editor (no person, not the server job) stay unlogged, as before.
  if who is null and not server then return null; end if;
  if tg_op = 'UPDATE' then
    select coalesce(jsonb_object_agg(n.key, n.value), '{}'::jsonb) into diff
    from jsonb_each(new_j) n
    where n.value is distinct from old_j -> n.key
      and not (server and n.key = any (admin.bookkeeping_columns(tg_table_name)));
    if diff = '{}'::jsonb then return null; end if;   -- nothing (that matters) changed
    -- Server rows keep only the old values of what changed, to keep the log small.
    if server then
      select jsonb_object_agg(k, old_j -> k) into before from jsonb_object_keys(diff) k;
    end if;
  elsif tg_op = 'INSERT' then
    -- A server insert is undone by its key alone; the row itself is in the table.
    diff := case when server then null else new_j end;
  end if;
  insert into admin.catalog_changes (changed_by, source, table_name, op, row_key, old_row, changes)
  values (who, case when server then 'server' else 'app' end, tg_table_name, tg_op,
          coalesce(r ->> 'id', (r ->> 'series_id') || '/' || coalesce(r ->> 'normalized', '')),
          before, diff);
  return null;
end;
$$;
revoke all on function admin.log_catalog_change() from public, anon, authenticated;

-- Puts back the server job's catalog changes between two times, newest first: added rows are
-- removed, changed values restored, removed rows added again. Without p_apply it only lists
-- what it would do. It never touches anyone's library: a series someone follows, or a volume
-- in someone's library (owned, read or wishlist), is kept and listed as kept.
-- Run from the SQL editor, e.g.:
--   select * from admin.undo_server_changes('2026-12-20 14:00+00', '2026-12-20 15:00+00');
--   select * from admin.undo_server_changes('2026-12-20 14:00+00', '2026-12-20 15:00+00', true);
create or replace function admin.undo_server_changes(p_from timestamptz, p_to timestamptz, p_apply boolean default false)
returns table (change_id bigint, table_name text, op text, row_key text, action text)
language plpgsql security definer set search_path = public, admin as $$
declare
  c record;
  cols text;
  sid uuid;
  norm text;
begin
  for c in
    select * from admin.catalog_changes x
    where x.source = 'server' and x.changed_at >= p_from and x.changed_at < p_to
    order by x.id desc
  loop
    change_id := c.id; table_name := c.table_name; op := c.op; row_key := c.row_key;
    if c.op = 'INSERT' then
      if c.table_name = 'volumes' and exists (select 1 from public.user_volumes where volume_id = c.row_key::uuid) then
        action := 'kept: in someone''s library';
      elsif c.table_name = 'series' and exists (select 1 from public.user_series where series_id = c.row_key::uuid) then
        action := 'kept: someone follows it';
      elsif c.table_name = 'series' and exists (
          select 1 from public.user_volumes uv join public.volumes v on v.id = uv.volume_id
          where v.series_id = c.row_key::uuid) then
        action := 'kept: a volume is in someone''s library';
      else
        action := 'remove';
        if p_apply then
          if c.table_name = 'series_titles' then
            sid := split_part(c.row_key, '/', 1)::uuid;
            norm := substr(c.row_key, length(split_part(c.row_key, '/', 1)) + 2);
            delete from public.series_titles where series_id = sid and normalized = norm;
          elsif c.table_name in ('series', 'volumes') then
            execute format('delete from public.%I where id = $1', c.table_name) using c.row_key::uuid;
          else
            action := 'skipped: unknown table';
          end if;
        end if;
      end if;
    elsif c.op = 'UPDATE' then
      action := 'restore ' || (select string_agg(k, ', ') from jsonb_object_keys(c.old_row) k);
      if p_apply and c.table_name in ('series', 'volumes') then
        select string_agg(format('%1$I = (jsonb_populate_record(null::public.%2$I, $1)).%1$I', k, c.table_name), ', ')
          into cols from jsonb_object_keys(c.old_row) k;
        execute format('update public.%I set %s where id = $2', c.table_name, cols) using c.old_row, c.row_key::uuid;
      elsif p_apply then
        action := 'skipped: unknown table';
      end if;
    else -- DELETE
      action := 'add back';
      if p_apply and c.table_name in ('series', 'volumes', 'series_titles') then
        execute format('insert into public.%1$I select * from jsonb_populate_record(null::public.%1$I, $1) on conflict do nothing',
                       c.table_name) using c.old_row;
      end if;
    end if;
    return next;
  end loop;
end;
$$;
revoke all on function admin.undo_server_changes(timestamptz, timestamptz, boolean) from public, anon, authenticated;

-- Server log rows are kept 90 days (a run worth undoing is noticed well before then).
do $$
begin
  if exists (select 1 from pg_namespace where nspname = 'cron') then
    perform cron.schedule('prune-server-catalog-log', '17 4 * * *',
      $cmd$delete from admin.catalog_changes where source = 'server' and changed_at < now() - interval '90 days'$cmd$);
  end if;
end $$;

-- ---------------------------------------------------------------------------
-- 3. Progress towards the full catalog (Table Editor, schema "admin")
-- ---------------------------------------------------------------------------

create or replace view admin.catalog_progress as
select
  (select count(*) from public.series) as series,
  (select count(*) from public.volumes) as volumes,
  (select count(*) from public.volumes where cover_copy is not null or cover_path is not null) as volumes_with_saved_cover,
  (select count(*) from public.volumes where cover_copy is null and cover_path is null and cover_link is not null) as volumes_with_link_only,
  (select count(*) from public.volumes where cover_copy is null and cover_path is null and cover_link is null) as volumes_without_cover,
  (select count(*) from public.series where coalesce(array_length(health_problems, 1), 0) > 0) as series_flagged,
  (select count(*) from public.english_index where print is not null) as english_list_checked,
  (select count(*) from public.english_index) as english_list_total,
  (select count(*) from public.english_index where print) as english_printed,
  (select round(coalesce(sum(cover_copy_bytes), 0) / 1e6) from public.volumes) as cover_copies_mb,
  (select count(*) from admin.catalog_changes where source = 'server' and changed_at > now() - interval '1 day') as server_changes_last_day;
revoke all on admin.catalog_progress from public, anon, authenticated;
