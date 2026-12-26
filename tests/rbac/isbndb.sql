-- The ISBNdb test picks series with and without ISBNs, skips ones done, stops when switched off,
-- and is out of reach for the app's users.
begin;
insert into public.series (id, title_display) values
  ('00000000-0000-0000-0000-0000000001a1', 'No Isbns'), ('00000000-0000-0000-0000-0000000001a2', 'Three Isbns');
insert into public.volumes (series_id, number, isbn) values
  ('00000000-0000-0000-0000-0000000001a1', 1, null),
  ('00000000-0000-0000-0000-0000000001a2', 1, '9781787740013'),
  ('00000000-0000-0000-0000-0000000001a2', 2, '9781787740020'),
  ('00000000-0000-0000-0000-0000000001a2', 3, '9781787740037');
do $$
declare kinds jsonb;
begin
  select jsonb_object_agg(x ->> 'id', x ->> 'kind') into kinds from jsonb_array_elements(public.isbndb_test_next(200)) x;
  if kinds ->> '00000000-0000-0000-0000-0000000001a1' is distinct from 'empty'
    or kinds ->> '00000000-0000-0000-0000-0000000001a2' is distinct from 'known' then
    raise exception 'ISBNdb test picked %', kinds;
  end if;
  insert into public.isbndb_test (series_id, kind) values ('00000000-0000-0000-0000-0000000001a1', 'empty');
  if public.isbndb_test_next(200)::text like '%0000000001a1%' then raise exception 'a tested series was picked again'; end if;
  update admin.settings set value = 'off' where key = 'isbndb';
  if public.isbndb_test_next(200) <> '[]' then raise exception 'the ISBNdb test ran while off'; end if;
end $$;
set local role authenticated;
do $$ begin
  perform public.isbndb_test_next(1);
  raise exception 'a user can run the ISBNdb test';
exception when insufficient_privilege then null; end $$;
do $$ begin
  perform 1 from public.isbndb_test;
  raise exception 'a user can read the ISBNdb test';
exception when insufficient_privilege then null; end $$;
rollback;
\echo ISBNdb test checks passed
