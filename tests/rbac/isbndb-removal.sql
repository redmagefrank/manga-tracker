-- Everything that came from ISBNdb can be taken out in one step, and nothing else goes with it.
begin;
insert into auth.users (id, email) values ('00000000-0000-0000-0000-0000000002b0', 'isbndb@example.test');
insert into public.series (id, title_display, health_checked_at) values
  ('00000000-0000-0000-0000-0000000002a1', 'From Isbndb', now()), ('00000000-0000-0000-0000-0000000002a2', 'Not From It', now());
insert into public.volumes (id, series_id, number, isbn, cover_url, source, release_date) values
  ('00000000-0000-0000-0000-000000000201', '00000000-0000-0000-0000-0000000002a1', 1, null, 'https://example.com/before.jpg', 'imported', '2020-01-01'),
  ('00000000-0000-0000-0000-000000000202', '00000000-0000-0000-0000-0000000002a1', 2, null, null, 'inferred', null),
  ('00000000-0000-0000-0000-000000000203', '00000000-0000-0000-0000-0000000002a1', 3, null, null, 'inferred', null),
  ('00000000-0000-0000-0000-000000000204', '00000000-0000-0000-0000-0000000002a1', 4, '9781787740044', 'https://example.com/4.jpg', 'imported', null),
  ('00000000-0000-0000-0000-000000000205', '00000000-0000-0000-0000-0000000002a1', 5, null, null, 'manual', null),
  ('00000000-0000-0000-0000-000000000211', '00000000-0000-0000-0000-0000000002a2', 1, '9781975346485', 'https://example.com/o.jpg', 'imported', '2021-01-01');
insert into public.isbndb_test (series_id, kind, found) values ('00000000-0000-0000-0000-0000000002a1', 'empty', '[{"isbn":"9781787740013"}]');
insert into public.isbndb_books (isbn, release_date, description, cover_path) values
  ('9781787740044', '2020-02-02', 'About it', 'x.jpg'), ('9781975346485', null, null, 'y.jpg');
create temp table untouched as select to_jsonb(v) j from public.volumes v
  where id in ('00000000-0000-0000-0000-000000000204', '00000000-0000-0000-0000-000000000205', '00000000-0000-0000-0000-000000000211');
create temp table isbns (n integer, isbn text);
insert into isbns select n, p || (10 - (select sum(substr(p, i, 1)::int * case when i % 2 = 0 then 3 else 1 end) from generate_series(1, 12) i) % 10) % 10
  from (select n, '97817877410' || n as p from generate_series(1, 9) n) x;

do $$
declare
  s uuid := '00000000-0000-0000-0000-0000000002a1';
  n text[] := (select array_agg(isbn order by isbns.n) from isbns);
  r jsonb;
begin
  update admin.settings set value = 'off' where key = 'isbndb';
  if public.isbndb_save(s, 1, 'standard', n[1]) then raise exception 'ISBNdb saved while off'; end if;
  update admin.settings set value = 'on' where key = 'isbndb';
  -- Saved by the server job, so the change log has it too.
  perform set_config('request.jwt.claims', '{"role":"service_role"}', true);
  if not (public.isbndb_save(s, 1, 'standard', n[1]) and public.isbndb_save(s, 2, 'standard', n[2])
      and public.isbndb_save(s, 3, 'standard', n[3])
      and public.isbndb_save(s, 8, 'standard', n[8])
      and public.isbndb_save(s, 6, 'standard', n[6]) and public.isbndb_save(s, 7, 'standard', n[7])) then
    raise exception 'an ISBN from ISBNdb was not saved';
  end if;
  if public.isbndb_save(s, 4, 'standard', n[4]) then raise exception 'ISBNdb replaced an ISBN'; end if;
  if public.isbndb_save(s, 5, 'standard', n[5]) then raise exception 'ISBNdb changed a hand-entered volume'; end if;
  if public.isbndb_save(s, 9, 'standard', n[1]) then raise exception 'one ISBN on two volumes'; end if;
  if public.isbndb_save(s, 9, 'standard', '9781787741011') or public.isbndb_save(s, 9, 'standard', '9781787741012') then raise exception 'a bad ISBN was saved'; end if;
  -- Later: a cover and a date found; 2 replaced by another source; 3 entered by a person; 7 marked;
  -- 8 found by its title elsewhere too. 1 found under another number isn't the same book.
  update public.volumes set cover_url = 'https://m.example.com/' || n[1] || '.jpg', cover_link = 'https://m.example.com/' || n[1],
    cover_path = 'a.jpg', cover_copy = 'copy-1', cover_copy_bytes = 9 where series_id = s and number = 1;
  update public.volumes set isbn = n[9], cover_url = 'https://example.com/9.jpg' where series_id = s and number = 2;
  perform set_config('request.jwt.claims', '', true);
  perform public.isbndb_confirm(s, jsonb_build_array(jsonb_build_object('number', 8, 'edition', 'standard', 'isbn', n[8]),
    jsonb_build_object('number', 9, 'edition', 'standard', 'isbn', n[1])));
  update public.volumes set source = 'manual' where series_id = s and number = 3;
  insert into public.user_volumes (user_id, volume_id, owned)
    select '00000000-0000-0000-0000-0000000002b0', id, true from public.volumes where series_id = s and number = 7;

  if (select array_agg(x order by x) from unnest(public.isbndb_only(s)) x) is distinct from array[n[1], n[6], n[7]] then
    raise exception 'only ISBNdb gave %', public.isbndb_only(s);
  end if;
  if public.isbndb_recheck_next() is distinct from s or public.isbndb_recheck_next() is not null then
    raise exception 'the series was not due once';
  end if;
  if not exists (select 1 from admin.catalog_changes where changes::text like '%' || n[1] || '%') then
    raise exception 'the change log had nothing to clean: this check proves nothing';
  end if;
  -- Its details: another source's cover makes theirs unneeded; the rest go with the removal.
  update public.volumes set cover_checked_at = now(), cover_path = 'own.jpg' where isbn = '9781975346485';
  delete from untouched where j ->> 'isbn' = '9781975346485';
  perform public.isbndb_details_tidy();
  if (select array_agg(path) from public.isbndb_cover_trash) is distinct from array['y.jpg'] then raise exception 'the wrong cover was dropped'; end if;
  update public.volumes set cover_checked_at = now(), cover_url = null where isbn = n[8];
  if not coalesce(public.isbndb_details_next(100) -> 0 @> jsonb_build_object('isbn', n[8], 'cover', true, 'number', 8, 'id', s), false)
    or public.isbndb_details_next(100)::text like '%9781975346485%' then
    raise exception 'asked about the wrong books: %', public.isbndb_details_next(100);
  end if;
  -- One book, at a rights holder's request: gone, and it doesn't come back.
  insert into public.isbndb_books (isbn, release_date, description, cover_path) values (n[8], '2020-03-03', 'Theirs', 'z.jpg');
  r := admin.isbndb_remove_book('978-' || substr(n[8], 4));
  if r <> jsonb_build_object('isbn', n[8], 'cover_removed', true, 'date_removed', true, 'description_removed', true, 'in_catalogue', true)
    or not exists (select 1 from public.isbndb_cover_trash where path = 'z.jpg') then
    raise exception 'removing one book did %', r;
  end if;
  insert into public.isbndb_books (isbn, description) values (n[8], 'Again') on conflict (isbn) do update set description = excluded.description;
  if exists (select 1 from public.isbndb_books where isbn = n[8]) or public.isbndb_details_next(100)::text like '%' || n[8] || '%' then
    raise exception 'a removed book came back';
  end if;
  if (select isbn from public.volumes where series_id = s and number = 8) is distinct from n[8]
    or not exists (select 1 from public.isbndb_books where isbn = '9781787740044') then
    raise exception 'removing one book touched something else';
  end if;
  begin
    perform admin.isbndb_remove_book('1787740');
    raise exception 'a bad ISBN was accepted';
  exception when raise_exception then
    if sqlerrm not like 'Give the 13-digit%' then raise; end if;
  end;
  r := admin.isbndb_remove_all();
  if r <> '{"isbns_from_isbndb":6,"cleared":2,"volumes_removed":1,"left_from_other_sources":3,"test_results_removed":1,"details_removed":2}'::jsonb || jsonb_build_object('log_entries_removed', r -> 'log_entries_removed') then
    raise exception 'the removal did %', r;
  end if;
  if not exists (select 1 from public.volumes where series_id = s and number = 1 and isbn is null and source = 'imported'
      and cover_url = 'https://example.com/before.jpg' and cover_link is null and cover_path is null and cover_copy is null
      and release_date = '2020-01-01') then
    raise exception 'volume 1 is not as it was: %', (select to_jsonb(v) from public.volumes v where series_id = s and number = 1);
  end if;
  if not exists (select 1 from public.cover_copy_trash where key = 'copy-1') then raise exception 'its saved cover was not binned'; end if;
  if (select isbn || cover_url from public.volumes where series_id = s and number = 2) <> n[9] || 'https://example.com/9.jpg' then
    raise exception 'another source''s ISBN went';
  end if;
  if (select isbn from public.volumes where series_id = s and number = 3) is distinct from n[3] then raise exception 'a hand-entered ISBN went'; end if;
  if (select isbn from public.volumes where series_id = s and number = 8) is distinct from n[8] then raise exception 'a confirmed ISBN went'; end if;
  if exists (select 1 from public.volumes where series_id = s and number = 6) then raise exception 'a volume only ISBNdb knew stayed'; end if;
  if not exists (select 1 from public.volumes v join public.user_volumes u on u.volume_id = v.id
      where v.series_id = s and v.number = 7 and v.isbn is null and u.owned) then
    raise exception 'a marked volume or its mark went, or kept the ISBN';
  end if;
  if exists (select 1 from untouched t where not exists (select 1 from public.volumes v where to_jsonb(v) = t.j)) then
    raise exception 'a volume ISBNdb had nothing to do with changed';
  end if;
  if exists (select 1 from public.isbndb_books) or not exists (select 1 from public.isbndb_cover_trash where path = 'x.jpg') then
    raise exception 'ISBNdb details stayed';
  end if;
  if exists (select 1 from admin.isbndb_isbns) or exists (select 1 from public.isbndb_test)
    or exists (select 1 from admin.catalog_changes c join isbns i on i.n in (1, 2, 6, 7) and to_jsonb(c)::text like '%' || i.isbn || '%') then
    raise exception 'something from ISBNdb is left';
  end if;
  if exists (select 1 from public.series where id = s and health_checked_at is not null)
    or not exists (select 1 from public.series where id = '00000000-0000-0000-0000-0000000002a2' and health_checked_at is not null) then
    raise exception 'the wrong series are due a new lookup';
  end if;
  -- Nothing comes back, from a run already under way or later.
  insert into public.isbndb_test (series_id, kind) values (s, 'empty');
  insert into public.isbndb_books (isbn) values (n[1]);
  if exists (select 1 from public.isbndb_books) or public.isbndb_details_next(9) <> '[]' then raise exception 'ISBNdb details came back'; end if;
  if public.isbndb_save(s, 1, 'standard', n[1]) or exists (select 1 from public.isbndb_test) or public.isbndb_run_next(200) <> '[]' then
    raise exception 'ISBNdb still works after the removal';
  end if;
  -- Running it again is harmless.
  if (admin.isbndb_remove_all() ->> 'cleared')::int <> 0 then raise exception 'a second removal cleared something'; end if;
end $$;

set local role authenticated;
select isbn, description from public.isbndb_books;
do $$ begin
  insert into public.isbndb_books (isbn) values ('9781787740013');
  raise exception 'a user can write ISBNdb details';
exception when insufficient_privilege then null; end $$;
do $$ begin
  perform public.isbndb_save('00000000-0000-0000-0000-0000000002a1', 1, 'standard', '9781787740013');
  raise exception 'a user can save as ISBNdb';
exception when insufficient_privilege then null; end $$;
do $$ begin
  perform admin.isbndb_remove_book('9781787740044');
  raise exception 'a user can remove a book';
exception when insufficient_privilege then null; end $$;
do $$ begin
  perform admin.isbndb_remove_all();
  raise exception 'a user can run the removal';
exception when insufficient_privilege then null; end $$;
rollback;
\echo ISBNdb removal checks passed
