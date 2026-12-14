-- Covers are now official only (a link set by hand, or the publisher scans Amazon and Penguin
-- Random House serve by ISBN). Every volume is checked again under that rule: a saved cover
-- from Google Books or Open Library is replaced by the publisher's, or removed when there is
-- none (the volume then shows its numbered tile). The app already skips older saved copies.
update public.volumes set cover_checked_at = null;

-- Sgt. Frog (Tokyopop): each volume's ISBN from Wikipedia's English list. Vol. 10 had another
-- book's. Saved as entered by hand so a lookup keeps them.
with books(number, isbn) as (
  values
    (1, '9781591827030'), (2, '9781591827047'), (3, '9781591827054'), (4, '9781591827061'),
    (5, '9781591827078'), (6, '9781591827085'), (7, '9781595324481'), (8, '9781595324498'),
    (9, '9781595327963'), (10, '9781591823445'), (11, '9781598165968'), (12, '9781598168655'),
    (13, '9781427802118'), (14, '9781427804600'), (15, '9781427810397'), (16, '9781427814623'),
    (17, '9781427815910'), (18, '9781427817099'), (19, '9781427817839'), (20, '9781427806192'),
    (21, '9781427833358')
)
update public.volumes v
set isbn = b.isbn, source = 'manual', cover_url = null, cover_path = null, cover_checked_at = null
from public.series s, books b
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) like '%sgt%frog%'
  and v.edition = 'standard'
  and v.number = b.number
  and v.isbn is distinct from b.isbn;

-- .hack//G.U.+ had picked up .hack//G.U. (the novels) because "+" was ignored in names.
-- Vol. 1 gets its own ISBN; the other volumes' looked-up ISBNs are cleared and the series is
-- looked up again under the new rule.
update public.volumes v
set isbn = '9781427806352', source = 'manual', cover_url = null, cover_path = null, cover_checked_at = null
from public.series s
where v.series_id = s.id
  and coalesce(s.title_english, s.title_display) ilike '%g.u.+%'
  and v.edition = 'standard'
  and v.number = 1
  and v.isbn is distinct from '9781427806352';

update public.volumes v
set isbn = null, cover_url = null, cover_path = null
from public.series s
where v.series_id = s.id
  and coalesce(s.title_english, s.title_display) ilike '%g.u.+%'
  and v.number > 1
  and v.source is distinct from 'manual';

-- Series with "+" in their names are looked up again first.
update public.series
set volumes_synced_at = null
where coalesce(title_english, title_display) like '%+%';
