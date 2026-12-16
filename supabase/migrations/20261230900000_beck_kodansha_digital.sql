-- Beck: Tokyopop's print run stopped at vol. 12; Kodansha published all 34 volumes digitally
-- (Mar 3, 2020). The book catalogues the lookup searches only list printed books, so vols.
-- 13-34 never got an ISBN, and without one there was no cover to find. These are Kodansha's
-- ISBNs (kodansha.us), entered by hand; Google Books has each cover. Safe to run again.
with books(number, isbn) as (
  values
    (13, '9781642122558'), (14, '9781642122565'), (15, '9781642123319'), (16, '9781642123616'),
    (17, '9781642123623'), (18, '9781642123630'), (19, '9781642123647'), (20, '9781642123654'),
    (21, '9781642123661'), (22, '9781642123678'), (23, '9781642123685'), (24, '9781642123692'),
    (25, '9781642123708'), (26, '9781642123715'), (27, '9781642123722'), (28, '9781642123739'),
    (29, '9781642123746'), (30, '9781642123753'), (31, '9781642123760'), (32, '9781642123777'),
    (33, '9781642123784'), (34, '9781642123791')
),
beck as (
  select id from public.series
  where lower(coalesce(title_english, title_display)) ~ '^beck($|[^a-z])'
)
insert into public.volumes (series_id, number, edition, isbn, source, release_date, date_approximate)
select b.id, x.number, 'standard', x.isbn, 'manual', date '2020-03-03', false
from beck b cross join books x
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn,
    source = 'manual',
    release_date = excluded.release_date,
    date_approximate = false,
    cover_url = null,
    cover_path = null,
    cover_checked_at = null
where public.volumes.isbn is distinct from excluded.isbn;
