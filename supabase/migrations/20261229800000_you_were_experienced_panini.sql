-- You Were Experienced, I Was Not: Our Dating Story: its English print manga comes from Panini
-- (UK), which Wikipedia doesn't list (it only names the light novels and Square Enix's digital
-- chapters), so the lookup found just 4 books. The 9 Panini volumes are set by hand, and
-- other single volumes not entered by hand are removed. Dates marked approximate where only
-- the month or season is known. Safe to run again.
with books(number, isbn, released, approximate) as (
  values
    (1, '9781804912591', date '2024-12-03', false),
    (2, '9781804912577', date '2025-02-01', true),
    (3, '9781804912942', date '2025-04-01', false),
    (4, '9781804913017', date '2025-06-01', true),
    (5, '9781804913376', date '2025-08-05', false),
    (6, '9781804913383', date '2025-10-01', true),
    (7, '9781804913390', date '2026-01-01', true),
    (8, '9781804913932', date '2026-06-02', false),
    (9, '9781804914755', date '2026-11-30', false)
),
target as (
  select id from public.series
  where lower(coalesce(title_english, title_display)) like 'you were experienced%'
)
insert into public.volumes (series_id, number, edition, isbn, source, release_date, date_approximate)
select t.id, b.number, 'standard', b.isbn, 'manual', b.released, b.approximate
from target t cross join books b
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn,
    source = 'manual',
    release_date = excluded.release_date,
    date_approximate = excluded.date_approximate,
    cover_url = null,
    cover_path = null,
    cover_checked_at = null
where public.volumes.isbn is distinct from excluded.isbn;

delete from public.volumes v
using public.series s
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) like 'you were experienced%'
  and v.edition = 'standard'
  and v.source is distinct from 'manual';
