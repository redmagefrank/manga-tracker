-- Books saved with another series' ISBN, which listed both series under Possible duplicates
-- (Dec 26). Each number below was checked against Google Books or the publisher's page.
-- Saved as set by hand, because the sources still list the wrong number (Wikipedia gives Sleepy
-- Princess 2 the ISBN of Komi Can't Communicate 2) and the next lookup would bring it back.
-- Updated in place, so readers' marks stay. Safe to run again.
with fix (series_id, number, wrong, isbn, released) as (
  values
    ('b62f6d35-64cb-4497-a427-a3ab87a9cc66'::uuid, 2, '9781974707133', '9781974700196', null::date),          -- Sleepy Princess in the Demon Castle 2 (had Komi Can't Communicate 2)
    ('7fee83f4-e9e8-4b03-8427-6846683d5276'::uuid, 5, '9781421524337', '9781421524863', null::date),          -- Haruka 5 (had The Prince of Tennis 32)
    ('7fee83f4-e9e8-4b03-8427-6846683d5276'::uuid, 6, '9781421527970', '9781421524870', null::date),          -- Haruka 6 (had Crimson Hero 13)
    ('108cfaf9-a44c-49fc-9936-d9c2bf3395d2'::uuid, 2, '9781421530079', '9781421520827', null::date),          -- Yu-Gi-Oh! GX 2 (had Yu-Gi-Oh! R 2)
    ('eb7d832c-cbfb-4c85-9b29-3d0477fb5c52'::uuid, 11, '9781648273803', '9798888430286', date '2023-10-24'),  -- Arifureta 11 (had Arifureta Zero 5)
    ('1b6a87d8-4832-406a-8cc4-fa08409c3314'::uuid, 1, '9781569709399', '9781569708743', null::date)           -- Flower of Life 1 (had Robot 1)
)
update public.volumes v
set isbn = f.isbn, source = 'manual', release_date = coalesce(f.released, v.release_date),
    date_approximate = case when f.released is null then v.date_approximate else false end,
    -- The old ISBN's cover goes too; the cover search finds the right one.
    cover_url = null, cover_path = null, cover_link = null, cover_copy = null, cover_copy_bytes = null,
    cover_checked_at = null
from fix f
where v.series_id = f.series_id and v.edition = 'standard' and v.number = f.number and v.isbn = f.wrong;
