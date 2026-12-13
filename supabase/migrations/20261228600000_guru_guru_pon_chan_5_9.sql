-- Guru Guru Pon-chan: vol. 5's Del Rey ISBN (now confirmed) and vol. 9, which was missing
-- from the list. Saved as entered by hand so a lookup keeps them; covers fetched afresh.
-- Safe to run again.
update public.volumes v
set isbn = '9780345481429',
    source = 'manual',
    cover_url = null,
    cover_path = null,
    cover_checked_at = null
from public.series s
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) like 'guru guru pon%chan%'
  and v.edition = 'standard'
  and v.number = 5
  and v.isbn is distinct from '9780345481429';

insert into public.volumes (series_id, number, edition, isbn, source, release_date, date_approximate)
select s.id, 9, 'standard', '9780345481467', 'manual', date '2008-01-01', true
from public.series s
where lower(coalesce(s.title_english, s.title_display)) like 'guru guru pon%chan%'
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn,
    source = 'manual',
    cover_url = null,
    cover_path = null,
    cover_checked_at = null
where public.volumes.isbn is distinct from excluded.isbn;
