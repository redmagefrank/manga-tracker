-- The Legend of Zelda: Oracle of Ages is one book, VIZ's "The Legend of Zelda, Vol. 5", but
-- its volume had another Zelda book's ISBN and cover. Set to the right ISBN, saved as entered
-- by hand so a lookup keeps it; the cover is fetched afresh on the next cover run. Safe to
-- run again.
update public.volumes v
set isbn = '9781421523316',
    source = 'manual',
    cover_url = null,
    cover_path = null,
    cover_checked_at = null
from public.series s
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) like '%legend of zelda%oracle of ages%'
  and lower(coalesce(s.title_english, s.title_display)) not like '%seasons%'
  and v.edition = 'standard'
  and v.number = 1
  and v.isbn is distinct from '9781421523316';
