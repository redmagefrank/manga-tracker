-- Checked catalog functions (stage 3), run by scripts/ci/rbac-check.sh after checks.sql, with
-- and without the stage 4 draft: they must work the same once direct writes are locked.
\set ON_ERROR_STOP on
\set QUIET on
\o /dev/null
insert into auth.users (id, email) values ('00000000-0000-0000-0000-00000000000c', 'friend@example.test');
update admin.settings set value = '3' where key = 'new_series_per_day';
grant usage on schema auth to authenticated;  -- as Supabase does
grant execute on all functions in schema public to authenticated;  -- as Supabase does, before the revokes
\i supabase/migrations/20261231700000_checked_catalog_writes.sql
\o
set role authenticated;

-- ---- Reader adds series ----
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000000b', false) \gset
do $$
declare r jsonb; sid uuid;
begin
  r := public.add_series_from_anilist(30013, 'One Piece', 'ONE PIECE', 'One Piece', null,
         'https://s4.anilist.co/file/anilistcdn/media/manga/cover/large/bx30013.jpg', '#e4a15d', 'RELEASING', 'MANGA', 'JP',
         array['Action'], '[{"title":"One Piece","normalized":"onepiece","lang":"en"}]');
  if r ->> 'matchedExisting' is not null then raise exception 'new AniList series reported as existing: %', r; end if;
  sid := (r ->> 'seriesId')::uuid;
  if (select created_by from public.series where id = sid) <> auth.uid() then raise exception 'created_by not set'; end if;
  if not exists (select 1 from public.series_titles where series_id = sid and normalized = 'onepiece') then
    raise exception 'names not saved';
  end if;
  -- Same AniList id again: reused, details untouched.
  r := public.add_series_from_anilist(30013, 'Hacked title', null, null, null, null, null, null, null, null, null, '[]');
  if r ->> 'matchedExisting' <> 'anilist' or (r ->> 'seriesId')::uuid <> sid then raise exception 'AniList id not reused'; end if;
  if (select title_display from public.series where id = sid) <> 'One Piece' then raise exception 'existing series changed'; end if;
  -- A cover from anywhere else is refused.
  begin
    perform public.add_series_from_anilist(1, 'Bad', null, null, null, 'https://evil.example/x.jpg', null, null, null, null, null, '[]');
    raise exception 'foreign cover accepted';
  exception when invalid_parameter_value then null;
  end;
end $$;

do $$
declare r jsonb;
begin
  r := public.add_series_by_name('devil''s candy', null, '[{"title":"devil''s candy","normalized":"devilscandy","lang":"en"}]');
  if r ->> 'matchedExisting' is not null then raise exception 'name series reported as existing'; end if;
  -- Daily limit (3 here): One Piece, Devil's Candy, then one more, then refused.
  perform public.add_series_by_name('Third', null, '[{"title":"Third","normalized":"third","lang":"en"}]');
  begin
    perform public.add_series_by_name('Fourth', null, '[{"title":"Fourth","normalized":"fourth","lang":"en"}]');
    raise exception 'daily limit not applied';
  exception when program_limit_exceeded then null;
  end;
end $$;

-- ---- Friend adds the same name: reused and tidied; can't change the reader's settings ----
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000000c', false) \gset
do $$
declare r jsonb; sid uuid;
begin
  r := public.add_series_by_name('Devil''s Candy', 'https://covers.openlibrary.org/b/id/1-L.jpg',
         '[{"title":"Devil''s Candy","normalized":"devilscandy","lang":"en"}]');
  if r ->> 'matchedExisting' <> 'title' then raise exception 'name series not reused: %', r; end if;
  sid := (r ->> 'seriesId')::uuid;
  if (select title_display || '|' || cover_url from public.series where id = sid)
     <> 'Devil''s Candy|https://covers.openlibrary.org/b/id/1-L.jpg' then
    raise exception 'reused series not tidied';
  end if;
  if public.can_edit_series_setup(sid) then raise exception 'friend may edit the reader''s series'; end if;
  perform public.set_known_edition(sid, 'Hacked', 'FINISHED', array['9781421500003']);  -- not theirs: no change, no error
  if (select coalesce(publisher_en, '') from public.series where id = sid) = 'Hacked' then
    raise exception 'friend changed the reader''s series as a known edition';
  end if;
  begin
    perform public.set_volume_isbns(sid, array['9781421500003']);
    raise exception 'friend changed the reader''s ISBN list';
  exception when insufficient_privilege then null;
  end;
end $$;

-- ---- Reader: own series, nobody else follows it yet ----
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000000b', false) \gset
do $$
declare sid uuid := (select id from public.series where title_display = 'Third');
begin
  if not public.can_edit_series_setup(sid) then raise exception 'reader may not edit own series'; end if;
  begin
    perform public.set_volume_isbns(sid, array['9781421500004']);
    raise exception 'bad check digit accepted';
  exception when invalid_parameter_value then null;
  end;
  perform public.set_volume_isbns(sid, array['9781421500003', '9781421500010']);
  if (select count(*) from public.volumes where series_id = sid and source = 'manual') <> 2 then
    raise exception 'ISBN list not saved';
  end if;
  perform public.set_lookup_settings(sid, ' VIZ Media ', '[{"title":"Third Books","normalized":"thirdbooks","lang":"en"}]');
  if (select publisher_en from public.series where id = sid) <> 'VIZ Media' then raise exception 'publisher not saved'; end if;
end $$;
reset role;
insert into public.user_series (user_id, series_id)
select '00000000-0000-0000-0000-00000000000c', id from public.series where title_display = 'Third';
set role authenticated;
do $$
declare sid uuid := (select id from public.series where title_display = 'Third');
begin
  begin
    perform public.set_lookup_settings(sid, 'Someone Else', '[]');
    raise exception 'reader changed a series someone else follows';
  exception when insufficient_privilege then null;
  end;
end $$;

-- ---- Small fill-ins ----
reset role;
update public.series set tags = null, health_problems = array['MangaUpdates lists 3 volumes for this series', 'No cover for vol. 2']
where title_display = 'One Piece';
set role authenticated;
do $$
declare sid uuid := (select id from public.series where title_display = 'One Piece');
begin
  perform public.fill_series_genres(sid, array['Action', 'Adventure'], array['Pirates']);
  perform public.fill_series_genres(sid, array['Spam'], array['Spam']);   -- already filled: ignored
  if (select tags from public.series where id = sid) <> array['Pirates'] then raise exception 'genres not filled once'; end if;
  perform public.set_health_problems(sid, array['No cover for vol. 2, 5']);  -- reworded, other dropped
  begin
    perform public.set_health_problems(sid, array['Visit evil.example for free manga']);
    raise exception 'made-up problem accepted';
  exception when invalid_parameter_value then null;
  end;
  perform public.request_series_check(sid);
  if (select health_requested_at from public.series where id = sid) is null then raise exception 'check not requested'; end if;
end $$;

-- ---- Nobody can call the helpers or bypass the limit ----
do $$ begin
  perform public.check_new_series_allowed();
  raise exception 'helper callable';
exception when insufficient_privilege then null;
end $$;
reset role;
\echo Checked function tests passed
