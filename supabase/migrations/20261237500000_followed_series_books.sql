-- Needs attention, the series someone follows (Dec 25): each flagged book checked by hand against
-- Open Library, Google Books, Anime News Network's release pages, Wikipedia and the publishers'
-- own pages. Every ISBN below is the printed book's. Readers' marks stay on their volume: rows
-- are updated in place, and only unmarked rows are removed. Safe to run again.

-- 1. Books filled in or corrected.
with fix (series_id, edition, number, isbn, released, approx, first_vol, last_vol, cover) as (
  values
    ('8016c492-f05b-4e0d-a26e-37cad35e48e3'::uuid, 'standard', 1, '9781626920743', date '2014-12-02', false, null::int, null::int, null::text),  -- Nightmare Trilogy, Afternoon Dream (Seven Seas Vol. 2)
    ('bb677d21-847e-4b4f-80a6-b6526a4ac578'::uuid, 'standard', 1, '9781626920897', date '2015-03-24', false, null::int, null::int, null::text),  -- Nightmare Trilogy, Late Night Nightmare (Seven Seas Vol. 3)
    ('6076ffb4-ebfe-4cbf-a864-8deb5686a867'::uuid, 'omnibus', 1, '9781595825223', date '2010-11-02', false, 1, 3, null::text),  -- Cardcaptor Sakura omnibus 1: Dark Horse (was a library rebind)
    ('6076ffb4-ebfe-4cbf-a864-8deb5686a867'::uuid, 'standard', 1, '9781892213365', date '2000-03-01', true, null::int, null::int, null::text),  -- Cardcaptor Sakura 1: Tokyopop (held the omnibus's ISBN)
    ('6076ffb4-ebfe-4cbf-a864-8deb5686a867'::uuid, 'standard', 2, '9781892213501', date '2000-12-31', false, null::int, null::int, null::text),  -- Cardcaptor Sakura 2: Tokyopop (held the omnibus's ISBN)
    ('6076ffb4-ebfe-4cbf-a864-8deb5686a867'::uuid, 'standard', 3, '9781892213594', date '2001-05-01', true, null::int, null::int, null::text),  -- Cardcaptor Sakura 3: Tokyopop (held the omnibus's ISBN)
    ('6076ffb4-ebfe-4cbf-a864-8deb5686a867'::uuid, 'standard', 4, '9781892213563', date '2001-09-30', false, null::int, null::int, null::text),  -- Cardcaptor Sakura 4: Tokyopop (held the omnibus's ISBN)
    ('6076ffb4-ebfe-4cbf-a864-8deb5686a867'::uuid, 'standard', 5, '9781892213730', date '2001-12-31', false, null::int, null::int, null::text),  -- Cardcaptor Sakura 5: Tokyopop (held the omnibus's ISBN)
    ('6076ffb4-ebfe-4cbf-a864-8deb5686a867'::uuid, 'standard', 6, '9781892213747', date '2002-04-01', true, null::int, null::int, null::text),  -- Cardcaptor Sakura 6: Tokyopop (held the omnibus's ISBN)
    ('6076ffb4-ebfe-4cbf-a864-8deb5686a867'::uuid, 'standard', 7, '9781892213754', date '2002-08-13', false, null::int, null::int, null::text),  -- Cardcaptor Sakura 7: Tokyopop (held the omnibus's ISBN)
    ('6076ffb4-ebfe-4cbf-a864-8deb5686a867'::uuid, 'standard', 8, '9781892213761', date '2002-12-17', false, null::int, null::int, null::text),  -- Cardcaptor Sakura 8: Tokyopop (held the omnibus's ISBN)
    ('6076ffb4-ebfe-4cbf-a864-8deb5686a867'::uuid, 'standard', 9, '9781892213778', date '2003-02-04', false, null::int, null::int, null::text),  -- Cardcaptor Sakura 9: Tokyopop (held the omnibus's ISBN)
    ('6076ffb4-ebfe-4cbf-a864-8deb5686a867'::uuid, 'standard', 10, '9781892213785', date '2003-04-08', false, null::int, null::int, null::text),  -- Cardcaptor Sakura 10: Tokyopop (held the omnibus's ISBN)
    ('6076ffb4-ebfe-4cbf-a864-8deb5686a867'::uuid, 'standard', 11, '9781892213792', date '2003-06-10', false, null::int, null::int, null::text),  -- Cardcaptor Sakura 11: Tokyopop (held the omnibus's ISBN)
    ('6076ffb4-ebfe-4cbf-a864-8deb5686a867'::uuid, 'standard', 12, '9781892213808', date '2003-08-05', false, null::int, null::int, null::text),  -- Cardcaptor Sakura 12: Tokyopop (held the omnibus's ISBN)
    ('ef13edb4-9c88-44b7-b951-8b83d9f4dcae'::uuid, 'standard', 1, '9781937867232', date '2013-04-02', false, null::int, null::int, null::text),  -- Crimson Empire 1: Seven Seas
    ('ef13edb4-9c88-44b7-b951-8b83d9f4dcae'::uuid, 'standard', 2, '9781937867447', date '2013-08-27', false, null::int, null::int, null::text),  -- Crimson Empire 2: Seven Seas
    ('ef13edb4-9c88-44b7-b951-8b83d9f4dcae'::uuid, 'standard', 3, '9781937867812', date '2013-12-24', false, null::int, null::int, null::text),  -- Crimson Empire 3: Seven Seas
    ('17fab46e-6485-48aa-b1a9-3c0cda1664d7'::uuid, 'standard', 1, '9781974757855', date '2026-06-02', false, null::int, null::int, null::text),  -- I'm No Angel 1: VIZ (was a 1992 novel of the same name)
    ('17fab46e-6485-48aa-b1a9-3c0cda1664d7'::uuid, 'standard', 2, '9781974765256', date '2026-10-01', true, null::int, null::int, null::text),  -- I'm No Angel 2: VIZ
    ('17fab46e-6485-48aa-b1a9-3c0cda1664d7'::uuid, 'standard', 3, '9781974765553', date '2026-12-15', false, null::int, null::int, null::text),  -- I'm No Angel 3: VIZ
    ('17fab46e-6485-48aa-b1a9-3c0cda1664d7'::uuid, 'standard', 4, '9781974766253', date '2027-03-02', false, null::int, null::int, null::text),  -- I'm No Angel 4: VIZ, the last one
    ('8d09ea8f-421a-4349-931a-016c45c47a86'::uuid, 'omnibus', 1, '9781975341732', date '2022-09-20', false, 1, 2, null::text),  -- Josee: Yen Press, both volumes in one book
    ('29ab3960-0303-403b-8f05-f023402f8e0d'::uuid, 'standard', 1, '9788952746122', date '2006-11-30', false, null::int, null::int, null::text),  -- Legend 1: Ice Kunion
    ('29ab3960-0303-403b-8f05-f023402f8e0d'::uuid, 'standard', 2, '9780759528680', date '2008-05-27', false, null::int, null::int, null::text),  -- Legend 2: Yen Press
    ('29ab3960-0303-403b-8f05-f023402f8e0d'::uuid, 'standard', 4, '9780759528703', date '2008-12-31', false, null::int, null::int, null::text),  -- Legend 4: Yen Press
    ('a610c05a-93e4-4aa9-96cb-4d231644dd49'::uuid, 'standard', 1, '9781931514606', date '2002-05-21', false, null::int, null::int, null::text),  -- Paradise Kiss 1: Tokyopop
    ('a610c05a-93e4-4aa9-96cb-4d231644dd49'::uuid, 'standard', 2, '9781931514613', date '2002-08-13', false, null::int, null::int, null::text),  -- Paradise Kiss 2: Tokyopop
    ('8b922583-8084-4d10-86cd-77e6cafc319b'::uuid, 'standard', 3, '9781413903201', date '2005-06-06', false, null::int, null::int, null::text),  -- Loki Ragnarok 3: ADV Manga
    ('71b143c5-2090-4891-9499-014ba89fff71'::uuid, 'standard', 4, '9781591822394', date '2003-10-14', false, null::int, null::int, 'https://m.media-amazon.com/images/P/0756959721.01._SCRMZZZZZZ_SX900_.jpg'),  -- Tokyo Mew Mew 4: right book; cover from the same volume's school-library copy
    ('b9033a0f-8fe0-45c5-b6f1-26639989bd3e'::uuid, 'standard', 5, '9781647293970', date '2024-09-17', false, null::int, null::int, null::text),  -- Twilight Out of Focus 5: Kodansha
    ('b9033a0f-8fe0-45c5-b6f1-26639989bd3e'::uuid, 'standard', 7, '9781647296490', date '2026-11-03', false, null::int, null::int, null::text),  -- Twilight Out of Focus 7: Kodansha
    ('82b38531-af20-4890-a0aa-ce777e3e2d0d'::uuid, 'standard', 1, '9781421508221', date '2007-01-02', false, null::int, null::int, null::text),  -- Vampire Knight 1: VIZ (was a library rebind)
    ('d2461a57-ad01-4b72-9bbf-b49e4565d2c6'::uuid, 'deluxe', 1, '9781646519781', null::date, false, 1, 3, null::text),  -- Vinland Saga Deluxe 1: a 3-in-1 (was saved as holding 8 volumes)
    ('d2461a57-ad01-4b72-9bbf-b49e4565d2c6'::uuid, 'deluxe', 2, '9781646519798', null::date, false, 4, 6, null::text),  -- Vinland Saga Deluxe 2: a 3-in-1 (was saved as holding 8 volumes)
    ('d2461a57-ad01-4b72-9bbf-b49e4565d2c6'::uuid, 'deluxe', 3, '9781646519804', null::date, false, 7, 9, null::text),  -- Vinland Saga Deluxe 3: a 3-in-1 (was saved as holding 8 volumes)
    ('d2461a57-ad01-4b72-9bbf-b49e4565d2c6'::uuid, 'deluxe', 4, '9781646519811', null::date, false, 10, 12, null::text),  -- Vinland Saga Deluxe 4: a 3-in-1 (was saved as holding 8 volumes)
    ('d2461a57-ad01-4b72-9bbf-b49e4565d2c6'::uuid, 'deluxe', 5, '9781646519828', null::date, false, 13, 15, null::text),  -- Vinland Saga Deluxe 5: a 3-in-1 (was saved as holding 8 volumes)
    ('d2461a57-ad01-4b72-9bbf-b49e4565d2c6'::uuid, 'deluxe', 6, '9781646519835', null::date, false, 16, 18, null::text),  -- Vinland Saga Deluxe 6: a 3-in-1 (was saved as holding 8 volumes)
    ('d2461a57-ad01-4b72-9bbf-b49e4565d2c6'::uuid, 'deluxe', 7, '9781646519842', null::date, false, 19, 21, null::text),  -- Vinland Saga Deluxe 7: a 3-in-1 (was saved as holding 8 volumes)
    ('d2461a57-ad01-4b72-9bbf-b49e4565d2c6'::uuid, 'deluxe', 8, '9781646519859', null::date, false, 22, 24, null::text),  -- Vinland Saga Deluxe 8: a 3-in-1 (was saved as holding 8 volumes)
    ('d2461a57-ad01-4b72-9bbf-b49e4565d2c6'::uuid, 'deluxe', 9, '9781646519866', date '2027-08-17', false, 25, 27, null::text),  -- Vinland Saga Deluxe 9: a 3-in-1 (was saved as holding 8 volumes)
    ('fe154adf-ebb4-4f17-ba38-932b86f7e8cd'::uuid, 'standard', 10, '9781569318966', date '2002-12-10', false, null::int, null::int, null::text)  -- X/1999 10: VIZ's first printing (the second has no picture anywhere)
)
insert into public.volumes as v
  (series_id, edition, number, isbn, source, release_date, date_approximate, covers_from, covers_to, cover_url)
select f.series_id, f.edition, f.number, f.isbn, 'manual', f.released, f.approx, f.first_vol, f.last_vol, f.cover
from fix f
where exists (select 1 from public.series s where s.id = f.series_id)
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn,
    source = 'manual',
    release_date = coalesce(excluded.release_date, v.release_date),
    date_approximate = case when excluded.release_date is null then v.date_approximate else excluded.date_approximate end,
    covers_from = excluded.covers_from,
    covers_to = excluded.covers_to,
    cover_url = case when v.isbn is distinct from excluded.isbn then excluded.cover_url
                     else coalesce(excluded.cover_url, v.cover_url) end,
    cover_path = case when v.isbn is distinct from excluded.isbn then null else v.cover_path end,
    cover_link = case when v.isbn is distinct from excluded.isbn then null else v.cover_link end,
    cover_copy = case when v.isbn is distinct from excluded.isbn then null else v.cover_copy end,
    cover_copy_bytes = case when v.isbn is distinct from excluded.isbn then null else v.cover_copy_bytes end,
    cover_checked_at = case when v.isbn is distinct from excluded.isbn or v.cover_path is null then null
                            else v.cover_checked_at end;

-- 2. Lines that ended in print. Goong: Yen Press printed 18 books (9 on hold two volumes each);
--    19-28 came out only as ebooks, and 19-24 were saved here with the ebooks' ISBNs. Loki
--    Ragnarok: ADV Manga stopped after 4. line_ends keeps the sync from adding them back.
update public.series s
set line_ends = array(select distinct e from unnest(coalesce(s.line_ends, '{}') || array[k.line_end]) e)
from (values
  ('6c498af6-2f1d-4bfe-a1b4-34a8095199d3'::uuid, 'standard:18'),
  ('8b922583-8084-4d10-86cd-77e6cafc319b'::uuid, 'standard:4')
) as k(series_id, line_end)
where s.id = k.series_id;

delete from public.volumes v
where v.edition = 'standard'
  and ((v.series_id = '6c498af6-2f1d-4bfe-a1b4-34a8095199d3' and v.number > 18)
    or (v.series_id = '8b922583-8084-4d10-86cd-77e6cafc319b' and v.number > 4))
  and v.source is distinct from 'manual'
  and not exists (select 1 from public.user_volumes uv where uv.volume_id = v.id);

-- 3. Checked again at the next hourly run, so Needs attention clears without waiting a week.
update public.series set health_requested_at = now()
where id in (
  '8016c492-f05b-4e0d-a26e-37cad35e48e3', 'bb677d21-847e-4b4f-80a6-b6526a4ac578',
  '6076ffb4-ebfe-4cbf-a864-8deb5686a867', 'ef13edb4-9c88-44b7-b951-8b83d9f4dcae',
  '6c498af6-2f1d-4bfe-a1b4-34a8095199d3', '17fab46e-6485-48aa-b1a9-3c0cda1664d7',
  '8d09ea8f-421a-4349-931a-016c45c47a86', '29ab3960-0303-403b-8f05-f023402f8e0d',
  'a610c05a-93e4-4aa9-96cb-4d231644dd49', '8b922583-8084-4d10-86cd-77e6cafc319b',
  '71b143c5-2090-4891-9499-014ba89fff71', 'b9033a0f-8fe0-45c5-b6f1-26639989bd3e',
  '82b38531-af20-4890-a0aa-ce777e3e2d0d', 'd2461a57-ad01-4b72-9bbf-b49e4565d2c6',
  'fe154adf-ebb4-4f17-ba38-932b86f7e8cd'
);
