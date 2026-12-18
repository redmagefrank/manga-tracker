-- Corrects collected books set wrong by 20261233600000 and earlier imports. Each ISBN was
-- checked against Open Library or the publisher's listing (Simon & Schuster). Rows are written
-- as entered by hand, so a refresh can't undo them. Nobody had marks on any of these. Safe to
-- run again.
--
-- Dragon Ball (AniList 30042) runs vols. 1-42 straight through. VIZ printed it in English as
-- Dragon Ball 1-16 and Dragon Ball Z 1-26, and its VIZBIG books (3 volumes a book) came in two
-- runs: Dragon Ball VIZBIG 1-5 (vols. 1-16, the last book holding 4) and Dragon Ball Z VIZBIG 1-9
-- (vols. 17-42, the last holding 2). 20261233600000 merged the two runs by book number, which
-- left the Dragon Ball Z books in the VIZBIG line, with Dragon Ball VIZBIG 5 in Z's slot 5, and
-- Dragon Ball VIZBIG 1-4 and Dragon Ball Z VIZBIG 5 missing. They become two lines again. Also,
-- the plain 3-in-1 line's books 3, 4 and 5 carried VIZBIG ISBNs (and one stray listing): they
-- get the 3-in-1 Edition's own.
--
-- Rurouni Kenshin (AniList 30022): VIZBIG 4-8 had no ISBN (their listings don't carry the
-- number, so the sweep couldn't find them; they're the five ISBNs between VIZBIG 3 and 9, all
-- "Vizbig ed." 2008-09). Both lines' last book holds vols. 25-28: the 3-in-1 said 33-36, from a
-- store calling it "4-in-1", and VIZBIG said 25-27.

update public.volumes v
set edition = 'named:Dragon Ball Z VIZBIG Edition'
from public.series s
where s.id = v.series_id
  and s.anilist_id = 30042
  and v.edition = 'named:VIZBIG Edition'
  and v.number <> 5
  and not exists (
    select 1 from public.volumes o
    where o.series_id = v.series_id and o.edition = 'named:Dragon Ball Z VIZBIG Edition' and o.number = v.number
  );

with fix (anilist_id, edition, number, isbn, covers_from, covers_to) as (
  values
    (30042, 'named:VIZBIG Edition', 1, '9781421520599', 1, 3),
    (30042, 'named:VIZBIG Edition', 2, '9781421520605', 4, 6),
    (30042, 'named:VIZBIG Edition', 3, '9781421520612', 7, 9),
    (30042, 'named:VIZBIG Edition', 4, '9781421520629', 10, 12),
    (30042, 'named:VIZBIG Edition', 5, '9781421520636', 13, 16),
    (30042, 'named:Dragon Ball Z VIZBIG Edition', 1, '9781421520643', 17, 19),
    (30042, 'named:Dragon Ball Z VIZBIG Edition', 2, '9781421520650', 20, 22),
    (30042, 'named:Dragon Ball Z VIZBIG Edition', 3, '9781421520667', 23, 25),
    (30042, 'named:Dragon Ball Z VIZBIG Edition', 4, '9781421520674', 26, 28),
    (30042, 'named:Dragon Ball Z VIZBIG Edition', 5, '9781421520681', 29, 31),
    (30042, 'named:Dragon Ball Z VIZBIG Edition', 6, '9781421520698', 32, 34),
    (30042, 'named:Dragon Ball Z VIZBIG Edition', 7, '9781421520704', 35, 37),
    (30042, 'named:Dragon Ball Z VIZBIG Edition', 8, '9781421520711', 38, 40),
    (30042, 'named:Dragon Ball Z VIZBIG Edition', 9, '9781421520728', 41, 42),
    (30042, 'omnibus', 3, '9781421555669', 7, 9),
    (30042, 'omnibus', 4, '9781421556123', 10, 12),
    (30042, 'omnibus', 5, '9781421564708', 13, 15),
    (30022, 'named:VIZBIG Edition', 4, '9781421520766', 10, 12),
    (30022, 'named:VIZBIG Edition', 5, '9781421520773', 13, 15),
    (30022, 'named:VIZBIG Edition', 6, '9781421520780', 16, 18),
    (30022, 'named:VIZBIG Edition', 7, '9781421520797', 19, 21),
    (30022, 'named:VIZBIG Edition', 8, '9781421520803', 22, 24),
    (30022, 'named:VIZBIG Edition', 9, '9781421520810', 25, 28),
    (30022, 'omnibus', 9, '9781421592534', 25, 28)
)
insert into public.volumes as v (series_id, edition, number, isbn, covers_from, covers_to, source)
select s.id, f.edition, f.number, f.isbn, f.covers_from, f.covers_to, 'manual'
from fix f
join public.series s on s.anilist_id = f.anilist_id
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn,
    covers_from = excluded.covers_from,
    covers_to = excluded.covers_to,
    source = 'manual',
    -- A changed ISBN brings its own cover and date.
    cover_url = case when v.isbn is distinct from excluded.isbn then null else v.cover_url end,
    cover_path = case when v.isbn is distinct from excluded.isbn then null else v.cover_path end,
    cover_link = case when v.isbn is distinct from excluded.isbn then null else v.cover_link end,
    cover_checked_at = case when v.isbn is distinct from excluded.isbn then null else v.cover_checked_at end,
    release_date = case when v.isbn is distinct from excluded.isbn then null else v.release_date end;
