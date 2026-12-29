-- Catalog totals (scripts/ci/rbac-check.sh): admins get the right counts, nobody else gets any.
-- Counted as the difference a few new rows make, then rolled back. Every check raises if it fails.
\set ON_ERROR_STOP on
reset role;
begin;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000000a', true);
create temp table before_totals on commit drop as select public.catalog_totals() as t;

insert into public.series (id, title_display, mangaupdates_id, cover_url, health_problems) values
  ('77777777-0000-0000-0000-000000000001', 'Totals One', 900001, 'https://example.test/s.jpg', '{}'),
  ('77777777-0000-0000-0000-000000000002', 'Totals Two', null, null,
    array['No book found for vol. 1', 'Missing omnibus books for omnibus 2', 'No cover found for vol. 2']),
  ('77777777-0000-0000-0000-000000000003', 'Totals Empty', null, null, '{}');
insert into public.volumes (series_id, number, isbn, cover_copy, cover_path) values
  ('77777777-0000-0000-0000-000000000001', 1, '9780000000011', 'v/a.jpg', null),
  ('77777777-0000-0000-0000-000000000001', 2, '9780000000028', null, 'p/b.jpg'),
  ('77777777-0000-0000-0000-000000000002', 1, null, null, null),
  -- The same book as the first series' volume 1, with no cover saved.
  ('77777777-0000-0000-0000-000000000002', 2, '9780000000011', null, null);
insert into public.english_index (mu_id, title, type, print, series_id) values
  (900001, 'Totals One', 'Manga', true, null),                                      -- here, by MangaUpdates id
  (900002, 'Totals Two', 'Manga', true, '77777777-0000-0000-0000-000000000002'),    -- here, by series
  (900003, 'Not Here Yet', 'Manga', true, null),
  (900004, 'Ebook Only', 'Manga', false, null),
  (900005, 'Not Checked', 'Manga', null, null);
insert into public.english_index (mu_id, title, type, print, held) values
  (900006, 'Held Back', 'Manga', true, 'adult on AniList');

set local role authenticated;
do $$
declare
  now_t jsonb := public.catalog_totals();
  want jsonb := '{"series": 3, "books": 4, "books_with_cover": 2, "series_to_add": 1, "books_no_isbn": 1,
    "books_no_cover": 2, "books_no_cover_with_isbn": 1, "series_no_books": 1, "series_no_cover": 2,
    "series_flagged": 1, "flagged_books_missing": 1, "flagged_covers_missing": 1,
    "flagged_contents_unknown": 0, "flagged_odd_isbn": 0, "possible_duplicates": 1}';
  k text;
  diff int;
begin
  for k in select jsonb_object_keys(want) loop
    reset role;
    select (now_t ->> k)::int - (t ->> k)::int into diff from before_totals;
    if diff is distinct from (want ->> k)::int then
      raise exception 'catalog total % rose by %, expected %', k, diff, want ->> k;
    end if;
  end loop;
end $$;

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-00000000000b', true);
do $$ begin
  perform public.catalog_totals();
  raise exception 'regular user can read the catalog totals';
exception when insufficient_privilege then null;
end $$;
rollback;
\echo Catalog totals checks passed
