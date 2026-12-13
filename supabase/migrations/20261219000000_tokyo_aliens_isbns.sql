-- Tokyo Aliens 9 and 11 (Square Enix Manga) aren't in Open Library yet, and Google's free
-- daily limit was used up, so their books were never found. ISBNs from the publisher's
-- listings; covers are then fetched by ISBN on the next cover run. Safe to run again.
update public.volumes v
set isbn = x.isbn, source = 'imported', cover_url = null, cover_path = null, cover_checked_at = null
from (values (9, '9781646093953'), (11, '9798899100048')) as x(number, isbn), public.series s
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) = 'tokyo aliens'
  and v.edition = 'standard'
  and v.number = x.number
  and v.isbn is null
  and v.source is distinct from 'manual';

update public.series
set health_requested_at = now()
where lower(coalesce(title_english, title_display)) = 'tokyo aliens';
