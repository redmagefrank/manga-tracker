-- Catalog totals for the app's page of that name (admins): how many series, books and saved
-- covers the catalogue holds right now, and how much is missing or needs fixing. Counts only;
-- changes no data. Safe to run more than once.

create or replace function public.catalog_totals() returns jsonb
language plpgsql stable security definer set search_path = public as $$
begin
  if not public.is_admin() then
    raise exception 'Only an admin can see the catalog totals' using errcode = 'insufficient_privilege';
  end if;
  return (
    with book as (
      select series_id, isbn is not null as has_isbn,
             (cover_copy is not null or cover_path is not null) as has_cover
      from volumes
    ),
    books as (
      select count(*) as total,
             count(*) filter (where has_cover) as with_cover,
             count(*) filter (where not has_isbn) as no_isbn,
             count(*) filter (where not has_cover and has_isbn) as no_cover_with_isbn
      from book
    ),
    per_series as (
      select series_id, bool_or(has_cover) as has_cover from book group by series_id
    ),
    -- The app shows a series' own picture or, failing that, one of its books' covers.
    listed as (
      select count(*) as total,
             count(*) filter (where p.series_id is null) as no_books,
             count(*) filter (where s.cover_url is null and not coalesce(p.has_cover, false)) as no_cover,
             count(*) filter (where cardinality(s.health_problems) > 0) as flagged
      from series s left join per_series p on p.series_id = s.id
    ),
    -- Why series are flagged, by the wording of _shared/health.ts. One series can have several.
    problems as (
      select count(distinct s.id) filter (where p like 'No English volumes%' or p like 'No book found%'
               or p like 'Missing %' or p like 'MangaUpdates lists%') as books_missing,
             count(distinct s.id) filter (where p like 'No cover%') as covers_missing,
             count(distinct s.id) filter (where p like 'Not known which volumes%') as contents_unknown,
             count(distinct s.id) filter (where p like 'ISBN from a different publisher%') as odd_isbn
      from series s cross join lateral unnest(s.health_problems) p
    ),
    -- Printed in English by MangaUpdates' list, and in the catalogue under none of its ids.
    to_add as (
      select count(*) as total
      from english_index e
      where e.print
        and not exists (select 1 from series s where s.id = e.series_id)
        and not exists (select 1 from series s where s.mangaupdates_id = e.mu_id)
        and not exists (select 1 from series s where s.anilist_id = e.anilist_id)
    ),
    -- Pairs of series listing the same book (as possible_duplicates, without its limit).
    shared as (
      select count(*) as total from (
        select distinct a.series_id, b.series_id
        from volumes a join volumes b on b.isbn = a.isbn and a.series_id < b.series_id
      ) pairs
    )
    select jsonb_build_object(
      'counted_at', now(),
      'series', listed.total,
      'books', books.total,
      'books_with_cover', books.with_cover,
      'series_to_add', to_add.total,
      'books_no_isbn', books.no_isbn,
      'books_no_cover', books.total - books.with_cover,
      'books_no_cover_with_isbn', books.no_cover_with_isbn,
      'series_no_books', listed.no_books,
      'series_no_cover', listed.no_cover,
      'series_flagged', listed.flagged,
      'flagged_books_missing', problems.books_missing,
      'flagged_covers_missing', problems.covers_missing,
      'flagged_contents_unknown', problems.contents_unknown,
      'flagged_odd_isbn', problems.odd_isbn,
      'possible_duplicates', shared.total
    )
    from listed, books, problems, to_add, shared
  );
end;
$$;
revoke all on function public.catalog_totals() from public, anon;
grant execute on function public.catalog_totals() to authenticated;
