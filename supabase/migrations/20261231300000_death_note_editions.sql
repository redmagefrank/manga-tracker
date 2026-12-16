-- Death Note: VIZ's Black Edition (six 2-in-1 paperbacks, 2010-2011), the All-in-One Edition
-- (the whole series in one book, 2017) and the 20th Anniversary Edition of vol. 1 (2023).
-- The lookup didn't recognise those edition names, so they were dropped; it does now. These
-- are entered by hand (dates from Anime News Network). Safe to run again.
with dn as (
  select id from public.series where lower(coalesce(title_english, title_display)) = 'death note'
),
books(edition, number, isbn, released, approx, first_vol, last_vol) as (
  values
    ('black', 1, '9781421539645', date '2010-12-28', false, 1, 2),
    ('black', 2, '9781421539652', date '2011-03-01', false, 3, 4),
    ('black', 3, '9781421539669', date '2011-05-03', false, 5, 6),
    ('black', 4, '9781421539676', date '2011-07-05', false, 7, 8),
    ('black', 5, '9781421539683', date '2011-09-06', false, 9, 10),
    ('black', 6, '9781421539690', date '2011-11-01', false, 11, 12),
    ('allinone', 1, '9781421597713', date '2017-10-01', true, 1, 12),
    ('special', 1, '9781974742790', date '2023-07-01', true, 1, 1)
)
insert into public.volumes (series_id, number, edition, isbn, source, release_date, date_approximate, covers_from, covers_to)
select d.id, b.number, b.edition, b.isbn, 'manual', b.released, b.approx, b.first_vol, b.last_vol
from dn d cross join books b
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn, source = 'manual', release_date = excluded.release_date,
    date_approximate = excluded.date_approximate, covers_from = excluded.covers_from,
    covers_to = excluded.covers_to, cover_url = null, cover_path = null, cover_checked_at = null
where public.volumes.isbn is distinct from excluded.isbn
   or public.volumes.covers_to is distinct from excluded.covers_to;

-- Every series is read again with the new edition names (LIST_RULES_UPDATED_AT), so other
-- series' named editions are picked up too.
