-- Which single volumes each collected book holds, for the books Needs attention still listed as
-- "Not known which volumes are inside the collected books" after PR 36 and PR 43. Same approach:
-- every range below is stated by a source, book by book, and entered as by hand so a refresh
-- can't change it. Sources are the publisher or its distributor where one says it ("Collects
-- volumes 20-22", "Includes Witch Hat Atelier Vols. 4-6"), then Anime News Network's release
-- pages, the author's own site (Cirque Du Freak) and Wikipedia's volume lists where no publisher
-- page names the volumes. Two books are set by elimination and say so below: every other book
-- of their line is stated, and only those volumes are left. Sources, book by book, are in the PR.
--
-- Two books split a volume between them, and both sources say so: Angelic Layer's Dark Horse
-- omnibuses (chapters 1-20, vols. 1-3; chapters 21-40, vols. 3-5) and Hellsing Deluxe 2 and 3
-- (vols. 5-8 and 8-10). Each book is given every volume it holds part of.
--
-- Only books already in the catalogue are changed (none is added) and nobody's marks are
-- touched. Battle Angel Alita Deluxe 2 had no ISBN and gets the one Kodansha lists. Safe to run
-- again.
with fix (anilist_id, edition, number, covers_from, covers_to) as (
  values
    -- Angelic Layer omnibus (Dark Horse; Wikipedia, citing Dark Horse)
    (30080, 'omnibus', 1, 1, 3),
    (30080, 'omnibus', 2, 3, 5),
    -- Battle Angel Alita Deluxe (Kodansha titles: "Deluxe 3 (Contains Vol. 5-6)")
    (30768, 'deluxe', 2, 3, 4),
    (30768, 'deluxe', 3, 5, 6),
    (30768, 'deluxe', 4, 7, 8),
    -- Battle Angel Alita: Last Order omnibus 1 (ANN: "Collects Vol. 1, 2 & 3")
    (30770, 'omnibus', 1, 1, 3),
    -- Blade of the Immortal omnibus (Dark Horse); 9 by elimination between 8 and 10 (29-31)
    (30658, 'omnibus', 6, 16, 19),
    (30658, 'omnibus', 7, 20, 22),
    (30658, 'omnibus', 8, 23, 25),
    (30658, 'omnibus', 9, 26, 28),
    -- Cardcaptor Sakura omnibus (Dark Horse; Wikipedia, citing Dark Horse)
    (30106, 'omnibus', 1, 1, 3),
    (30106, 'omnibus', 2, 4, 6),
    (30106, 'omnibus', 3, 7, 9),
    (30106, 'omnibus', 4, 10, 12),
    -- Cirque Du Freak omnibus (Yen Press; darrenshan.com: "collects Books 3 and 4")
    (36140, 'omnibus', 1, 1, 2),
    (36140, 'omnibus', 2, 3, 4),
    (36140, 'omnibus', 3, 5, 6),
    (36140, 'omnibus', 4, 7, 8),
    (36140, 'omnibus', 5, 9, 10),
    (36140, 'omnibus', 6, 11, 12),
    -- Dance in the Vampire Bund omnibus (Seven Seas; ANN and the publisher's text)
    (37627, 'omnibus', 1, 1, 3),
    (37627, 'omnibus', 2, 4, 6),
    (37627, 'omnibus', 3, 7, 9),
    (37627, 'omnibus', 4, 10, 12),
    (37627, 'omnibus', 5, 13, 14),
    -- Drifters omnibus (Dark Horse: "the first three Drifters volumes", "volumes 4, 5 and 6")
    (43801, 'omnibus', 1, 1, 3),
    (43801, 'omnibus', 2, 4, 6),
    -- Firefighter! Daigo: these are single volumes ("Vol. 1 (Special Edition)")
    (35711, 'collector', 1, 1, 1),
    (35711, 'collector', 3, 3, 3),
    -- Genshiken omnibus (Kodansha; ANN for 1-2, Wikipedia for 3)
    (30348, 'omnibus', 1, 1, 3),
    (30348, 'omnibus', 2, 4, 6),
    (30348, 'omnibus', 3, 7, 9),
    -- Hayate X Blade omnibus (Seven Seas; ANN)
    (34145, 'omnibus', 1, 1, 3),
    (34145, 'omnibus', 2, 4, 6),
    -- Hellsing Deluxe (Dark Horse: "chapters 63-88 from Hellsing volumes 8-10")
    (30267, 'deluxe', 1, 1, 4),
    (30267, 'deluxe', 2, 5, 8),
    (30267, 'deluxe', 3, 8, 10),
    -- Pokémon Adventures Collector's Edition (VIZ: "Collects the original volumes 4, 5 & 6")
    (30928, 'collector', 2, 4, 6),
    (30928, 'collector', 3, 7, 9),
    (30928, 'collector', 4, 10, 12),
    (30928, 'collector', 5, 13, 15),
    (30928, 'collector', 6, 16, 18),
    (30928, 'collector', 7, 19, 21),
    (30928, 'collector', 8, 22, 24),
    (30928, 'collector', 9, 25, 27),
    (30928, 'collector', 10, 28, 29),
    -- Trigun Maximum omnibus (Dark Horse and ANN)
    (30704, 'omnibus', 1, 1, 3),
    (30704, 'omnibus', 2, 4, 6),
    (30704, 'omnibus', 3, 7, 9),
    (30704, 'omnibus', 4, 10, 12),
    (30704, 'omnibus', 5, 13, 14),
    -- Tsubasa omnibus (Kodansha via ANN and Penguin Random House)
    (30009, 'omnibus', 2, 4, 6),
    (30009, 'omnibus', 3, 7, 9),
    (30009, 'omnibus', 4, 10, 12),
    (30009, 'omnibus', 5, 13, 15),
    (30009, 'omnibus', 6, 16, 18),
    (30009, 'omnibus', 7, 19, 21),
    (30009, 'omnibus', 8, 22, 24),
    (30009, 'omnibus', 9, 25, 26),
    (30009, 'omnibus', 10, 27, 28),
    -- Twinkle Stars omnibus (Yen Press; Wikipedia's volume list)
    (31660, 'omnibus', 1, 1, 2),
    (31660, 'omnibus', 2, 3, 4),
    (31660, 'omnibus', 3, 5, 6),
    (31660, 'omnibus', 4, 7, 8),
    (31660, 'omnibus', 5, 9, 11),
    -- Witch Hat Atelier Grimoire Edition (Kodansha: "Includes Witch Hat Atelier Vols. 4-6")
    (98263, 'named:Grimoire Edition', 1, 1, 3),
    (98263, 'named:Grimoire Edition', 2, 4, 6),
    -- xxxHOLiC omnibus (Kodansha via ANN: "Collects volumes 16-17")
    (30010, 'omnibus', 1, 1, 3),
    (30010, 'omnibus', 2, 4, 6),
    (30010, 'omnibus', 3, 7, 9),
    (30010, 'omnibus', 4, 10, 12),
    (30010, 'omnibus', 5, 13, 15),
    (30010, 'omnibus', 6, 16, 17),
    (30010, 'omnibus', 7, 18, 19),
    -- Yellow omnibus (DMP: book 2 is "the final two full volumes"; book 1 by elimination)
    (30767, 'omnibus', 1, 1, 2),
    (30767, 'omnibus', 2, 3, 4)
)
update public.volumes v
set covers_from = f.covers_from, covers_to = f.covers_to, source = 'manual'
from fix f
join public.series s on s.anilist_id = f.anilist_id
where v.series_id = s.id
  and v.edition = f.edition
  and v.number = f.number
  and (v.covers_from is distinct from f.covers_from or v.covers_to is distinct from f.covers_to or v.source <> 'manual');

-- Battle Angel Alita Deluxe 2 had no ISBN: "Battle Angel Alita Deluxe 2 (Contains Vol. 3-4)".
update public.volumes v
set isbn = '9781632365996'
from public.series s
where s.anilist_id = 30768 and v.series_id = s.id
  and v.edition = 'deluxe' and v.number = 2 and v.isbn is null
  and not exists (select 1 from public.volumes o where o.series_id = s.id and o.isbn = '9781632365996');

-- Look at these series again soon, so Needs attention catches up.
update public.series s
set health_requested_at = now()
where s.anilist_id in (
  30080, 30768, 30770, 30658, 30106, 36140, 37627, 43801, 35711, 30348, 34145, 30267,
  30928, 30704, 30009, 31660, 98263, 30010, 30767
);
