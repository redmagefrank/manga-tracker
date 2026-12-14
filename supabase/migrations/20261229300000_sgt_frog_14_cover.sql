-- Sgt. Frog vol. 14: Amazon's picture for its ISBN is a faded scan; Google Books has the
-- publisher's vivid cover. Set as a cover link by hand (the same as picking it in Fix this
-- cover), so the automatic checks keep it. Safe to run again.
update public.volumes v
set cover_url = 'https://books.google.com/books/content?vid=ISBN9781427804600&printsec=frontcover&img=1&zoom=1&fife=w800',
    source = 'manual',
    cover_path = null,
    cover_checked_at = null
from public.series s
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) like '%sgt%frog%'
  and v.edition = 'standard'
  and v.number = 14
  and v.cover_url is distinct from 'https://books.google.com/books/content?vid=ISBN9781427804600&printsec=frontcover&img=1&zoom=1&fife=w800';
