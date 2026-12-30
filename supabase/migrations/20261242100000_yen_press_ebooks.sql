-- 1. Yen Press's ebooks have ISBNs like its paperbacks', and some got in as the volume's. Its own
-- pages tell them apart: the job reads them (yen-press.ts) and every ebook found goes in
-- ebook_isbns, which keeps it off any book from then on. Books saved under one already keep it
-- until each is dealt with. 2. ISBNdb counts every ISBN of a bulk request against its daily limit,
-- so the details of books that lack nothing wait until the search for missing ISBNs is done.
-- No book is changed. Safe to run more than once.
create table if not exists public.yen_titles (
  isbn      text primary key check (isbn ~ '^97[89][0-9]{10}$'),
  path      text,
  kind      text check (kind in ('print', 'ebook')),
  listed_at timestamptz not null default now(),
  read_at   timestamptz
);
alter table public.yen_titles enable row level security;
revoke all on public.yen_titles from public, anon, authenticated;
grant select, insert, update on public.yen_titles to service_role;

-- The next pages to read: the catalogue's own books first, then the newest numbers.
create or replace function public.yen_titles_next(p_limit integer) returns table (isbn text, path text)
language sql stable security definer set search_path = public as $$
  select y.isbn, y.path from public.yen_titles y
  where y.read_at is null and y.path is not null
  order by exists (select 1 from public.volumes v where v.isbn = y.isbn) desc, y.isbn desc
  limit p_limit
$$;
revoke all on function public.yen_titles_next(integer) from public, anon, authenticated;
grant execute on function public.yen_titles_next(integer) to service_role;

-- What a page said, about its own ISBN and the other edition's. Returns how many are ebooks.
create or replace function public.yen_titles_note(p_isbn text, p_books jsonb) returns integer
language plpgsql security definer set search_path = public as $$
declare n integer;
begin
  update public.yen_titles set read_at = now() where isbn = p_isbn;
  insert into public.yen_titles (isbn, kind, read_at)
    select b ->> 'isbn', b ->> 'kind', now() from jsonb_array_elements(p_books) b
    on conflict (isbn) do update set kind = excluded.kind, read_at = excluded.read_at;
  insert into public.ebook_isbns (isbn)
    select b ->> 'isbn' from jsonb_array_elements(p_books) b where b ->> 'kind' = 'ebook'
    on conflict do nothing;
  get diagnostics n = row_count;
  return n;
end $$;
revoke all on function public.yen_titles_note(text, jsonb) from public, anon, authenticated;
grant execute on function public.yen_titles_note(text, jsonb) to service_role;

-- The next ISBNs to ask about (`sure`: another source has confirmed it), with what tells whether the book is the right one. Books without a cover
-- first, then without a date, then those of followed series. Each is asked once, once more when a
-- cover turns out to be missing, and after a week when the series' own details couldn't be read. While
-- series still wait for the search, only books without a cover or a date are asked about.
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
        and (v.release_date is null or public.volume_lacks_cover(v)
          or (select jsonb_array_length(public.isbndb_run_next(1)) = 0))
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
