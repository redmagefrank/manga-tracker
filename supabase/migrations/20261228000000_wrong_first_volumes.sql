-- Perfect World 1 and Roses and Champagne 1 had picked up the ISBN of another book with the
-- same name, so they showed that book's cover. The right ISBNs are from the publishers'
-- listings (Kodansha; Seven Seas). Saved as entered by hand so a lookup can't swap them back;
-- the other book's date is cleared (the next lookup fills in the real one), and covers are
-- fetched afresh by ISBN on the next cover run. Safe to run again.
update public.volumes v
set isbn = x.isbn,
    source = 'manual',
    cover_url = null,
    cover_path = null,
    cover_checked_at = null,
    release_date = null,
    date_approximate = false
from (values
  ('perfect world', '9781642121902', '9781632368119'),
  ('roses and champagne', '9781299296862', '9798893738162')
) as x(title, wrong, isbn), public.series s
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) = x.title
  and v.edition = 'standard'
  and v.number = 1
  and v.isbn = x.wrong;

update public.series
set health_requested_at = now()
where lower(coalesce(title_english, title_display)) in ('perfect world', 'roses and champagne');
