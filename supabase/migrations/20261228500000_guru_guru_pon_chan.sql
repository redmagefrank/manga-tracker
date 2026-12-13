-- Guru Guru Pon-chan (Del Rey): vol. 1 had no ISBN and vols. 6 and 9 had library-rebind
-- ISBNs that no cover site has a picture for, so they showed blank or grey. Set to Del Rey's
-- own ISBNs (vol. 5's isn't confirmed, so it's left to the lookup), saved as entered by hand,
-- with covers fetched afresh. Safe to run again.
with books(number, isbn) as (
  values
    (1, '9780345480958'),
    (2, '9780345480965'),
    (3, '9780345481412'),
    (4, '9780345480972'),
    (6, '9780345481436'),
    (7, '9780345481443'),
    (8, '9780345481450'),
    (9, '9780345481467')
)
update public.volumes v
set isbn = b.isbn,
    source = 'manual',
    cover_url = null,
    cover_path = null,
    cover_checked_at = null
from public.series s, books b
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) like 'guru guru pon%chan%'
  and v.edition = 'standard'
  and v.number = b.number
  and v.isbn is distinct from b.isbn;
