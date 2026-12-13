-- The Legend of Zelda: Four Swords and Ocarina of Time each came out in English as two books
-- (VIZ numbers all its Zelda books in one run, so "Vol. 7" is Four Swords Part 2 and the
-- lookup can't place it). Part 2 is added where it's missing, saved as entered by hand.
-- Safe to run again.
with books(game, isbn, released, approximate) as (
  values
    ('%four swords%', '9781421523330', date '2009-10-06', false),
    ('%ocarina of time%', '9781421523286', date '2008-01-01', true)
)
insert into public.volumes (series_id, number, edition, isbn, source, release_date, date_approximate)
select s.id, 2, 'standard', b.isbn, 'manual', b.released, b.approximate
from public.series s
join books b on lower(coalesce(s.title_english, s.title_display)) like b.game
where lower(coalesce(s.title_english, s.title_display)) like '%zelda%'
  and lower(coalesce(s.title_english, s.title_display)) not like '%legendary%'
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn,
    source = 'manual',
    cover_url = null,
    cover_path = null,
    cover_checked_at = null
where public.volumes.isbn is distinct from excluded.isbn;
