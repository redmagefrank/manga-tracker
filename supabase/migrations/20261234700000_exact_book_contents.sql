-- Collected books mark single volumes owned only when their volume list is exact (see
-- src/lib/exact-contents.ts). Three books' lists are checked by hand here so the rule keeps them:
--
-- - Bleach 3-in-1 Edition 25 (VIZ, 9781421598703) holds vols. 73-74. It said 49-50, which sat
--   inside book 17 (49-51); Open Library lists it as "Bleach #73-74".
-- - Air Gear 15/16/17 (Del Rey) and The Wallflower 22, 23, 24 (Kodansha) are one-off books that
--   say on the cover which volumes they hold. Their ranges were already right; they are marked
--   as entered by hand, so they count as exact.
--
-- Nobody's marks are touched. Safe to run again.
update public.volumes v
set covers_from = 73, covers_to = 74, source = 'manual'
from public.series s
where s.id = v.series_id and s.anilist_id = 30012 and v.edition = 'omnibus' and v.number = 25
  and v.isbn = '9781421598703';

update public.volumes v
set source = 'manual'
from public.series s
where s.id = v.series_id and v.edition = 'omnibus' and v.number = 1
  and ((s.anilist_id = 30074 and v.covers_from = 15 and v.covers_to = 17)
    or (s.anilist_id = 30422 and v.covers_from = 22 and v.covers_to = 24));
