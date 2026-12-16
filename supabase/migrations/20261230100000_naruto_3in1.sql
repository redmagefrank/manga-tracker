-- Naruto (VIZ): like Bleach, Wikipedia lists the 72 singles but not VIZ's 3-in-1 Edition, so
-- those came from scattered store listings with gaps. All 24 are set by hand from the
-- publisher's list, each with the three volumes it holds (24 is vols. 70-72). Safe to run again.
with books(number, isbn, first, last) as (
  values
    (1, '9781421539898', 1, 3),
    (2, '9781421539904', 4, 6),
    (3, '9781421539911', 7, 9),
    (4, '9781421554884', 10, 12),
    (5, '9781421554891', 13, 15),
    (6, '9781421554907', 16, 18),
    (7, '9781421554952', 19, 21),
    (8, '9781421564517', 22, 24),
    (9, '9781421564753', 25, 27),
    (10, '9781421564746', 28, 30),
    (11, '9781421573816', 31, 33),
    (12, '9781421573823', 34, 36),
    (13, '9781421582535', 37, 39),
    (14, '9781421582542', 40, 42),
    (15, '9781421583419', 43, 45),
    (16, '9781421583426', 46, 48),
    (17, '9781421583433', 49, 51),
    (18, '9781421583440', 52, 54),
    (19, '9781421591148', 55, 57),
    (20, '9781421591155', 58, 60),
    (21, '9781421591162', 61, 63),
    (22, '9781421597058', 64, 66),
    (23, '9781421597065', 67, 69),
    (24, '9781421597072', 70, 72)
),
naruto as (
  select id from public.series where lower(coalesce(title_english, title_display)) = 'naruto'
)
insert into public.volumes (series_id, number, edition, isbn, source, covers_from, covers_to)
select s.id, b.number, 'omnibus', b.isbn, 'manual', b.first, b.last
from naruto s cross join books b
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn,
    source = 'manual',
    covers_from = excluded.covers_from,
    covers_to = excluded.covers_to,
    cover_url = null,
    cover_path = null,
    cover_checked_at = null
where public.volumes.isbn is distinct from excluded.isbn
   or public.volumes.covers_from is distinct from excluded.covers_from
   or public.volumes.covers_to is distinct from excluded.covers_to;

-- Bleach 20th Anniversary Edition, Vol. 1 (VIZ, Aug 2, 2022): a one-off reprint of vol. 1, kept
-- as a special edition of that volume (owning it counts as owning vol. 1).
insert into public.volumes (series_id, number, edition, isbn, source, release_date, date_approximate, covers_from, covers_to)
select s.id, 1, 'special', '9781974735983', 'manual', date '2022-08-02', false, 1, 1
from public.series s
where lower(coalesce(s.title_english, s.title_display)) = 'bleach'
on conflict (series_id, number, edition) do nothing;
