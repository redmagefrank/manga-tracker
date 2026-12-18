-- "ISBN from a different publisher than the volumes around it" (Dec 18): each flagged book
-- was checked by hand against its catalogue record and store listings (Open Library, Simon &
-- Schuster, Barnes & Noble, Wikipedia's volume lists). Wrong books are replaced by the right
-- printing; books confirmed as right are kept as entered so the check stops flagging them.
-- Readers' marks stay on their volume: rows are updated in place, never replaced.

-- 1. Wrong books replaced. Ranma 1/2 is set in full from Wikipedia's list of the VIZ release
--    (36 volumes): from vol. 22 on the saved books had slipped (vol. 22 held vol. 20, vol. 25
--    held vol. 23, vol. 32 held vol. 30, and so on).
with fix (series_id, edition, number, isbn) as (
  values
    ('ebf1dfac-8363-4df1-9489-08f392d7ba26'::uuid, 'standard', 6, '9781591168386'),  -- Detective Conan: VIZ "Case Closed, Vol. 6" (was the UK Gollancz book)
    ('91e8a0d6-677f-42b8-9747-0659982bb1f8'::uuid, 'standard', 14, '9781421501420'),  -- Maison Ikkoku: VIZ Vol. 14 (was the UK Gollancz book)
    ('a3dda089-c877-446b-98e4-be819c2b5ded'::uuid, 'standard', 11, '9781647290924'),  -- Miss Nagatoro: Vertical Vol. 11
    ('82b38531-af20-4890-a0aa-ce777e3e2d0d'::uuid, 'standard', 8, '9781421530734'),  -- Vampire Knight: VIZ Vol. 8
    ('82b38531-af20-4890-a0aa-ce777e3e2d0d'::uuid, 'standard', 9, '9781421531724'),  -- Vampire Knight: VIZ Vol. 9
    ('82b38531-af20-4890-a0aa-ce777e3e2d0d'::uuid, 'standard', 10, '9781421535692'),  -- Vampire Knight: VIZ Vol. 10
    ('8536cf83-01c2-4d34-9550-fb1cd040968e'::uuid, 'standard', 16, '9781638582946'),  -- The Ancient Magus' Bride: Seven Seas Vol. 16
    ('06f64cc0-b4ad-43c6-b086-14653e9731c2'::uuid, 'standard', 9, '9781931514194'),  -- Peach Girl: Change of Heart Vol. 1 (was Book 9)
    ('06f64cc0-b4ad-43c6-b086-14653e9731c2'::uuid, 'standard', 10, '9781591821953'),  -- Peach Girl: Change of Heart Vol. 2 (was Book 10)
    ('06f64cc0-b4ad-43c6-b086-14653e9731c2'::uuid, 'standard', 14, '9781591824954'),  -- Peach Girl: Change of Heart Vol. 6
    ('06f64cc0-b4ad-43c6-b086-14653e9731c2'::uuid, 'standard', 18, '9781591824992'),  -- Peach Girl: Change of Heart Book 10 (Tokyopop, not a library rebind)
    ('f28384f4-f995-4533-8058-c91db3de0e08'::uuid, 'standard', 2, '9781569315545'),  -- Magical Pokemon Journey 2, "Pokemon Matchmakers" (was a 40-page comic issue)
    ('f28384f4-f995-4533-8058-c91db3de0e08'::uuid, 'standard', 3, '9781569316443'),  -- Magical Pokemon Journey 3, "Abra and Kadabra Magic" (VIZ, not a library rebind)
    ('f28384f4-f995-4533-8058-c91db3de0e08'::uuid, 'standard', 4, '9781569316450'),  -- Magical Pokemon Journey 4, "Friends and Families" (was a 40-page comic issue)
    ('98a80a65-07fb-4f02-a515-518b63636106'::uuid, 'standard', 2, '9781421517742'),  -- Record of a Fallen Vampire: VIZ Vol. 2 (was the Yen Press ebook)
    ('98a80a65-07fb-4f02-a515-518b63636106'::uuid, 'standard', 3, '9781421517759'),  -- Record of a Fallen Vampire: VIZ Vol. 3
    ('98a80a65-07fb-4f02-a515-518b63636106'::uuid, 'standard', 4, '9781421517766'),  -- Record of a Fallen Vampire: VIZ Vol. 4
    ('98a80a65-07fb-4f02-a515-518b63636106'::uuid, 'standard', 6, '9781421522289'),  -- Record of a Fallen Vampire: VIZ Vol. 6
    ('98a80a65-07fb-4f02-a515-518b63636106'::uuid, 'standard', 7, '9781421522296'),  -- Record of a Fallen Vampire: VIZ Vol. 7
    ('98a80a65-07fb-4f02-a515-518b63636106'::uuid, 'standard', 9, '9781421529028'),  -- Record of a Fallen Vampire: VIZ Vol. 9
    ('8fa22e4e-f2a9-4895-a234-6e6a347bd90c'::uuid, 'complete', 2, '9781897376225'),  -- Silent Mobius: Udon Complete Edition Volume 2 (was saved as VIZ vol. 2)
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 1, '9781569319628'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 2, '9781569319635'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 3, '9781591160625'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 4, '9781591160632'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 5, '9781591160649'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 6, '9781591160656'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 7, '9781591161295'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 8, '9781591161301'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 9, '9781591162834'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 10, '9781591162841'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 11, '9781591162858'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 12, '9781591162865'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 13, '9781591162872'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 14, '9781591162889'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 15, '9781591162896'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 16, '9781591162902'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 17, '9781591162919'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 18, '9781591162926'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 19, '9781591162933'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 20, '9781591162940'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 21, '9781591162957'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 22, '9781569318904'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 23, '9781591160601'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 24, '9781591160618'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 25, '9781591161288'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 26, '9781591162964'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 27, '9781591164593'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 28, '9781591165842'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 29, '9781591166818'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 30, '9781591167761'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 31, '9781591168607'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 32, '9781421500720'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 33, '9781421502564'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 34, '9781421505053'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 35, '9781421505060'),
    ('bce0865e-98f1-4e8b-81d1-afcd3c826bda'::uuid, 'standard', 36, '9781421505077')
)
insert into public.volumes as v (series_id, edition, number, isbn, source)
select f.series_id, f.edition, f.number, f.isbn, 'manual'
from fix f
where exists (select 1 from public.series s where s.id = f.series_id)
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn,
    source = 'manual',
    cover_url = case when v.isbn is distinct from excluded.isbn then null else v.cover_url end,
    cover_path = case when v.isbn is distinct from excluded.isbn then null else v.cover_path end,
    cover_link = case when v.isbn is distinct from excluded.isbn then null else v.cover_link end,
    cover_checked_at = case when v.isbn is distinct from excluded.isbn then null else v.cover_checked_at end,
    release_date = case when v.isbn is distinct from excluded.isbn then null else v.release_date end;

-- 2. Silent Mobius vol. 2 held the Udon Complete Edition book (moved above); the VIZ vol. 2 is
--    looked for again by the sweep.
update public.volumes
set isbn = null, release_date = null, date_approximate = false, source = 'inferred',
    cover_url = null, cover_path = null, cover_link = null, cover_checked_at = null
where series_id = '8fa22e4e-f2a9-4895-a234-6e6a347bd90c' and edition = 'standard' and number = 2
  and isbn = '9781897376225' and source <> 'manual';

-- 3. Ranma 1/2: VIZ printed 36 volumes, so there is no English vol. 37 or 38 (the 2-in-1
--    edition's last book holds the Japanese vols. 37-38). The "deluxe" line held VIZ's first
--    printings of the same 36 volumes under the wrong numbers; Ranma 1/2 had no deluxe edition.
--    Only rows no reader has marked are removed.
delete from public.volumes v
where v.series_id = 'bce0865e-98f1-4e8b-81d1-afcd3c826bda'
  and ((v.edition = 'standard' and v.number > 36) or v.edition = 'deluxe')
  and not exists (select 1 from public.user_volumes uv where uv.volume_id = v.id);

-- 4. Books confirmed as right (a later printing or another publisher of the same volume, as the
--    catalogue record states) are kept as entered.
update public.volumes v
set source = 'manual'
from (values
  ('dcdee314-5d5b-4c8b-adbc-23896b4aec02'::uuid, 8),
  ('4eb3adbf-ade4-4c8b-b54c-b81cdd0f4170'::uuid, 4),
  ('4eb3adbf-ade4-4c8b-b54c-b81cdd0f4170'::uuid, 5),
  ('492fce60-d222-4ad3-8931-63a7057ebbc8'::uuid, 6),
  ('91e8a0d6-677f-42b8-9747-0659982bb1f8'::uuid, 8),
  ('a9924344-fe21-4f32-b642-0d2152ee1e85'::uuid, 7),
  ('a9924344-fe21-4f32-b642-0d2152ee1e85'::uuid, 8),
  ('26c481d2-8b53-4455-a1aa-a10155f0946e'::uuid, 2),
  ('26c481d2-8b53-4455-a1aa-a10155f0946e'::uuid, 3),
  ('26c481d2-8b53-4455-a1aa-a10155f0946e'::uuid, 4),
  ('ad49f071-2bf0-41ee-b959-230a9e26d909'::uuid, 14),
  ('ad49f071-2bf0-41ee-b959-230a9e26d909'::uuid, 20),
  ('641a38c1-0526-46ce-bd56-b861c90144b5'::uuid, 2),
  ('641a38c1-0526-46ce-bd56-b861c90144b5'::uuid, 3),
  ('9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e'::uuid, 32),
  ('98a80a65-07fb-4f02-a515-518b63636106'::uuid, 5),
  ('98a80a65-07fb-4f02-a515-518b63636106'::uuid, 8)
) as k(series_id, number)
where v.series_id = k.series_id and v.edition = 'standard' and v.number = k.number and v.isbn is not null;
