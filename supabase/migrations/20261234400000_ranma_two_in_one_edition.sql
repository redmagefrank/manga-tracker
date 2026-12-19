-- Ranma 1/2 (2-in-1 Edition): VIZ's 19 omnibus books (2014-2017) were never in the app; the
-- "deluxe" rows removed on Dec 18 were first printings of the singles, not these. Books, dates and
-- contents are from Wikipedia's volume list (each cited to viz.com) and match the Simon & Schuster
-- and Barnes & Noble listings ("Includes Volumes 21 & 22", "Includes Volumes 37 & 38").
-- The contents follow the Japanese 38-volume numbering that VIZ prints on each book; VIZ's
-- older singles were a 36-volume set, so omnibus numbers past vol. 21 don't line up one-to-one
-- with them.
insert into public.volumes as v (series_id, edition, number, isbn, covers_from, covers_to, release_date, source)
select s.id, 'omnibus', b.number, b.isbn, b.covers_from, b.covers_to, b.release_date, 'manual'
from (values
    (1, '9781421565941', 1, 2, date '2014-03-11'),
    (2, '9781421565958', 3, 4, date '2014-05-13'),
    (3, '9781421566160', 5, 6, date '2014-07-08'),
    (4, '9781421566177', 7, 8, date '2014-09-09'),
    (5, '9781421566184', 9, 10, date '2014-11-11'),
    (6, '9781421566191', 11, 12, date '2015-01-13'),
    (7, '9781421566207', 13, 14, date '2015-03-10'),
    (8, '9781421566214', 15, 16, date '2015-05-12'),
    (9, '9781421566221', 17, 18, date '2015-07-14'),
    (10, '9781421566238', 19, 20, date '2015-09-08'),
    (11, '9781421566320', 21, 22, date '2015-11-10'),
    (12, '9781421566337', 23, 24, date '2016-01-12'),
    (13, '9781421566344', 25, 26, date '2016-03-08'),
    (14, '9781421566351', 27, 28, date '2016-05-10'),
    (15, '9781421566368', 29, 30, date '2016-07-12'),
    (16, '9781421566375', 31, 32, date '2016-09-13'),
    (17, '9781421566382', 33, 34, date '2016-11-08'),
    (18, '9781421566399', 35, 36, date '2017-01-10'),
    (19, '9781421585802', 37, 38, date '2017-03-14')
) as b(number, isbn, covers_from, covers_to, release_date)
join public.series s on s.id = 'bce0865e-98f1-4e8b-81d1-afcd3c826bda'
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn, covers_from = excluded.covers_from, covers_to = excluded.covers_to,
    release_date = excluded.release_date, source = 'manual';
