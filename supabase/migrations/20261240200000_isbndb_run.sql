-- ISBNdb for every series the free sources left without ISBNs, in three steps, by the setting
-- admin.settings isbndb:
--   'test'   the first test's 125 series once more, by stricter rules. Nothing is saved.
--   'batch'  50 series, ISBNs saved. Then it waits, so the covers can be looked at.
--   'on'     all the others.
-- The setting is changed by hand; this leaves it at 'test'. Every ISBN goes in through isbndb_save,
-- so admin.isbndb_remove_all() can take them all out again. Safe to run more than once.
drop function if exists public.isbndb_test_next(integer);

-- What the first test found moves to `before`, to compare. `held`: books not saved, and why
-- ([{edition, number, isbn, why}]): the list to look at.
do $$ begin
  if not exists (select 1 from information_schema.columns where table_schema = 'public'
                 and table_name = 'isbndb_test' and column_name = 'stage') then
    alter table public.isbndb_test add column stage text not null default 'run' check (stage in ('test', 'tested', 'run')),
      add column held jsonb not null default '[]', add column before jsonb;
    alter table public.isbndb_test drop constraint isbndb_test_kind_check;
    alter table public.isbndb_test add constraint isbndb_test_kind_check check (kind in ('empty', 'known', 'partial'));
    update public.isbndb_test set stage = 'test', before = isbndb_test.found, found = '[]', error = null;
  end if;
end $$;

-- As before, and saving in the 'batch' step too.
create or replace function public.isbndb_save(p_series_id uuid, p_number integer, p_edition text, p_isbn text)
returns boolean language plpgsql security definer set search_path = public, admin as $$
declare
  setting text;
  v public.volumes;
  had boolean;
begin
  -- Held until this is saved, so a removal waits for it, and then takes it out too.
  select value into setting from admin.settings where key = 'isbndb' for share;
  if setting is null or setting not in ('batch', 'on') then return false; end if;
  if not coalesce(public.isbn13_ok(p_isbn), false) or public.is_ebook_isbn(p_isbn) then return false; end if;
  if exists (select 1 from public.volumes where series_id = p_series_id and isbn = p_isbn) then return false; end if;
  select * into v from public.volumes
  where series_id = p_series_id and number = p_number and edition = p_edition for update;
  had := found;
  if had then
    if v.isbn is not null or v.source = 'manual' then return false; end if;
    update public.volumes set isbn = p_isbn where id = v.id;
  else
    insert into public.volumes (series_id, number, edition, isbn, source)
    values (p_series_id, p_number, p_edition, p_isbn, 'imported')
    on conflict (series_id, number, edition) do nothing
    returning * into v;
    if v.id is null then return false; end if;
  end if;
  insert into admin.isbndb_isbns (volume_id, series_id, isbn, created, cover_before, source_before)
  values (v.id, p_series_id, p_isbn, not had, case when had then v.cover_url end, case when had then v.source end)
  on conflict (volume_id, isbn) do nothing;
  return true;
end;
$$;

-- The next series to ask about, each once: with no ISBN at all, or with a released volume without
-- one. One that failed is tried again a day later.
create or replace function public.isbndb_run_next(p_limit integer) returns jsonb
language sql stable security definer set search_path = public, admin as $$
  with setting as (select (select value from admin.settings where key = 'isbndb') as step),
  counted as (
    select s.id, count(v.isbn) as isbns,
      count(*) filter (where v.isbn is null and v.edition = 'standard' and v.source is distinct from 'manual'
        and (v.release_date is null or v.release_date <= current_date)) as missing
    from public.series s left join public.volumes v on v.series_id = s.id
    where (select step from setting) in ('batch', 'on')
      and s.format is distinct from 'ISBN_LIST'
      and not exists (select 1 from public.isbndb_test t where t.series_id = s.id and t.stage = 'run'
                      and (t.error is null or t.checked_at > now() - interval '1 day'))
    group by s.id
  ),
  ranked as (
    select c.id, case when isbns = 0 then 'empty' else 'partial' end as kind, 'run' as stage,
      -- The batch is a mix of all kinds; after it, followed series and then empty ones go first.
      row_number() over (order by
        (select step from setting) = 'on' and exists (select 1 from public.user_series u where u.series_id = c.id) desc,
        (select step from setting) = 'on' and isbns = 0 desc, md5(c.id::text)) as place
    from counted c where isbns = 0 or missing > 0
    union all
    select t.series_id, t.kind, 'test', row_number() over (order by md5(t.series_id::text))
    from public.isbndb_test t
    where (select step from setting) = 'test' and (t.stage = 'test'
      or (t.stage = 'tested' and t.error is not null and t.checked_at < now() - interval '1 hour'))
  ),
  picked as (
    select * from ranked where place <= case when (select step from setting) = 'batch'
      then least(p_limit, 50 - (select count(*) from public.isbndb_test where stage = 'run')) else p_limit end
  )
  select coalesce(jsonb_agg(jsonb_build_object(
    'id', s.id, 'kind', p.kind, 'stage', p.stage,
    'anilist_id', s.anilist_id, 'mu_id', coalesce(s.mangaupdates_id, e.mu_id),
    'titles', jsonb_build_array(s.title_english, s.title_display, s.title_romaji),
    'names', (select jsonb_agg(t.title) from public.series_titles t where t.series_id = s.id),
    'volumes', (select jsonb_agg(jsonb_build_object('number', v.number, 'edition', v.edition, 'isbn', v.isbn,
      'release_date', v.release_date) order by v.number) from public.volumes v where v.series_id = s.id),
    'publishers', e.publishers, 'year', e.year) order by p.place), '[]')
  from picked p join public.series s on s.id = p.id
  left join lateral (
    select publishers, year, mu_id from public.english_index e
    where e.anilist_id = s.anilist_id or e.mu_id = s.mangaupdates_id or e.series_id = s.id
    order by e.print desc nulls last limit 1
  ) e on true
$$;
revoke all on function public.isbndb_run_next(integer) from public, anon, authenticated;
grant execute on function public.isbndb_run_next(integer) to service_role;
