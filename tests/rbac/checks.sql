-- Role-based access checks (scripts/ci/rbac-check.sh). Every check raises if it fails.
-- Two people: an admin and a regular user. With :stage4 = 'on', the stage 4 draft is in place.
\set ON_ERROR_STOP on
insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-00000000000a', 'admin@example.test'),
  ('00000000-0000-0000-0000-00000000000b', 'reader@example.test');
insert into public.user_roles (user_id, role) values ('00000000-0000-0000-0000-00000000000a', 'admin');
insert into public.series (id, title_display) values ('11111111-1111-1111-1111-111111111111', 'Test Series');
insert into public.volumes (id, series_id, number) values
  ('22222222-2222-2222-2222-222222222222', '11111111-1111-1111-1111-111111111111', 1);
grant usage on schema public to authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;  -- as Supabase does

-- Server and SQL-editor changes are not logged.
do $$ begin
  if exists (select 1 from admin.catalog_changes) then raise exception 'server changes were logged'; end if;
end $$;

-- ---- Regular user ----
set role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000000b', false);

do $$ begin
  if public.is_admin() then raise exception 'regular user counted as admin'; end if;
  begin
    insert into public.user_roles (user_id, role) values (auth.uid(), 'admin');
    raise exception 'regular user made themselves admin';
  exception when insufficient_privilege then null;
  end;
  if (select count(*) from public.user_roles) <> 0 then raise exception 'regular user sees other roles'; end if;
  begin
    perform 1 from admin.catalog_changes;
    raise exception 'regular user can read the history';
  exception when insufficient_privilege then null;
  end;
end $$;

-- Today's rules (stage 4 off): the edit goes through and is logged. Stage 4 on: refused.
do $$
declare n int; stage4 boolean := current_setting('rbac.stage4', true) = 'on';
begin
  update public.volumes set isbn = '9781421500001' where id = '22222222-2222-2222-2222-222222222222';
  get diagnostics n = row_count;
  if stage4 and n <> 0 then raise exception 'stage 4: regular user could edit a volume'; end if;
  if not stage4 and n <> 1 then raise exception 'regular user edit did not go through before stage 4'; end if;
  begin
    insert into public.series (title_display) values ('Spam series');
    if stage4 then raise exception 'stage 4: regular user could add a series'; end if;
  exception when insufficient_privilege then
    if not stage4 then raise exception 'regular user could not add a series before stage 4'; end if;
  end;
end $$;

-- ---- Admin ----
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000000a', false);
do $$
declare n int;
begin
  if not public.is_admin() then raise exception 'admin not counted as admin'; end if;
  update public.volumes set release_date = '2027-01-05' where id = '22222222-2222-2222-2222-222222222222';
  get diagnostics n = row_count;
  if n <> 1 then raise exception 'admin could not edit a volume'; end if;
  -- An update that changes nothing is not logged.
  update public.volumes set release_date = '2027-01-05' where id = '22222222-2222-2222-2222-222222222222';
end $$;
reset role;

-- ---- History ----
do $$
declare stage4 boolean := current_setting('rbac.stage4', true) = 'on'; expected int;
begin
  expected := case when stage4 then 1 else 3 end;   -- admin edit (+ reader edit and series before stage 4)
  if (select count(*) from admin.catalog_changes) <> expected then
    raise exception 'expected % logged changes, found %', expected, (select count(*) from admin.catalog_changes);
  end if;
  if not exists (select 1 from admin.catalog_changes
                 where changed_by = '00000000-0000-0000-0000-00000000000a'
                   and changes = '{"release_date": "2027-01-05"}' and old_row ->> 'release_date' is null) then
    raise exception 'admin change not logged with only the changed column';
  end if;
  if not stage4 and not exists (select 1 from admin.catalog_changes
                 where changed_by = '00000000-0000-0000-0000-00000000000b' and changes ->> 'isbn' = '9781421500001') then
    raise exception 'regular user change not logged';
  end if;
end $$;
\echo Role checks passed
