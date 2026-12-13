-- Tokyo Mew Mew Omnibus (Kodansha): the books don't say which volumes they hold, so the
-- lookup saved them without a range and owning one didn't fill in the singles. Omnibus 1 has
-- vols. 1-2, Omnibus 2 vols. 3-4 and Omnibus 3 vols. 5-7 (Kodansha's series page). A la Mode,
-- a separate series, is left alone. Safe to run again.
with books(number, first, last) as (values (1, 1, 2), (2, 3, 4), (3, 5, 7))
update public.volumes v
set covers_from = b.first,
    covers_to = b.last
from public.series s, books b
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) like '%tokyo mew mew%'
  and lower(coalesce(s.title_english, s.title_display)) not like '%la mode%'
  and lower(coalesce(s.title_english, s.title_display)) not like '%2020%'
  and v.edition = 'omnibus'
  and v.number = b.number
  and (v.covers_from is distinct from b.first or v.covers_to is distinct from b.last);
