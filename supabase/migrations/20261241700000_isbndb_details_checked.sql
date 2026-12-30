-- ISBNdb's covers and details are now used only when its book is the volume the ISBN is saved for.
-- Some saved ISBNs are wrong, and the first 300 lookups (Dec 29) brought in other books' covers:
-- those rows go, and are asked for again. Only ISBNdb's own store is touched. Safe to run more than once.
do $$ begin
  if not exists (select 1 from information_schema.columns where table_schema = 'public'
                 and table_name = 'isbndb_books' and column_name = 'doubt') then
    -- Why its book isn't that volume (see wrongBook): the row then holds nothing else.
    alter table public.isbndb_books add column doubt text;
    delete from public.isbndb_books;
    -- Paused for this fix. The test's series are all asked about again, now that ISBNdb's books go
    -- through the same check as the other sources' (it saves nothing).
    update admin.settings set value = 'test' where key = 'isbndb' and value = 'off';
    update public.isbndb_test set stage = 'test' where stage = 'tested';
  end if;
end $$;

-- The next ISBNs to ask about, with what tells whether the book is the right one. Books without a cover
-- first, then without a date, then those of followed series. Each is asked once, once more when a
-- cover turns out to be missing, and after a week when the series' own details couldn't be read.
create or replace function public.isbndb_details_next(p_limit integer) returns jsonb
language sql stable security definer set search_path = public, admin as $$
  select coalesce(jsonb_agg(jsonb_build_object('isbn', x.isbn, 'cover', x.cover, 'number', x.number, 'edition', x.edition,
    'id', s.id, 'anilist_id', s.anilist_id, 'mu_id', coalesce(s.mangaupdates_id, e.mu_id), 'publishers', e.publishers,
    'names', to_jsonb(array[s.title_english, s.title_display, s.title_romaji]
      || array(select t.title from public.series_titles t where t.series_id = s.id))) order by x.place), '[]')
  from (
    select *, row_number() over (order by cover desc, undated desc, followed desc, series_id, isbn) as place from (
      select distinct on (v.isbn) v.isbn, v.number, v.edition, v.series_id,
        public.volume_lacks_cover(v) as cover, v.release_date is null as undated,
        exists (select 1 from public.user_series u where u.series_id = v.series_id) as followed
      from public.volumes v left join public.isbndb_books b on b.isbn = v.isbn
      where v.isbn is not null
        and (select value from admin.settings where key = 'isbndb') in ('test', 'batch', 'on')
        -- An ISBN that seems to be another book's shows that book's cover.
        and not exists (select 1 from public.isbn_checks c where c.series_id = v.series_id and c.isbn = v.isbn
          and (c.verdict = 'refused' or c.why in ('another title', 'another volume number')))
        and (b.isbn is null
          or (b.cover_tried_at is null and b.doubt is null and public.volume_lacks_cover(v))
          or (b.doubt = 'series details missing' and b.asked_at < now() - interval '7 days'))
      order by v.isbn, public.volume_lacks_cover(v) desc, v.id
    ) o order by place limit p_limit
  ) x join public.series s on s.id = x.series_id
  left join lateral (
    select publishers, mu_id from public.english_index e
    where e.anilist_id = s.anilist_id or e.mu_id = s.mangaupdates_id or e.series_id = s.id
    order by e.print desc nulls last limit 1
  ) e on true
$$;
revoke all on function public.isbndb_details_next(integer) from public, anon, authenticated;
grant execute on function public.isbndb_details_next(integer) to service_role;

-- As before, and never an ISBN found to be another book's.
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
  if exists (select 1 from public.isbn_checks where series_id = p_series_id and isbn = p_isbn and verdict = 'refused') then
    return false;
  end if;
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
-- one. One that failed is tried again a day later. Series waiting for a new lookup in the other sources
-- (their wrong ISBNs were removed on Dec 30) go last, so those get the first turn.
create or replace function public.isbndb_run_next(p_limit integer) returns jsonb
language sql stable security definer set search_path = public, admin as $$
  with setting as (select (select value from admin.settings where key = 'isbndb') as step),
  counted as (
    select s.id, coalesce(s.volumes_synced_at < '2001-01-01', false) as waiting, count(v.isbn) as isbns,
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
      row_number() over (order by waiting,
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
