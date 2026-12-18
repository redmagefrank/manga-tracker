-- Which single volumes each collected book holds, for books whose listings never said. Every
-- range below is stated by the publisher or its distributor (Penguin Random House, Dark Horse,
-- Kodansha, VIZ): "Collects Berserk volumes 13-15", "Contains Vol. 1-5 of Attack on Titan" and
-- so on. Nothing is worked out from page counts or "N-in-1"; books no source stated for are left
-- unknown. Entered as by hand, so a refresh can't change them. Only books already in the
-- catalogue are changed (none is added) and nobody's marks are touched. Safe to run again.
--
-- Several lines don't run evenly, which is why each book was checked: Berserk Deluxe 14 holds
-- vols. 40-41 (plus the guidebook), Blade of the Immortal Deluxe 6 holds 16-19, Kitchen Princess
-- omnibus 3 and 4 hold three volumes after two two-volume books, and Trigun Maximum Deluxe 5 and
-- Attack on Titan Colossal 7 hold what's left. Sources, book by book, are in the PR.
with fix (anilist_id, edition, number, covers_from, covers_to) as (
  values
    (30002, 'deluxe', 1, 1, 3),
    (30002, 'deluxe', 2, 4, 6),
    (30002, 'deluxe', 3, 7, 9),
    (30002, 'deluxe', 4, 10, 12),
    (30002, 'deluxe', 5, 13, 15),
    (30002, 'deluxe', 6, 16, 18),
    (30002, 'deluxe', 7, 19, 21),
    (30002, 'deluxe', 8, 22, 24),
    (30002, 'deluxe', 9, 25, 27),
    (30002, 'deluxe', 10, 28, 30),
    (30002, 'deluxe', 11, 31, 33),
    (30002, 'deluxe', 12, 34, 36),
    (30002, 'deluxe', 13, 37, 39),
    (30002, 'deluxe', 14, 40, 41),
    (30658, 'deluxe', 1, 1, 3),
    (30658, 'deluxe', 2, 4, 6),
    (30658, 'deluxe', 3, 7, 9),
    (30658, 'deluxe', 4, 10, 12),
    (30658, 'deluxe', 5, 13, 15),
    (30658, 'deluxe', 6, 16, 19),
    (30658, 'deluxe', 7, 20, 22),
    (30658, 'deluxe', 8, 23, 25),
    (30658, 'deluxe', 9, 26, 28),
    (30658, 'deluxe', 10, 29, 31),
    (30658, 'omnibus', 1, 1, 3),
    (30658, 'omnibus', 2, 4, 6),
    (30658, 'omnibus', 3, 7, 9),
    (30658, 'omnibus', 4, 10, 12),
    (30658, 'omnibus', 5, 13, 15),
    (30658, 'omnibus', 10, 29, 31),
    (30375, 'omnibus', 1, 1, 2),
    (30375, 'omnibus', 2, 3, 4),
    (30375, 'omnibus', 3, 5, 6),
    (30375, 'omnibus', 4, 7, 8),
    (30375, 'omnibus', 5, 9, 10),
    (30375, 'omnibus', 6, 11, 12),
    (30375, 'omnibus', 7, 13, 14),
    (30375, 'omnibus', 8, 15, 16),
    (30375, 'omnibus', 9, 17, 18),
    (30375, 'omnibus', 10, 19, 20),
    (30375, 'omnibus', 11, 21, 22),
    (30375, 'omnibus', 12, 23, 24),
    (53390, 'named:Colossal Edition', 1, 1, 5),
    (53390, 'named:Colossal Edition', 2, 6, 10),
    (53390, 'named:Colossal Edition', 3, 11, 15),
    (53390, 'named:Colossal Edition', 4, 16, 20),
    (53390, 'named:Colossal Edition', 5, 21, 25),
    (53390, 'named:Colossal Edition', 6, 26, 30),
    (53390, 'named:Colossal Edition', 7, 31, 34),
    (30015, 'omnibus', 1, 1, 3),
    (30015, 'omnibus', 2, 4, 6),
    (30015, 'omnibus', 3, 7, 9),
    (30015, 'omnibus', 4, 10, 12),
    (30015, 'omnibus', 5, 13, 15),
    (30015, 'omnibus', 6, 16, 18),
    (30015, 'omnibus', 7, 19, 21),
    (30015, 'omnibus', 8, 22, 24),
    (30015, 'omnibus', 9, 25, 27),
    (30411, 'omnibus', 1, 1, 2),
    (30411, 'omnibus', 2, 3, 4),
    (30411, 'omnibus', 3, 5, 7),
    (30411, 'omnibus', 4, 8, 10),
    (30704, 'deluxe', 1, 1, 3),
    (30704, 'deluxe', 2, 4, 6),
    (30704, 'deluxe', 3, 7, 9),
    (30704, 'deluxe', 4, 10, 12),
    (30704, 'deluxe', 5, 13, 14),
    (30446, 'omnibus', 2, 4, 6),
    (30446, 'omnibus', 3, 7, 9),
    (30598, 'named:Master''s Edition', 1, 1, 5),
    (30598, 'named:Master''s Edition', 3, 11, 15),
    (30016, 'omnibus', 3, 7, 9),
    (30770, 'omnibus', 5, 13, 15),
    (30009, 'omnibus', 1, 1, 3),
    (30928, 'collector', 1, 1, 3),
    (30768, 'deluxe', 1, 1, 2)
)
update public.volumes v
set covers_from = f.covers_from, covers_to = f.covers_to, source = 'manual'
from fix f
join public.series s on s.anilist_id = f.anilist_id
where v.series_id = s.id
  and v.edition = f.edition
  and v.number = f.number
  and (v.covers_from is distinct from f.covers_from or v.covers_to is distinct from f.covers_to or v.source <> 'manual');
