-- When ISBNdb passes on a rights holder's request, one book's cover, date and description are taken
-- out and stay out: admin.isbndb_remove_book('9781234567890'). Safe to run more than once.
create table if not exists admin.isbndb_removed_books (
  isbn       text primary key check (isbn ~ '^97[89][0-9]{10}$'),
  removed_at timestamptz not null default now()
);
revoke all on admin.isbndb_removed_books from public, anon, authenticated, service_role;

-- Nothing about such a book is saved again, not even by a run already under way.
create or replace function public.isbndb_books_removed() returns trigger
language plpgsql security definer set search_path = public, admin as $$
begin
  if exists (select 1 from admin.isbndb_removed_books r where r.isbn = new.isbn) then return null; end if;
  return new;
end;
$$;
revoke all on function public.isbndb_books_removed() from public, anon, authenticated;
-- Named to fire after isbndb_books_allowed, which waits for a removal under way.
drop trigger if exists isbndb_books_removed on public.isbndb_books;
create trigger isbndb_books_removed before insert or update on public.isbndb_books
  for each row execute function public.isbndb_books_removed();

/* Removes ISBNdb's cover, date and description of one book, for good. The book stays in the
   catalogue with its ISBN and what other sources gave. The cover's file is deleted by the covers job,
   within minutes. */
create or replace function admin.isbndb_remove_book(p_isbn text) returns jsonb
language plpgsql security definer set search_path = public, admin as $$
declare
  n text := regexp_replace(coalesce(p_isbn, ''), '[^0-9]', '', 'g');
  gone public.isbndb_books;
begin
  if n !~ '^97[89][0-9]{10}$' then raise exception 'Give the 13-digit ISBN, not "%"', p_isbn; end if;
  -- A save under way finishes first and is then deleted; a later one sees the note.
  perform 1 from admin.settings where key = 'isbndb' for update;
  insert into admin.isbndb_removed_books (isbn) values (n) on conflict (isbn) do nothing;
  delete from public.isbndb_books where isbn = n returning * into gone;
  return jsonb_build_object('isbn', n, 'cover_removed', gone.cover_path is not null,
    'date_removed', gone.release_date is not null, 'description_removed', gone.description is not null,
    'in_catalogue', exists (select 1 from public.volumes where isbn = n));
end;
$$;
revoke all on function admin.isbndb_remove_book(text) from public, anon, authenticated, service_role;

-- As in 20261242100000, but a removed book isn't asked about.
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
        and not exists (select 1 from admin.isbndb_removed_books r where r.isbn = v.isbn)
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
