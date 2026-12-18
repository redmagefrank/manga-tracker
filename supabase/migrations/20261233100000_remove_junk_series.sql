-- Removes seven catalogue entries from Needs attention that were empty, duplicates or held the
-- wrong books. None had a follower or any owned, read, wishlist or preorder mark (checked on
-- December 18, 2026):
--   Fjfkkf                    a keyboard-mash test entry, no books
--   Rosen Maiden              an empty misspelled copy of Rozen Maiden
--   Bleach―ブリーチ―            an empty copy of Bleach under its Japanese name
--   Toman's B-side            an empty Tokyo Revengers spin-off entry, no English books
--   Frieren Tome              a copy of Frieren: Beyond Journey's End; its one ISBN
--                             (978-1-032-71084-6) is an academic book, not manga
--   JoJo no Kimyou na Bouken  added from MangaUpdates; its 23 books are Stardust Crusaders'
--                             13, listed twice (JoJo Part 3 keeps them)
--   Opus                      300 volume slots; its only two ISBNs (978-0-395-…) are US trade
--                             books, not Satoshi Kon's manga
-- Deleting a series removes its volumes, other names and health warnings (on delete cascade);
-- English-list and report rows that pointed at it keep their history (on delete set null), and
-- the English-list job won't add the JoJo entry again (it is already marked as handled).
-- Each one is matched by id and name, and skipped if anyone has since followed it or marked
-- one of its books. Safe to run again.
delete from public.series s
where (s.id, s.title_display) in (
    ('982190f4-e78c-40b2-804e-77c8b5f42c92'::uuid, 'Fjfkkf'),
    ('4bcb944b-2071-427f-973f-f1a4a95ff0c4'::uuid, 'Rosen Maiden'),
    ('1663bae5-c5cf-465f-92ca-c599c5ce8416'::uuid, 'Bleach―ブリーチ―'),
    ('6628e5ae-bfb4-4efe-8769-3deb09f827ad'::uuid, 'Toman''s B-side'),
    ('1236805b-bcce-40e4-b281-1ee7ac44e6cd'::uuid, 'Frieren Tome'),
    ('097d1e9c-760f-42e9-bc08-8710daf5666d'::uuid, 'JoJo no Kimyou na Bouken'),
    ('e39e8812-75cc-4df2-a76d-dd3d935b3227'::uuid, 'Opus')
  )
  and not exists (select 1 from public.user_series us where us.series_id = s.id)
  and not exists (
    select 1 from public.user_volumes uv
    join public.volumes v on v.id = uv.volume_id
    where v.series_id = s.id
  );
