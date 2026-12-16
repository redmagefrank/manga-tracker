-- Bleach (VIZ). Wikipedia lists the 74 single volumes but not VIZ's 3-in-1 Edition, so those
-- came from scattered store listings: three were missing (23-25) and three had no usable
-- ISBN (7, 9, 12). All 25 are set by hand from the publisher's list, with the volumes each
-- holds (25 is a 2-in-1 with vols. 73-74). Singles 48, 49 and 56 are set to their VIZ print
-- ISBNs, so their covers match the rest. Covers are fetched afresh. Safe to run again.
with books(number, isbn, first, last, released, approximate) as (
  values
    (1, '9781421539928', 1, 3, null::date, false), (2, '9781421539935', 4, 6, null, false),
    (3, '9781421539942', 7, 9, null, false), (4, '9781421554679', 10, 12, null, false),
    (5, '9781421554686', 13, 15, null, false), (6, '9781421554693', 16, 18, null, false),
    (7, '9781421559117', 19, 21, null, false), (8, '9781421564593', 22, 24, date '2014-05-06', false),
    (9, '9781421564654', 25, 27, null, false), (10, '9781421564661', 28, 30, null, false),
    (11, '9781421576879', 31, 33, null, false), (12, '9781421578651', 34, 36, null, false),
    (13, '9781421582108', 37, 39, null, false), (14, '9781421585314', 40, 42, null, false),
    (15, '9781421585321', 43, 45, null, false), (16, '9781421585338', 46, 48, date '2016-08-02', false),
    (17, '9781421585819', 49, 51, date '2016-11-01', false), (18, '9781421585826', 52, 54, null, false),
    (19, '9781421590967', 55, 57, null, false), (20, '9781421590974', 58, 60, null, false),
    (21, '9781421596037', 61, 63, null, false), (22, '9781421596044', 64, 66, null, false),
    (23, '9781421596051', 67, 69, date '2018-05-01', false), (24, '9781421596068', 70, 72, date '2018-10-02', false),
    (25, '9781421598703', 73, 74, date '2019-03-05', false)
),
bleach as (
  select id from public.series where lower(coalesce(title_english, title_display)) = 'bleach'
)
insert into public.volumes (series_id, number, edition, isbn, source, release_date, date_approximate, covers_from, covers_to)
select s.id, b.number, 'omnibus', b.isbn, 'manual', b.released, false, b.first, b.last
from bleach s cross join books b
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn,
    source = 'manual',
    covers_from = excluded.covers_from,
    covers_to = excluded.covers_to,
    release_date = coalesce(public.volumes.release_date, excluded.release_date),
    date_approximate = case when public.volumes.release_date is null then excluded.date_approximate else public.volumes.date_approximate end,
    cover_url = null,
    cover_path = null,
    cover_checked_at = null
where public.volumes.isbn is distinct from excluded.isbn
   or public.volumes.covers_from is distinct from excluded.covers_from
   or public.volumes.covers_to is distinct from excluded.covers_to;

with singles(number, isbn) as (
  values (48, '9781421543017'), (49, '9781421543024'), (56, '9781421554761')
)
update public.volumes v
set isbn = x.isbn, source = 'manual', cover_url = null, cover_path = null, cover_checked_at = null
from public.series s, singles x
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) = 'bleach'
  and v.edition = 'standard'
  and v.number = x.number
  and (v.isbn is distinct from x.isbn or v.source is distinct from 'manual');
