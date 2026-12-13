-- Death Note Short Stories is one book, but its page had picked up the main Death Note
-- volumes (and any collected editions) from Wikipedia's Death Note list. Those are removed
-- and volume 1 gets the book's own ISBN (VIZ), saved as entered by hand so a lookup keeps it.
-- Safe to run again.
with dnss as (
  select id from public.series
  where lower(coalesce(title_english, title_display)) in ('death note short stories', 'death note: short stories')
)
delete from public.volumes v
using dnss
where v.series_id = dnss.id
  and (v.edition <> 'standard' or v.number > 1)
  and v.source is distinct from 'manual';

update public.volumes v
set isbn = '9781974730735',
    source = 'manual',
    cover_url = null,
    cover_path = null,
    cover_checked_at = null,
    release_date = '2022-10-04',
    date_approximate = false
from public.series s
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) in ('death note short stories', 'death note: short stories')
  and v.edition = 'standard'
  and v.number = 1
  and v.isbn is distinct from '9781974730735';
