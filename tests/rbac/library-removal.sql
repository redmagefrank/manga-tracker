-- Removing a series from the library clears that person's marks on it, and only theirs
-- (supabase/migrations/20261234800000_library_removal_clears_marks.sql).
\set ON_ERROR_STOP on
insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-0000000000c1', 'one@example.test'),
  ('00000000-0000-0000-0000-0000000000c2', 'two@example.test');
insert into public.series (id, title_display) values
  ('a1a1a1a1-0000-0000-0000-000000000001', 'Removed Series'),
  ('a1a1a1a1-0000-0000-0000-000000000002', 'Kept Series');
insert into public.volumes (id, series_id, number, edition) values
  ('b2b2b2b2-0000-0000-0000-000000000001', 'a1a1a1a1-0000-0000-0000-000000000001', 1, 'standard'),
  ('b2b2b2b2-0000-0000-0000-000000000002', 'a1a1a1a1-0000-0000-0000-000000000001', 1, 'deluxe'),
  ('b2b2b2b2-0000-0000-0000-000000000003', 'a1a1a1a1-0000-0000-0000-000000000002', 1, 'standard');
insert into public.chapters (id, series_id, number) values
  ('c3c3c3c3-0000-0000-0000-000000000001', 'a1a1a1a1-0000-0000-0000-000000000001', 1);
insert into public.user_series (user_id, series_id) values
  ('00000000-0000-0000-0000-0000000000c1', 'a1a1a1a1-0000-0000-0000-000000000001'),
  ('00000000-0000-0000-0000-0000000000c1', 'a1a1a1a1-0000-0000-0000-000000000002'),
  ('00000000-0000-0000-0000-0000000000c2', 'a1a1a1a1-0000-0000-0000-000000000001');
insert into public.user_volumes (user_id, volume_id, owned, read) values
  ('00000000-0000-0000-0000-0000000000c1', 'b2b2b2b2-0000-0000-0000-000000000001', true, true),
  ('00000000-0000-0000-0000-0000000000c1', 'b2b2b2b2-0000-0000-0000-000000000002', true, false),
  ('00000000-0000-0000-0000-0000000000c1', 'b2b2b2b2-0000-0000-0000-000000000003', true, true),
  ('00000000-0000-0000-0000-0000000000c2', 'b2b2b2b2-0000-0000-0000-000000000001', true, true);
insert into public.user_chapters (user_id, chapter_id) values
  ('00000000-0000-0000-0000-0000000000c1', 'c3c3c3c3-0000-0000-0000-000000000001');
insert into public.volume_alerts (user_id, volume_id, kind, sent_at) values
  ('00000000-0000-0000-0000-0000000000c1', 'b2b2b2b2-0000-0000-0000-000000000001', 'announced', null),
  ('00000000-0000-0000-0000-0000000000c1', 'b2b2b2b2-0000-0000-0000-000000000001', 'released', now());

-- Person one removes the series from their library, as the app does.
set role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-0000000000c1', false);
delete from public.user_series where series_id = 'a1a1a1a1-0000-0000-0000-000000000001';
reset role;

do $$ begin
  if exists (select 1 from public.user_volumes uv join public.volumes v on v.id = uv.volume_id
             where uv.user_id = '00000000-0000-0000-0000-0000000000c1'
               and v.series_id = 'a1a1a1a1-0000-0000-0000-000000000001') then
    raise exception 'marks on a removed series were kept';
  end if;
  if exists (select 1 from public.user_chapters where user_id = '00000000-0000-0000-0000-0000000000c1') then
    raise exception 'read chapters of a removed series were kept';
  end if;
  if (select count(*) from public.volume_alerts where user_id = '00000000-0000-0000-0000-0000000000c1') <> 1
     or exists (select 1 from public.volume_alerts where user_id = '00000000-0000-0000-0000-0000000000c1' and sent_at is null) then
    raise exception 'unsent alerts should go, sent ones stay';
  end if;
  if not exists (select 1 from public.user_volumes where user_id = '00000000-0000-0000-0000-0000000000c1'
                 and volume_id = 'b2b2b2b2-0000-0000-0000-000000000003' and owned) then
    raise exception 'marks on another series were cleared';
  end if;
  if not exists (select 1 from public.user_volumes where user_id = '00000000-0000-0000-0000-0000000000c2'
                 and volume_id = 'b2b2b2b2-0000-0000-0000-000000000001' and owned) then
    raise exception 'another person''s marks were cleared';
  end if;
end $$;

-- Adding it back starts clean.
insert into public.user_series (user_id, series_id)
  values ('00000000-0000-0000-0000-0000000000c1', 'a1a1a1a1-0000-0000-0000-000000000001');
do $$ begin
  if exists (select 1 from public.user_volumes uv join public.volumes v on v.id = uv.volume_id
             where uv.user_id = '00000000-0000-0000-0000-0000000000c1'
               and v.series_id = 'a1a1a1a1-0000-0000-0000-000000000001') then
    raise exception 're-added series came back with old marks';
  end if;
end $$;

-- Deleting the series itself (catalog clean-up) still works, through the cascade.
delete from public.series where id = 'a1a1a1a1-0000-0000-0000-000000000002';
do $$ begin
  if exists (select 1 from public.user_series where series_id = 'a1a1a1a1-0000-0000-0000-000000000002') then
    raise exception 'series delete left a follow';
  end if;
end $$;
