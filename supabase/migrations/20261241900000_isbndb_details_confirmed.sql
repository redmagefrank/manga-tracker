-- ISBNdb often leaves the volume number out of a title or spells an author its own way. That kept its
-- date, description and cover from about a third of the first 600 books, all but a few of them right.
-- For an ISBN another source has confirmed, those doubts no longer count. Books turned away for them
-- are asked about again. Only ISBNdb's own store is touched. Safe to run more than once.
delete from public.isbndb_books b where b.doubt in ('another title', 'another author', 'another publisher')
  and exists (select 1 from public.isbn_checks c where c.isbn = b.isbn and c.verdict = 'confirmed');

-- The next ISBNs to ask about (as before, plus whether another source has confirmed each: `sure`), with what tells whether the book is the right one. Books without a cover
-- first, then without a date, then those of followed series. Each is asked once, once more when a
-- cover turns out to be missing, and after a week when the series' own details couldn't be read.
create or replace function public.isbndb_details_next(p_limit integer) returns jsonb
language sql stable security definer set search_path = public, admin as $$
  select coalesce(jsonb_agg(jsonb_build_object('isbn', x.isbn, 'cover', x.cover, 'sure', exists (select 1 from public.isbn_checks c
      where c.series_id = x.series_id and c.isbn = x.isbn and c.verdict = 'confirmed'), 'number', x.number, 'edition', x.edition,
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
