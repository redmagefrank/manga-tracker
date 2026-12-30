-- Series the catalogue fill never saw, although they are printed in English:
-- 1. MangaUpdates' "licensed" list leaves out licences that ended and publishers that closed, so
--    the fill also reads the series list of every publisher that prints (or printed) manga.
-- 2. Titles marked "Digital" there although the publisher sells the printed book: their proof
--    from the publisher's own list is kept (print_proof), and titles on a print publisher's list
--    are checked again each week.
-- 3. AniList decides what counts as adult (Frank, 2026-12-29). A title MangaUpdates marks adult is
--    added when its AniList entry isn't adult, and held when AniList has no sure entry for it.
-- Adds no series by itself; the fill does, once deployed. Safe to run more than once.

alter table public.english_index
  add column if not exists mu_adult boolean,    -- MangaUpdates' Adult or Hentai genre (null: not read yet)
  add column if not exists held text,           -- why it is not added, though printed (null: it is)
  add column if not exists print_proof text;    -- where the publisher itself lists the printed book

create table if not exists public.english_publishers (
  mu_publisher_id bigint primary key,
  name text not null,
  listed_at timestamptz  -- when its series were last read (weekly)
);
alter table public.english_publishers enable row level security;
revoke all on public.english_publishers from anon, authenticated;
grant all on public.english_publishers to service_role;

insert into public.english_publishers (mu_publisher_id, name) values
  (19696828225, 'VIZ Media'),
  (67035326566, 'SuBLime'),
  (28807065747, 'Wiz Corporation'),
  (30861931748, 'Via Lactea'),
  (50997583596, '801 Media'),
  (52425676473, 'Yen Press'),
  (54646822093, 'Ten Speed Press'),
  (72831532509, 'Antarctic Press'),
  (69717806437, 'Bonnier Books UK'),
  (29467139442, 'Breakdown Press'),
  (7452203713, 'IZE Press'),
  (68330060825, 'Kodansha International'),
  (26428483402, 'Ablaze Publishing'),
  (51359011521, 'Aloha Comics'),
  (14002102646, 'Animate USA'),
  (27706415190, 'Square Enix USA'),
  (40177150989, 'Vertical'),
  (74922614003, 'Del Rey'),
  (4049363506, 'Seven Seas Entertainment'),
  (48650615194, 'The Orion Publishing Group'),
  (3118485454, 'Dark Horse Comics'),
  (8716328529, 'Central Park Media'),
  (16527870043, 'TokyoPop'),
  (38895608912, 'Blu'),
  (67944044673, 'Simon & Schuster'),
  (61444185615, 'Titan Publishing Group'),
  (9851978990, 'Abrams ComicArts'),
  (8104054329, 'ADV Manga'),
  (17225718825, 'UDON Entertainment'),
  (2681528803, 'Denpa'),
  (67892710924, 'One Peace Books'),
  (15306566707, 'Comics One'),
  (1543503083, 'Juné'),
  (43235589687, 'Digital Manga'),
  (27428923949, 'Omoi'),
  (51359521733, 'Transworld Publishers'),
  (72553387626, 'DokiDoki'),
  (9767474812, 'Media Blasters'),
  (40628216080, 'CMX'),
  (52874770949, 'Go! Comi'),
  (59912253442, 'Aurora Publishing'),
  (39249254283, 'ALC Publishing'),
  (41531623980, 'Blackstone Publishing'),
  (11002689738, 'Deux'),
  (12897653042, 'MyFutprint Entertainment, LLC'),
  (54026204522, 'Be Beautiful'),
  (48893105133, 'Infinity Studios'),
  (4958061785, 'Mirage Studios'),
  (50961567290, 'Ice Kunion'),
  (50509638862, 'DrMaster'),
  (47867426401, 'Yaoi Press'),
  (28047721688, 'Yaoi Generation'),
  (63788645354, 'Yaoi Revolution'),
  (67060569633, 'The Yaoi Army'),
  (33570176714, 'Broccoli Books'),
  (11524411242, 'Alien Books'),
  (19521214791, 'Alma Books'),
  (54530421270, 'Blast Books'),
  (45401773146, 'Bandai Entertainment'),
  (59218078362, 'Cosmics Entertainment'),
  (31280328403, 'Ponent Mon'),
  (1598540469, 'Full Moon'),
  (54304548836, 'Drawn & Quarterly'),
  (5092912383, 'Constable & Robinson'),
  (49162369938, 'Fantagraphics'),
  (35850356862, 'Last Gasp'),
  (15238883443, 'VAST Visual'),
  (73419556562, 'Top Shelf Productions'),
  (22854278849, 'Top Cow'),
  (46392915565, 'POP Comics'),
  (41951848289, 'NBM Publishing'),
  (75228805133, 'Knopf Doubleday'),
  (37578413835, 'Star Fruit Books'),
  (8878653989, 'Studio Ironcat'),
  (33651239282, 'Glacier Bay Books'),
  (22692488707, 'Kaiten Books'),
  (25529084955, 'Tuttle'),
  (30205048771, 'HarperCollins Publishing'),
  (56388095716, 'Rotten Blossoms'),
  (36061101146, 'Winged Cloud'),
  (69250460773, 'Inklore'),
  (64872335847, 'Net Comics'),
  (18072473792, 'Kodama Tales Inc.'),
  (69375300810, 'PictureBox'),
  (77024346675, 'Living the Line, LLC.'),
  (48904058566, 'The Beguiling'),
  (27539542154, 'New York Review Comics'),
  (20640320884, 'New York Review Books'),
  (2927753879, 'New Directions Publishing'),
  (25903501713, 'Stone Bridge Press'),
  (65569643801, 'First Comics'),
  (75670888826, 'Image Comics'),
  (16375644401, 'IDW Publishing'),
  (20582399103, 'Scholastic'),
  (44845878087, 'Random House Graphic'),
  (21196623802, 'Silent Manga Audition'),
  (15061675665, 'Gutsoon! Entertainment'),
  (37871901000, 'Eclipse Comics'),
  (39416075733, 'Marvel Comics'),
  (47948808247, 'Button Books'),
  (27730830826, 'Bubbles Zine'),
  (27640327162, 'Drama Queen'),
  (15961325551, 'Kitty Media'),
  (6745775471, 'Radio Comix'),
  (47358931307, 'Studio Ekonte'),
  (64955406116, 'Manga Mavericks'),
  (23179207911, 'Sol Press'),
  (37264115269, 'Penguin Random House'),
  (61732584917, 'Penguin Random House Australia'),
  (50372459129, 'Penguin Random House UK'),
  (26075971894, 'Manga Classics'),
  (56127943439, 'Magnetic Press'),
  (35901919621, 'Peow2'),
  (34434578686, 'Nakama Press'),
  (30570263614, 'Animate International'),
  (75064766607, 'Shogakukan Asia'),
  (42827769428, 'No Starch Press'),
  (58690760826, 'DH Publishing'),
  (71755041469, 'Mahjong Pros'),
  (817750511, 'Chuang Yi'),
  (38912374057, 'Tanoshimi'),
  (30361225546, 'Hollow Press'),
  (3324997917, 'Black Hook Press'),
  (61772929241, 'Retrofit Comics'),
  (36625805115, 'Uncivilized'),
  (34807417049, 'JR Comics'),
  (69751988887, 'Blaft Publications'),
  (51866703280, 'Tyndale House'),
  (67416684337, 'Nintendo Co., Ltd.'),
  (66355153637, 'Floating World Comics'),
  (29865280444, 'Comicle'),
  (19340000322, 'Shusuisha inc.'),
  (3817873957, 'Cork')
on conflict (mu_publisher_id) do nothing;

-- One publisher's series, as [{mu_id, title, year}]. New ones wait for their page to be read (it
-- gives the type). One found not printed over a week ago is read again: publishers' notes change
-- when a digital title gets a printed edition. Returns how many wait because of this.
create or replace function public.english_list_from_publisher(p_publisher bigint, p_series jsonb)
returns integer language plpgsql security definer set search_path = public as $$
declare n integer;
begin
  insert into english_index as e (mu_id, title, type, year)
  select distinct on (r.mu_id) r.mu_id, left(r.title, 300), 'Unknown', r.year
  from jsonb_to_recordset(p_series) as r(mu_id bigint, title text, year smallint)
  where r.mu_id is not null and r.title <> ''
  order by r.mu_id
  on conflict (mu_id) do update set print = null
    where e.print is false and e.type in ('Manga', 'Manhwa', 'Manhua')
      and (e.checked_at is null or e.checked_at < now() - interval '7 days');
  get diagnostics n = row_count;
  update english_publishers set listed_at = now() where mu_publisher_id = p_publisher;
  return n;
end;
$$;
revoke all on function public.english_list_from_publisher(bigint, jsonb) from public, anon, authenticated;
grant execute on function public.english_list_from_publisher(bigint, jsonb) to service_role;

-- Printed books on the publishers' own lists (read 2026-12-29), for titles whose MangaUpdates
-- notes say only "Digital" or name another edition. Checked again with this proof.
insert into public.english_index as e (mu_id, title, type, year, print_proof) values
  (67109595079, 'The Fable', 'Manga', 2014, 'Kodansha, ISBN 9798888772447'),
  (58133898951, 'Shangri-La Frontier: Kusoge Hunter, Kami-gee ni Idoman to su', 'Manga', 2020, 'Kodansha, ISBN 9781646514823'),
  (33387177009, 'Koi to Uso', 'Manga', 2014, 'Kodansha, ISBN 9781632364999'),
  (13686185541, 'Yaiteru Futari', 'Manga', 2020, 'Kodansha, print release calendar'),
  (40283294490, 'Kuro no Shoukanshi', 'Manga', 2018, 'Yen Press, ISBN 9781975392222'),
  (26977861324, 'Medalist', 'Manga', 2020, 'Kodansha, ISBN 9798888771853'),
  (60881860791, 'Jitsu wa Ore, Saikyou deshita?', 'Manga', 2019, 'Kodansha, ISBN 9781646517701'),
  (34691121680, 'Majo to Yajuu (SATAKE Kousuke)', 'Manga', 2016, 'Kodansha, ISBN 9781646510214'),
  (32438703112, 'Franken Fran', 'Manga', 2006, 'Seven Seas, ISBN 9798888432358'),
  (76169560986, 'Black Jack', 'Manga', 1973, 'Kodansha, ISBN 9781647296155'),
  (43318975498, 'Kajiya de Hajimeru Isekai Slow Life', 'Manga', 2020, 'Yen Press, ISBN 9781718320703'),
  (40814871160, 'Seirei Gensouki - Konna Sekai de Deaeta Kimi ni (MINAZUKI Futago)', 'Manga', 2017, 'Yen Press, ISBN 9781718353442'),
  (1712540884, 'Honzuki no Gekokujou Part 1', 'Manga', 2015, 'Yen Press, ISBN 9781718372504'),
  (64503428384, 'Tonari no Seki-kun', 'Manga', 2010, 'Kodansha, ISBN 9781939130969'),
  (30271685851, 'Mayo Chiki!', 'Manga', 2010, 'Seven Seas, ISBN 9781937867058'),
  (30201431287, 'The Lady and Her Butler', 'Manhwa', 2017, 'Seven Seas, ISBN 9798891602908'),
  (42923941664, 'Hoshi Furu Oukoku no Nina', 'Manga', 2019, 'Kodansha, ISBN 9781646518609'),
  (64133044293, 'Tearmoon Teikoku Monogatari: Dantoudai kara Hajimaru, Hime no Tensei Gyakuten Story @COMIC', 'Manga', 2019, 'Yen Press, ISBN 9781718338517'),
  (15071532937, 'Honzuki no Gekokujou Part 2', 'Manga', 2018, 'Yen Press, ISBN 9781718372573'),
  (45868920657, 'Potion-danomi de Ikinobimasu!', 'Manga', 2017, 'Yen Press, ISBN 9781718372306'),
  (15910492960, 'Online Game Nakama to Sashi Off shitara Shokuba no Onijoushi ga Kita.', 'Manga', 2020, 'Kodansha, ISBN 9798888771235'),
  (74182917893, 'Shinigami-sama to 4-nin no Kanojo', 'Manga', 2013, 'Yen Press, ISBN 9781975320249'),
  (57602735502, 'Denjin N', 'Manga', 2019, 'Kodansha, ISBN 9798888778494'),
  (17396036904, 'Isshun de Chiryou Shiteita noni Yakudatazu to Tsuihou Sareta Tensai Chiyushi, Yami Healer to shite Tanoshiku Ikiru', 'Manga', 2022, 'Yen Press, ISBN 9781718337428'),
  (15172931231, 'Shaman King - Flowers', 'Manga', 2011, 'Kodansha, ISBN 9781646518166'),
  (76604664566, 'Shingeki! Kyojin Chuugakkou', 'Manga', 2012, 'Kodansha, ISBN 9781612629162'),
  (64691059829, 'Clockwork Planet', 'Manga', 2013, 'Kodansha, ISBN 9781632364470'),
  (13772617529, 'Douse, Koishiteshimau nda.', 'Manga', 2020, 'Kodansha, ISBN 9798888771150'),
  (10984849928, 'Honzuki no Gekokujou Part 3', 'Manga', 2018, 'Yen Press, ISBN 9781718372696'),
  (14010698120, 'Seiken no Blacksmith', 'Manga', 2009, 'Seven Seas, ISBN 9781937867324'),
  (11116667890, 'Taboo-Tattoo', 'Manga', 2009, 'Yen Press, ISBN 9780316268905'),
  (40596614259, 'Amaesasete Hinamori-san!', 'Manga', 2021, 'Kodansha, ISBN 9798888772188'),
  (20076742095, 'Abe-kun ni Nerawaretemasu', 'Manga', 2018, 'Kodansha, print release calendar'),
  (64047847524, 'Adachi to Shimamura', 'Manga', 2016, 'Yen Press, ISBN 9781975320034'),
  (70128395065, 'Fujiwara Hakushaku no Junan', 'Manga', 2014, 'Yen Press, ISBN 9781975358051'),
  (6016890632, 'Dokusai Grimoire', 'Manga', 2011, 'Seven Seas, ISBN 9781937867935'),
  (35128227245, 'Dive!!', 'Manga', 2007, 'Yen Press, ISBN 9781975328573'),
  (21236694871, 'Elden Ring: Tooki Hazama no Monogatari', 'Manga', 2024, 'Yen Press, ISBN 9798855430592'),
  (20704478813, 'Fairy Girls', 'Manga', 2014, 'Kodansha, ISBN 9781632361844'),
  (67933129667, 'Fuku-Fuku Funya~n', 'Manga', 1988, 'Kodansha, ISBN 9781942993438'),
  (42843338594, 'Golosseum', 'Manga', 2015, 'Kodansha, ISBN 9781632366955'),
  (70380965062, 'Ore Alice - Danjo Gyakuten', 'Manga', 2012, 'Seven Seas, ISBN 9781626920651'),
  (67988990337, 'Ore, Akuyaku Kishidanchou ni Tensei suru', 'Manga', 2025, 'Seven Seas, ISBN 9798902096764'),
  (18219403751, 'Infinite Dendrogram', 'Manga', 2016, 'Yen Press, ISBN 9781718355804'),
  (15124248819, 'Jack Frost', 'Manhwa', 2007, 'Yen Press, ISBN 9780759529540'),
  (57515241782, 'Hell Blade', 'Manhwa', 2009, 'Seven Seas, ISBN 9781935934769'),
  (9050071714, 'Kanokon', 'Manga', 2007, 'Seven Seas, ISBN 9781626920125'),
  (23949105386, 'Kigurumi Boueitai', 'Manga', 2013, 'Kodansha, ISBN 9781632364906'),
  (204232835, 'Log Horizon', 'Manga', 2012, 'Yen Press, ISBN 9780316383066'),
  (28948805405, 'Itoshi no Muco', 'Manga', 2011, 'Kodansha, ISBN 9781647292393'),
  (18151967588, 'Make wa Tada no Mahou janai no: Beginners', 'Manga', 2018, 'Seven Seas, ISBN 9781645054467'),
  (78353879955, 'Mamama - Mahou Iinchou Mako-chan Mahou Shidou', 'Manga', 2010, 'Seven Seas, ISBN 9781626927506'),
  (66567065096, 'My Boyfriend Is a Vampire', 'Manhwa', 2010, 'Seven Seas, ISBN 9781935934110'),
  (5640918210, 'Sodachi Sugita Tama: Uchi no Kai Neko ga Sekai Saikyou ni Narimashita?!', 'Manga', 2025, 'Seven Seas, ISBN 9798902096740'),
  (39153152118, 'Nekogahara', 'Manga', 2015, 'Kodansha, ISBN 9781632363657'),
  (35831288932, 'Senran Kagura - Shoujotachi no Shinei', 'Manga', 2011, 'Seven Seas, ISBN 9781626920262'),
  (46363475340, 'Suzunari!', 'Manga', 2006, 'Yen Press, ISBN 9780759530720'),
  (46726679432, 'Sekigan, Sekiwan, Sekkyaku no Majutsushi - Mori no Koya ni Komotteitara Haya 2000-nen. Kizukeba Majin to Yobareteita. Boku wa Tada Majutsu no Tankyuu wo Shitai Dake na no ni', 'Manga', 2023, 'Seven Seas, ISBN 9798898635473'),
  (16437142677, 'Venus Versus Virus', 'Manga', 2005, 'Seven Seas, ISBN 9781933164489'),
  (70519957760, 'Christie High Tension', 'Manga', 2007, 'Seven Seas, ISBN 9781935934868'),
  (44204403380, 'Zero no Tsukaima', 'Manga', 2006, 'Seven Seas, ISBN 9781934876077'),
  (48303451390, 'Zukyun x Bakyun', 'Manga', 2023, 'Seven Seas, ISBN 9798905684418'),
  (54152558400, 'Übel Blatt II: Shiseru Ou no Kishidan', 'Manga', 2024, 'Yen Press, ISBN 9798855449877'),
  (9201285558, 'Maou ni Natta node, Dungeon Tsukutte Jingai Musume to Honobono Suru', 'Manga', 2018, 'Yen Press, ISBN 9781718341531'),
  (16823802515, 'Doukutsu-ou kara Hajimeru Rakuen Life: Bannou no Saikutsu Skill de Saikyou ni!?', 'Manga', 2020, 'Yen Press, ISBN 9781718335523'),
  (17528439054, 'Ryoumin 0-nin Start no Henkyou Ryoushusama', 'Manga', 2018, 'Yen Press, ISBN 9781718397415'),
  (57233515620, 'Love So Pure', 'Manhwa', 2020, 'Yen Press, ISBN 9798400907043'),
  (72632655514, 'Kon''yakusha ga Uwaki Aite to Kakeochi Shimashita. Ouji Denka ni Dekiai Sarete Shiawase nanode, Imasara Modoritai to Iwaretemo Komarimasu.', 'Manga', 2024, 'Yen Press, ISBN 9781718319820'),
  (62335682579, 'Kabe-saa Doujin Sakka no Nekoyashiki-kun wa Shounin Yokkyuu o Kojiraseteiru', 'Manga', 2020, 'Yen Press, ISBN 9781718335653'),
  (76163277592, 'Koujo Denka no Kateikyoushi', 'Manga', 2018, 'Yen Press, ISBN 9781718344587')
on conflict (mu_id) do update set print_proof = excluded.print_proof,
  print = case when e.print then true end
  where e.print_proof is distinct from excluded.print_proof;

-- The Catalog totals page: held titles are not waiting to be added. Otherwise unchanged.
create or replace function public.catalog_totals() returns jsonb
language plpgsql stable security definer set search_path = public as $$
begin
  if not public.is_admin() then
    raise exception 'Only an admin can see the catalog totals' using errcode = 'insufficient_privilege';
  end if;
  return (
    with book as (
      select series_id, isbn is not null as has_isbn,
             (cover_copy is not null or cover_path is not null) as has_cover
      from volumes
    ),
    books as (
      select count(*) as total,
             count(*) filter (where has_cover) as with_cover,
             count(*) filter (where not has_isbn) as no_isbn,
             count(*) filter (where not has_cover and has_isbn) as no_cover_with_isbn
      from book
    ),
    per_series as (
      select series_id, bool_or(has_cover) as has_cover from book group by series_id
    ),
    -- The app shows a series' own picture or, failing that, one of its books' covers.
    listed as (
      select count(*) as total,
             count(*) filter (where p.series_id is null) as no_books,
             count(*) filter (where s.cover_url is null and not coalesce(p.has_cover, false)) as no_cover,
             count(*) filter (where cardinality(s.health_problems) > 0) as flagged
      from series s left join per_series p on p.series_id = s.id
    ),
    -- Why series are flagged, by the wording of _shared/health.ts. One series can have several.
    problems as (
      select count(distinct s.id) filter (where p like 'No English volumes%' or p like 'No book found%'
               or p like 'Missing %' or p like 'MangaUpdates lists%') as books_missing,
             count(distinct s.id) filter (where p like 'No cover%') as covers_missing,
             count(distinct s.id) filter (where p like 'Not known which volumes%') as contents_unknown,
             count(distinct s.id) filter (where p like 'ISBN from a different publisher%') as odd_isbn
      from series s cross join lateral unnest(s.health_problems) p
    ),
    -- Printed in English by MangaUpdates' list, and in the catalogue under none of its ids.
    to_add as (
      select count(*) as total
      from english_index e
      where e.print
        and e.held is null
        and not exists (select 1 from series s where s.id = e.series_id)
        and not exists (select 1 from series s where s.mangaupdates_id = e.mu_id)
        and not exists (select 1 from series s where s.anilist_id = e.anilist_id)
    ),
    -- Pairs of series listing the same book (as possible_duplicates, without its limit).
    shared as (
      select count(*) as total from (
        select distinct a.series_id, b.series_id
        from volumes a join volumes b on b.isbn = a.isbn and a.series_id < b.series_id
      ) pairs
    )
    select jsonb_build_object(
      'counted_at', now(),
      'series', listed.total,
      'books', books.total,
      'books_with_cover', books.with_cover,
      'series_to_add', to_add.total,
      'books_no_isbn', books.no_isbn,
      'books_no_cover', books.total - books.with_cover,
      'books_no_cover_with_isbn', books.no_cover_with_isbn,
      'series_no_books', listed.no_books,
      'series_no_cover', listed.no_cover,
      'series_flagged', listed.flagged,
      'flagged_books_missing', problems.books_missing,
      'flagged_covers_missing', problems.covers_missing,
      'flagged_contents_unknown', problems.contents_unknown,
      'flagged_odd_isbn', problems.odd_isbn,
      'possible_duplicates', shared.total
    )
    from listed, books, problems, to_add, shared
  );
end;
$$;
revoke all on function public.catalog_totals() from public, anon;
grant execute on function public.catalog_totals() to authenticated;
