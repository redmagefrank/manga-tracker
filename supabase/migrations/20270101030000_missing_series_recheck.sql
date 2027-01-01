-- Twelve more printed series found by rechecking the titles marked not printed, and three Junji Ito entries
-- put right (Frank chose "Add 12 and fix three", 1 Jan 2027). Safe to run again.

-- 1. Moan held the book Tombs, which gets its own entry below (AniList lists Tombs as another name of Moan).
update public.volumes set isbn = '9781974754663', release_date = null, cover_url = null, cover_checked_at = null
where series_id = 'f28ccdf6-cede-4a07-9182-a80c1b51ab37' and edition = 'standard' and number = 1 and isbn = '9781974736041'
  and not exists (select 1 from public.volumes o where o.isbn = '9781974754663');
delete from public.series_titles where series_id = 'f28ccdf6-cede-4a07-9182-a80c1b51ab37' and title in ('Tombs', 'Bohyou no Machi');
-- The Liminal Zone 1 had no ISBN, and Deserter had no book.
update public.volumes set isbn = '9781974726448', release_date = '2022-07-26', date_approximate = false, source = 'imported',
  cover_url = null, cover_checked_at = null
where series_id = '7cf922a1-25c4-413f-a21b-1ee24a6490d9' and edition = 'standard' and number = 1 and isbn is null
  and not exists (select 1 from public.volumes o where o.isbn = '9781974726448');
insert into public.volumes (series_id, edition, number, isbn, release_date, source)
select s.id, 'standard', 1, '9781974719860', '2021-12-21', 'imported' from public.series s
where s.id = '23d60fc9-1be4-414d-bc77-9c44682907a1' and not exists (select 1 from public.volumes o where o.isbn = '9781974719860')
on conflict (series_id, number, edition) do nothing;
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, why, checked_by, rules)
select s.id, x.isbn, 'standard', 1, x.verdict, x.why, 'person', 2
from public.series s join (values
  ('f28ccdf6-cede-4a07-9182-a80c1b51ab37'::uuid, '9781974754663', 'confirmed', null),
  ('f28ccdf6-cede-4a07-9182-a80c1b51ab37', '9781974736041', 'refused', 'this is Tombs, another book'),
  ('7cf922a1-25c4-413f-a21b-1ee24a6490d9', '9781974726448', 'confirmed', null),
  ('23d60fc9-1be4-414d-bc77-9c44682907a1', '9781974719860', 'confirmed', null)) x (series_id, isbn, verdict, why) on x.series_id = s.id
on conflict (series_id, isbn) do update set verdict = excluded.verdict, why = excluded.why, checked_by = 'person', checked_at = now();

-- 2. The twelve series. print_proof keeps them in when the list is checked again.
drop table if exists ms_series, ms_titles, ms_books;
create temp table ms_series (k int, anilist_id int, mangaupdates_id bigint, title_display text, title_romaji text, title_native text,
  cover_url text, cover_color text, status text, format text, country text, genres text[], publisher_en text, proof text, id uuid);
insert into ms_series (k, anilist_id, mangaupdates_id, title_display, title_romaji, title_native, cover_url, cover_color, status, format, country, genres, publisher_en, proof) values
  (1, 31397, 4516607520, 'Chi''s Sweet Home', 'Chi''s Sweet Home', 'チーズスイートホーム', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/medium/bx31397-nk2SNXoSRwwF.jpg', '#e4e486', 'FINISHED', 'MANGA', 'JP', '{"Comedy","Slice of Life"}', 'Vertical', 'Vertical, ISBN 9781934287811'),
  (2, 41553, 32391569391, 'Honey Blood', 'Mitsu-Aji Blood', '蜜味ブラッド', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/medium/bx41553-dnH5LSMU4hKd.png', '#f15086', 'FINISHED', 'MANGA', 'JP', '{"Romance","Supernatural"}', 'VIZ Media', 'VIZ Media, ISBN 9781421573397'),
  (3, 53280, 71448321977, 'Zero''s Familiar Chevalier', 'Zero no Tsukaima Chevalier', 'ゼロの使い魔シュヴァリエ', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/medium/bx53280-qLVECrREJceZ.jpg', '#780d50', 'FINISHED', 'MANGA', 'JP', '{"Action","Comedy","Ecchi","Romance"}', 'Seven Seas', 'Seven Seas, ISBN 9781626920415'),
  (4, 100935, 43261870415, 'Neo Parasyte m', 'Neo Kiseijuu m', 'ネオ寄生獣', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/medium/nx100935-rmH1vR0W7jJJ.jpg', '#1a6b43', 'FINISHED', 'MANGA', 'JP', '{"Action","Horror","Sci-Fi"}', 'Kodansha Comics', 'Kodansha Comics, ISBN 9781632366047'),
  (5, 194075, 14112754678, 'Call of the Night: Paradise Arc', 'Yofukashi no Uta: Rakuen-hen', 'よふかしのうた -楽園編-', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/medium/bx194075-wDaqeWnsYtCc.jpg', '#bbf11a', 'FINISHED', 'MANGA', 'JP', '{"Comedy","Psychological","Romance","Slice of Life","Supernatural"}', 'VIZ Media', 'VIZ Media, ISBN 9781974769445'),
  (6, null, 16284366697, 'Smashed: Junji Ito Story Collection', 'Kaidan', '潰談', null, null, null, 'MANGA', 'JP', null, 'VIZ Media', 'VIZ Media, ISBN 9781421598468'),
  (7, null, 25677334839, 'Tombs: Junji Ito Story Collection', 'Bohyou no Machi', '墓標の町', null, null, null, 'MANGA', 'JP', null, 'VIZ Media', 'VIZ Media, ISBN 9781974736041'),
  (8, 31493, 72776044218, 'Glass Wings', 'Hane Hari no Kimi.', '羽根玻璃ノ君。', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/medium/b31493-fw9c83sUrEWT.jpg', '#e45086', 'FINISHED', 'MANGA', 'JP', '{"Drama","Romance","Supernatural"}', 'TOKYOPOP', 'TOKYOPOP, ISBN 9781598161588'),
  (9, 34860, 55447736148, 'The King of Debt', 'The King Of Debt', '借金大王', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/medium/4860.jpg', '#f1785d', 'FINISHED', 'MANGA', 'JP', null, '801 Media', '801 Media, ISBN 9781934129166'),
  (10, 33135, 41672641180, 'Endless Rain', 'Oto no Nai Ame wa Furitsuzuku', '音のない雨は降り続く', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/medium/bx33135-K9Ur61L1x1gO.jpg', '#f1ae43', 'FINISHED', 'MANGA', 'JP', '{"Drama","Romance"}', 'Digital Manga', 'Digital Manga, ISBN 9781569707364'),
  (11, 91928, null, 'Rumic Theater', 'P no Higeki', 'Pの悲劇', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/medium/91928-0DFUdxfaTpMQ.jpg', '#e4c993', 'FINISHED', 'MANGA', 'JP', '{"Comedy","Slice of Life","Supernatural"}', 'VIZ Media', 'VIZ Media, ISBN 9781569310540'),
  (12, null, 23638454033, 'A Drunken Dream and Other Stories', null, null, null, null, null, 'MANGA', 'JP', null, 'Fantagraphics', 'Fantagraphics, ISBN 9781606993774');
create temp table ms_titles (k int, title text, normalized text, lang text);
insert into ms_titles values
  (1, 'Chi''s Sweet Home', 'chis sweet home', 'romaji'),
  (1, 'チーズスイートホーム', 'chiizusuiitohoomu', 'ja'),
  (1, 'チーズスイートホーム', 'chiizusuiitohomu', 'ja'),
  (1, 'Chii''s Sweet Home', 'chiis sweet home', 'synonym'),
  (1, 'El Dulce Hogar de Chi', 'el dulce hogar de chi', 'synonym'),
  (1, 'Милый дом Чи', 'милыи дом чи', 'synonym'),
  (1, 'Chi - une vie de chat', 'chi une vie de chat', 'synonym'),
  (1, 'Chis lune hjem', 'chis lune hjem', 'synonym'),
  (1, 'Чi “Життя однієї киці”', 'чi життя однієі киці', 'synonym'),
  (1, 'Przytulny dom Chi', 'przytulny dom chi', 'synonym'),
  (1, 'Kleine Katze Chi', 'kleine katze chi', 'synonym'),
  (1, 'Chi - viață de pisică', 'chi viata de pisica', 'synonym'),
  (1, 'Nhật kí tung tăng của Chi', 'nhat ki tung tang cua chi', 'synonym'),
  (2, 'Mitsu-Aji Blood', 'mitsu aji blood', 'romaji'),
  (2, 'Mitsu-Aji Blood', 'mitsu aji blod', 'romaji'),
  (2, 'Honey Blood', 'honey blood', 'en'),
  (2, 'Honey Blood', 'honey blod', 'en'),
  (2, '蜜味ブラッド', '蜜味buraddo', 'ja'),
  (2, 'Honey Flavored Blood', 'honey flavored blood', 'synonym'),
  (2, 'Honey Flavored Blood', 'honey flavored blod', 'synonym'),
  (2, 'Mitsuaji Blood', 'mitsuaji blood', 'synonym'),
  (2, 'Mitsuaji Blood', 'mitsuaji blod', 'synonym'),
  (2, 'Mitsu Aji Buraddo', 'mitsu aji buraddo', 'synonym'),
  (2, 'Mitsu Aji Burrado', 'mitsu aji burrado', 'synonym'),
  (2, 'Mitsu-Aji Blood: Mitsuya Hatsukoi Shinjuu', 'mitsu aji blood mitsuya hatsukoi shinjuu', 'synonym'),
  (2, 'Mitsu-Aji Blood: Mitsuya Hatsukoi Shinjuu', 'mitsu aji blod mitsuya hatsukoi shinju', 'synonym'),
  (2, 'Néctar de Sangre', 'nectar de sangre', 'synonym'),
  (2, 'Honey Blood: Tale Zero', 'honey blood tale zero', 'synonym'),
  (2, 'Honey Blood: Tale Zero', 'honey blod tale zero', 'synonym'),
  (3, 'Zero no Tsukaima Chevalier', 'zero no tsukaima chevalier', 'romaji'),
  (3, 'Zero''s Familiar Chevalier', 'zeros familiar chevalier', 'en'),
  (3, 'ゼロの使い魔シュヴァリエ', 'zerono使i魔shuvarie', 'ja'),
  (3, 'Zero''s Familiar Chevailier', 'zeros familiar chevailier', 'synonym'),
  (4, 'Neo Kiseijuu m', 'neo kiseijuu m', 'romaji'),
  (4, 'Neo Kiseijuu m', 'neo kiseiju m', 'romaji'),
  (4, 'Neo Parasyte m', 'neo parasyte m', 'en'),
  (4, 'ネオ寄生獣', 'neo寄生獣', 'ja'),
  (4, 'Kiseijuu Tribute', 'kiseijuu tribute', 'synonym'),
  (4, 'Kiseijuu Tribute', 'kiseiju tribute', 'synonym'),
  (4, 'Lucy and Migi', 'lucy and migi', 'synonym'),
  (4, 'Lucy to Migi', 'lucy to migi', 'synonym'),
  (5, 'Yofukashi no Uta: Rakuen-hen', 'yofukashi no uta rakuen hen', 'romaji'),
  (5, 'Call of the Night: Paradise Arc', 'call of the night paradise arc', 'en'),
  (5, 'よふかしのうた -楽園編-', 'yofukashinouta 楽園編', 'ja'),
  (5, 'よふかしのうた -楽園編-', 'yofukashinota 楽園編', 'ja'),
  (5, 'Call of The Night - Paradise -', 'call of the night paradise', 'synonym'),
  (6, 'Kaidan', 'kaidan', 'romaji'),
  (6, 'Smashed: Junji Ito Story Collection', 'smashed junji ito story collection', 'en'),
  (6, '潰談', '潰談', 'ja'),
  (7, 'Bohyou no Machi', 'bohyou no machi', 'romaji'),
  (7, 'Bohyou no Machi', 'bohyo no machi', 'romaji'),
  (7, 'Tombs: Junji Ito Story Collection', 'tombs junji ito story collection', 'en'),
  (7, '墓標の町', '墓標no町', 'ja'),
  (8, 'Hane Hari no Kimi.', 'hane hari no kimi', 'romaji'),
  (8, 'Glass Wings', 'glass wings', 'en'),
  (8, '羽根玻璃ノ君。', '羽根玻璃no君', 'ja'),
  (8, 'Hane Garasu no Kimi', 'hane garasu no kimi', 'synonym'),
  (9, 'The King Of Debt', 'the king of debt', 'romaji'),
  (9, '借金大王', '借金大王', 'ja'),
  (9, 'Shakking', 'shakking', 'synonym'),
  (9, 'Shakkin Daiou', 'shakkin daiou', 'synonym'),
  (9, 'Shakkin Daiou', 'shakkin daio', 'synonym'),
  (10, 'Oto no Nai Ame wa Furitsuzuku', 'oto no nai ame wa furitsuzuku', 'romaji'),
  (10, 'Endless Rain', 'endless rain', 'en'),
  (10, '音のない雨は降り続く', '音nonai雨ha降ri続ku', 'ja'),
  (10, 'The rain without sound continues to fall', 'the rain without sound continues to fall', 'synonym'),
  (10, 'The rain without sound continues to fall', 'the rain withot sond continues to fall', 'synonym'),
  (11, 'P no Higeki', 'p no higeki', 'romaji'),
  (11, 'Rumic Theater', 'rumic theater', 'en'),
  (11, 'Pの悲劇', 'pno悲劇', 'ja'),
  (11, 'Takahashi Rumiko Gekijou', 'takahashi rumiko gekijou', 'synonym'),
  (11, 'Takahashi Rumiko Gekijou', 'takahashi rumiko gekijo', 'synonym'),
  (11, 'Takahashi Rumiko Kessakushuu', 'takahashi rumiko kessakushuu', 'synonym'),
  (11, 'Takahashi Rumiko Kessakushuu', 'takahashi rumiko kessakushu', 'synonym'),
  (11, 'La Tragedia de P', 'la tragedia de p', 'synonym'),
  (11, '高橋留美子傑作集', '高橋留美子傑作集', 'synonym'),
  (12, 'A Drunken Dream and Other Stories', 'a drunken dream and other stories', 'en'),
  (12, 'A Drunken Dream', 'a drunken dream', 'synonym');
-- number, and for books holding several volumes the first and last one.
create temp table ms_books (k int, edition text, number int, isbn text, released date, covers_from int, covers_to int);
insert into ms_books values
  (1, 'standard', 1, '9781934287811', null, null, null),
  (1, 'standard', 2, '9781934287859', null, null, null),
  (1, 'standard', 3, '9781934287910', null, null, null),
  (1, 'standard', 4, '9781934287965', null, null, null),
  (1, 'standard', 5, '9781934287132', null, null, null),
  (1, 'standard', 6, '9781935654148', null, null, null),
  (1, 'standard', 7, '9781935654216', null, null, null),
  (1, 'standard', 8, '9781935654353', null, null, null),
  (1, 'standard', 9, '9781935654421', null, null, null),
  (1, 'standard', 10, '9781935654698', null, null, null),
  (1, 'standard', 11, '9781939130518', null, null, null),
  (1, 'standard', 12, '9781941220252', null, null, null),
  (1, 'omnibus', 1, '9781942993162', null, 1, 3),
  (1, 'omnibus', 2, '9781942993179', null, 4, 6),
  (1, 'omnibus', 3, '9781942993483', null, 7, 9),
  (1, 'omnibus', 4, '9781942993575', null, 10, 12),
  (2, 'standard', 0, '9781421573397', null, null, null),
  (2, 'standard', 1, '9781421573373', null, null, null),
  (2, 'standard', 2, '9781421573380', null, null, null),
  (3, 'standard', 1, '9781626920415', null, null, null),
  (3, 'standard', 2, '9781626920675', null, null, null),
  (3, 'standard', 3, '9781626920880', null, null, null),
  (3, 'standard', 4, '9781626921092', null, null, null),
  (4, 'standard', 1, '9781632366047', '2017-11-21', null, null),
  (5, 'standard', 1, '9781974769445', '2026-12-08', null, null),
  (6, 'standard', 1, '9781421598468', '2019-04-16', null, null),
  (7, 'standard', 1, '9781974736041', '2023-03-28', null, null),
  (8, 'standard', 1, '9781598161588', '2006-02-07', null, null),
  (9, 'standard', 1, '9781934129166', '2008-01-29', null, null),
  (10, 'standard', 1, '9781569707364', '2008-05-13', null, null),
  (11, 'standard', 1, '9781569310540', '1996-06-05', null, null),
  (12, 'standard', 1, '9781606993774', null, null, null);

-- Left out: a series that came in meanwhile, or whose book is already saved. An empty test copy of the
-- database gets nothing: it holds only the few series earlier changes add.
delete from ms_series n
where (select count(*) from public.series) < 1000
   or exists (select 1 from public.series s where s.anilist_id = n.anilist_id or s.mangaupdates_id = n.mangaupdates_id)
   or exists (select 1 from ms_books b join public.volumes v on v.isbn = b.isbn where b.k = n.k);
-- Without an AniList or MangaUpdates id, the name is all there is to go by.
delete from ms_series n
where n.anilist_id is null and n.mangaupdates_id is null
  and exists (select 1 from public.series s where lower(s.title_display) = lower(n.title_display));
update ms_series set id = gen_random_uuid();
insert into public.series (id, anilist_id, mangaupdates_id, title_display, title_romaji, title_native, cover_url, cover_color, status, format, country, genres, title_english, publisher_en)
select id, anilist_id, mangaupdates_id, title_display, title_romaji, title_native, cover_url, cover_color, status, format, country, genres, title_display, publisher_en from ms_series;
insert into public.series_titles (series_id, title, normalized, lang)
select n.id, t.title, t.normalized, t.lang from ms_titles t join ms_series n using (k)
on conflict (series_id, normalized) do nothing;
insert into public.volumes (series_id, edition, number, isbn, release_date, covers_from, covers_to, source)
select n.id, b.edition, b.number, b.isbn, b.released, b.covers_from, b.covers_to, 'imported' from ms_books b join ms_series n using (k);
-- Each book was checked by its ISBN, so a later search can't swap it.
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, why, checked_by, rules)
select n.id, b.isbn, b.edition, b.number, 'confirmed', null, 'person', 2 from ms_books b join ms_series n using (k)
on conflict (series_id, isbn) do update set verdict = excluded.verdict, why = excluded.why, checked_by = 'person', checked_at = now();
-- The English list points at them, so the fill doesn't add them a second time.
update public.english_index e set series_id = n.id, anilist_id = n.anilist_id, print = true, print_proof = n.proof,
  held = null, match_note = null, matched_at = coalesce(e.matched_at, now()), added_at = now(), add_note = 'added from the not-printed recheck'
from ms_series n where e.mu_id = n.mangaupdates_id;
drop table ms_series, ms_titles, ms_books;
