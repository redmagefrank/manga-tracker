-- Twelve printed Seven Seas series the catalogue fill can't add (Frank approved the list, 31 Dec 2026):
-- MangaUpdates, the only list it reads, has no entry for nine and no English publisher for one, and
-- two were held because the fill couldn't tell their AniList entry (neither is adult there). Books, ISBNs and
-- dates are from Seven Seas' own pages. A series already here is left as it is. Safe to run again.
drop table if exists ss_series, ss_titles, ss_books;
create temp table ss_series (k int, anilist_id int, mangaupdates_id bigint, title_display text, title_romaji text, title_native text,
  cover_url text, cover_color text, status text, format text, country text, genres text[], id uuid);
insert into ss_series (k, anilist_id, mangaupdates_id, title_display, title_romaji, title_native, cover_url, cover_color, status, format, country, genres) values
  (25, 196133, null, 'Gladiator Battle Life', 'Teikoku Kizoku no Kentoushi Seikatsu', '帝国貴族の剣闘士生活', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/large/bx196133-R4YjikJyDNcc.jpg', '#d6bb78', 'FINISHED', 'MANGA', 'JP', '{"Action","Fantasy"}'),
  (27, 113982, 52081243637, 'GUNBURED × SISTERS', 'Gunbured x Sisters', 'ガンバレッド×シスターズ', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/large/bx113982-UfptxS7DnqOE.jpg', '#e4505d', 'FINISHED', 'MANGA', 'JP', '{"Action"}'),
  (39, null, null, 'Living With My New Cat', null, null, null, null, null, 'MANGA', 'JP', null),
  (44, 211970, null, 'My Name is Mienne: Tales of a Blind Kitten', 'Waga Na wa Miene', '我が名はミエーヌ', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/large/bx211970-RYBdvOsBhYjo.jpg', '#e4e4ae', 'RELEASING', 'MANGA', 'JP', '{"Slice of Life"}'),
  (45, 197321, null, 'My Sketchy Roommate', 'Moto Rakugaki to One Room-gurashi', '元らくがきとワンルーム暮らし', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/large/bx197321-iIZCXevfLC1S.jpg', '#e4bb28', 'FINISHED', 'MANGA', 'JP', '{"Slice of Life"}'),
  (59, 111969, 34664144870, 'Syrup: A Yuri Anthology', 'Syrup: Shakaijin Yuri Anthology', 'シロップ 社会人百合アンソロジー', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/large/bx111969-ZYtu5x6AiTrx.png', '#3593a1', 'FINISHED', 'MANGA', 'JP', '{"Drama","Romance","Slice of Life"}'),
  (60, null, null, 'The Apothecary and the Wounded Elf', null, null, null, null, null, 'MANGA', 'JP', null),
  (63, 207189, null, 'The Moon Cries at the Final Wish', 'Saigo no Negai ni Tsuki ga Naku', '最期の願いに月が泣く', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/large/bx207189-rUzluoGGPHt0.jpg', '#d61a1a', 'RELEASING', 'MANGA', 'JP', '{"Action","Drama","Fantasy"}'),
  (67, null, null, 'Two Cats and a Dog', null, null, null, null, null, 'MANGA', 'JP', null),
  (68, null, 29561748294, 'Ultraman by Kazuo Umezz', null, null, null, null, null, 'MANGA', 'JP', null),
  (71, null, null, 'What If My Human Didn''t Come Home?', null, null, null, null, null, 'MANGA', 'JP', null),
  (74, 206085, null, 'WONDER CATS', 'Yurui 4-koma Shuu', 'ゆるい4コマ集', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/large/bx206085-DoqnK2eb4Rg6.jpg', null, 'FINISHED', 'MANGA', 'JP', '{"Comedy","Slice of Life"}');
create temp table ss_titles (k int, title text, normalized text, lang text);
insert into ss_titles values
  (25, 'Gladiator Battle Life', 'gladiator battle life', 'en'),
  (25, 'Teikoku Kizoku no Kentoushi Seikatsu', 'teikoku kizoku no kentoushi seikatsu', 'romaji'),
  (25, 'Teikoku Kizoku no Kentoushi Seikatsu', 'teikoku kizoku no kentoshi seikatsu', 'romaji'),
  (25, '帝国貴族の剣闘士生活', '帝国貴族no剣闘士生活', 'ja'),
  (27, 'GUNBURED × SISTERS', 'gunbured sisters', 'en'),
  (27, 'Gunbured x Sisters', 'gunbured x sisters', 'romaji'),
  (27, 'ガンバレッド×シスターズ', 'ganbareddo shisutaazu', 'ja'),
  (27, 'Gunbared x Sisters', 'gunbared x sisters', 'synonym'),
  (27, 'Crimson Sisters', 'crimson sisters', 'synonym'),
  (27, 'เรดซิสเตอร์ X กระสุนเดือด', 'เรดซ สเตอร x กระส นเด อด', 'synonym'),
  (39, 'Living With My New Cat', 'living with my new cat', 'en'),
  (44, 'My Name is Mienne: Tales of a Blind Kitten', 'my name is mienne tales of a blind kitten', 'en'),
  (44, 'Waga Na wa Miene', 'waga na wa miene', 'romaji'),
  (44, '我が名はミエーヌ', '我ga名hamieenu', 'ja'),
  (45, 'My Sketchy Roommate', 'my sketchy roommate', 'en'),
  (45, 'My Sketchy Roommate', 'my sketchy rommate', 'en'),
  (45, 'Moto Rakugaki to One Room-gurashi', 'moto rakugaki to one room gurashi', 'romaji'),
  (45, 'Moto Rakugaki to One Room-gurashi', 'moto rakugaki to one rom gurashi', 'romaji'),
  (45, '元らくがきとワンルーム暮らし', '元rakugakitowanruumu暮rashi', 'ja'),
  (45, '元らくがきとワンルーム暮らし', '元rakugakitowanrumu暮rashi', 'ja'),
  (45, '1R Life With My Living Doodle', '1r life with my living doodle', 'synonym'),
  (45, '1R Life With My Living Doodle', '1r life with my living dodle', 'synonym'),
  (45, '元らくがきと1R暮らし', '元rakugakito1r暮rashi', 'synonym'),
  (59, 'Syrup: A Yuri Anthology', 'syrup a yuri anthology', 'en'),
  (59, 'Syrup: Shakaijin Yuri Anthology', 'syrup shakaijin yuri anthology', 'romaji'),
  (59, 'シロップ 社会人百合アンソロジー', 'shiroppu 社会人百合ansorojii', 'ja'),
  (59, 'Syrup: Women Love Anthology', 'syrup women love anthology', 'synonym'),
  (59, 'SYRUP ไซรัป ยูริแอนโธโลจี วัยทำงาน', 'syrup ไซร ป ย ร แอนโธโลจ ว ยท างาน', 'synonym'),
  (60, 'The Apothecary and the Wounded Elf', 'the apothecary and the wounded elf', 'en'),
  (60, 'The Apothecary and the Wounded Elf', 'the apothecary and the wonded elf', 'en'),
  (63, 'The Moon Cries at the Final Wish', 'the moon cries at the final wish', 'en'),
  (63, 'The Moon Cries at the Final Wish', 'the mon cries at the final wish', 'en'),
  (63, 'Saigo no Negai ni Tsuki ga Naku', 'saigo no negai ni tsuki ga naku', 'romaji'),
  (63, '最期の願いに月が泣く', '最期no願ini月ga泣ku', 'ja'),
  (67, 'Two Cats and a Dog', 'two cats and a dog', 'en'),
  (68, 'Ultraman by Kazuo Umezz', 'ultraman by kazuo umezz', 'en'),
  (71, 'What If My Human Didn''t Come Home?', 'what if my human didnt come home', 'en'),
  (74, 'Wonder Cats', 'wonder cats', 'en'),
  (74, 'Yurui 4-koma Shuu', 'yurui 4 koma shuu', 'romaji'),
  (74, 'Yurui 4-koma Shuu', 'yurui 4 koma shu', 'romaji'),
  (74, 'ゆるい4コマ集', 'yurui4koma集', 'ja');
create temp table ss_books (k int, number int, isbn text, released date);
insert into ss_books values
  (25, 1, '9798897654086', '2026-06-16'),
  (25, 2, '9798897654093', '2026-10-20'),
  (27, 1, '9781638581635', '2022-03-22'),
  (27, 2, '9781638582854', '2022-07-05'),
  (27, 3, '9781638587408', '2023-01-17'),
  (27, 4, '9781685794873', '2023-04-11'),
  (39, 1, '9798905682445', '2027-08-10'),
  (44, 1, '9798902092520', '2027-03-09'),
  (45, 1, '9798898634964', '2026-12-15'),
  (59, 1, '9781645055334', '2020-08-11'),
  (59, 2, '9781645057291', '2020-12-22'),
  (59, 3, '9781645057970', '2021-04-27'),
  (59, 4, '9781648272387', '2022-05-31'),
  (60, 1, '9798902093459', '2027-03-09'),
  (63, 1, '9798902098522', '2027-05-25'),
  (67, 1, '9798905682476', '2027-09-14'),
  (68, 1, '9798898637026', '2027-07-06'),
  (71, 1, '9798902096702', '2027-05-04'),
  (74, 1, '9798895613283', '2026-07-28');

-- Left out: a series that came in meanwhile, or whose book is already saved.
delete from ss_series n
where exists (select 1 from public.series s where s.anilist_id = n.anilist_id or s.mangaupdates_id = n.mangaupdates_id
                or lower(s.title_display) = lower(n.title_display))
   or exists (select 1 from ss_books b join public.volumes v on v.isbn = b.isbn where b.k = n.k);
update ss_series set id = gen_random_uuid();
insert into public.series (id, anilist_id, mangaupdates_id, title_display, title_romaji, title_native, cover_url, cover_color, status, format, country, genres, title_english, publisher_en)
select id, anilist_id, mangaupdates_id, title_display, title_romaji, title_native, cover_url, cover_color, status, format, country, genres, title_display, 'Seven Seas' from ss_series;
insert into public.series_titles (series_id, title, normalized, lang)
select n.id, t.title, t.normalized, t.lang from ss_titles t join ss_series n using (k)
on conflict (series_id, normalized) do nothing;
insert into public.volumes (series_id, edition, number, isbn, release_date, source)
select n.id, 'standard', b.number, b.isbn, b.released, 'imported' from ss_books b join ss_series n using (k);
-- The publisher's own page names each book, so a later search can't swap it.
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, why, checked_by, rules)
select n.id, b.isbn, 'standard', b.number, 'confirmed', null, 'person', 2 from ss_books b join ss_series n using (k)
on conflict (series_id, isbn) do update set verdict = excluded.verdict, why = excluded.why, checked_by = 'person', checked_at = now();
-- The English list points at them, so the fill doesn't add them a second time.
update public.english_index e set series_id = n.id, anilist_id = coalesce(e.anilist_id, n.anilist_id), held = null, match_note = null,
  matched_at = coalesce(e.matched_at, now()), added_at = now(), add_note = 'added from Seven Seas'' own list'
from ss_series n where e.mu_id = n.mangaupdates_id;
drop table ss_series, ss_titles, ss_books;
