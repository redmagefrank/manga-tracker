-- Fixes from the 26 Dec 2026 security recheck, run by scripts/ci/rbac-check.sh.
\set ON_ERROR_STOP on
\set QUIET on
\o /dev/null
-- functions.sql runs the older function definitions again, so put the current ones back.
\i supabase/migrations/20261239100000_security_recheck.sql
insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-0000000000e1', 'boss@example.test'),
  ('00000000-0000-0000-0000-0000000000e2', 'reader2@example.test');
insert into public.user_roles (user_id, role) values ('00000000-0000-0000-0000-0000000000e1', 'admin');
insert into public.series (id, title_display, anilist_id, health_problems) values
  ('33333333-3333-3333-3333-333333333331', 'Main series', 990001, array['Missing 3']),
  ('33333333-3333-3333-3333-333333333332', 'Only a name', null, '{}');
insert into public.series_titles (series_id, title, normalized, lang) values
  ('33333333-3333-3333-3333-333333333332', 'Only a name', 'onlyaname', 'en');
insert into public.volumes (series_id, number, edition, isbn, source)
values ('33333333-3333-3333-3333-333333333331', 1, 'standard', '9781421585642', 'manual');
update admin.settings set value = '1' where key = 'new_series_per_day';
grant usage on schema storage to authenticated;  -- as Supabase does
grant insert, select on storage.objects to authenticated;
grant select, insert on public.bug_reports, public.usage_events to authenticated;
\o

-- ---- Signed out: no rights on any table ----
do $$
declare t text;
begin
  select string_agg(relname, ', ') into t from pg_class
  where relnamespace = 'public'::regnamespace and relkind in ('r', 'v', 'p')
    and has_table_privilege('anon', oid, 'select, insert, update, delete, truncate');
  if t is not null then raise exception 'signed-out callers have rights on: %', t; end if;
end $$;

-- ---- Regular user ----
set role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-0000000000e2', false) \gset
do $$
declare r jsonb;
begin
  -- A shared cover: ignored.
  perform public.save_found_cover(990002, '9781974700523');
  if exists (select 1 from public.found_covers where anilist_id = 990002) then raise exception 'reader shared a cover'; end if;

  -- Adding a series that's there: works, but adds no names to it.
  r := public.add_series_from_anilist(990001, 'x', null, null, null, null, null, null, null, null, null,
         '[{"title":"Wrong","normalized":"wrong","lang":"en"}]');
  if r ->> 'matchedExisting' <> 'anilist' then raise exception 'series not reused: %', r; end if;
  if exists (select 1 from public.series_titles where normalized = 'wrong') then raise exception 'reader named a series'; end if;

  -- Tying a named series to AniList works, and counts towards the daily limit (1 here).
  r := public.add_series_from_anilist(990003, 'Only a name', null, null, null, null, null, null, null, null, null,
         '[{"title":"Only a name","normalized":"onlyaname","lang":"en"},{"title":"Other","normalized":"other name","lang":"en"}]');
  if r ->> 'matchedExisting' <> 'title' then raise exception 'named series not tied: %', r; end if;
  if not exists (select 1 from public.series_titles where normalized = 'other name') then raise exception 'names not added on tying'; end if;
  begin
    perform public.add_series_by_name('One more', null, '[{"title":"One more","normalized":"onemore","lang":"en"}]');
    raise exception 'tying a series did not count towards the limit';
  exception when program_limit_exceeded then null;
  end;

  -- Warnings: only on a series they follow.
  perform public.set_health_problems('33333333-3333-3333-3333-333333333331', '{}');
  if (select cardinality(health_problems) from public.series where id = '33333333-3333-3333-3333-333333333331') <> 1 then
    raise exception 'reader cleared the warnings of a series they do not follow';
  end if;
  insert into public.user_series (user_id, series_id) values (auth.uid(), '33333333-3333-3333-3333-333333333331');
  perform public.set_health_problems('33333333-3333-3333-3333-333333333331', '{}');
  if (select cardinality(health_problems) from public.series where id = '33333333-3333-3333-3333-333333333331') <> 0 then
    raise exception 'reader could not clear the warnings of a series they follow';
  end if;
end $$;

-- ---- Bug reports, screenshots and usage notes ----
do $$
begin
  begin
    insert into public.bug_reports (message, screenshot_path) values ('x', '00000000-0000-0000-0000-0000000000e1/1.jpg');
    raise exception 'report with another person''s screenshot accepted';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.bug_reports (message, emailed_at) values ('x', now());
    raise exception 'report marked as emailed accepted';
  exception when insufficient_privilege then null;
  end;
  insert into public.bug_reports (message, screenshot_path) values ('x', auth.uid() || '/1.jpg');
  -- A date in the past doesn't get around the limit.
  for i in 2..20 loop insert into public.bug_reports (message, created_at) values ('x', '2020-01-01'); end loop;
  begin
    insert into public.bug_reports (message) values ('x');
    raise exception '21st report accepted';
  exception when program_limit_exceeded then null;
  end;

  for i in 1..20 loop insert into storage.objects (bucket_id, name) values ('bug-screenshots', auth.uid() || '/' || i || '.jpg'); end loop;
  begin
    insert into storage.objects (bucket_id, name) values ('bug-screenshots', auth.uid() || '/21.jpg');
    raise exception '21st screenshot accepted';
  exception when insufficient_privilege then null;
  end;

  for i in 1..505 loop insert into public.usage_events (kind) values ('open'); end loop;
end $$;
reset role;
do $$
begin
  if (select count(*) from public.usage_events where user_id = '00000000-0000-0000-0000-0000000000e2') <> 500 then
    raise exception 'usage notes not capped at 500';
  end if;
end $$;

-- ---- Admin: may share a cover, but not another series' book ----
set role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-0000000000e1', false) \gset
do $$
begin
  perform public.save_found_cover(990002, '9781974700523');
  perform public.save_found_cover(990004, '9781421585642');
  if (select count(*) from public.found_covers where anilist_id in (990002, 990004)) <> 1 then
    raise exception 'admin cover sharing is wrong';
  end if;
end $$;
reset role;
\echo Security recheck passed
