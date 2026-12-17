-- Higurashi When They Cry (Yen Press) printed each arc as its own short series. Abducted by
-- Demons Arc and Cotton Drifting Arc both had the same six books: Abducted by Demons 1-2, Eye
-- Opening Arc 3-4, and the Massacre and Festival Accompanying omnibuses, from Wikipedia's
-- "List of Higurashi When They Cry chapters" (the spin-off rule fixed with City Hero no
-- longer takes that list for an arc). Each arc's two books are set here, entered by hand,
-- and the rest removed. Rows are changed in place, so marks on vol. 1 and 2 stay. Safe to run
-- again.
with arcs(anilist_id, title, number, isbn, released) as (
  values
    (31257, 'higurashi when they cry: abducted by demons arc', 1, '9780759529830', date '2008-11-18'),
    (31257, 'higurashi when they cry: abducted by demons arc', 2, '9780759529847', date '2009-02-17'),
    (31258, 'higurashi when they cry: cotton drifting arc', 1, '9780759529854', date '2009-05-19'),
    (31258, 'higurashi when they cry: cotton drifting arc', 2, '9780759529861', date '2009-08-18')
)
insert into public.volumes (series_id, number, edition, isbn, source, release_date, date_approximate)
select s.id, a.number, 'standard', a.isbn, 'manual', a.released, false
from public.series s
join arcs a on s.anilist_id = a.anilist_id or lower(coalesce(s.title_english, s.title_display)) = a.title
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn, source = 'manual', release_date = excluded.release_date, date_approximate = false,
    cover_url = case when public.volumes.isbn is distinct from excluded.isbn then null else public.volumes.cover_url end
where public.volumes.isbn is distinct from excluded.isbn or public.volumes.source <> 'manual';

delete from public.volumes v
using public.series s
where s.id = v.series_id
  and (s.anilist_id in (31257, 31258)
       or lower(coalesce(s.title_english, s.title_display)) in
          ('higurashi when they cry: abducted by demons arc', 'higurashi when they cry: cotton drifting arc'))
  and v.source is distinct from 'manual'
  and not (v.edition = 'standard' and v.number in (1, 2));
