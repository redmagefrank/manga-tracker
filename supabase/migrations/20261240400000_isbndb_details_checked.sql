-- ISBNdb's covers and details are now used only when its book is the volume the ISBN is saved for.
-- Some saved ISBNs are wrong, and the first 300 lookups (Dec 29) brought in other books' covers:
-- those rows go, and are asked for again. Only ISBNdb's own store is touched. Safe to run more than once.
do $$ begin
  if not exists (select 1 from information_schema.columns where table_schema = 'public'
                 and table_name = 'isbndb_books' and column_name = 'doubt') then
    -- Why its book isn't that volume (see wrongBook): the row then holds nothing else.
    alter table public.isbndb_books add column doubt text;
    delete from public.isbndb_books;
    -- Paused for this fix.
    update admin.settings set value = 'test' where key = 'isbndb' and value = 'off';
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
