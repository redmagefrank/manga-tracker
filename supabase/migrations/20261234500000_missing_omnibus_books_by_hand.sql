-- Collected books Needs attention listed as missing ("Missing omnibus books for ..."), filled in
-- from the publisher or its distributor: Simon & Schuster for VIZ, Penguin Random House and
-- kodansha.us for Kodansha and Dark Horse, Anime News Network and Open Library where no
-- publisher page was found (Kizuna, from Digital Manga, which is out of business). Only what a
-- source states is entered: a book's volumes are set only where its title or description says
-- them ("Includes vols. 25, 26 & 27"), and a date only where a US listing gives one. Every row is
-- entered as by hand, so the sweep can't change it. Sources, book by book, are in the PR.
--
-- Not filled, because no such book was printed (or isn't yet): Fairy Tail Omnibus 4 and later
-- (Kodansha has published 3), Fairy Tail Master's Edition 6 and later (the line stopped at 5),
-- Negima! Omnibus 10-12 (digital only; print stopped at 9) and One Piece Omnibus 38 (not
-- announced; 37 is out in early 2027). Those warnings stay until the check learns a line can end.
--
-- Vagabond's VIZBIG Edition 3, 6 and 10 carried ISBNs from marketplace listings ("Generic",
-- "Spiral-Bound") that VIZ never used; they get the ISBNs Simon & Schuster lists for them.
--
-- Negima! had a second, empty copy of its omnibus line ("Negima Magister Negi Magi Omnibus"),
-- whose three books with ISBNs repeat the omnibus line's. Its rows go, unless someone marked one.
--
-- Nobody's marks are touched. Safe to run again.
insert into public.volumes as v (series_id, edition, number, isbn, covers_from, covers_to, release_date, source)
select b.series_id::uuid, b.edition, b.number, b.isbn, b.covers_from, b.covers_to, b.release_date, 'manual'
from (values
    -- D.Gray-man (3-in-1 Edition)
    ('fde1d43f-5174-420b-82d3-0d74d4e38fc5', 'omnibus', 9, '9781974749423', 25, 27, date '2024-12-10'),
    -- Fairy Tail Master's Edition (Kodansha): "An oversized collection of volumes 16-20"
    ('2ea7e342-330b-44d4-b1ea-392f302773ab', 'named:Master''s Edition', 4, '9781632363374', 16, 20, date '2017-08-15'),
    ('2ea7e342-330b-44d4-b1ea-392f302773ab', 'named:Master''s Edition', 5, '9781632364777', 21, 25, date '2017-10-31'),
    -- Genshiken Omnibus (Kodansha)
    ('43bcbdc1-4df4-4b1e-b565-1ede830b0f66', 'omnibus', 2, '9781935429371', null, null, date '2012-09-18'),
    -- Lone Wolf and Cub Omnibus (Dark Horse)
    ('8c0e7444-d4b6-463d-9a6a-5c8345d82572', 'omnibus', 3, '9781616552008', null, null, date '2013-11-26'),
    ('8c0e7444-d4b6-463d-9a6a-5c8345d82572', 'omnibus', 4, '9781616553920', null, null, date '2014-05-20'),
    -- Love Hina Omnibus (Kodansha)
    ('d4ecba13-3eeb-47cc-888b-cfe15b24f502', 'omnibus', 1, '9781935429470', null, null, date '2011-10-25'),
    -- Negima! Omnibus (Kodansha)
    ('cca39f05-ed15-41f8-a0a3-7fd283d51c84', 'omnibus', 7, '9781612629995', 19, 21, date '2013-06-25'),
    -- Red River (3-in-1 Edition; book 9 is a 4-in-1)
    ('bf151d95-0e5a-46aa-b16a-69794e0bf815', 'omnibus', 4, '9781974755233', 10, 12, date '2025-07-15'),
    ('bf151d95-0e5a-46aa-b16a-69794e0bf815', 'omnibus', 6, '9781974762408', 16, 18, date '2026-01-20'),
    ('bf151d95-0e5a-46aa-b16a-69794e0bf815', 'omnibus', 8, '9781974764983', 22, 24, date '2026-07-21'),
    ('bf151d95-0e5a-46aa-b16a-69794e0bf815', 'omnibus', 9, '9781974765478', 25, 28, date '2026-10-20'),
    -- Shaman King Omnibus (Kodansha)
    ('62afe082-74d3-4c4c-bb9d-ac563e9d1ccc', 'omnibus', 9, '9781646513895', 25, 27, date '2022-06-07'),
    -- Silent Möbius: Complete Edition (Udon)
    ('8fa22e4e-f2a9-4895-a234-6e6a347bd90c', 'complete', 1, '9781897376218', null, null, date '2009-09-01'),
    -- Sweet Blue Flowers (VIZ)
    ('aa1a3fc2-461d-4c27-9b76-2902155a046f', 'omnibus', 4, '9781421593012', null, null, date '2018-06-19'),
    -- Vagabond (VIZBIG Edition): "Three volumes in one!"
    ('72043929-f252-4e3a-8988-98045d5f9e0b', 'named:VIZBIG Edition', 1, '9781421520544', 1, 3, date '2008-09-16'),
    ('72043929-f252-4e3a-8988-98045d5f9e0b', 'named:VIZBIG Edition', 2, '9781421522449', 4, 6, date '2008-12-16'),
    ('72043929-f252-4e3a-8988-98045d5f9e0b', 'named:VIZBIG Edition', 3, '9781421522456', 7, 9, date '2009-04-21'),
    ('72043929-f252-4e3a-8988-98045d5f9e0b', 'named:VIZBIG Edition', 4, '9781421522463', 10, 12, date '2009-07-21'),
    ('72043929-f252-4e3a-8988-98045d5f9e0b', 'named:VIZBIG Edition', 5, '9781421522470', 13, 15, date '2009-10-20'),
    ('72043929-f252-4e3a-8988-98045d5f9e0b', 'named:VIZBIG Edition', 6, '9781421522807', 16, 18, date '2010-01-19'),
    ('72043929-f252-4e3a-8988-98045d5f9e0b', 'named:VIZBIG Edition', 7, '9781421522814', 19, 21, date '2010-04-20'),
    ('72043929-f252-4e3a-8988-98045d5f9e0b', 'named:VIZBIG Edition', 8, '9781421522821', 22, 24, date '2010-07-20'),
    ('72043929-f252-4e3a-8988-98045d5f9e0b', 'named:VIZBIG Edition', 9, '9781421523132', 25, 27, date '2010-11-16'),
    ('72043929-f252-4e3a-8988-98045d5f9e0b', 'named:VIZBIG Edition', 10, '9781421529158', 28, 30, date '2011-07-19'),
    ('72043929-f252-4e3a-8988-98045d5f9e0b', 'named:VIZBIG Edition', 11, '9781421549293', 31, 33, date '2012-12-18'),
    ('72043929-f252-4e3a-8988-98045d5f9e0b', 'named:VIZBIG Edition', 12, '9781421573342', 34, 36, date '2015-04-21'),
    -- Yu-Gi-Oh! (3-in-1 Edition; book 13 is a 2-in-1)
    ('9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'omnibus', 1, '9781421579245', 1, 3, date '2015-02-03'),
    ('9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'omnibus', 2, '9781421579252', 4, 6, date '2015-05-05'),
    ('9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'omnibus', 3, '9781421579269', 7, 9, date '2015-08-04'),
    ('9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'omnibus', 4, '9781421579276', 10, 12, date '2015-11-03'),
    ('9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'omnibus', 5, '9781421579283', 13, 15, date '2016-02-02'),
    ('9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'omnibus', 6, '9781421579290', 16, 18, date '2016-05-03'),
    ('9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'omnibus', 12, '9781421579351', 34, 36, date '2017-11-07'),
    ('9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'omnibus', 13, '9781421579368', 37, 38, date '2018-02-06'),
    -- Kizuna Deluxe Edition (Digital Manga)
    ('ce62cb76-d41e-476a-be15-e2821d03985c', 'deluxe', 1, '9781569701775', null, null, date '2010-10-13'),
    ('ce62cb76-d41e-476a-be15-e2821d03985c', 'deluxe', 2, '9781569701782', null, null, date '2011-02-15')
) as b(series_id, edition, number, isbn, covers_from, covers_to, release_date)
join public.series s on s.id = b.series_id::uuid
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn,
    covers_from = coalesce(excluded.covers_from, v.covers_from),
    covers_to = coalesce(excluded.covers_to, v.covers_to),
    release_date = excluded.release_date,
    source = 'manual';

delete from public.volumes v
where v.series_id = 'cca39f05-ed15-41f8-a0a3-7fd283d51c84'
  and v.edition = 'named:Negima Magister Negi Magi Omnibus'
  and v.source <> 'manual'
  and not exists (select 1 from public.user_volumes uv where uv.volume_id = v.id);

-- Look at these series again soon, so Needs attention catches up.
update public.series s
set health_requested_at = now()
where s.id in (
  'fde1d43f-5174-420b-82d3-0d74d4e38fc5', '43bcbdc1-4df4-4b1e-b565-1ede830b0f66',
  '2ea7e342-330b-44d4-b1ea-392f302773ab', '8c0e7444-d4b6-463d-9a6a-5c8345d82572', 'd4ecba13-3eeb-47cc-888b-cfe15b24f502',
  'cca39f05-ed15-41f8-a0a3-7fd283d51c84', 'bf151d95-0e5a-46aa-b16a-69794e0bf815',
  '62afe082-74d3-4c4c-bb9d-ac563e9d1ccc', '8fa22e4e-f2a9-4895-a234-6e6a347bd90c',
  'aa1a3fc2-461d-4c27-9b76-2902155a046f', '72043929-f252-4e3a-8988-98045d5f9e0b',
  '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'ce62cb76-d41e-476a-be15-e2821d03985c'
);
