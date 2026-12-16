-- Beck: kept to Kodansha's English print omnibuses only, as asked. Single volumes 1-34 are
-- removed (Tokyopop's long out-of-print 1-12 and Kodansha's digital-only 13-34), and with
-- them any marks on those volumes. Safe to run again.
delete from public.volumes v
using public.series s
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) ~ '^beck($|[^a-z])'
  and v.edition = 'standard';

-- Kodansha's new print edition: 2-in-1 paperback omnibuses (new translation), four announced
-- so far. Entered by hand from Penguin Random House's listings. The series is then kept as
-- entered (a refresh would bring the singles back), so later omnibuses are added by hand.
with beck as (
  select id from public.series
  where lower(coalesce(title_english, title_display)) ~ '^beck($|[^a-z])'
),
books(number, isbn, released, first_vol) as (
  values
    (1, '9798888778470', date '2026-11-17', 1),
    (2, '9798888778753', date '2027-02-16', 3),
    (3, '9798888778760', date '2027-05-18', 5),
    (4, '9798888778777', date '2027-08-17', 7)
)
insert into public.volumes (series_id, number, edition, isbn, source, release_date, date_approximate, covers_from, covers_to)
select b.id, x.number, 'omnibus', x.isbn, 'manual', x.released, false, x.first_vol, x.first_vol + 1
from beck b cross join books x
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn, source = 'manual', release_date = excluded.release_date,
    date_approximate = false, covers_from = excluded.covers_from, covers_to = excluded.covers_to,
    cover_url = null, cover_path = null, cover_checked_at = null
where public.volumes.isbn is distinct from excluded.isbn
   or public.volumes.covers_from is distinct from excluded.covers_from;

update public.series
set format = 'ISBN_LIST'
where lower(coalesce(title_english, title_display)) ~ '^beck($|[^a-z])'
  and coalesce(format, '') not in ('NOVEL', 'ISBN_LIST');
