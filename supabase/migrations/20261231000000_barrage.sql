-- Barrage (VIZ, 2 volumes): Wikipedia's search found "Barrage (artillery)" instead of the
-- "Barrage (manga)" article holding its volume list, so it got one volume with no ISBN, no
-- cover, and AniList's Japanese picture. The lookup now asks for "<name> (manga)" too; both
-- volumes are set here as well, entered by hand. Safe to run again.
with books(number, isbn, released) as (
  values (1, '9781421552750', date '2013-03-05'), (2, '9781421555713', date '2013-04-02')
)
insert into public.volumes (series_id, number, edition, isbn, source, release_date, date_approximate)
select s.id, b.number, 'standard', b.isbn, 'manual', b.released, false
from public.series s cross join books b
where s.anilist_id = 67601
   or lower(coalesce(s.title_english, s.title_display)) = 'barrage'
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn, source = 'manual', release_date = excluded.release_date,
    date_approximate = false, cover_url = null, cover_path = null, cover_checked_at = null
where public.volumes.isbn is distinct from excluded.isbn;

-- Other series the same thing may have happened to: every series without a single volume
-- that has an ISBN is read again with the new lookup, a batch an hour.
update public.series s
set volumes_synced_at = null
where coalesce(s.format, '') <> 'ISBN_LIST'
  and not exists (select 1 from public.volumes v where v.series_id = s.id and v.isbn is not null);
