-- ISBNdb is asked about series with missing ISBNs only, each once, stops when switched off,
-- and is out of reach for the app's users.
begin;
insert into public.series (id, title_display) values
  ('00000000-0000-0000-0000-0000000001a1', 'No Isbns'), ('00000000-0000-0000-0000-0000000001a2', 'Three Isbns'),
  ('00000000-0000-0000-0000-0000000001a3', 'Complete');
insert into public.volumes (series_id, number, isbn, source) values
  ('00000000-0000-0000-0000-0000000001a1', 1, null, 'imported'),
  ('00000000-0000-0000-0000-0000000001a2', 1, '9781787740013', 'imported'),
  ('00000000-0000-0000-0000-0000000001a2', 2, '9781787740020', 'imported'),
  ('00000000-0000-0000-0000-0000000001a2', 3, null, 'imported'),
  ('00000000-0000-0000-0000-0000000001a3', 1, '9781787740037', 'imported');
insert into public.volumes (series_id, number, isbn, source, release_date) values
  ('00000000-0000-0000-0000-0000000001a3', 2, null, 'imported', current_date + 30); -- not out yet
do $$
declare kinds jsonb;
begin
  -- 'test' asks only about the first test's series; 'batch' stops after 50.
  update admin.settings set value = 'test' where key = 'isbndb';
  if public.isbndb_run_next(200) <> '[]' then raise exception 'ISBNdb asked about more than its test'; end if;
  insert into public.isbndb_test (series_id, kind, stage) values ('00000000-0000-0000-0000-0000000001a3', 'known', 'test');
  if public.isbndb_run_next(200) #>> '{0,stage}' is distinct from 'test' then raise exception 'the test was not run again'; end if;
  if public.isbndb_save('00000000-0000-0000-0000-0000000001a1', 1, 'standard', '9781787740044') then raise exception 'ISBNdb saved during the test'; end if;
  update public.isbndb_test set stage = 'tested';
  if public.isbndb_run_next(200) <> '[]' then raise exception 'the test never ends'; end if;
  update admin.settings set value = 'batch' where key = 'isbndb';
  insert into public.series (title_display) select 'Batch ' || n from generate_series(1, 60) n;
  if jsonb_array_length(public.isbndb_run_next(200)) <> 50 then raise exception 'the batch is not 50 series'; end if;
  insert into public.isbndb_test (series_id, kind) select id, 'empty' from public.series where title_display like 'Batch %' limit 50;
  if public.isbndb_run_next(200) <> '[]' then raise exception 'the batch did not wait'; end if;
  delete from public.isbndb_test;
  -- One found to be another book's is never saved again; and a series waiting for the other sources goes last.
  insert into public.isbn_checks (series_id, isbn, edition, number, verdict, checked_by, rules)
    values ('00000000-0000-0000-0000-0000000001a1', '9781787740044', 'standard', 1, 'refused', 'person', 2);
  if public.isbndb_save('00000000-0000-0000-0000-0000000001a1', 1, 'standard', '9781787740044') then raise exception 'a refused ISBN was saved'; end if;
  update public.series set volumes_synced_at = '2000-01-01' where id = '00000000-0000-0000-0000-0000000001a1';
  if public.isbndb_run_next(50)::text like '%0000000001a1%' then raise exception 'a waiting series was not left for last'; end if;
  update admin.settings set value = 'on' where key = 'isbndb';
  select jsonb_object_agg(x ->> 'id', x ->> 'kind') into kinds from jsonb_array_elements(public.isbndb_run_next(200)) x;
  if kinds ->> '00000000-0000-0000-0000-0000000001a1' is distinct from 'empty'
    or kinds ->> '00000000-0000-0000-0000-0000000001a2' is distinct from 'partial' or kinds ? '00000000-0000-0000-0000-0000000001a3' then
    raise exception 'ISBNdb picked %', kinds;
  end if;
  insert into public.isbndb_test (series_id, kind) values ('00000000-0000-0000-0000-0000000001a1', 'empty');
  if public.isbndb_run_next(200)::text like '%0000000001a1%' then raise exception 'a finished series was picked again'; end if;
  update public.isbndb_test set error = 'x', checked_at = now() - interval '2 days';
  if public.isbndb_run_next(200)::text not like '%0000000001a1%' then raise exception 'a failed series was not tried again'; end if;
  -- While series wait for the search, only a book without a cover or a date is asked about; then the rest.
  update public.volumes set release_date = '2020-01-01', cover_link = 'https://example.com/a'
    where isbn = '9781787740037';
  if public.isbndb_details_next(500)::text like '%9781787740037%' then raise exception 'details took the search''s requests'; end if;
  if public.isbndb_details_next(500)::text not like '%9781787740013%' then raise exception 'a book without a date was not asked about'; end if;
  insert into public.isbndb_test (series_id, kind) select id, 'empty' from public.series
    on conflict (series_id) do update set stage = 'run', error = null;
  if public.isbndb_details_next(500)::text not like '%9781787740037%' then raise exception 'details did not go on after the search'; end if;
  update admin.settings set value = 'off' where key = 'isbndb';
  if public.isbndb_run_next(200) <> '[]' then raise exception 'the ISBNdb run went on while off'; end if;
end $$;
do $$ begin
  -- What Yen Press's page says of both editions is kept, and the ebook's ISBN stays off books.
  insert into public.yen_titles (isbn, path) values ('9781975390013', '/titles/9781975390013-x'), ('9781975390020', '/titles/9781975390020-x');
  if public.yen_titles_note('9781975390013', '[{"isbn":"9781975390013","kind":"ebook"},{"isbn":"9781975390020","kind":"print"}]') <> 1 then
    raise exception 'the ebook was not counted';
  end if;
  if exists (select 1 from public.yen_titles_next(9)) or not public.is_ebook_isbn('9781975390013') or public.is_ebook_isbn('9781975390020') then
    raise exception 'Yen Press''s page was not noted';
  end if;
  -- A page that failed waits, and a novel it sells stays off books too.
  insert into public.yen_titles (isbn, path, failed_at) values ('9781975390037', '/titles/9781975390037-x', now());
  insert into public.yen_titles (isbn, path, kind, read_at) values ('9781975390044', '/titles/9781975390044-x-light-novel', 'novel', now());
  if exists (select 1 from public.yen_titles_next(9)) then raise exception 'a failed page was read again at once'; end if;
  if not public.is_ebook_isbn('9781975390044') then raise exception 'a novel can get on a book'; end if;
end $$;
set local role authenticated;
do $$ begin
  perform 1 from public.yen_titles;
  raise exception 'a user can read the Yen Press list';
exception when insufficient_privilege then null; end $$;
do $$ begin
  perform public.isbndb_run_next(1);
  raise exception 'a user can run ISBNdb';
exception when insufficient_privilege then null; end $$;
do $$ begin
  perform 1 from public.isbndb_test;
  raise exception 'a user can read what ISBNdb found';
exception when insufficient_privilege then null; end $$;
rollback;
\echo ISBNdb run checks passed
