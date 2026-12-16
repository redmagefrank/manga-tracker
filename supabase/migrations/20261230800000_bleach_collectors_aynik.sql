-- Bleach Collector's Edition Vol. 1 (VIZ hardcover, Aug 5, 2008): a one-off printing of vol. 1
-- that no volume list carries, so it was never added. Added as a collector's edition holding
-- vol. 1, entered by hand; owning it counts vol. 1 as owned.
insert into public.volumes (series_id, number, edition, isbn, source, release_date, date_approximate, covers_from, covers_to)
select s.id, 1, 'collector', '9781421525761', 'manual', date '2008-08-05', false, 1, 1
from public.series s
where lower(coalesce(s.title_english, s.title_display)) = 'bleach'
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn, source = 'manual', release_date = excluded.release_date,
    date_approximate = false, covers_from = 1, covers_to = 1,
    cover_url = null, cover_path = null, cover_checked_at = null
where public.volumes.isbn is distinct from excluded.isbn;

-- All You Need Is Kill (manga): two volumes in Japan, but VIZ printed both as one 2-in-1 book
-- (Nov 4, 2014). The book replaces the two volumes; anyone's owned, read or wishlist marks on
-- them move to it. The series' volumes are then kept as entered (a refresh would list the
-- two Japanese volumes again). Safe to run again.
with aynik as (
  select id from public.series
  where lower(coalesce(title_english, title_display)) = 'all you need is kill'
    and coalesce(format, '') <> 'NOVEL'
)
insert into public.volumes (series_id, number, edition, isbn, source, release_date, date_approximate, covers_from, covers_to)
select id, 1, 'omnibus', '9781421576015', 'manual', date '2014-11-04', false, 1, 2
from aynik
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn, source = 'manual', release_date = excluded.release_date,
    date_approximate = false, covers_from = 1, covers_to = 2,
    cover_url = null, cover_path = null, cover_checked_at = null
where public.volumes.isbn is distinct from excluded.isbn
   or public.volumes.covers_to is distinct from 2;

insert into public.user_volumes (user_id, volume_id, owned, read, wishlist, preordered)
select uv.user_id, o.id, bool_or(uv.owned), bool_or(uv.read), bool_or(uv.wishlist), bool_or(uv.preordered)
from public.user_volumes uv
join public.volumes v on v.id = uv.volume_id and v.edition = 'standard'
join public.series s on s.id = v.series_id
  and lower(coalesce(s.title_english, s.title_display)) = 'all you need is kill'
  and coalesce(s.format, '') <> 'NOVEL'
join public.volumes o on o.series_id = v.series_id and o.edition = 'omnibus' and o.number = 1
group by uv.user_id, o.id
on conflict (user_id, volume_id) do update
set owned = public.user_volumes.owned or excluded.owned,
    read = public.user_volumes.read or excluded.read,
    wishlist = public.user_volumes.wishlist or excluded.wishlist,
    preordered = public.user_volumes.preordered or excluded.preordered,
    updated_at = now();

delete from public.volumes v
using public.series s
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) = 'all you need is kill'
  and coalesce(s.format, '') <> 'NOVEL'
  and v.edition = 'standard';

update public.series
set format = 'ISBN_LIST'
where lower(coalesce(title_english, title_display)) = 'all you need is kill'
  and coalesce(format, '') not in ('NOVEL', 'ISBN_LIST');
