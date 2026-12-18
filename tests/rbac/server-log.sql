-- The server job's catalog changes are logged and can be put back (scripts/ci/rbac-check.sh),
-- without ever touching anyone's library. Every check raises if it fails.
\set ON_ERROR_STOP on
reset role;
select set_config('request.jwt.claim.sub', '', false);

-- A series someone follows, with one owned volume, before the server job runs.
insert into public.series (id, title_display) values ('33333333-3333-3333-3333-333333333333', 'Followed Series');
insert into public.volumes (id, series_id, number, isbn) values
  ('44444444-4444-4444-4444-444444444441', '33333333-3333-3333-3333-333333333333', 1, '9781421500018');
insert into public.user_series (user_id, series_id) values
  ('00000000-0000-0000-0000-00000000000b', '33333333-3333-3333-3333-333333333333');
insert into public.user_volumes (user_id, volume_id, owned) values
  ('00000000-0000-0000-0000-00000000000b', '44444444-4444-4444-4444-444444444441', true);

-- ---- The server job (service role) ----
select set_config('request.jwt.claims', '{"role":"service_role"}', false);
select now() - interval '1 second' as run_start \gset
insert into public.series (id, title_display) values ('55555555-5555-5555-5555-555555555555', 'New Series');
insert into public.volumes (id, series_id, number) values
  ('66666666-6666-6666-6666-666666666661', '55555555-5555-5555-5555-555555555555', 1);
-- A volume added to the followed series, which someone then marks owned.
insert into public.volumes (id, series_id, number) values
  ('44444444-4444-4444-4444-444444444442', '33333333-3333-3333-3333-333333333333', 2);
update public.volumes set cover_link = 'https://example.test/1.jpg', cover_checked_at = now()
  where id = '44444444-4444-4444-4444-444444444441';
-- Bookkeeping alone isn't logged.
update public.volumes set cover_checked_at = now() where id = '66666666-6666-6666-6666-666666666661';
update public.series set health_checked_at = now(), completeness = 50 where id = '55555555-5555-5555-5555-555555555555';
-- A new ISBN moves the volume's cover copy to the trash.
update public.volumes set cover_copy = 'v/old.jpg', cover_copy_bytes = 1000 where id = '66666666-6666-6666-6666-666666666661';
update public.volumes set isbn = '9781421500025' where id = '66666666-6666-6666-6666-666666666661';
select set_config('request.jwt.claims', '', false);
insert into public.user_volumes (user_id, volume_id, owned) values
  ('00000000-0000-0000-0000-00000000000b', '44444444-4444-4444-4444-444444444442', true);

do $$
declare n int;
begin
  select count(*) into n from admin.catalog_changes where source = 'server';
  -- 3 inserts, the cover link, the cover copy, the ISBN change (with the copy cleared).
  if n <> 6 then raise exception 'expected 6 server changes, found %', n; end if;
  if exists (select 1 from admin.catalog_changes where source = 'server' and changed_by is not null) then
    raise exception 'server change has a person';
  end if;
  if not exists (select 1 from admin.catalog_changes where source = 'server' and op = 'UPDATE'
                 and changes = '{"cover_link": "https://example.test/1.jpg"}' and old_row = '{"cover_link": null}') then
    raise exception 'server update not logged with only the changed column';
  end if;
  if not exists (select 1 from public.cover_copy_trash where key = 'v/old.jpg' and bytes = 1000) then
    raise exception 'old cover copy not trashed when the ISBN changed';
  end if;
  if (public.cover_copy_state() ->> 'stored_bytes')::bigint <> 1000 then
    raise exception 'trashed copy not counted against the cap: %', public.cover_copy_state();
  end if;
  if public.cover_copy_state() ->> 'setting' <> 'off' then raise exception 'cover copies not off by default'; end if;
end $$;

-- ---- Undo: a preview changes nothing ----
select count(*) as previewed from admin.undo_server_changes(:'run_start', now() + interval '1 minute') \gset
do $$ begin
  if not exists (select 1 from public.series where id = '55555555-5555-5555-5555-555555555555') then
    raise exception 'preview removed a series';
  end if;
end $$;

-- ---- Undo, applied ----
select * from admin.undo_server_changes(:'run_start', now() + interval '1 minute', true);
do $$ begin
  if exists (select 1 from public.series where id = '55555555-5555-5555-5555-555555555555') then
    raise exception 'added series not removed';
  end if;
  if (select cover_link from public.volumes where id = '44444444-4444-4444-4444-444444444441') is not null then
    raise exception 'changed cover link not restored';
  end if;
  -- Owned and read marks are never touched: the owned volume the server added stays.
  if not exists (select 1 from public.volumes where id = '44444444-4444-4444-4444-444444444442') then
    raise exception 'undo removed a volume in someone''s library';
  end if;
  if (select count(*) from public.user_volumes where user_id = '00000000-0000-0000-0000-00000000000b') <> 2 then
    raise exception 'undo touched owned marks';
  end if;
end $$;
\echo Server log checks passed

-- The catalog-links run picks only volumes of series nobody follows.
reset role;
insert into public.series (id, title_display) values ('77777777-7777-7777-7777-777777777777', 'Unfollowed');
insert into public.volumes (id, series_id, number, isbn, source, cover_link, cover_checked_at) values
  ('88888888-8888-8888-8888-888888888881', '77777777-7777-7777-7777-777777777777', 1, '9781421500032', 'imported', null, null),
  ('88888888-8888-8888-8888-888888888882', '77777777-7777-7777-7777-777777777777', 2, '9781421500049', 'imported', 'https://example.test/2.jpg', now());
update public.volumes set cover_checked_at = null, source = 'imported' where id = '44444444-4444-4444-4444-444444444441';
do $$ begin
  if exists (select 1 from public.catalog_link_candidates(50, now() - interval '30 days', false) id
             where id = '44444444-4444-4444-4444-444444444441') then
    raise exception 'a followed series'' volume was picked';
  end if;
  if not exists (select 1 from public.catalog_link_candidates(50, now() - interval '30 days', false) id
                 where id = '88888888-8888-8888-8888-888888888881') then
    raise exception 'unchecked unfollowed volume not picked';
  end if;
  if exists (select 1 from public.catalog_link_candidates(50, now() - interval '30 days', false) id
             where id = '88888888-8888-8888-8888-888888888882') then
    raise exception 'recently checked volume picked without the copy backlog';
  end if;
  if not exists (select 1 from public.catalog_link_candidates(50, now() - interval '30 days', true) id
                 where id = '88888888-8888-8888-8888-888888888882') then
    raise exception 'copy backlog not picked up';
  end if;
end $$;
\echo Link candidate checks passed
