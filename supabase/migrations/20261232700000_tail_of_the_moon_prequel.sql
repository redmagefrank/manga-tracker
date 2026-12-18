-- Tail of the Moon Prequel: The Other Hanzo(u) (VIZ, one volume, 2009): its 15 wrong books
-- (Tail of the Moon's) were removed with the City Hero fix, and no catalogue search finds the
-- real one by name. Its book is set here, entered by hand (reported Dec 17, checked against
-- its cover). Safe to run again.
insert into public.volumes (series_id, number, edition, isbn, source, release_date, date_approximate)
select s.id, 1, 'standard', '9781421530536', 'manual', date '2009-01-01', true
from public.series s
where s.anilist_id = 31815
   or lower(coalesce(s.title_english, s.title_display)) = 'tail of the moon: the other hanzo(u)'
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn, source = 'manual', release_date = excluded.release_date,
    date_approximate = true, cover_url = null, cover_path = null, cover_checked_at = null
where public.volumes.isbn is distinct from excluded.isbn or public.volumes.source <> 'manual';

update public.series
set volumes_sync_note = null
where anilist_id = 31815
   or lower(coalesce(title_english, title_display)) = 'tail of the moon: the other hanzo(u)';
