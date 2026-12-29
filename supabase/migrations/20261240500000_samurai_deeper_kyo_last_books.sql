-- Samurai Deeper Kyo (Dec 29): Tokyopop printed 1-34 and Del Rey the last four as two books, 35/36
-- and 37/38 (Wikipedia's list and Anime News Network's release pages agree). 35 held the first
-- book's ISBN as if it were a single, so 36-38 looked missing. Safe to run again.
insert into public.volumes as v
  (series_id, edition, number, isbn, source, release_date, date_approximate, covers_from, covers_to)
select s.id, 'omnibus', b.number, b.isbn, 'manual', b.released, false, b.first_vol, b.last_vol
from public.series s
cross join (values
  (1, '9780345520265', date '2009-12-15', 35, 36),
  (2, '9780345521552', date '2010-06-22', 37, 38)
) as b(number, isbn, released, first_vol, last_vol)
where s.id = 'f023f3a8-b53b-49ab-973f-b86e6f4837af'
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn, source = 'manual', release_date = excluded.release_date,
    date_approximate = false, covers_from = excluded.covers_from, covers_to = excluded.covers_to;

-- The singles stay listed as part of those books, without a book of their own.
update public.volumes v
set isbn = null, source = 'inferred', cover_url = null, cover_path = null, cover_link = null,
    cover_copy = null, cover_copy_bytes = null, cover_checked_at = null
where v.series_id = 'f023f3a8-b53b-49ab-973f-b86e6f4837af' and v.edition = 'standard'
  and v.number between 35 and 38 and v.source <> 'manual'
  and (v.isbn is null or v.isbn in ('9780345520265', '9780345521552'));

update public.series set health_requested_at = now() where id = 'f023f3a8-b53b-49ab-973f-b86e6f4837af';
