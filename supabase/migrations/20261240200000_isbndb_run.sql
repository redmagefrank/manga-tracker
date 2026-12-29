-- ISBNdb for every series the free sources left without ISBNs. Its test (125 series, Dec 28) found
-- print ISBNs for 18 of 100 series that had none. Every ISBN goes in through isbndb_save, so
-- admin.isbndb_remove_all() can take them all out again. Safe to run more than once.
drop function if exists public.isbndb_test_next(integer);

-- The table now notes each series asked about. The test's rows go: those series are asked again.
do $$ begin
  if exists (select 1 from pg_constraint where conrelid = 'public.isbndb_test'::regclass
             and conname = 'isbndb_test_kind_check' and pg_get_constraintdef(oid) like '%known%') then
    delete from public.isbndb_test;
    alter table public.isbndb_test drop constraint isbndb_test_kind_check;
    alter table public.isbndb_test add constraint isbndb_test_kind_check check (kind in ('empty', 'partial'));
    -- Not if it was switched off, or everything was removed.
    update admin.settings set value = 'on' where key = 'isbndb' and value = 'test';
  end if;
end $$;

-- The next series to ask about, each once: with no ISBN at all, or with a released volume without
-- one. Followed ones first. One that failed is tried again a day later.
create or replace function public.isbndb_run_next(p_limit integer) returns jsonb
language sql stable security definer set search_path = public, admin as $$
  with counted as (
    select s.id, count(v.isbn) as isbns,
      count(*) filter (where v.isbn is null and v.edition = 'standard' and v.source is distinct from 'manual'
        and (v.release_date is null or v.release_date <= current_date)) as missing
    from public.series s left join public.volumes v on v.series_id = s.id
    where (select value from admin.settings where key = 'isbndb') = 'on'
      and s.format is distinct from 'ISBN_LIST'
      and not exists (select 1 from public.isbndb_test t where t.series_id = s.id
                      and (t.error is null or t.checked_at > now() - interval '1 day'))
    group by s.id
  ),
  picked as (
    select c.id, case when isbns = 0 then 'empty' else 'partial' end as kind,
      exists (select 1 from public.user_series u where u.series_id = c.id) as followed
    from counted c where isbns = 0 or missing > 0
    order by followed desc, isbns = 0 desc, md5(c.id::text)
    limit p_limit
  )
  select coalesce(jsonb_agg(jsonb_build_object(
    'id', s.id, 'kind', p.kind,
    'titles', jsonb_build_array(s.title_english, s.title_display, s.title_romaji),
    'names', (select jsonb_agg(t.title) from public.series_titles t where t.series_id = s.id),
    'volumes', (select jsonb_agg(jsonb_build_object('number', v.number, 'edition', v.edition, 'isbn', v.isbn,
      'release_date', v.release_date) order by v.number) from public.volumes v where v.series_id = s.id),
    'publishers', e.publishers, 'year', e.year) order by p.followed desc, p.kind), '[]')
  from picked p join public.series s on s.id = p.id
  left join lateral (
    select publishers, year from public.english_index e
    where e.anilist_id = s.anilist_id or e.mu_id = s.mangaupdates_id or e.series_id = s.id
    order by e.print desc nulls last limit 1
  ) e on true
$$;
revoke all on function public.isbndb_run_next(integer) from public, anon, authenticated;
grant execute on function public.isbndb_run_next(integer) to service_role;
