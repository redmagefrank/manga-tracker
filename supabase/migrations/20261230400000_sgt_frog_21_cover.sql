-- Sgt. Frog 21: Amazon and Penguin Random House only have the pre-release mock-up (stamped
-- "ART NOT FINAL") or a "Cover Coming Soon" card; Google Books has the final cover. It's set
-- as the cover link, used first. Safe to run again.
update public.volumes v
set cover_url = 'https://books.google.com/books/content?vid=ISBN9781427833358&printsec=frontcover&img=1&zoom=1&fife=w800',
    source = 'manual', cover_path = null, cover_checked_at = null
from public.series s
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) like '%sgt%frog%'
  and v.edition = 'standard'
  and v.number = 21
  and v.cover_url is distinct from 'https://books.google.com/books/content?vid=ISBN9781427833358&printsec=frontcover&img=1&zoom=1&fife=w800';
