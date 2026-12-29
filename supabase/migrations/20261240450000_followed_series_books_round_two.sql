-- Needs attention, the series someone follows, second round (Dec 29). Each ISBN below was checked:
-- Google Books names that volume under it, and Penguin Random House or Amazon has a print cover.
-- (Case Closed 4-15 already had the right ISBNs, the same as Wikipedia's; only their dates change.)
-- Dates are from Wikipedia's lists, Anime News Network's release pages and Penguin. Readers' marks
-- stay on their volume: rows are updated in place. Safe to run again.

-- 1. Books filled in or corrected. Saved as set by hand, so a list that has them wrong can't undo it.
with fix (series_id, edition, number, isbn, released, first_vol, last_vol) as (
  values
    ('859f14db-8b36-4fff-8f92-3a372da75298'::uuid, 'standard', 2, '9798891609181', date '2025-04-08', null::int, null::int),  -- 100 Ghost Stories 2: Seven Seas
    ('95d04124-cf9a-4f8e-8a20-8966279d260d', 'standard', 2, '9781935934929', date '2012-09-04', null, null),  -- Cheshire Cat Waltz 2: Seven Seas
    ('95d04124-cf9a-4f8e-8a20-8966279d260d', 'standard', 3, '9781935934936', date '2012-11-13', null, null),  -- Cheshire Cat Waltz 3: Seven Seas
    ('95d04124-cf9a-4f8e-8a20-8966279d260d', 'standard', 4, '9781937867102', date '2013-03-05', null, null),  -- Cheshire Cat Waltz 4: Seven Seas
    ('95d04124-cf9a-4f8e-8a20-8966279d260d', 'standard', 5, '9781937867331', date '2013-07-02', null, null),  -- Cheshire Cat Waltz 5: Seven Seas
    ('95d04124-cf9a-4f8e-8a20-8966279d260d', 'standard', 6, '9781937867669', date '2013-09-24', null, null),  -- Cheshire Cat Waltz 6: Seven Seas
    ('95d04124-cf9a-4f8e-8a20-8966279d260d', 'standard', 7, '9781937867744', date '2013-11-19', null, null),  -- Cheshire Cat Waltz 7: Seven Seas
    ('50ab5294-4437-4463-88c7-9c15c5763318', 'standard', 2, '9781626920637', date '2014-09-02', null, null),  -- Knight's Knowledge 2: Seven Seas
    ('c80559e2-9b14-4d32-9df4-d2f9384588ce', 'standard', 1, '9781937867782', date '2013-11-19', null, null),  -- Mad Hatter's Late Night Tea Party 1: Seven Seas (held vol. 2's ISBN)
    ('c80559e2-9b14-4d32-9df4-d2f9384588ce', 'standard', 2, '9781626920026', date '2014-01-07', null, null),  -- Mad Hatter's Late Night Tea Party 2: Seven Seas
    ('ccba0683-e878-4ff0-8ef4-951957e018d8', 'standard', 1, '9781427802989', date '2007-09-11', null, null),  -- Demon Flowers 1: Tokyopop
    ('ccba0683-e878-4ff0-8ef4-951957e018d8', 'standard', 2, '9781427802996', date '2008-01-08', null, null),  -- Demon Flowers 2: Tokyopop
    ('ccba0683-e878-4ff0-8ef4-951957e018d8', 'standard', 3, '9781427803009', date '2008-05-13', null, null),  -- Demon Flowers 3: Tokyopop
    ('ccba0683-e878-4ff0-8ef4-951957e018d8', 'standard', 4, '9781427803016', date '2008-09-16', null, null),  -- Demon Flowers 4: Tokyopop
    ('e555dd92-240b-4263-8421-f6d6c6d867fe', 'standard', 1, '9781974728381', date '2022-01-04', null, null),  -- Demon Slayer, Stories of Water and Flame: VIZ
    ('ebf1dfac-8363-4df1-9489-08f392d7ba26', 'standard', 1, '9781591163275', date '2004-09-07', null, null),  -- Case Closed 1: VIZ (held the British printing by Gollancz)
    ('ebf1dfac-8363-4df1-9489-08f392d7ba26', 'standard', 2, '9781591165873', date '2004-11-03', null, null),  -- Case Closed 2: VIZ
    ('ebf1dfac-8363-4df1-9489-08f392d7ba26', 'standard', 3, '9781591165897', date '2005-01-04', null, null),  -- Case Closed 3: VIZ (held the British printing by Gollancz)
    ('ebf1dfac-8363-4df1-9489-08f392d7ba26', 'standard', 4, '9781591166320', date '2005-03-01', null, null),  -- Case Closed 4: VIZ
    ('ebf1dfac-8363-4df1-9489-08f392d7ba26', 'standard', 5, '9781591166337', date '2005-05-05', null, null),  -- Case Closed 5: VIZ
    ('ebf1dfac-8363-4df1-9489-08f392d7ba26', 'standard', 6, '9781591168386', date '2005-07-05', null, null),  -- Case Closed 6: VIZ
    ('ebf1dfac-8363-4df1-9489-08f392d7ba26', 'standard', 7, '9781591169789', date '2005-09-08', null, null),  -- Case Closed 7: VIZ
    ('ebf1dfac-8363-4df1-9489-08f392d7ba26', 'standard', 8, '9781421501116', date '2005-11-15', null, null),  -- Case Closed 8: VIZ
    ('ebf1dfac-8363-4df1-9489-08f392d7ba26', 'standard', 9, '9781421501666', date '2006-01-17', null, null),  -- Case Closed 9: VIZ
    ('ebf1dfac-8363-4df1-9489-08f392d7ba26', 'standard', 10, '9781421503165', date '2006-03-21', null, null),  -- Case Closed 10: VIZ
    ('ebf1dfac-8363-4df1-9489-08f392d7ba26', 'standard', 11, '9781421504414', date '2006-05-16', null, null),  -- Case Closed 11: VIZ
    ('ebf1dfac-8363-4df1-9489-08f392d7ba26', 'standard', 12, '9781421504421', date '2006-07-18', null, null),  -- Case Closed 12: VIZ
    ('ebf1dfac-8363-4df1-9489-08f392d7ba26', 'standard', 13, '9781421504438', date '2006-09-19', null, null),  -- Case Closed 13: VIZ
    ('ebf1dfac-8363-4df1-9489-08f392d7ba26', 'standard', 14, '9781421504445', date '2006-11-21', null, null),  -- Case Closed 14: VIZ
    ('ebf1dfac-8363-4df1-9489-08f392d7ba26', 'standard', 15, '9781421504452', date '2007-01-16', null, null),  -- Case Closed 15: VIZ
    ('ebf1dfac-8363-4df1-9489-08f392d7ba26', 'standard', 32, '9781421522005', date '2009-11-17', null, null),  -- Case Closed 32: VIZ (Wikipedia repeats vol. 33's ISBN)
    ('ebf1dfac-8363-4df1-9489-08f392d7ba26', 'standard', 55, '9781421577838', date '2015-07-14', null, null),  -- Case Closed 55: VIZ (Wikipedia repeats vol. 56's ISBN)
    ('b4f6b203-8f5f-4985-b5de-3cca3f457d6d', 'named:VIZBIG Edition', 5, '9781421532844', date '2010-11-09', 13, 15),  -- InuYasha VIZBIG 5
    ('ea7a0835-fcbd-4588-b77a-804c602baf64', 'standard', 1, '9781421599106', date '2018-04-03', null, null),  -- Kenka Bancho Otome 1: VIZ (held vol. 2's ISBN)
    ('ea7a0835-fcbd-4588-b77a-804c602baf64', 'standard', 2, '9781421599113', date '2018-07-03', null, null),  -- Kenka Bancho Otome 2: VIZ
    ('a8301b67-fded-429a-8b2e-620b9720e253', 'standard', 2, '9781421573670', date '2015-01-06', null, null),  -- Kiss of the Rose Princess 2: VIZ
    ('a8301b67-fded-429a-8b2e-620b9720e253', 'standard', 3, '9781421573687', date '2015-03-03', null, null),  -- Kiss of the Rose Princess 3: VIZ
    ('a8301b67-fded-429a-8b2e-620b9720e253', 'standard', 4, '9781421573694', date '2015-05-05', null, null),  -- Kiss of the Rose Princess 4: VIZ
    ('a8301b67-fded-429a-8b2e-620b9720e253', 'standard', 5, '9781421573700', date '2015-07-07', null, null),  -- Kiss of the Rose Princess 5: VIZ
    ('a8301b67-fded-429a-8b2e-620b9720e253', 'standard', 6, '9781421573717', date '2015-09-01', null, null),  -- Kiss of the Rose Princess 6: VIZ
    ('a8301b67-fded-429a-8b2e-620b9720e253', 'standard', 7, '9781421582825', date '2015-11-03', null, null),  -- Kiss of the Rose Princess 7: VIZ
    ('a8301b67-fded-429a-8b2e-620b9720e253', 'standard', 9, '9781421585703', date '2016-03-01', null, null),  -- Kiss of the Rose Princess 9: VIZ
    ('6d21764d-31d4-4fad-ab01-472ce02a89ee', 'standard', 17, '9781974736546', date '2024-10-01', null, null),  -- Moriarty the Patriot 17: VIZ
    ('6d21764d-31d4-4fad-ab01-472ce02a89ee', 'standard', 20, '9781974765775', date '2026-07-21', null, null),  -- Moriarty the Patriot 20: VIZ
    ('6d21764d-31d4-4fad-ab01-472ce02a89ee', 'standard', 21, '9781974768479', date '2026-12-08', null, null),  -- Moriarty the Patriot 21: VIZ
    ('4594e308-40f7-4e91-bc8a-ed44609fd98a', 'standard', 1, '9798893738162', date '2025-10-14', null, null),  -- Roses and Champagne 1: Seven Seas (had the ebook's date)
    ('4594e308-40f7-4e91-bc8a-ed44609fd98a', 'standard', 2, '9798893738179', date '2026-02-17', null, null),  -- Roses and Champagne 2: Seven Seas (had the ebook's date)
    ('4594e308-40f7-4e91-bc8a-ed44609fd98a', 'standard', 3, '9798893738186', date '2026-05-12', null, null),  -- Roses and Champagne 3: Seven Seas (had the ebook's date)
    ('4594e308-40f7-4e91-bc8a-ed44609fd98a', 'standard', 4, '9798895613962', date '2026-10-20', null, null),  -- Roses and Champagne 4: Seven Seas (had the ebook's date)
    ('f43b485a-fb1f-4f98-94ba-b1997c2a2a8c', 'collector', 5, '9798893733617', date '2026-04-07', null, null),  -- Rozen Maiden Collector's Edition 5: Seven Seas
    ('c7ad2725-d125-4aba-87e5-e93d765ae780', 'standard', 6, '9781975341923', date '2022-08-23', null, null),  -- Sasaki and Miyano 6: Yen Press
    ('ea0bda92-9e02-4b46-8910-922b2217351d', 'perfect', 1, '9781646090013', date '2020-07-28', null, null),  -- Soul Eater: The Perfect Edition 1: Square Enix (held an unofficial bundle)
    ('ea0bda92-9e02-4b46-8910-922b2217351d', 'perfect', 2, '9781646090020', date '2020-11-03', null, null),  -- Soul Eater: The Perfect Edition 2: Square Enix
    ('ea0bda92-9e02-4b46-8910-922b2217351d', 'perfect', 3, '9781646090037', date '2021-02-16', null, null),  -- Soul Eater: The Perfect Edition 3: Square Enix
    ('ea0bda92-9e02-4b46-8910-922b2217351d', 'perfect', 4, '9781646090044', date '2021-07-13', null, null),  -- Soul Eater: The Perfect Edition 4: Square Enix
    ('ea0bda92-9e02-4b46-8910-922b2217351d', 'perfect', 5, '9781646090051', date '2022-01-18', null, null),  -- Soul Eater: The Perfect Edition 5: Square Enix
    ('ea0bda92-9e02-4b46-8910-922b2217351d', 'perfect', 6, '9781646090068', date '2022-02-22', null, null),  -- Soul Eater: The Perfect Edition 6: Square Enix
    ('ea0bda92-9e02-4b46-8910-922b2217351d', 'perfect', 7, '9781646090075', date '2022-07-12', null, null),  -- Soul Eater: The Perfect Edition 7: Square Enix
    ('ea0bda92-9e02-4b46-8910-922b2217351d', 'perfect', 8, '9781646090082', date '2022-09-06', null, null),  -- Soul Eater: The Perfect Edition 8: Square Enix
    ('ea0bda92-9e02-4b46-8910-922b2217351d', 'perfect', 9, '9781646090099', date '2022-11-29', null, null),  -- Soul Eater: The Perfect Edition 9: Square Enix
    ('ea0bda92-9e02-4b46-8910-922b2217351d', 'perfect', 10, '9781646090105', date '2023-03-28', null, null),  -- Soul Eater: The Perfect Edition 10: Square Enix
    ('ea0bda92-9e02-4b46-8910-922b2217351d', 'perfect', 11, '9781646090112', date '2023-07-25', null, null),  -- Soul Eater: The Perfect Edition 11: Square Enix
    ('ea0bda92-9e02-4b46-8910-922b2217351d', 'perfect', 12, '9781646090129', date '2023-10-24', null, null),  -- Soul Eater: The Perfect Edition 12: Square Enix
    ('ea0bda92-9e02-4b46-8910-922b2217351d', 'perfect', 13, '9781646090136', date '2024-01-23', null, null),  -- Soul Eater: The Perfect Edition 13: Square Enix
    ('ea0bda92-9e02-4b46-8910-922b2217351d', 'perfect', 14, '9781646090143', date '2024-04-23', null, null),  -- Soul Eater: The Perfect Edition 14: Square Enix
    ('ea0bda92-9e02-4b46-8910-922b2217351d', 'perfect', 15, '9781646090150', date '2024-06-25', null, null),  -- Soul Eater: The Perfect Edition 15: Square Enix
    ('ea0bda92-9e02-4b46-8910-922b2217351d', 'perfect', 16, '9781646090525', date '2024-09-24', null, null),  -- Soul Eater: The Perfect Edition 16: Square Enix
    ('ea0bda92-9e02-4b46-8910-922b2217351d', 'perfect', 17, '9781646090532', date '2025-02-04', null, null),  -- Soul Eater: The Perfect Edition 17: Square Enix
    ('1de74d92-8924-4183-8fd7-ddb12686944b', 'standard', 5, '9781974749164', date '2024-10-01', null, null),  -- Tamon's B-Side 5: VIZ
    ('1de74d92-8924-4183-8fd7-ddb12686944b', 'standard', 9, '9781974759156', date '2025-10-07', null, null),  -- Tamon's B-Side 9: VIZ
    ('1de74d92-8924-4183-8fd7-ddb12686944b', 'standard', 11, '9781974716708', date '2026-06-02', null, null),  -- Tamon's B-Side 11: VIZ
    ('5198b454-e4b6-4162-a8e4-8f1484a6d09a', 'standard', 11, '9780316195768', date '2012-02-28', null, null),  -- Haruhi Suzumiya 11: Yen Press
    ('a0516111-c3d9-4510-9b51-486ed61a84de', 'standard', 1, '9781974709403', date '2019-09-17', null, null),  -- The Way of the Househusband 1: VIZ (Wikipedia gives the ebook's ISBN)
    ('05c3e27d-d555-41e0-915a-e3c7922cd0ff', 'standard', 5, '9781421521633', date '2008-11-25', null, null),  -- Wild Ones 5: VIZ (had the ebook's date)
    ('05c3e27d-d555-41e0-915a-e3c7922cd0ff', 'standard', 6, '9781421526591', date '2009-03-03', null, null),  -- Wild Ones 6: VIZ (had the ebook's date)
    ('05c3e27d-d555-41e0-915a-e3c7922cd0ff', 'standard', 7, '9781421526607', date '2009-06-02', null, null),  -- Wild Ones 7: VIZ (had the ebook's date)
    ('05c3e27d-d555-41e0-915a-e3c7922cd0ff', 'standard', 8, '9781421530376', date '2009-10-06', null, null),  -- Wild Ones 8: VIZ (had the ebook's date)
    ('05c3e27d-d555-41e0-915a-e3c7922cd0ff', 'standard', 9, '9781421532394', date '2010-03-02', null, null),  -- Wild Ones 9: VIZ (had the ebook's date)
    ('931febed-aa87-4ad8-a5ca-005110edde50', 'standard', 1, '9798898630652', date '2026-09-29', null, null)  -- Can You Kiss Me First? 1: Seven Seas
)
insert into public.volumes as v
  (series_id, edition, number, isbn, source, release_date, date_approximate, covers_from, covers_to)
select f.series_id, f.edition, f.number, f.isbn, 'manual', f.released, false, f.first_vol, f.last_vol
from fix f
where exists (select 1 from public.series s where s.id = f.series_id)
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn,
    source = 'manual',
    release_date = excluded.release_date,
    date_approximate = false,
    covers_from = excluded.covers_from,
    covers_to = excluded.covers_to,
    -- The old ISBN's cover goes too; the cover search finds the right one.
    cover_url = case when v.isbn is distinct from excluded.isbn then null else v.cover_url end,
    cover_path = case when v.isbn is distinct from excluded.isbn then null else v.cover_path end,
    cover_link = case when v.isbn is distinct from excluded.isbn then null else v.cover_link end,
    cover_copy = case when v.isbn is distinct from excluded.isbn then null else v.cover_copy end,
    cover_copy_bytes = case when v.isbn is distinct from excluded.isbn then null else v.cover_copy_bytes end,
    cover_checked_at = case when v.isbn is distinct from excluded.isbn then null else v.cover_checked_at end;

-- 2. Lines that ended in print. Cipher: CMX stopped at 11 of 12 (12 has an ISBN but no release). Demon
--    Flowers: Tokyopop stopped at 4 of 5. line_ends keeps the sync from adding the rest back.
update public.series s
set line_ends = array(select distinct e from unnest(coalesce(s.line_ends, '{}') || array[k.line_end]) e)
from (values
  ('bb483faf-2185-4c1b-b4b6-f74500da635e'::uuid, 'standard:11'),
  ('ccba0683-e878-4ff0-8ef4-951957e018d8'::uuid, 'standard:4')
) as k(series_id, line_end)
where s.id = k.series_id;

delete from public.volumes v
where v.series_id = 'bb483faf-2185-4c1b-b4b6-f74500da635e' and v.edition = 'standard' and v.number > 11
  and v.source is distinct from 'manual'
  and not exists (select 1 from public.user_volumes uv where uv.volume_id = v.id);

-- 3. Roses and Champagne 5 is out only as an ebook so far; Seven Seas has announced 1 to 4. It is
--    added by itself once a print ISBN turns up.
update public.series s
set digital_only_books = array(select distinct e from unnest(coalesce(s.digital_only_books, '{}') || array['standard:5']) e)
where s.id = '4594e308-40f7-4e91-bc8a-ed44609fd98a'
  and not exists (select 1 from public.volumes v
                  where v.series_id = s.id and v.edition = 'standard' and v.number = 5 and v.isbn is not null);

delete from public.volumes v
where v.series_id = '4594e308-40f7-4e91-bc8a-ed44609fd98a' and v.edition = 'standard' and v.number = 5
  and v.isbn is null and v.source is distinct from 'manual'
  and not exists (select 1 from public.user_volumes uv where uv.volume_id = v.id);

-- 4. Printed in English as "Can You Kiss Me First?" (Seven Seas); it was listed under a word-for-word
--    translation, which no English source uses, so its books were never found. Both names
--    are already searchable.
update public.series set title_display = 'Can You Kiss Me First?', title_english = 'Can You Kiss Me First?'
where id = '931febed-aa87-4ad8-a5ca-005110edde50' and title_display = 'You Should Be The One To Come Kiss Me';

-- 5. Checked again at the next hourly run, so Needs attention clears without waiting a week.
update public.series set health_requested_at = now()
where id in (
  '05c3e27d-d555-41e0-915a-e3c7922cd0ff',
  '1de74d92-8924-4183-8fd7-ddb12686944b',
  '4594e308-40f7-4e91-bc8a-ed44609fd98a',
  '50ab5294-4437-4463-88c7-9c15c5763318',
  '5198b454-e4b6-4162-a8e4-8f1484a6d09a',
  '6d21764d-31d4-4fad-ab01-472ce02a89ee',
  '859f14db-8b36-4fff-8f92-3a372da75298',
  '931febed-aa87-4ad8-a5ca-005110edde50',
  '95d04124-cf9a-4f8e-8a20-8966279d260d',
  'a0516111-c3d9-4510-9b51-486ed61a84de',
  'a8301b67-fded-429a-8b2e-620b9720e253',
  'b4f6b203-8f5f-4985-b5de-3cca3f457d6d',
  'bb483faf-2185-4c1b-b4b6-f74500da635e',
  'c7ad2725-d125-4aba-87e5-e93d765ae780',
  'c80559e2-9b14-4d32-9df4-d2f9384588ce',
  'ccba0683-e878-4ff0-8ef4-951957e018d8',
  'e555dd92-240b-4263-8421-f6d6c6d867fe',
  'ea0bda92-9e02-4b46-8910-922b2217351d',
  'ea7a0835-fcbd-4588-b77a-804c602baf64',
  'ebf1dfac-8363-4df1-9489-08f392d7ba26',
  'f43b485a-fb1f-4f98-94ba-b1997c2a2a8c'
);
