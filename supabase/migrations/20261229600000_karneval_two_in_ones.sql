-- Karneval (Yen Press) came out in English as 14 two-in-one books, each holding two Japanese
-- volumes, but the app listed all 28 Japanese volumes, so half had no cover. The 14 books are
-- added (numbered as Yen Press numbers them), each person's owned/read/wishlist marks move from
-- the two volumes to the book that holds them, and the 28 single volumes are removed. The
-- lookup now reads Wikipedia's "Part of omnibus volume N" rows the same way, so a refresh
-- keeps it this way. Safe to run again.
with books(number, isbn, released) as (
  values
    (1, '9780316383097', date '2015-03-24'),
    (2, '9780316263474', date '2015-07-21'),
    (3, '9780316263481', date '2015-11-17'),
    (4, '9780316263498', date '2016-03-22'),
    (5, '9780316263504', date '2016-07-26'),
    (6, '9780316263535', date '2016-11-22'),
    (7, '9780316547802', date '2017-05-23'),
    (8, '9780316472340', date '2017-11-28'),
    (9, '9781975326463', date '2019-12-10'),
    (10, '9781975306441', date '2020-05-19'),
    (11, '9781975317010', date '2021-03-30'),
    (12, '9781975323158', date '2021-07-27'),
    (13, '9781975337155', date '2022-05-17'),
    (14, '9781975351823', date '2023-01-17')
),
karneval as (
  select id from public.series
  where lower(coalesce(title_english, title_display)) like '%karneval%'
)
insert into public.volumes (series_id, number, edition, isbn, source, release_date, date_approximate, covers_from, covers_to)
select k.id, b.number, 'omnibus', b.isbn, 'manual', b.released, false, b.number * 2 - 1, b.number * 2
from karneval k cross join books b
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn,
    source = 'manual',
    release_date = excluded.release_date,
    date_approximate = false,
    covers_from = excluded.covers_from,
    covers_to = excluded.covers_to,
    cover_url = null,
    cover_path = null,
    cover_checked_at = null
where public.volumes.isbn is distinct from excluded.isbn
   or public.volumes.covers_from is distinct from excluded.covers_from;

-- Marks on the single volumes move to the book that holds them.
insert into public.user_volumes (user_id, volume_id, owned, read, wishlist, preordered)
select uv.user_id, o.id, bool_or(uv.owned), bool_or(uv.read), bool_or(uv.wishlist), bool_or(uv.preordered)
from public.user_volumes uv
join public.volumes v on v.id = uv.volume_id and v.edition = 'standard'
join public.series s on s.id = v.series_id and lower(coalesce(s.title_english, s.title_display)) like '%karneval%'
join public.volumes o on o.series_id = v.series_id and o.edition = 'omnibus' and v.number between o.covers_from and o.covers_to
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
  and lower(coalesce(s.title_english, s.title_display)) like '%karneval%'
  and v.edition = 'standard';
