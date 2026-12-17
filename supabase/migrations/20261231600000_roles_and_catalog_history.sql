-- Role-based access, stage 1 (see docs/rbac/README.md): who is an admin, and a history of every
-- change a signed-in person makes to the shared catalog, so a bad edit can be found and put back.
-- Changes nothing anyone can do yet: the catalog's rules stay as they are until stage 4.
-- Safe to run again.

-- ---------------------------------------------------------------------------
-- Roles
-- ---------------------------------------------------------------------------

-- Everyone without a row here is a regular user. Only the dashboard, the SQL editor or the
-- server (service role) can add a row: nobody can make themselves an admin from the app.
create table if not exists public.user_roles (
  user_id    uuid primary key references auth.users (id) on delete cascade,
  role       text not null check (role in ('admin')),
  granted_at timestamptz not null default now()
);
alter table public.user_roles enable row level security;
revoke all on public.user_roles from anon, authenticated;
grant select on public.user_roles to authenticated;

drop policy if exists read_own_role on public.user_roles;
create policy read_own_role on public.user_roles for select to authenticated
  using (user_id = auth.uid());

-- True for a signed-in admin. Used by the catalog rules from stage 4 on, and by the checked
-- functions of stage 3. Reads user_roles as its owner, so it works whatever that table's rules.
create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.user_roles where user_id = auth.uid() and role = 'admin')
$$;
revoke all on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated;

-- ---------------------------------------------------------------------------
-- Catalog history
-- ---------------------------------------------------------------------------

-- In the admin schema (created in 20261227000000_usage.sql), which the app's API never shows.
-- Only changes made by a signed-in person through the API are kept: the hourly server job
-- (service role) and fixes in the SQL editor are already in migrations or reproducible.
create table if not exists admin.catalog_changes (
  id         bigint generated always as identity primary key,
  changed_at timestamptz not null default now(),
  changed_by uuid not null,
  table_name text not null,
  op         text not null check (op in ('INSERT', 'UPDATE', 'DELETE')),
  row_key    text not null,
  old_row    jsonb,          -- the whole row before (UPDATE, DELETE)
  changes    jsonb           -- only the columns that changed, with their new values (INSERT: all)
);
create index if not exists catalog_changes_row_idx on admin.catalog_changes (table_name, row_key, changed_at desc);
create index if not exists catalog_changes_by_idx on admin.catalog_changes (changed_by, changed_at desc);
revoke all on admin.catalog_changes from public, anon, authenticated;

create or replace function admin.log_catalog_change() returns trigger
language plpgsql security definer set search_path = public, admin as $$
declare
  who uuid := auth.uid();
  old_j jsonb := case when tg_op in ('UPDATE', 'DELETE') then to_jsonb(old) end;
  new_j jsonb := case when tg_op in ('INSERT', 'UPDATE') then to_jsonb(new) end;
  r jsonb := coalesce(new_j, old_j);
  diff jsonb;
begin
  if who is null then return null; end if;
  if tg_op = 'UPDATE' then
    select coalesce(jsonb_object_agg(n.key, n.value), '{}'::jsonb) into diff
    from jsonb_each(new_j) n
    where n.value is distinct from old_j -> n.key;
    if diff = '{}'::jsonb then return null; end if;   -- nothing actually changed
  else
    diff := new_j;
  end if;
  insert into admin.catalog_changes (changed_by, table_name, op, row_key, old_row, changes)
  values (who, tg_table_name, tg_op,
          coalesce(r ->> 'id', (r ->> 'series_id') || '/' || coalesce(r ->> 'normalized', '')),
          old_j, diff);
  return null;
end;
$$;
revoke all on function admin.log_catalog_change() from public, anon, authenticated;

do $$
declare t text;
begin
  foreach t in array array['series', 'series_titles', 'volumes', 'chapters'] loop
    execute format('drop trigger if exists log_catalog_change on public.%I', t);
    execute format(
      'create trigger log_catalog_change after insert or update or delete on public.%I
         for each row execute function admin.log_catalog_change()', t);
  end loop;
end $$;

-- Who changed the catalog lately, newest first (Table Editor, schema "admin").
create or replace view admin.recent_catalog_changes as
select c.changed_at, u.email, c.table_name, c.op, c.row_key, c.changes, c.old_row
from admin.catalog_changes c
left join auth.users u on u.id = c.changed_by
order by c.changed_at desc;
revoke all on admin.recent_catalog_changes from public, anon, authenticated;
