-- "ISBN from a different publisher than the volumes around it" (Dec 21): each flagged book, and
-- the series around it, checked by hand against Wikipedia's volume lists, Open Library and Google
-- Books' record for each ISBN (which says when an ISBN is the ebook). Many flags were ebook ISBNs
-- (Seven Seas and Yen Press give ebooks their own numbers), and four series held another book
-- altogether: Mushoku Tensei and Overlord held the light novels (Overlord's as audiobooks),
-- Vampire Hunter D held Dark Horse's novels after the 8 manga volumes, Negima!? Neo held the
-- main Negima! series, and Pokémon Adventures: Black & White held the small "Pokémon Black and
-- White" books from vol. 10 on. Every replacement below was checked as a printed book.
-- Readers' marks stay on their volume: rows are updated in place, never replaced, and rows
-- anyone marked or entered by hand are never removed.

-- 1. Wrong books replaced (or empty ones filled) with the printed book.
with fix (series_id, edition, number, isbn) as (
  values
    ('b1709da6-1495-4c64-80bf-79033b76138d'::uuid, 'standard', 1, '9780316378611'),  -- Ani-Imo 1: Yen Press print (was empty)
    ('b1709da6-1495-4c64-80bf-79033b76138d'::uuid, 'standard', 3, '9780316380461'),  -- Ani-Imo 3: Yen Press print (was the ebook)
    ('c9b74e25-2249-4be5-8b93-0ad1973a7d84'::uuid, 'standard', 2, '9781638589570'),  -- Crossplay Love 2: print (was the ebook)
    ('c9b74e25-2249-4be5-8b93-0ad1973a7d84'::uuid, 'standard', 8, '9798888433461'),  -- Crossplay Love 8: print (was the ebook)
    ('c9b74e25-2249-4be5-8b93-0ad1973a7d84'::uuid, 'standard', 10, '9798891600409'),  -- Crossplay Love 10: print (was the ebook)
    ('c9b74e25-2249-4be5-8b93-0ad1973a7d84'::uuid, 'standard', 11, '9798891607453'),  -- Crossplay Love 11: print (was the ebook)
    ('a467b9ef-d87c-4e20-9dbf-2962ee59155e'::uuid, 'standard', 2, '9798891609235'),  -- Glasses With a Chance of Delinquent 2: print (was empty)
    ('a467b9ef-d87c-4e20-9dbf-2962ee59155e'::uuid, 'standard', 8, '9798895617809'),  -- Glasses With a Chance of Delinquent 8: print (was the ebook)
    ('6c498af6-2f1d-4bfe-a1b4-34a8095199d3'::uuid, 'standard', 1, '9788952744876'),  -- Goong 1: Ice Kunion/Yen print (was the 2013 ebook)
    ('6c498af6-2f1d-4bfe-a1b4-34a8095199d3'::uuid, 'standard', 3, '9780759528727'),  -- Goong 3: Yen Press print (was the 2013 ebook)
    ('6c498af6-2f1d-4bfe-a1b4-34a8095199d3'::uuid, 'standard', 4, '9780759528734'),  -- Goong 4: Yen Press print (was the 2013 ebook)
    ('6c498af6-2f1d-4bfe-a1b4-34a8095199d3'::uuid, 'standard', 5, '9780759531239'),  -- Goong 5: Yen Press print (was the 2013 ebook)
    ('6c498af6-2f1d-4bfe-a1b4-34a8095199d3'::uuid, 'standard', 7, '9780759531512'),  -- Goong 7: Yen Press print (was the 2013 ebook)
    ('6c498af6-2f1d-4bfe-a1b4-34a8095199d3'::uuid, 'standard', 8, '9780759531529'),  -- Goong 8: Yen Press print (was the 2013 ebook)
    ('ed296cc7-09cf-46fd-8bca-c3ab54458b69'::uuid, 'standard', 1, '9780316336666'),  -- He's My Only Vampire 1
    ('ed296cc7-09cf-46fd-8bca-c3ab54458b69'::uuid, 'standard', 2, '9780316382717'),  -- He's My Only Vampire 2
    ('ed296cc7-09cf-46fd-8bca-c3ab54458b69'::uuid, 'standard', 3, '9780316260558'),  -- He's My Only Vampire 3
    ('ed296cc7-09cf-46fd-8bca-c3ab54458b69'::uuid, 'standard', 4, '9780316261685'),  -- He's My Only Vampire 4
    ('ed296cc7-09cf-46fd-8bca-c3ab54458b69'::uuid, 'standard', 5, '9780316302197'),  -- He's My Only Vampire 5
    ('ed296cc7-09cf-46fd-8bca-c3ab54458b69'::uuid, 'standard', 8, '9780316345835'),  -- He's My Only Vampire 8
    ('ed296cc7-09cf-46fd-8bca-c3ab54458b69'::uuid, 'standard', 9, '9780316345842'),  -- He's My Only Vampire 9
    ('536efc05-e313-4da2-afb6-70fbe71d4d04'::uuid, 'standard', 4, '9781626923423'),  -- Mushoku Tensei (manga) 4
    ('536efc05-e313-4da2-afb6-70fbe71d4d04'::uuid, 'standard', 5, '9781626924543'),  -- Mushoku Tensei (manga) 5
    ('536efc05-e313-4da2-afb6-70fbe71d4d04'::uuid, 'standard', 7, '9781626927230'),  -- Mushoku Tensei (manga) 7
    ('536efc05-e313-4da2-afb6-70fbe71d4d04'::uuid, 'standard', 8, '9781626929456'),  -- Mushoku Tensei (manga) 8
    ('536efc05-e313-4da2-afb6-70fbe71d4d04'::uuid, 'standard', 13, '9781648272837'),  -- Mushoku Tensei (manga) 13
    ('536efc05-e313-4da2-afb6-70fbe71d4d04'::uuid, 'standard', 15, '9781638586081'),  -- Mushoku Tensei (manga) 15
    ('536efc05-e313-4da2-afb6-70fbe71d4d04'::uuid, 'standard', 16, '9781685794729'),  -- Mushoku Tensei (manga) 16
    ('536efc05-e313-4da2-afb6-70fbe71d4d04'::uuid, 'standard', 18, '9798888433737'),  -- Mushoku Tensei (manga) 18
    ('536efc05-e313-4da2-afb6-70fbe71d4d04'::uuid, 'standard', 19, '9798891601932'),  -- Mushoku Tensei (manga) 19
    ('536efc05-e313-4da2-afb6-70fbe71d4d04'::uuid, 'standard', 20, '9798891608825'),  -- Mushoku Tensei (manga) 20
    ('536efc05-e313-4da2-afb6-70fbe71d4d04'::uuid, 'standard', 21, '9798893739138'),  -- Mushoku Tensei (manga) 21
    ('536efc05-e313-4da2-afb6-70fbe71d4d04'::uuid, 'standard', 22, '9798895619964'),  -- Mushoku Tensei (manga) 22
    ('536efc05-e313-4da2-afb6-70fbe71d4d04'::uuid, 'standard', 23, '9798897658619'),  -- Mushoku Tensei (manga) 23
    ('536efc05-e313-4da2-afb6-70fbe71d4d04'::uuid, 'standard', 24, '9798898632090'),  -- Mushoku Tensei (manga) 24
    ('baedd092-e353-439a-985e-37e50ebc04bb'::uuid, 'standard', 1, '9780316272278'),  -- Overlord (manga) 1
    ('baedd092-e353-439a-985e-37e50ebc04bb'::uuid, 'standard', 2, '9780316397667'),  -- Overlord (manga) 2
    ('baedd092-e353-439a-985e-37e50ebc04bb'::uuid, 'standard', 3, '9780316434256'),  -- Overlord (manga) 3
    ('baedd092-e353-439a-985e-37e50ebc04bb'::uuid, 'standard', 4, '9780316476430'),  -- Overlord (manga) 4
    ('baedd092-e353-439a-985e-37e50ebc04bb'::uuid, 'standard', 6, '9780316517270'),  -- Overlord (manga) 6
    ('baedd092-e353-439a-985e-37e50ebc04bb'::uuid, 'standard', 7, '9781975353353'),  -- Overlord (manga) 7
    ('baedd092-e353-439a-985e-37e50ebc04bb'::uuid, 'standard', 8, '9781975328139'),  -- Overlord (manga) 8
    ('baedd092-e353-439a-985e-37e50ebc04bb'::uuid, 'standard', 9, '9781975382827'),  -- Overlord (manga) 9
    ('baedd092-e353-439a-985e-37e50ebc04bb'::uuid, 'standard', 10, '9781975357399'),  -- Overlord (manga) 10
    ('baedd092-e353-439a-985e-37e50ebc04bb'::uuid, 'standard', 11, '9781975332303'),  -- Overlord (manga) 11
    ('baedd092-e353-439a-985e-37e50ebc04bb'::uuid, 'standard', 12, '9781975312961'),  -- Overlord (manga) 12
    ('baedd092-e353-439a-985e-37e50ebc04bb'::uuid, 'standard', 14, '9781975323356'),  -- Overlord (manga) 14
    ('baedd092-e353-439a-985e-37e50ebc04bb'::uuid, 'standard', 15, '9781975344856'),  -- Overlord (manga) 15
    ('8536cf83-01c2-4d34-9550-fb1cd040968e'::uuid, 'standard', 15, '9781648272721'),  -- The Ancient Magus' Bride 15: print (was the ebook)
    ('8536cf83-01c2-4d34-9550-fb1cd040968e'::uuid, 'standard', 18, '9781685795771'),  -- The Ancient Magus' Bride 18: print (was the ebook)
    ('8536cf83-01c2-4d34-9550-fb1cd040968e'::uuid, 'standard', 19, '9798888430521'),  -- The Ancient Magus' Bride 19: print (was the ebook)
    ('8536cf83-01c2-4d34-9550-fb1cd040968e'::uuid, 'standard', 21, '9798895611104'),  -- The Ancient Magus' Bride 21: print (was the ebook)
    ('8536cf83-01c2-4d34-9550-fb1cd040968e'::uuid, 'standard', 22, '9798895617182'),  -- The Ancient Magus' Bride 22: print (was the ebook)
    ('eed76347-c917-44e1-a358-efda3186e8a8'::uuid, 'standard', 1, '9781645056379'),  -- Dororo and Hyakkimaru 1: print (was the ebook)
    ('eed76347-c917-44e1-a358-efda3186e8a8'::uuid, 'standard', 4, '9781648273506'),  -- Dororo and Hyakkimaru 4: print (was the ebook)
    ('eed76347-c917-44e1-a358-efda3186e8a8'::uuid, 'standard', 5, '9781638582380'),  -- Dororo and Hyakkimaru 5: print (was the ebook)
    ('eed76347-c917-44e1-a358-efda3186e8a8'::uuid, 'standard', 6, '9781638588474'),  -- Dororo and Hyakkimaru 6: print (was the ebook)
    ('eed76347-c917-44e1-a358-efda3186e8a8'::uuid, 'standard', 7, '9798888430170'),  -- Dororo and Hyakkimaru 7: print (was the ebook)
    ('eed76347-c917-44e1-a358-efda3186e8a8'::uuid, 'standard', 8, '9798888433959'),  -- Dororo and Hyakkimaru 8: print (was the ebook)
    ('eed76347-c917-44e1-a358-efda3186e8a8'::uuid, 'standard', 9, '9798891609099'),  -- Dororo and Hyakkimaru 9: print (was the ebook)
    ('eed76347-c917-44e1-a358-efda3186e8a8'::uuid, 'standard', 11, '9798895612774'),  -- Dororo and Hyakkimaru 11: print (was the ebook)
    ('eed76347-c917-44e1-a358-efda3186e8a8'::uuid, 'standard', 12, '9798897655502'),  -- Dororo and Hyakkimaru 12: print (was the ebook)
    ('2f832efc-1af4-4095-bae7-2672d33755a5'::uuid, 'standard', 1, '9781421582511'),  -- YO-KAI WATCH 1: VIZ (was empty)
    ('2f832efc-1af4-4095-bae7-2672d33755a5'::uuid, 'standard', 4, '9781421582740'),  -- YO-KAI WATCH 4: VIZ (was empty)
    ('2f832efc-1af4-4095-bae7-2672d33755a5'::uuid, 'standard', 6, '9781421592176'),  -- YO-KAI WATCH 6: VIZ (was empty)
    ('2f832efc-1af4-4095-bae7-2672d33755a5'::uuid, 'standard', 7, '9781421592183'),  -- YO-KAI WATCH 7: VIZ (was empty)
    ('2f832efc-1af4-4095-bae7-2672d33755a5'::uuid, 'standard', 8, '9781421596914'),  -- YO-KAI WATCH 8: VIZ (was empty)
    ('2f832efc-1af4-4095-bae7-2672d33755a5'::uuid, 'standard', 9, '9781421597539'),  -- YO-KAI WATCH 9: VIZ (was empty)
    ('2f832efc-1af4-4095-bae7-2672d33755a5'::uuid, 'standard', 15, '9781974706082'),  -- YO-KAI WATCH 15: VIZ (was a library rebind)
    ('2f832efc-1af4-4095-bae7-2672d33755a5'::uuid, 'standard', 17, '9781974718818'),  -- YO-KAI WATCH 17: VIZ (was a library rebind)
    ('abe4f9de-9857-476b-9c6a-d2fef6998f9a'::uuid, 'standard', 3, '9781569707883'),  -- Vampire Hunter D (manga) 3: Digital Manga Publishing (was a novel)
    ('abe4f9de-9857-476b-9c6a-d2fef6998f9a'::uuid, 'standard', 5, '9781569707906'),  -- Vampire Hunter D (manga) 5: Digital Manga Publishing (was a novel)
    ('abe4f9de-9857-476b-9c6a-d2fef6998f9a'::uuid, 'standard', 6, '9781569707913'),  -- Vampire Hunter D (manga) 6: Digital Manga Publishing (was a novel)
    ('abe4f9de-9857-476b-9c6a-d2fef6998f9a'::uuid, 'standard', 7, '9781569702765'),  -- Vampire Hunter D (manga) 7: Digital Manga Publishing (was a novel)
    ('abe4f9de-9857-476b-9c6a-d2fef6998f9a'::uuid, 'standard', 8, '9781569703267'),  -- Vampire Hunter D (manga) 8: Digital Manga Publishing (was a novel)
    ('df5309c3-07f2-424d-aa4b-520aec8c0b2b'::uuid, 'standard', 1, '9780345509987'),  -- Negima!? Neo 1: Del Rey (held Neo 2's book)
    ('df5309c3-07f2-424d-aa4b-520aec8c0b2b'::uuid, 'standard', 2, '9780345510174'),  -- Negima!? Neo 2: Del Rey (already right; now set by hand)
    ('df5309c3-07f2-424d-aa4b-520aec8c0b2b'::uuid, 'standard', 6, '9780345520593'),  -- Negima!? Neo 6: Del Rey (already right; now set by hand)
    ('df5309c3-07f2-424d-aa4b-520aec8c0b2b'::uuid, 'standard', 7, '9781935429609'),  -- Negima!? Neo 7: Kodansha Comics print (was the 2013 ebook)
    ('8fa22e4e-f2a9-4895-a234-6e6a347bd90c'::uuid, 'standard', 2, '9781569313671'),  -- Silent Möbius 2: VIZ Vol. 2 (was the Udon Complete Edition book)
    ('bd29fb32-c057-4d96-a557-74b97ae347d0'::uuid, 'standard', 4, '9781593070939')  -- Hellboy 4: "The Right Hand of Doom" (was the Library Edition hardcover)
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

-- 2. Negima!? Neo vols. 3-5 held the main series' books; no source for Del Rey's Neo 3-5 was
--    found, so they're emptied for the sweep to look up again.
update public.volumes
set isbn = null, release_date = null, date_approximate = false, source = 'inferred',
    cover_url = null, cover_path = null, cover_link = null, cover_checked_at = null
where series_id = 'df5309c3-07f2-424d-aa4b-520aec8c0b2b' and edition = 'standard' and number between 3 and 5
  and source <> 'manual';

-- 3. Volumes that don't exist as printed books of the series, where nobody marked them:
--    Negima!? Neo has 7 volumes (8-38 were Negima! books), the Vampire Hunter D manga 8 (9-30
--    were the novels), the Mushoku Tensei manga 24 so far (25-26 were the light novels), and
--    Pokémon Adventures: Black & White 9 (10 on were "Pokémon Black and White").
delete from public.volumes v
where v.edition = 'standard'
  and ((v.series_id = 'df5309c3-07f2-424d-aa4b-520aec8c0b2b' and v.number > 7)
    or (v.series_id = 'abe4f9de-9857-476b-9c6a-d2fef6998f9a' and v.number > 8)
    or (v.series_id = '536efc05-e313-4da2-afb6-70fbe71d4d04' and v.number > 24)
    or (v.series_id = '9804890f-6804-4603-b11b-c96cb36aeb32' and v.number > 9))
  and v.source <> 'manual'
  and not exists (select 1 from public.user_volumes uv where uv.volume_id = v.id);

-- 4. Books confirmed as right (another printing of the same volume by the same publisher, or a
--    print book on a newer publisher prefix) are kept as entered so the check stops flagging them:
--    X 9-11 (VIZ's first and second printings), Steam Detectives 5-6 (VIZ), The Heroic Legend
--    of Arslan 16 (Kodansha print), Glasses With a Chance of Delinquent 5 (Seven Seas print),
--    Overlord 5 (Yen Press print), Goong 2 and 6 (Yen Press print).
update public.volumes v
set source = 'manual'
from (values
  ('fe154adf-ebb4-4f17-ba38-932b86f7e8cd'::uuid, 9),
  ('fe154adf-ebb4-4f17-ba38-932b86f7e8cd'::uuid, 10),
  ('fe154adf-ebb4-4f17-ba38-932b86f7e8cd'::uuid, 11),
  ('78c46116-1da6-4d28-a0d7-cad0cde7c6ac'::uuid, 5),
  ('78c46116-1da6-4d28-a0d7-cad0cde7c6ac'::uuid, 6),
  ('182ddf4d-97e8-41ba-8d18-663670ae6eea'::uuid, 16),
  ('a467b9ef-d87c-4e20-9dbf-2962ee59155e'::uuid, 5),
  ('baedd092-e353-439a-985e-37e50ebc04bb'::uuid, 5),
  ('6c498af6-2f1d-4bfe-a1b4-34a8095199d3'::uuid, 2),
  ('6c498af6-2f1d-4bfe-a1b4-34a8095199d3'::uuid, 6)
) as k(series_id, number)
where v.series_id = k.series_id and v.edition = 'standard' and v.number = k.number and v.isbn is not null;

-- 5. Collected books from the PR 44 leftovers.
--    Planetes Deluxe Edition Book 1 had no ISBN (Dark Horse's listing on ANN gives it).
insert into public.volumes as v (series_id, edition, number, isbn, source)
values ('3dc7745d-8890-4743-9e73-7b538dd3c60c', 'deluxe', 1, '9781506750149', 'manual')
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn, source = 'manual', cover_url = null, cover_path = null, cover_link = null,
    cover_checked_at = null, release_date = null
where v.isbn is distinct from excluded.isbn;

--    Chobits 20th Anniversary Edition 1-4 were saved as holding one volume each, which made
--    owning one mark that single owned. They are 300-350-page hardcovers over eight volumes and
--    no listing says which volumes each holds, so the ranges are cleared.
update public.volumes
set covers_from = null, covers_to = null
where series_id = '6cd84f4a-d9bc-4341-a40d-b41d1d29219d' and edition = 'special'
  and source <> 'manual' and covers_from = number and covers_to = number;

--    Contents from Frank (Dec 21): Love Hina's five omnibuses are 3-in-1s, the last a 2-in-1
--    (4 and 5 added: Kodansha Comics, checked as print); RG Veda's three Dark Horse books are
--    3-in-1s over its ten volumes, the last also holding vol. 10 ("collects the entire story").
with books (series_id, edition, number, isbn, covers_from, covers_to) as (
  values
    ('d4ecba13-3eeb-47cc-888b-cfe15b24f502'::uuid, 'omnibus', 1, '9781935429470', 1, 3),
    ('d4ecba13-3eeb-47cc-888b-cfe15b24f502'::uuid, 'omnibus', 2, '9781935429487', 4, 6),
    ('d4ecba13-3eeb-47cc-888b-cfe15b24f502'::uuid, 'omnibus', 3, '9781612620206', 7, 9),
    ('d4ecba13-3eeb-47cc-888b-cfe15b24f502'::uuid, 'omnibus', 4, '9781612620213', 10, 12),
    ('d4ecba13-3eeb-47cc-888b-cfe15b24f502'::uuid, 'omnibus', 5, '9781612620220', 13, 14),
    ('9ef89680-3526-4513-99c8-7f1672b63986'::uuid, 'omnibus', 1, '9781616559885', 1, 3),
    ('9ef89680-3526-4513-99c8-7f1672b63986'::uuid, 'omnibus', 2, '9781506700281', 4, 6),
    ('9ef89680-3526-4513-99c8-7f1672b63986'::uuid, 'omnibus', 3, '9781506701547', 7, 10)
)
insert into public.volumes as v (series_id, edition, number, isbn, covers_from, covers_to, source)
select b.series_id, b.edition, b.number, b.isbn, b.covers_from, b.covers_to, 'manual'
from books b
where exists (select 1 from public.series s where s.id = b.series_id)
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn,
    covers_from = excluded.covers_from,
    covers_to = excluded.covers_to,
    source = 'manual',
    cover_url = case when v.isbn is distinct from excluded.isbn then null else v.cover_url end,
    cover_path = case when v.isbn is distinct from excluded.isbn then null else v.cover_path end,
    cover_link = case when v.isbn is distinct from excluded.isbn then null else v.cover_link end,
    cover_checked_at = case when v.isbn is distinct from excluded.isbn then null else v.cover_checked_at end,
    release_date = case when v.isbn is distinct from excluded.isbn then null else v.release_date end;

--    Tokyo Babylon: Yen Press's CLAMP Premium Collection (2023-2025), a 7-volume reprint of the
--    seven volumes, one each (Frank, Dec 21; ISBNs checked as print). A line of its own; the
--    original singles and Dark Horse's two omnibuses stay as they are. Frank asked that each be
--    linked only once it's confirmed to match the single of the same number: the publisher
--    summaries of vols. 2-7 tell the same cases as Tokyopop's vols. 2-7 (Mitsuki's dream, the
--    prank calls, the shrine and the Inugami, the old man, Seishirou's eye and Yuuya, the bet),
--    and page counts track volume by volume (Premium 150/166/150/174/174/166/158 against
--    Tokyopop 160/168/160/184/176/176/160). Vol. 1 is the remaining opening volume of both.
with books (series_id, edition, number, isbn, covers_from, covers_to) as (
  values
    ('b0521834-7679-4726-95f3-ff076a17e4a1'::uuid, 'named:CLAMP Premium Collection', 1, '9781975373252', 1, 1),
    ('b0521834-7679-4726-95f3-ff076a17e4a1'::uuid, 'named:CLAMP Premium Collection', 2, '9781975373276', 2, 2),
    ('b0521834-7679-4726-95f3-ff076a17e4a1'::uuid, 'named:CLAMP Premium Collection', 3, '9781975373290', 3, 3),
    ('b0521834-7679-4726-95f3-ff076a17e4a1'::uuid, 'named:CLAMP Premium Collection', 4, '9781975373313', 4, 4),
    ('b0521834-7679-4726-95f3-ff076a17e4a1'::uuid, 'named:CLAMP Premium Collection', 5, '9781975373337', 5, 5),
    ('b0521834-7679-4726-95f3-ff076a17e4a1'::uuid, 'named:CLAMP Premium Collection', 6, '9781975373351', 6, 6),
    ('b0521834-7679-4726-95f3-ff076a17e4a1'::uuid, 'named:CLAMP Premium Collection', 7, '9781975373375', 7, 7)
)
insert into public.volumes as v (series_id, edition, number, isbn, covers_from, covers_to, source)
select b.series_id, b.edition, b.number, b.isbn, b.covers_from, b.covers_to, 'manual'
from books b
where exists (select 1 from public.series s where s.id = b.series_id)
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn, covers_from = excluded.covers_from, covers_to = excluded.covers_to,
    source = 'manual';

--    Collected books whose publisher doesn't list the volumes inside, and no other source does
--    (Frank, Dec 21: don't count the volumes inside those). Set by hand with no range, they mark
--    no singles and the health check stops asking for their contents.
update public.volumes v
set source = 'manual'
where v.edition <> 'standard' and v.covers_from is null and v.source <> 'manual'
  and v.series_id in (
    'b0521834-7679-4726-95f3-ff076a17e4a1',  -- Tokyo Babylon omnibus 1-2
    '3dc7745d-8890-4743-9e73-7b538dd3c60c',  -- Planetes omnibus 1-2, Deluxe 1-2
    '6cd84f4a-d9bc-4341-a40d-b41d1d29219d',  -- Chobits omnibus 1-2, 20th Anniversary 1-4
    '99afc504-f4d5-418e-9768-1bd4ed767f1f',  -- Astro Boy omnibus 1-7
    'ce62cb76-d41e-476a-be15-e2821d03985c',  -- Kizuna Deluxe 3-4
    '8fa22e4e-f2a9-4895-a234-6e6a347bd90c'   -- Silent Möbius Complete 3-4 (Japanese volumes)
  );

--    Goong 19-28 came out in English only as ebooks (Yen Press's print run ended at vol. 18);
--    the app lists printed books only (Frank, Dec 21: remove them). Marked rows are kept.
delete from public.volumes v
where v.series_id = '6c498af6-2f1d-4bfe-a1b4-34a8095199d3' and v.edition = 'standard' and v.number > 18
  and not exists (select 1 from public.user_volumes uv where uv.volume_id = v.id);

-- 6. Ask for a fresh health check on every series touched, so stale warnings clear.
update public.series
set health_requested_at = now()
where id in ('b1709da6-1495-4c64-80bf-79033b76138d', 'c9b74e25-2249-4be5-8b93-0ad1973a7d84', 'a467b9ef-d87c-4e20-9dbf-2962ee59155e', '6c498af6-2f1d-4bfe-a1b4-34a8095199d3', 'ed296cc7-09cf-46fd-8bca-c3ab54458b69', '536efc05-e313-4da2-afb6-70fbe71d4d04', 'baedd092-e353-439a-985e-37e50ebc04bb', '8536cf83-01c2-4d34-9550-fb1cd040968e', 'eed76347-c917-44e1-a358-efda3186e8a8', '2f832efc-1af4-4095-bae7-2672d33755a5', 'abe4f9de-9857-476b-9c6a-d2fef6998f9a',
             'df5309c3-07f2-424d-aa4b-520aec8c0b2b', '8fa22e4e-f2a9-4895-a234-6e6a347bd90c', 'bd29fb32-c057-4d96-a557-74b97ae347d0', '9804890f-6804-4603-b11b-c96cb36aeb32',
             'fe154adf-ebb4-4f17-ba38-932b86f7e8cd', '78c46116-1da6-4d28-a0d7-cad0cde7c6ac',
             '182ddf4d-97e8-41ba-8d18-663670ae6eea', '3dc7745d-8890-4743-9e73-7b538dd3c60c',
             '6cd84f4a-d9bc-4341-a40d-b41d1d29219d', 'd4ecba13-3eeb-47cc-888b-cfe15b24f502',
             '9ef89680-3526-4513-99c8-7f1672b63986', 'b0521834-7679-4726-95f3-ff076a17e4a1',
             '99afc504-f4d5-418e-9768-1bd4ed767f1f', 'ce62cb76-d41e-476a-be15-e2821d03985c');
