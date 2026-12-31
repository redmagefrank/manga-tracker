-- Books Yen Press prints that the catalog lacked, from its own title pages (Dec 31; the list is in the pull request).
-- 454 are new rows; 241 were listed without an ISBN and get theirs; 29 had another book's or edition's and get the right one. Rows are
-- updated in place, so owned, read and wishlist marks stay. covers_from/to are set only where Yen Press says which
-- volumes a book holds, or for a complete omnibus; any other collected book is 'manual' with no range. Safe to run again.

-- Paper books from its novel line that its addresses don't call novels: kept out from now on.
insert into public.yen_titles (isbn, kind, read_at)
select unnest(string_to_array('9780316448277,9780316448291,9780316469920,9780316471862,9781975303709,9781975303921,9781975308728,9781975312916,9781975314217,9781975314811,9781975315672,9781975315696,9781975316419,9781975318314,9781975318338,9781975318352,9781975318550,9781975318697,9781975319519,9781975319670,9781975319694,9781975319717,9781975325718,9781975325732,9781975325756,9781975325770,9781975325794,9781975326876,9781975326883,9781975326913,9781975326937,9781975326951,9781975327354,9781975327378,9781975328610,9781975329310,9781975333676,9781975333867,9781975335137,9781975335465,9781975335489,9781975335809,9781975336011,9781975336455,9781975337865,9781975337889,9781975337902,9781975337926,9781975337940,9781975337964,9781975338015,9781975339050,9781975339067,9781975339074,9781975339081,9781975339654,9781975339791,9781975340537,9781975340551,9781975340575,9781975343422,9781975344177,9781975345617,9781975347802,9781975347826,9781975347840,9781975347864,9781975347956,9781975347970,9781975348250,9781975348335,9781975350062,9781975350956,9781975351588,9781975351694,9781975352103,9781975352127,9781975352226,9781975353117,9781975360122,9781975360290,9781975360504,9781975360528,9781975360887,9781975361938,9781975362416,9781975363079,9781975364458,9781975366308,9781975367572,9781975367596,9781975367619,9781975367763,9781975367824,9781975367886,9781975368975,9781975369446,9781975370077,9781975370251,9781975370336,9781975370596,9781975370619,9781975370633,9781975370657,9781975370671,9781975370695,9781975370718,9781975370732,9781975370756,9781975371050,9781975371074,9781975371098,9781975371111,9781975371135,9781975371173,9781975371197,9781975371210,9781975371234,9781975371258,9781975373061,9781975373177,9781975373191,9781975373214,9781975373238,9781975373993,9781975374143,9781975374167,9781975374990,9781975375010,9781975375034,9781975375058,9781975375072,9781975375096,9781975376697,9781975378684,9781975378707,9781975378721,9781975378745,9781975378769,9781975378783,9781975378806,9781975378820,9781975378844,9781975378929,9781975379568,9781975379582,9781975379889,9781975379902,9781975379926,9781975379988,9781975380632,9781975382353,9781975382360,9781975382377,9781975382384,9781975382391,9781975382407,9781975382605,9781975382636,9781975382650,9781975382674,9781975383312,9781975388331,9781975388713,9781975388737,9781975388751,9781975388775,9781975388799,9781975388812,9781975388935,9781975389116,9781975389468,9781975389482,9781975389505,9781975389529,9781975390440,9781975392024,9781975392390,9781975392413,9781975392437,9781975392499,9781975392550,9781975392611,9781975392666,9781975393502,9781975393687,9781975393830,9781975393908,9781975393922,9781975394080,9781975394271,9781975394295,9781975394844,9781975397180,9781975397203,9781975397661,9781975397791,9781975397814,9781975397951,9781975399368,9781975399887,9798855400250,9798855400373,9798855400717,9798855400878,9798855400892,9798855400915,9798855401103,9798855401202,9798855401226,9798855401264,9798855402834,9798855405361,9798855405743,9798855405767,9798855407037,9798855407051,9798855407075,9798855407334,9798855407372,9798855407495,9798855407518,9798855407570,9798855407594,9798855407679,9798855407693,9798855407716,9798855408317,9798855408577,9798855408591,9798855408713,9798855408737,9798855408904,9798855409949,9798855410273,9798855410808,9798855410822,9798855410860,9798855411362,9798855412499,9798855413083,9798855413137,9798855413151,9798855413175,9798855413199,9798855413779,9798855414271,9798855414288,9798855414295,9798855416862,9798855417425,9798855417852,9798855418279,9798855418576,9798855418590,9798855418620,9798855418767,9798855418781,9798855419467,9798855419641,9798855421514,9798855421927,9798855421989,9798855422474,9798855422535,9798855422573,9798855423051,9798855423556,9798855423587,9798855423693,9798855423723,9798855423754,9798855424324,9798855424362,9798855424447,9798855424478,9798855424539,9798855424775,9798855426939,9798855426960,9798855426991,9798855427448,9798855427479,9798855427912,9798855427936,9798855428780,9798855430141,9798855430165,9798855430189,9798855430363,9798855433647,9798855433890,9798855434057,9798855434484,9798855434521,9798855436280,9798855436303,9798855437072,9798855437713,9798855437775,9798855438192,9798855438215,9798855438277,9798855438499,9798855438970,9798855439748,9798855439977,9798855440102,9798855440164,9798855440645,9798855440928,9798855440959,9798855441208,9798855441352,9798855442014,9798855442021,9798855442120,9798855442182,9798855443295,9798855443639,9798855443752,9798855443783,9798855443981,9798855445350,9798855447323,9798855447361,9798855447392,9798855447859,9798855449587', ',')), 'novel', now()
on conflict (isbn) do update set kind = 'novel';

-- Two books in the wrong place: a Yen On novel, and an anthology's third book saved as Lycoris Recoil 7.
drop table if exists wrong_book;
create temp table wrong_book (series_id uuid, isbn text);
insert into wrong_book values
  ('71aca273-b1f3-4f1f-b3f6-ddd67a8f68e9', '9798855428780'), -- Kyoukai no Melody 1 (the novel)
  ('e06fbb10-d358-400e-a071-9013b54af95b', '9798855415025'); -- Lycoris Recoil 7 (Official Comic Anthology: Reload 3)
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, why, checked_by, rules)
select v.series_id, v.isbn, v.edition, v.number, 'refused', null, 'person', 2
from wrong_book b join public.volumes v on v.series_id = b.series_id and v.isbn = b.isbn
on conflict (series_id, isbn) do update
set verdict = excluded.verdict, why = excluded.why, checked_by = 'person', checked_at = now();
delete from public.volumes v using wrong_book b
where v.series_id = b.series_id and v.isbn = b.isbn and v.source is distinct from 'manual'
  and not exists (select 1 from public.user_volumes u where u.volume_id = v.id);
update public.volumes v
set isbn = null, source = case when v.source = 'manual' then 'manual' else 'inferred' end, release_date = null,
    cover_url = null, cover_path = null, cover_link = null, cover_copy = null, cover_copy_bytes = null, cover_checked_at = null
from wrong_book b where v.series_id = b.series_id and v.isbn = b.isbn;
drop table wrong_book;

-- `wrong` is the number the row has now, where it isn't this book's paper edition; `other` says whether it is another real book's.
drop table if exists yen_books;
create temp table yen_books (series_id uuid, edition text, number int, isbn text, released date, cfrom int, cto int, source text, wrong text, other boolean);
insert into yen_books values
  ('8d6dfe35-249a-4269-8f57-76f077396cea', 'standard', 1, '9781718335516', '2027-01-26', null, null, 'imported', null, false), -- A Cave King’s Road to Paradise: Climbing to the Top with My Almighty Mining Skills! 1
  ('8d6dfe35-249a-4269-8f57-76f077396cea', 'standard', 2, '9781718335523', '2027-03-23', null, null, 'imported', null, false), -- A Cave King’s Road to Paradise: Climbing to the Top with My Almighty Mining Skills! 2
  ('8d6dfe35-249a-4269-8f57-76f077396cea', 'standard', 3, '9781718335530', '2027-05-25', null, null, 'imported', null, false), -- A Cave King’s Road to Paradise: Climbing to the Top with My Almighty Mining Skills! 3
  ('f88b47f5-67a8-44de-8faa-8776cbb8858e', 'standard', 1, '9798855419443', '2026-05-12', null, null, 'imported', null, false), -- A Long & Short Love Story 1
  ('26667676-8ef1-4d42-8082-d1f4484f29d7', 'standard', 2, '9798855423624', '2026-10-27', null, null, 'imported', null, false), -- A Timid Lady was Turned into an Ugly Cat, but on the Verge of Fainting Is Picked Up by the Most Fearsome Military Duke 2
  ('939fd4e1-1495-439e-a0d4-f4e6ae7f18ea', 'standard', 1, '9781975375898', '2024-03-19', null, null, 'imported', null, false), -- Adults' Picture Book 1
  ('939fd4e1-1495-439e-a0d4-f4e6ae7f18ea', 'standard', 2, '9781975375911', '2024-06-18', null, null, 'imported', null, false), -- Adults' Picture Book 2
  ('68c0931f-a3d8-4a24-baec-9764c8c47596', 'standard', 6, '9798855435993', '2027-04-27', null, null, 'imported', null, false), -- Agents of the Four Seasons: Dance of Spring 6
  ('f7271d5a-944e-496a-8a31-cc4905114a3e', 'standard', 1, '9798855425314', '2026-07-28', null, null, 'imported', null, false), -- Akegarasu Yume Koiuta 1
  ('2e483791-23f4-4c5d-b65e-cd4b308b3192', 'standard', 1, '9781975361051', '2023-03-21', null, null, 'imported', null, false), -- Akuyaku Reijou wa Kyou mo Karei ni Anyaku Suru: Tsuihou-go mo Oshi no Tame ni Akutou to shite Shien Shimasu! 1
  ('2e483791-23f4-4c5d-b65e-cd4b308b3192', 'standard', 2, '9781975373559', '2023-10-31', null, null, 'imported', null, false), -- Akuyaku Reijou wa Kyou mo Karei ni Anyaku Suru: Tsuihou-go mo Oshi no Tame ni Akutou to shite Shien Shimasu! 2
  ('2e483791-23f4-4c5d-b65e-cd4b308b3192', 'standard', 3, '9781975375515', '2024-02-20', null, null, 'imported', null, false), -- Akuyaku Reijou wa Kyou mo Karei ni Anyaku Suru: Tsuihou-go mo Oshi no Tame ni Akutou to shite Shien Shimasu! 3
  ('2e483791-23f4-4c5d-b65e-cd4b308b3192', 'standard', 4, '9798855410174', '2025-03-25', null, null, 'imported', null, false), -- Akuyaku Reijou wa Kyou mo Karei ni Anyaku Suru: Tsuihou-go mo Oshi no Tame ni Akutou to shite Shien Shimasu! 4
  ('2e483791-23f4-4c5d-b65e-cd4b308b3192', 'standard', 5, '9798855420593', '2026-01-20', null, null, 'imported', null, false), -- Akuyaku Reijou wa Kyou mo Karei ni Anyaku Suru: Tsuihou-go mo Oshi no Tame ni Akutou to shite Shien Shimasu! 5
  ('2e483791-23f4-4c5d-b65e-cd4b308b3192', 'standard', 6, '9798855436167', '2026-10-27', null, null, 'imported', null, false), -- Akuyaku Reijou wa Kyou mo Karei ni Anyaku Suru: Tsuihou-go mo Oshi no Tame ni Akutou to shite Shien Shimasu! 6
  ('fcbfe86e-e75d-473a-9e7d-09f116f30a57', 'standard', 1, '9781975372170', '2024-11-19', null, null, 'imported', null, false), -- All or Nothing 1
  ('877d91cc-9168-4ae9-832a-46ebe22bdd15', 'standard', 4, '9798855428315', '2027-04-27', null, null, 'imported', null, false), -- Almark 4
  ('1b9cae79-8ad6-4882-9503-8578526e014b', 'standard', 2, '9798855417890', '2026-06-23', null, null, 'imported', null, false), -- Animan 2
  ('1b9cae79-8ad6-4882-9503-8578526e014b', 'standard', 3, '9798855439588', '2027-01-26', null, null, 'imported', null, false), -- Animan 3
  ('5df03e78-cbe5-4085-806a-db64f80ceae4', 'standard', 1, '9780316272179', '2016-05-24', null, null, 'imported', null, false), -- Anne Happy: Unhappy Go Lucky! 1
  ('5df03e78-cbe5-4085-806a-db64f80ceae4', 'standard', 2, '9780316276122', '2016-08-30', null, null, 'imported', null, false), -- Anne Happy: Unhappy Go Lucky! 2
  ('5df03e78-cbe5-4085-806a-db64f80ceae4', 'standard', 4, '9780316317887', '2017-02-28', null, null, 'imported', null, false), -- Anne Happy: Unhappy Go Lucky! 4
  ('5df03e78-cbe5-4085-806a-db64f80ceae4', 'standard', 5, '9780316471633', '2017-05-23', null, null, 'imported', null, false), -- Anne Happy: Unhappy Go Lucky! 5
  ('5df03e78-cbe5-4085-806a-db64f80ceae4', 'standard', 6, '9780316559683', '2017-08-22', null, null, 'imported', null, false), -- Anne Happy: Unhappy Go Lucky! 6
  ('d8f665fe-4740-44b0-b30b-c4c6f81b3d55', 'standard', 3, '9780316553353', '2017-02-21', null, null, 'imported', null, false), -- Aoharu x Kikanjuu 3
  ('d8f665fe-4740-44b0-b30b-c4c6f81b3d55', 'standard', 4, '9780316435666', '2017-04-18', null, null, 'imported', null, false), -- Aoharu x Kikanjuu 4
  ('d8f665fe-4740-44b0-b30b-c4c6f81b3d55', 'standard', 6, '9780316435680', '2017-08-22', null, null, 'imported', null, false), -- Aoharu x Kikanjuu 6
  ('d8f665fe-4740-44b0-b30b-c4c6f81b3d55', 'standard', 7, '9780316435703', '2017-11-07', null, null, 'imported', null, false), -- Aoharu x Kikanjuu 7
  ('d8f665fe-4740-44b0-b30b-c4c6f81b3d55', 'standard', 9, '9780316416047', '2018-02-27', null, null, 'imported', null, false), -- Aoharu x Kikanjuu 9
  ('d8f665fe-4740-44b0-b30b-c4c6f81b3d55', 'standard', 10, '9781975300302', '2018-04-24', null, null, 'imported', null, false), -- Aoharu x Kikanjuu 10
  ('d8f665fe-4740-44b0-b30b-c4c6f81b3d55', 'standard', 12, '9781975354831', '2018-08-21', null, null, 'imported', null, false), -- Aoharu x Kikanjuu 12
  ('d8f665fe-4740-44b0-b30b-c4c6f81b3d55', 'standard', 13, '9781975302443', '2018-10-30', null, null, 'imported', null, false), -- Aoharu x Kikanjuu 13
  ('1bebed86-d616-4cb3-8efc-e0f83f0a46b0', 'standard', 1, '9781975360580', '2023-06-20', null, null, 'imported', null, false), -- Appare-Ranman! 1
  ('40671108-bc9d-4a36-bff4-1ddd216121db', 'omnibus', 1, '9780316219969', '2012-11-20', null, null, 'manual', null, false), -- Aron's Absurd Armada (omnibus) 1
  ('40671108-bc9d-4a36-bff4-1ddd216121db', 'omnibus', 2, '9780316219976', '2013-06-25', null, null, 'manual', null, false), -- Aron's Absurd Armada (omnibus) 2
  ('090f5cf1-68e4-4d5c-9087-4b9e4602f2f4', 'standard', 1, '9781718372504', '2020-09-01', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 1 If there aren't any books, I'll just have make some! 1
  ('090f5cf1-68e4-4d5c-9087-4b9e4602f2f4', 'standard', 2, '9781718372511', '2020-11-03', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 1 If there aren't any books, I'll just have make some! 2
  ('090f5cf1-68e4-4d5c-9087-4b9e4602f2f4', 'standard', 3, '9781718372528', '2021-01-05', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 1 If there aren't any books, I'll just have make some! 3
  ('090f5cf1-68e4-4d5c-9087-4b9e4602f2f4', 'standard', 4, '9781718372535', '2021-04-06', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 1 If there aren't any books, I'll just have make some! 4
  ('090f5cf1-68e4-4d5c-9087-4b9e4602f2f4', 'standard', 5, '9781718372542', '2021-05-04', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 1 If there aren't any books, I'll just have make some! 5
  ('090f5cf1-68e4-4d5c-9087-4b9e4602f2f4', 'standard', 6, '9781718372559', '2021-07-06', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 1 If there aren't any books, I'll just have make some! 6
  ('090f5cf1-68e4-4d5c-9087-4b9e4602f2f4', 'standard', 7, '9781718372566', '2021-09-21', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 1 If there aren't any books, I'll just have make some! 7
  ('059e55e4-fba0-4aba-a90e-6fbad5e80f5f', 'standard', 1, '9781718372573', '2022-01-11', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 2 I'll even join the temple to read books! 1
  ('059e55e4-fba0-4aba-a90e-6fbad5e80f5f', 'standard', 2, '9781718372580', '2022-03-29', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 2 I'll even join the temple to read books! 2
  ('059e55e4-fba0-4aba-a90e-6fbad5e80f5f', 'standard', 3, '9781718372597', '2022-06-07', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 2 I'll even join the temple to read books! 3
  ('059e55e4-fba0-4aba-a90e-6fbad5e80f5f', 'standard', 4, '9781718372603', '2022-10-04', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 2 I'll even join the temple to read books! 4
  ('059e55e4-fba0-4aba-a90e-6fbad5e80f5f', 'standard', 5, '9781718372610', '2022-12-13', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 2 I'll even join the temple to read books! 5
  ('059e55e4-fba0-4aba-a90e-6fbad5e80f5f', 'standard', 6, '9781718372627', '2023-04-18', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 2 I'll even join the temple to read books! 6
  ('059e55e4-fba0-4aba-a90e-6fbad5e80f5f', 'standard', 7, '9781718372634', '2023-08-08', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 2 I'll even join the temple to read books! 7
  ('059e55e4-fba0-4aba-a90e-6fbad5e80f5f', 'standard', 9, '9781718372658', '2025-02-11', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 2 I'll even join the temple to read books! 9
  ('059e55e4-fba0-4aba-a90e-6fbad5e80f5f', 'standard', 10, '9781718372665', '2026-11-10', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 2 I'll even join the temple to read books! 10
  ('059e55e4-fba0-4aba-a90e-6fbad5e80f5f', 'standard', 11, '9781718372672', '2027-03-09', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 2 I'll even join the temple to read books! 11
  ('60bedd7b-c81b-4e0e-9398-db321a717ca0', 'standard', 1, '9781718372696', '2024-04-09', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 3 Let's spread books through the duchy! 1
  ('60bedd7b-c81b-4e0e-9398-db321a717ca0', 'standard', 2, '9781718372702', '2024-08-13', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 3 Let's spread books through the duchy! 2
  ('60bedd7b-c81b-4e0e-9398-db321a717ca0', 'standard', 3, '9781718372719', '2025-06-10', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 3 Let's spread books through the duchy! 3
  ('60bedd7b-c81b-4e0e-9398-db321a717ca0', 'standard', 4, '9781718372726', '2025-10-14', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 3 Let's spread books through the duchy! 4
  ('60bedd7b-c81b-4e0e-9398-db321a717ca0', 'standard', 5, '9781718372733', '2027-01-12', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 3 Let's spread books through the duchy! 5
  ('60bedd7b-c81b-4e0e-9398-db321a717ca0', 'standard', 6, '9781718372740', '2027-05-11', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 3 Let's spread books through the duchy! 6
  ('6609941b-46c0-4ee5-94c1-a23f122951bd', 'standard', 1, '9781718373105', '2025-12-09', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 4 I want to save the Royal Academy's library! 1
  ('6609941b-46c0-4ee5-94c1-a23f122951bd', 'standard', 2, '9781718373112', '2026-02-10', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 4 I want to save the Royal Academy's library! 2
  ('6609941b-46c0-4ee5-94c1-a23f122951bd', 'standard', 3, '9781718373129', '2026-04-13', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 4 I want to save the Royal Academy's library! 3
  ('6609941b-46c0-4ee5-94c1-a23f122951bd', 'standard', 4, '9781718373136', '2026-06-09', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 4 I want to save the Royal Academy's library! 4
  ('6609941b-46c0-4ee5-94c1-a23f122951bd', 'standard', 5, '9781718373143', '2026-08-11', null, null, 'imported', null, false), -- Ascendance of a Bookworm ~I'll do anything to become a librarian!~ Part 4 I want to save the Royal Academy's library! 5
  ('3097c372-858f-4ac1-964a-d5f62e3bf164', 'deluxe', 1, '9798855431445', '2026-01-27', null, null, 'manual', null, false), -- Battle Royale (deluxe) 1
  ('3097c372-858f-4ac1-964a-d5f62e3bf164', 'deluxe', 3, '9798855431483', '2026-12-15', null, null, 'manual', null, false), -- Battle Royale (deluxe) 3
  ('3097c372-858f-4ac1-964a-d5f62e3bf164', 'deluxe', 4, '9798855431506', '2027-06-22', null, null, 'manual', null, false), -- Battle Royale (deluxe) 4
  ('3b7daaa0-180f-4387-8d8c-f026849f8341', 'standard', 3, '9798855428582', '2027-06-22', null, null, 'imported', null, false), -- Battlefront of the Great Powers 3
  ('ce347a0f-3e07-48f0-8d5e-d7f7e7d63425', 'standard', 5, '9781975397623', '2027-01-26', null, null, 'imported', null, false), -- Be My Worst Nightmare! 5
  ('40e4a2ee-2fa9-4898-938a-2dca2143e689', 'standard', 2, '9798855410426', '2026-07-28', null, null, 'imported', null, false), -- Beatrice 2
  ('40e4a2ee-2fa9-4898-938a-2dca2143e689', 'standard', 3, '9798855439809', '2026-12-08', null, null, 'imported', null, false), -- Beatrice 3
  ('40e4a2ee-2fa9-4898-938a-2dca2143e689', 'standard', 4, '9798855439823', '2027-04-27', null, null, 'imported', null, false), -- Beatrice 4
  ('8f96b2d4-4c22-422b-b880-aa05e1758271', 'standard', 2, '9798855421828', '2026-12-15', null, null, 'imported', null, false), -- Beneath the Fur 2
  ('e1976b8a-75db-469b-9e8a-35921c8c1d32', 'standard', 3, '9781975336776', '2021-11-02', null, null, 'imported', null, false), -- Bestia (SANDA Makoto) 3
  ('838cf73c-d8a9-4d8a-aa38-90555377633c', 'standard', 10, '9798400905810', '2027-03-09', null, null, 'imported', null, false), -- Beware the Villainess! 10
  ('838cf73c-d8a9-4d8a-aa38-90555377633c', 'standard', 11, '9798400907241', '2027-06-15', null, null, 'imported', null, false), -- Beware the Villainess! 11
  ('10e8f53b-8439-4a65-91a8-741ee3e170d1', 'standard', 1, '9780316345033', '2015-09-22', null, null, 'imported', null, false), -- Black Bullet 1
  ('10e8f53b-8439-4a65-91a8-741ee3e170d1', 'standard', 4, '9780316272360', '2016-06-28', null, null, 'imported', null, false), -- Black Bullet 4
  ('dc749f94-39c8-49db-8a41-dfc4bf99461b', 'standard', 36, '9798855455335', '2027-06-22', null, null, 'imported', null, false), -- Black Butler 36
  ('5d927a70-2e7e-42c3-8a01-3678aed6b2f5', 'standard', 8, '9798855425390', '2026-07-28', null, null, 'imported', null, false), -- Black Summoner 8
  ('5d927a70-2e7e-42c3-8a01-3678aed6b2f5', 'standard', 9, '9798855425406', '2026-10-27', null, null, 'imported', null, false), -- Black Summoner 9
  ('5d927a70-2e7e-42c3-8a01-3678aed6b2f5', 'standard', 10, '9798855450415', '2027-06-22', null, null, 'imported', null, false), -- Black Summoner 10
  ('ffd29fb6-2dec-4c60-a833-e03e7ab2f021', 'standard', 6, '9798855445565', '2027-03-23', null, null, 'imported', null, false), -- Blade & Bastard 6
  ('65b43677-4159-4a24-bcfa-cd7dab3c4fb6', 'standard', 5, '9798855428179', '2027-06-22', null, null, 'imported', null, false), -- Bocchi the Rock! Comic Anthology 5
  ('2da27261-8910-4b0f-a233-d6f806e8b9e0', 'standard', 4, '9798855423846', '2026-12-15', null, null, 'imported', null, false), -- Bocchi the Rock! Side Story: Kikuri Hiroi's Heavy-Drinking Diary 4
  ('b6e24e75-f643-446a-9d6b-7b4c32fcf743', 'standard', 1, '9798855432725', '2026-11-24', null, null, 'imported', null, false), -- Boku no Kanojo wa Dekkawaii 1
  ('b6e24e75-f643-446a-9d6b-7b4c32fcf743', 'standard', 2, '9798855449839', '2027-03-23', null, null, 'imported', null, false), -- Boku no Kanojo wa Dekkawaii 2
  ('c7209fba-af61-4be8-a1f3-6967ada0db6c', 'standard', 1, '9798855430516', '2026-10-27', null, null, 'imported', null, false), -- Boku no Tsugai wa Neko Shinshi Gaiden 1
  ('82e5cede-38d4-4349-9c5d-beb34214504b', 'standard', 1, '9781975379124', '2024-01-23', null, null, 'imported', null, false), -- Bride of the Barrier Master 1
  ('82e5cede-38d4-4349-9c5d-beb34214504b', 'standard', 2, '9781975393168', '2024-06-18', null, null, 'imported', null, false), -- Bride of the Barrier Master 2
  ('82e5cede-38d4-4349-9c5d-beb34214504b', 'standard', 3, '9798855407778', '2024-11-26', null, null, 'imported', null, false), -- Bride of the Barrier Master 3
  ('82e5cede-38d4-4349-9c5d-beb34214504b', 'standard', 4, '9798855415568', '2025-06-24', null, null, 'imported', null, false), -- Bride of the Barrier Master 4
  ('82e5cede-38d4-4349-9c5d-beb34214504b', 'standard', 5, '9798855420999', '2026-01-20', null, null, 'imported', null, false), -- Bride of the Barrier Master 5
  ('82e5cede-38d4-4349-9c5d-beb34214504b', 'standard', 7, '9798855448733', '2027-02-23', null, null, 'imported', null, false), -- Bride of the Barrier Master 7
  ('4cfd5343-ab08-49d4-90a9-b34834e764f9', 'standard', 9, '9780316468237', '2018-12-11', null, null, 'imported', '9780316468435', false), -- Bungo Stray Dogs 9
  ('d7b90ebb-e83b-4e5f-a049-7114ef720563', 'standard', 2, '9781975399788', '2024-11-19', null, null, 'imported', null, false), -- Bungo Stray Dogs: The Official Comic Anthology 2
  ('d7b90ebb-e83b-4e5f-a049-7114ef720563', 'standard', 3, '9781975399801', '2025-04-22', null, null, 'imported', null, false), -- Bungo Stray Dogs: The Official Comic Anthology 3
  ('d7b90ebb-e83b-4e5f-a049-7114ef720563', 'standard', 4, '9781975399825', '2025-08-26', null, null, 'imported', null, false), -- Bungo Stray Dogs: The Official Comic Anthology 4
  ('d7b90ebb-e83b-4e5f-a049-7114ef720563', 'standard', 5, '9781975399849', '2026-02-24', null, null, 'imported', null, false), -- Bungo Stray Dogs: The Official Comic Anthology 5
  ('d7b90ebb-e83b-4e5f-a049-7114ef720563', 'standard', 6, '9798855406788', '2026-08-25', null, null, 'imported', null, false), -- Bungo Stray Dogs: The Official Comic Anthology 6
  ('bdbc5491-a415-4724-a00c-e68034fa3dc1', 'standard', 1, '9798855440126', '2027-05-25', null, null, 'imported', null, false), -- Bushinden: Left as a Sacrifice, I Was Divinely Chosen to Master the Art of Combat 1
  ('ce44ad63-0697-4f9f-86c9-139a35a2b7d8', 'standard', 1, '9798855450378', '2027-06-22', null, null, 'imported', null, false), -- Buying a Classmate Once a Week 1
  ('961b363f-515a-47ce-894a-d7de162b5128', 'standard', 18, '9781975362157', '2027-01-26', null, null, 'imported', null, false), -- Cheeky Brat 18
  ('b245c8b4-bbca-402b-96b1-b12fbec9791c', 'omnibus', 4, '9781975321628', '2021-11-09', 7, 8, 'imported', null, false), -- Cirque Du Freak (omnibus) 4
  ('b245c8b4-bbca-402b-96b1-b12fbec9791c', 'standard', 1, '9780759530416', '2009-06-09', null, null, 'imported', null, false), -- Cirque Du Freak 1
  ('b245c8b4-bbca-402b-96b1-b12fbec9791c', 'standard', 2, '9780759530386', '2009-08-04', null, null, 'imported', null, false), -- Cirque Du Freak 2
  ('b245c8b4-bbca-402b-96b1-b12fbec9791c', 'standard', 3, '9780759530430', '2009-10-27', null, null, 'imported', null, false), -- Cirque Du Freak 3
  ('b245c8b4-bbca-402b-96b1-b12fbec9791c', 'standard', 4, '9780759530393', '2010-01-26', null, null, 'imported', null, false), -- Cirque Du Freak 4
  ('b245c8b4-bbca-402b-96b1-b12fbec9791c', 'standard', 5, '9780759530423', '2010-04-20', null, null, 'imported', null, false), -- Cirque Du Freak 5
  ('b245c8b4-bbca-402b-96b1-b12fbec9791c', 'standard', 6, '9780759530409', '2010-07-27', null, null, 'imported', null, false), -- Cirque Du Freak 6
  ('c1714a60-ed7c-4246-b475-1c763c357604', 'standard', 3, '9798855443158', '2027-03-23', null, null, 'imported', null, false), -- Clevatess: The King of Dark Beasts, the Baby, and the Undead Hero 3
  ('1059e5eb-4e17-42f9-9360-7ecde83e7956', 'standard', 1, '9781975306090', '2019-09-24', null, null, 'imported', null, false), -- Combatants Will Be Dispatched! 1
  ('7dd3e1b8-fcd6-48ec-a9db-f8feab9b6e42', 'standard', 3, '9798855434545', '2026-08-25', null, null, 'imported', null, false), -- Common-Sense Monster 3
  ('4400e400-e810-4710-a78b-d8ec421d122e', 'standard', 3, '9798855435696', '2027-01-26', null, null, 'imported', null, false), -- Convenient Semi-Friend 3
  ('6c0b6962-6c84-465b-920a-5330c9055a29', 'standard', 2, '9798855417838', '2026-06-23', null, null, 'imported', null, false), -- Corpse Knight Gunther 2
  ('6c0b6962-6c84-465b-920a-5330c9055a29', 'standard', 3, '9798855417845', '2027-03-23', null, null, 'imported', null, false), -- Corpse Knight Gunther 3
  ('119223ce-207d-4e5c-a97e-5522763c0ef6', 'standard', 1, '9780316441698', '2017-11-21', null, null, 'imported', null, false), -- Corpse Party: Book of Shadows 1
  ('1aee9578-76ae-4a1e-a616-f36934584a96', 'standard', 1, '9781975358051', '2019-08-27', null, null, 'imported', null, false), -- Count Fujiwara’s Suffering 1
  ('31d69d1a-ed68-442f-9d23-c6a50d2eb30d', 'standard', 8, '9798855438352', '2027-04-27', null, null, 'imported', null, false), -- Cross-Dressing Villainess Cecilia Sylvie 8
  ('43716593-618d-4d10-9702-e18bf801ee8c', 'standard', 5, '9798855425208', '2027-06-22', null, null, 'imported', null, false), -- Dara-san of Reiwa 5
  ('b8173705-8d4a-4054-a4d9-e33f68e74018', 'standard', 13, '9798855419832', '2026-02-24', null, null, 'imported', null, false), -- Daughter of the Emperor 13
  ('b8173705-8d4a-4054-a4d9-e33f68e74018', 'standard', 14, '9798855419856', '2026-09-22', null, null, 'imported', null, false), -- Daughter of the Emperor 14
  ('be9aa458-c607-4701-91ce-a9f1ea671d4b', 'standard', 6, '9798855455083', '2027-06-22', null, null, 'imported', null, false), -- Days with My Stepsister 6
  ('471d8db8-22ac-44c0-a400-5d3321492df0', 'standard', 1, '9798855418453', '2025-07-22', null, null, 'imported', null, false), -- Dead Mount Death Play: Phantom Solitaire's Supernatural Impersonation 1
  ('471d8db8-22ac-44c0-a400-5d3321492df0', 'standard', 2, '9798855420555', '2026-01-20', null, null, 'imported', null, false), -- Dead Mount Death Play: Phantom Solitaire's Supernatural Impersonation 2
  ('471d8db8-22ac-44c0-a400-5d3321492df0', 'standard', 3, '9798855435429', '2026-09-22', null, null, 'imported', null, false), -- Dead Mount Death Play: Phantom Solitaire's Supernatural Impersonation 3
  ('471d8db8-22ac-44c0-a400-5d3321492df0', 'standard', 4, '9798855448405', '2027-03-23', null, null, 'imported', null, false), -- Dead Mount Death Play: Phantom Solitaire's Supernatural Impersonation 4
  ('7e93e194-10df-49a3-9faf-f86f373b0144', 'standard', 6, '9781975302054', '2019-01-22', null, null, 'imported', null, false), -- Death March to the Parallel World Rhapsody 6
  ('7e93e194-10df-49a3-9faf-f86f373b0144', 'standard', 7, '9781975304126', '2019-04-30', null, null, 'imported', null, false), -- Death March to the Parallel World Rhapsody 7
  ('7e93e194-10df-49a3-9faf-f86f373b0144', 'standard', 18, '9798855423242', '2026-03-24', null, null, 'imported', null, false), -- Death March to the Parallel World Rhapsody 18
  ('7e93e194-10df-49a3-9faf-f86f373b0144', 'standard', 19, '9798855447644', '2027-01-26', null, null, 'imported', null, false), -- Death March to the Parallel World Rhapsody 19
  ('e061d8cc-7b83-4eb8-9b58-44d299ce03a4', 'standard', 1, '9798855421569', '2026-08-25', null, null, 'imported', null, false), -- Deep-Sea Aquarium Magmell 1
  ('e061d8cc-7b83-4eb8-9b58-44d299ce03a4', 'standard', 2, '9798855421583', '2026-12-15', null, null, 'imported', null, false), -- Deep-Sea Aquarium Magmell 2
  ('1dec6819-89f6-48d6-8793-d3b494652e51', 'standard', 1, '9798855436464', '2027-01-26', null, null, 'imported', null, false), -- Disenchantment Camera 1
  ('640dc031-4a63-42c7-baba-0780713506da', 'standard', 1, '9781975328573', '2019-01-22', null, null, 'imported', null, false), -- DIVE!! (AKASHIBA Ruzuru) 1
  ('640dc031-4a63-42c7-baba-0780713506da', 'standard', 2, '9781975304140', '2019-04-30', null, null, 'imported', null, false), -- DIVE!! (AKASHIBA Ruzuru) 2
  ('640dc031-4a63-42c7-baba-0780713506da', 'standard', 3, '9781975357894', '2019-07-23', null, null, 'imported', null, false), -- DIVE!! (AKASHIBA Ruzuru) 3
  ('592536f4-c69c-47d1-b189-8e015547bc94', 'standard', 3, '9798855427837', '2026-12-22', null, null, 'imported', null, false), -- Divine Incursions 3
  ('1a789e33-a889-49b5-9b15-67cba7d3b3fb', 'standard', 1, '9781975319755', '2021-03-02', null, null, 'imported', null, false), -- Do You Like the Nerdy Nurse? 1
  ('1cf2fb2a-ff77-41a7-b945-e5ba1e98bcef', 'standard', 1, '9798855437614', '2027-03-23', null, null, 'imported', null, false), -- Doka Kimi ni Abakaretai 1
  ('94e2130c-6e05-44af-9270-d1a33c7e0165', 'standard', 1, '9798855423730', '2026-08-25', null, null, 'imported', null, false), -- Don't Confuse Me, Yamori-kun 1
  ('26924d45-9f8a-4eec-891e-25dc38abc3f4', 'standard', 4, '9798855408980', '2027-05-25', null, null, 'imported', null, false), -- Double the Trouble, Twice as Nice 4
  ('63096bd8-d8cd-43cb-8570-c2a5cf71da28', 'standard', 1, '9780316245302', '2013-04-23', null, null, 'imported', null, false), -- Doubt 1
  ('63096bd8-d8cd-43cb-8570-c2a5cf71da28', 'standard', 2, '9780316245319', '2013-07-23', null, null, 'imported', null, false), -- Doubt 2
  ('34cf9ad7-47a1-4bc3-998b-6841a2d6ee1c', 'standard', 1, '9781975389161', '2024-11-19', null, null, 'imported', null, false), -- Dracula’s on the Night Shift 1
  ('2106a351-8833-488a-90c5-91e5568e5cd3', 'standard', 1, '9780316480130', '2018-03-20', null, null, 'imported', null, false), -- Dungeon ni Deai o Motomeru no wa Machigatte Iru Darou ka 4-koma - Kami-sama no Nichijou 1
  ('2106a351-8833-488a-90c5-91e5568e5cd3', 'standard', 2, '9781975382278', '2018-09-18', null, null, 'imported', null, false), -- Dungeon ni Deai o Motomeru no wa Machigatte Iru Darou ka 4-koma - Kami-sama no Nichijou 2
  ('a722d5f4-ecb1-4a83-b758-a2e4f8f130e6', 'standard', 1, '9780316245326', '2013-03-26', null, null, 'imported', null, false), -- Durarara!! Saika Arc 1
  ('a722d5f4-ecb1-4a83-b758-a2e4f8f130e6', 'standard', 2, '9780316250948', '2013-05-28', null, null, 'imported', null, false), -- Durarara!! Saika Arc 2
  ('a722d5f4-ecb1-4a83-b758-a2e4f8f130e6', 'standard', 3, '9780316369015', '2014-01-21', null, null, 'imported', null, false), -- Durarara!! Saika Arc 3
  ('0e7e1713-0b48-42a0-b8b4-a7e5938ad7ad', 'standard', 1, '9781975377977', '2023-11-21', null, null, 'imported', null, false), -- Eiyuu-ou, Bu o Kiwameru tame Tensei Su: Soshite, Sekai Saikyou no Minarai Kishi ♀ 1
  ('0e7e1713-0b48-42a0-b8b4-a7e5938ad7ad', 'standard', 2, '9781975377984', '2024-03-19', null, null, 'imported', null, false), -- Eiyuu-ou, Bu o Kiwameru tame Tensei Su: Soshite, Sekai Saikyou no Minarai Kishi ♀ 2
  ('0e7e1713-0b48-42a0-b8b4-a7e5938ad7ad', 'standard', 3, '9781975377991', '2024-06-18', null, null, 'imported', null, false), -- Eiyuu-ou, Bu o Kiwameru tame Tensei Su: Soshite, Sekai Saikyou no Minarai Kishi ♀ 3
  ('0e7e1713-0b48-42a0-b8b4-a7e5938ad7ad', 'standard', 4, '9798855403428', '2024-10-01', null, null, 'imported', null, false), -- Eiyuu-ou, Bu o Kiwameru tame Tensei Su: Soshite, Sekai Saikyou no Minarai Kishi ♀ 4
  ('0e7e1713-0b48-42a0-b8b4-a7e5938ad7ad', 'standard', 5, '9798855415193', '2025-02-18', null, null, 'imported', null, false), -- Eiyuu-ou, Bu o Kiwameru tame Tensei Su: Soshite, Sekai Saikyou no Minarai Kishi ♀ 5
  ('0e7e1713-0b48-42a0-b8b4-a7e5938ad7ad', 'standard', 6, '9798855415278', '2027-03-30', null, null, 'imported', null, false), -- Eiyuu-ou, Bu o Kiwameru tame Tensei Su: Soshite, Sekai Saikyou no Minarai Kishi ♀ 6
  ('cc9497bd-96b1-4d3d-aa05-1b9371fc5c5e', 'standard', 1, '9798855430592', '2026-08-25', null, null, 'imported', null, false), -- ELDEN RING: Distant Tales Between 1
  ('5154c6c6-afa0-4a0b-8a39-93ebef489a42', 'standard', 10, '9798855448160', '2027-02-23', null, null, 'imported', null, false), -- ELDEN RING: The Road to the Erdtree 10
  ('5c2fa078-4823-4a9b-98f6-582ba19d59c1', 'omnibus', 1, '9780316302234', '2015-05-19', null, null, 'manual', null, false), -- Emma (omnibus) 1
  ('5c2fa078-4823-4a9b-98f6-582ba19d59c1', 'omnibus', 2, '9780316304443', '2015-08-18', null, null, 'manual', null, false), -- Emma (omnibus) 2
  ('5c2fa078-4823-4a9b-98f6-582ba19d59c1', 'omnibus', 3, '9780316304450', '2015-12-15', null, null, 'manual', null, false), -- Emma (omnibus) 3
  ('5c2fa078-4823-4a9b-98f6-582ba19d59c1', 'omnibus', 4, '9780316304467', '2016-04-26', null, null, 'manual', null, false), -- Emma (omnibus) 4
  ('5c2fa078-4823-4a9b-98f6-582ba19d59c1', 'omnibus', 5, '9780316304474', '2016-08-30', null, null, 'manual', null, false), -- Emma (omnibus) 5
  ('fad605c9-73c5-4515-8eda-0b8829fe399e', 'standard', 13, '9798855440249', '2027-06-22', null, null, 'imported', null, false), -- Eris no Seihai: Kon'yaku Haki Sareta Reijou wa, Kidai no Akujo ni Tasukerareta Daisho to shite Fukushuu ni Tsuki Awasaremasu 13
  ('626f9a22-e3bc-4de0-9dff-2d9fa4d845a0', 'standard', 2, '9798855419542', '2026-06-23', null, null, 'imported', null, false), -- Even a Replica Can Fall in Love 2
  ('626f9a22-e3bc-4de0-9dff-2d9fa4d845a0', 'standard', 3, '9798855427653', '2027-04-27', null, null, 'imported', null, false), -- Even a Replica Can Fall in Love 3
  ('bbd2d09c-8717-4ec3-9a6c-8405dddcaacc', 'standard', 5, '9798855423358', '2027-05-25', null, null, 'imported', null, false), -- Everyone’s Darling Has a Secret 5
  ('bf431afa-e979-42b2-b24c-534f013cc91f', 'standard', 13, '9798855436044', '2026-08-25', null, null, 'imported', null, false), -- Final Fantasy Lost Stranger 13
  ('bb6b272d-bf02-46fa-8c3f-6701d72c0545', 'standard', 1, '9780316348911', '2015-09-22', null, null, 'imported', '9781975326418', false), -- Final Fantasy Type-0 1
  ('d4cc1111-16f1-4c6c-b233-03631840a615', 'standard', 8, '9798400904998', '2026-07-21', null, null, 'imported', null, false), -- Finding Camellia 8
  ('d4cc1111-16f1-4c6c-b233-03631840a615', 'standard', 9, '9798400905155', '2026-10-20', null, null, 'imported', null, false), -- Finding Camellia 9
  ('0b882168-58c8-470f-b664-98d62cd81c2b', 'standard', 1, '9788952746054', '2006-08-02', null, null, 'imported', null, false), -- Freak: Legend of the Nonblonds 1
  ('0b882168-58c8-470f-b664-98d62cd81c2b', 'standard', 2, '9788952746108', '2006-11-15', null, null, 'imported', null, false), -- Freak: Legend of the Nonblonds 2
  ('0b882168-58c8-470f-b664-98d62cd81c2b', 'standard', 3, '9780759529571', '2008-06-17', null, null, 'imported', null, false), -- Freak: Legend of the Nonblonds 3
  ('0b882168-58c8-470f-b664-98d62cd81c2b', 'standard', 4, '9780759529588', '2008-10-28', null, null, 'imported', null, false), -- Freak: Legend of the Nonblonds 4
  ('79c24260-bc2b-429c-8ef9-590d9f6a04cc', 'standard', 2, '9781718333635', '2027-01-26', null, null, 'imported', null, false), -- From Villainess to Healer: I Know the Cheat to Change My Fate 2
  ('79c24260-bc2b-429c-8ef9-590d9f6a04cc', 'standard', 3, '9781718333642', '2027-03-23', null, null, 'imported', null, false), -- From Villainess to Healer: I Know the Cheat to Change My Fate 3
  ('79c24260-bc2b-429c-8ef9-590d9f6a04cc', 'standard', 4, '9781718333659', '2027-05-25', null, null, 'imported', null, false), -- From Villainess to Healer: I Know the Cheat to Change My Fate 4
  ('d2f9fa6e-6124-43dc-a963-037f04284e9d', 'standard', 1, '9798855440348', '2026-11-03', null, null, 'imported', null, false), -- Full Metal Panic! Family 1
  ('fd0b3441-3011-497a-a1af-1cf58746e060', 'standard', 4, '9798855413298', '2026-12-15', null, null, 'imported', null, false), -- Futari Switch 4
  ('ee8d84e0-03da-45d7-94f3-94bcd5a1e8ed', 'standard', 4, '9798855422931', '2027-06-22', null, null, 'imported', null, false), -- Gals Can’t Be Kind to Otaku!? 4
  ('c5755b02-3d14-4112-aa88-b2c6fbd77050', 'standard', 5, '9781975315252', '2020-07-28', null, null, 'imported', '9781975315245', false), -- Goblin Slayer Side Story: Year One 5
  ('ed0e7c20-b44e-4163-a462-c3becf022cd3', 'standard', 1, '9798855435573', '2026-08-25', null, null, 'imported', null, false), -- Golden Man (Petos) 1
  ('d967499e-8ed4-437c-94bb-16406610b775', 'standard', 1, '9798855430615', '2026-11-03', null, null, 'imported', null, false), -- Gozen Ni-ji wa Shokutaku de 1
  ('d967499e-8ed4-437c-94bb-16406610b775', 'standard', 2, '9798855448719', '2027-02-23', null, null, 'imported', null, false), -- Gozen Ni-ji wa Shokutaku de 2
  ('c88391a5-983f-4378-845b-cd25dfa19fbc', 'standard', 1, '9780316412919', '2017-12-19', null, null, 'imported', '9780316448390', false), -- Graineliers 1
  ('c88391a5-983f-4378-845b-cd25dfa19fbc', 'standard', 2, '9780316415996', '2018-03-27', null, null, 'imported', '9780316448413', false), -- Graineliers 2
  ('c780e62a-7f49-4c2c-8e24-f7ebbaaf5408', 'standard', 1, '9781975320249', '2021-01-26', null, null, 'imported', null, false), -- Grim Reaper and Four Girlfriends 1
  ('fb4c8860-fbb9-4260-9d14-ae6800d9dc53', 'standard', 2, '9780316441810', '2017-10-31', null, null, 'imported', null, false), -- Grimgar of Fantasy and Ash 2
  ('fb4c8860-fbb9-4260-9d14-ae6800d9dc53', 'standard', 3, '9780316441827', '2018-02-06', null, null, 'imported', null, false), -- Grimgar of Fantasy and Ash 3
  ('7d2fbf8b-c145-49b1-a0d9-47dfc8011386', 'standard', 1, '9798855426663', '2026-08-25', null, null, 'imported', null, false), -- Hand in Hand with Mu-chan: Lessons from My Autistic Daughter 1
  ('7d2fbf8b-c145-49b1-a0d9-47dfc8011386', 'standard', 2, '9798855426687', '2026-12-15', null, null, 'imported', null, false), -- Hand in Hand with Mu-chan: Lessons from My Autistic Daughter 2
  ('cf715157-d351-4038-a2e8-4e81b35e349c', 'standard', 11, '9798855448771', '2027-02-23', null, null, 'imported', null, false), -- Handyman Saitou in Another World 11
  ('2bc63e52-92d0-4b2e-91cb-463bf6fe815f', 'standard', 1, '9798855436549', '2027-05-25', null, null, 'imported', null, false), -- Haru no Déjà-vu ni Odore 1
  ('1d1384ca-78a5-4c92-b860-10feec348a1d', 'standard', 5, '9781975370459', '2027-01-26', null, null, 'imported', null, false), -- Hell Is Dark with No Flowers 5
  ('1e493e30-8edc-4a42-951b-bb20b1b6552d', 'standard', 1, '9781975380120', '2024-12-17', null, null, 'imported', null, false), -- Hereditary Triangle 1
  ('d8be9454-d304-4730-aa3f-60fdcbe0b56f', 'standard', 9, '9780316473903', '2017-08-22', null, null, 'imported', '9780316474788', false), -- High School DxD 9
  ('faadc4fe-da17-4743-9b7f-047b5219bd1c', 'standard', 7, '9781975308896', '2020-04-28', null, null, 'imported', null, false), -- High School Prodigies Have It Easy Even in Another World! 7
  ('cb3894db-c9ae-45f5-9245-bbe0cc48e84a', 'standard', 1, '9780316073349', '2011-05-31', null, null, 'imported', null, false), -- Higurashi WHEN THEY CRY: Demon Exposing Arc 1
  ('ec61a692-97a6-4b83-b37a-eabc3908c21b', 'standard', 1, '9798855437140', '2027-04-27', null, null, 'imported', null, false), -- Hiroware Lily wa Amai Uso ni Hodasareru Wakeari Kizoku-sama wa Shoya kara Dekiai desu 1
  ('6a066d3d-e23b-41d3-b3fe-f41674374ec3', 'standard', 1, '9798855411980', '2025-05-27', null, null, 'imported', null, false), -- Horror Collector 1
  ('c2c87c28-245f-4174-a505-abc23a1f9dc4', 'omnibus', 3, '9781718341050', '2022-01-11', 5, 5, 'imported', null, false), -- How a Realist Hero Rebuilt the Kingdom (omnibus) 3
  ('c2c87c28-245f-4174-a505-abc23a1f9dc4', 'omnibus', 4, '9781718341074', '2022-12-13', 6, 6, 'imported', null, false), -- How a Realist Hero Rebuilt the Kingdom (omnibus) 4
  ('c2c87c28-245f-4174-a505-abc23a1f9dc4', 'omnibus', 5, '9781718341098', '2024-10-08', 7, 7, 'imported', null, false), -- How a Realist Hero Rebuilt the Kingdom (omnibus) 5
  ('2baf8751-8ab6-460d-9fdd-1d27af8f5ac8', 'standard', 2, '9798855447149', '2027-04-27', null, null, 'imported', null, false), -- How to Handle My Sassy Big Sis 2
  ('3ae26f3e-41f7-4cb9-a32f-1424b7af213f', 'standard', 1, '9798855419795', '2026-10-27', null, null, 'imported', null, false), -- How to Keep a Human 1
  ('3ae26f3e-41f7-4cb9-a32f-1424b7af213f', 'standard', 2, '9798855425413', '2027-06-22', null, null, 'imported', null, false), -- How to Keep a Human 2
  ('29dc8d8a-4897-4e1e-869b-a05351c1b207', 'standard', 3, '9798855439274', '2027-05-25', null, null, 'imported', null, false), -- How to Love a Loser 3
  ('ee47ed74-2df4-48b4-b6e7-d88d492cf18e', 'standard', 1, '9780316476485', '2017-10-31', null, null, 'imported', '9780316444552', false), -- Hybrid x Heart Magias Academy Ataraxia 1
  ('ee47ed74-2df4-48b4-b6e7-d88d492cf18e', 'standard', 3, '9781975301231', '2018-04-24', null, null, 'imported', '9781975301248', false), -- Hybrid x Heart Magias Academy Ataraxia 3
  ('46138f34-d0fc-4b80-9dae-111f7c11efaa', 'standard', 10, '9798855448207', '2027-02-23', null, null, 'imported', null, false), -- I Cannot Reach You 10
  ('86424739-ec85-42cb-9465-d4bd28c9015c', 'standard', 1, '9798855412512', '2025-09-23', null, null, 'imported', null, false), -- I Don’t Know How to Love 1
  ('2b8dc69e-2fb2-481f-ae8a-b5b1571b9759', 'standard', 9, '9798855437690', '2027-04-27', null, null, 'imported', null, false), -- I Kept Pressing the 100-Million-Year Button and Came Out on Top 9
  ('48837464-3d02-4359-9f1a-7572852aea55', 'standard', 4, '9798400904264', '2026-12-15', null, null, 'imported', null, false), -- I Love Amy 4
  ('da6958c9-4e95-4c37-9894-2b1adfdc578c', 'standard', 3, '9798855411300', '2026-06-23', null, null, 'imported', null, false), -- I Made Friends with the Second Prettiest Girl in My Class 3
  ('da6958c9-4e95-4c37-9894-2b1adfdc578c', 'standard', 4, '9798855425222', '2027-04-27', null, null, 'imported', null, false), -- I Made Friends with the Second Prettiest Girl in My Class 4
  ('3dafd239-47c9-46d6-bf07-0d6a31ccdc00', 'standard', 6, '9798855435191', '2027-02-23', null, null, 'imported', null, false), -- I May Be a Guild Receptionist, but I’ll Solo Any Boss to Clock Out on Time 6
  ('8d3b8f5b-441b-478e-b305-e67189c156e7', 'standard', 1, '9781718372306', '2020-11-03', null, null, 'imported', null, false), -- I Shall Survive Using Potions! 1
  ('8d3b8f5b-441b-478e-b305-e67189c156e7', 'standard', 2, '9781718372313', '2021-01-05', null, null, 'imported', null, false), -- I Shall Survive Using Potions! 2
  ('8d3b8f5b-441b-478e-b305-e67189c156e7', 'standard', 3, '9781718372320', '2021-04-06', null, null, 'imported', null, false), -- I Shall Survive Using Potions! 3
  ('8d3b8f5b-441b-478e-b305-e67189c156e7', 'standard', 4, '9781718372337', '2021-07-06', null, null, 'imported', null, false), -- I Shall Survive Using Potions! 4
  ('8d3b8f5b-441b-478e-b305-e67189c156e7', 'standard', 5, '9781718372344', '2021-12-07', null, null, 'imported', null, false), -- I Shall Survive Using Potions! 5
  ('8d3b8f5b-441b-478e-b305-e67189c156e7', 'standard', 6, '9781718372351', '2022-02-15', null, null, 'imported', null, false), -- I Shall Survive Using Potions! 6
  ('8d3b8f5b-441b-478e-b305-e67189c156e7', 'standard', 7, '9781718340121', '2022-05-24', null, null, 'imported', null, false), -- I Shall Survive Using Potions! 7
  ('8d3b8f5b-441b-478e-b305-e67189c156e7', 'standard', 8, '9781718372375', '2022-07-19', null, null, 'imported', null, false), -- I Shall Survive Using Potions! 8
  ('8d3b8f5b-441b-478e-b305-e67189c156e7', 'standard', 9, '9781718372382', '2023-02-14', null, null, 'imported', null, false), -- I Shall Survive Using Potions! 9
  ('c871c511-3051-48cc-a1bf-9544f7043848', 'standard', 5, '9798855433661', '2027-01-26', null, null, 'imported', null, false), -- I Want a Gal Gamer to Praise Me 5
  ('0089c4f5-929b-4782-b93b-1c2d78619153', 'standard', 9, '9798855455922', '2027-05-25', null, null, 'imported', null, false), -- I Want to Be a Receptionist in This Magical World 9
  ('9754af74-db42-45d3-a0ac-ccdc1585ddcd', 'standard', 5, '9798855426144', '2027-03-23', null, null, 'imported', null, false), -- I'll Become a Villainess Who Goes Down in History: It Seems Turning into a High-Born Baddie Makes the Prince All the More Lovestruck 5
  ('020467be-bd9b-4e8f-9564-dd0127dec18f', 'standard', 13, '9798855435443', '2027-02-16', null, null, 'imported', null, false), -- I'm a Behemoth, an S-Ranked Monster, but Mistaken for a Cat, I Live as an Elf Girl's Pet 13
  ('21f9b182-4bc9-4e08-856c-60628cb8b810', 'standard', 1, '9798855442939', '2026-12-15', null, null, 'imported', null, false), -- I'm That Monster Girl You Once Helped Out: A Middle-Aged Teacher Finds Unexpected Popularity in Another World 1
  ('7ba3363c-2492-4844-b31e-f08369167d8e', 'standard', 1, '9798855429633', '2027-04-27', null, null, 'imported', null, false), -- Ikebo Haishinsha wa Ore Nerai!? 1
  ('52e3906d-76a3-431a-8242-de55658af3d5', 'standard', 1, '9798855425451', '2026-09-22', null, null, 'imported', null, false), -- Iki Nokotta 6-nin ni Yoru to 1
  ('52e3906d-76a3-431a-8242-de55658af3d5', 'standard', 2, '9798855425475', '2027-05-25', null, null, 'imported', null, false), -- Iki Nokotta 6-nin ni Yoru to 2
  ('884d2be4-cac1-42f2-a052-479688dade7f', 'standard', 1, '9798855440768', '2027-05-25', null, null, 'imported', null, false), -- Imasara desuga, Osananajimi o Suki ni Natteshimaimashita 1
  ('64f2b365-f48b-441d-8fde-b2c0f12cbe66', 'standard', 1, '9781975367008', '2023-07-18', null, null, 'imported', null, false), -- Imitation (PARK Kyung-ran) 1
  ('64f2b365-f48b-441d-8fde-b2c0f12cbe66', 'standard', 2, '9781975367022', '2024-02-13', null, null, 'imported', null, false), -- Imitation (PARK Kyung-ran) 2
  ('64f2b365-f48b-441d-8fde-b2c0f12cbe66', 'standard', 3, '9781975367046', '2024-06-18', null, null, 'imported', null, false), -- Imitation (PARK Kyung-ran) 3
  ('64f2b365-f48b-441d-8fde-b2c0f12cbe66', 'standard', 4, '9781975367060', '2024-10-22', null, null, 'imported', null, false), -- Imitation (PARK Kyung-ran) 4
  ('64f2b365-f48b-441d-8fde-b2c0f12cbe66', 'standard', 5, '9798855412727', '2025-02-18', null, null, 'imported', null, false), -- Imitation (PARK Kyung-ran) 5
  ('64f2b365-f48b-441d-8fde-b2c0f12cbe66', 'standard', 6, '9798855412741', '2025-06-24', null, null, 'imported', null, false), -- Imitation (PARK Kyung-ran) 6
  ('64f2b365-f48b-441d-8fde-b2c0f12cbe66', 'standard', 7, '9798855412765', '2025-09-23', null, null, 'imported', null, false), -- Imitation (PARK Kyung-ran) 7
  ('64f2b365-f48b-441d-8fde-b2c0f12cbe66', 'standard', 8, '9798855412789', '2026-02-24', null, null, 'imported', null, false), -- Imitation (PARK Kyung-ran) 8
  ('64f2b365-f48b-441d-8fde-b2c0f12cbe66', 'standard', 9, '9798855412802', '2026-07-28', null, null, 'imported', null, false), -- Imitation (PARK Kyung-ran) 9
  ('64f2b365-f48b-441d-8fde-b2c0f12cbe66', 'standard', 10, '9798855412826', '2027-01-26', null, null, 'imported', null, false), -- Imitation (PARK Kyung-ran) 10
  ('6a9df62c-20e4-4323-a567-89c75c59cc0e', 'standard', 3, '9798855415742', '2027-04-27', null, null, 'imported', null, false), -- Immortality and Punishment 3
  ('47d42833-400d-4a71-96c5-1613858490ae', 'standard', 5, '9798855453164', '2027-06-22', null, null, 'imported', null, false), -- In Another World, My Sister Stole My Name 5
  ('22ff0b04-9332-437a-a1c8-396e42fb9b21', 'omnibus', 1, '9781718355804', '2020-12-01', 1, 2, 'imported', null, false), -- Infinite Dendrogram (omnibus) 1
  ('22ff0b04-9332-437a-a1c8-396e42fb9b21', 'omnibus', 2, '9781718355811', '2021-04-06', 3, 4, 'imported', null, false), -- Infinite Dendrogram (omnibus) 2
  ('22ff0b04-9332-437a-a1c8-396e42fb9b21', 'omnibus', 3, '9781718355828', '2021-09-21', 5, 6, 'imported', null, false), -- Infinite Dendrogram (omnibus) 3
  ('22ff0b04-9332-437a-a1c8-396e42fb9b21', 'omnibus', 4, '9781718355835', '2022-03-29', 7, 8, 'imported', null, false), -- Infinite Dendrogram (omnibus) 4
  ('22ff0b04-9332-437a-a1c8-396e42fb9b21', 'omnibus', 5, '9781718355842', '2023-07-11', 9, 10, 'imported', null, false), -- Infinite Dendrogram (omnibus) 5
  ('22ff0b04-9332-437a-a1c8-396e42fb9b21', 'omnibus', 6, '9781718355859', '2025-06-10', 11, 12, 'imported', null, false), -- Infinite Dendrogram (omnibus) 6
  ('22ff0b04-9332-437a-a1c8-396e42fb9b21', 'omnibus', 7, '9781718355866', '2026-10-13', null, null, 'manual', null, false), -- Infinite Dendrogram (omnibus) 7
  ('c6ee38ea-2f65-4285-bdc7-cc0699fcedf7', 'standard', 1, '9780316302173', '2015-05-19', null, null, 'imported', '9780316480130', true), -- Is it Wrong to Try to Pick Up Girls in a Dungeon? 1
  ('c6ee38ea-2f65-4285-bdc7-cc0699fcedf7', 'standard', 3, '9780316352079', '2015-11-17', null, null, 'imported', null, false), -- Is it Wrong to Try to Pick Up Girls in a Dungeon? 3
  ('c6ee38ea-2f65-4285-bdc7-cc0699fcedf7', 'standard', 7, '9780316439787', '2017-07-18', null, null, 'imported', null, false), -- Is it Wrong to Try to Pick Up Girls in a Dungeon? 7
  ('c6ee38ea-2f65-4285-bdc7-cc0699fcedf7', 'standard', 8, '9780316411905', '2017-11-28', null, null, 'imported', null, false), -- Is it Wrong to Try to Pick Up Girls in a Dungeon? 8
  ('c6ee38ea-2f65-4285-bdc7-cc0699fcedf7', 'standard', 9, '9781975326517', '2018-05-22', null, null, 'imported', null, false), -- Is it Wrong to Try to Pick Up Girls in a Dungeon? 9
  ('c6ee38ea-2f65-4285-bdc7-cc0699fcedf7', 'standard', 10, '9781975383589', '2019-01-22', null, null, 'imported', null, false), -- Is it Wrong to Try to Pick Up Girls in a Dungeon? 10
  ('ad095639-c583-4845-aa1a-79a954f931a0', 'standard', 7, '9798855453324', '2027-06-22', null, null, 'imported', null, false), -- Is It Wrong to Try to Pick Up Girls in a Dungeon? II 7
  ('5aad9e13-f506-454d-825a-d6014c1d8bea', 'standard', 13, '9798855428391', '2026-07-28', null, null, 'imported', null, false), -- Isekai Ojisan 13
  ('5aad9e13-f506-454d-825a-d6014c1d8bea', 'standard', 14, '9798855439335', '2027-04-27', null, null, 'imported', null, false), -- Isekai Ojisan 14
  ('7f02d40a-3da9-4c5e-8dcc-7cbd6535cdcd', 'standard', 7, '9781718360440', '2026-08-11', null, null, 'imported', null, false), -- Isekai Tensei: Recruited to Another World 7
  ('7f02d40a-3da9-4c5e-8dcc-7cbd6535cdcd', 'standard', 8, '9781718360457', '2026-10-13', null, null, 'imported', null, false), -- Isekai Tensei: Recruited to Another World 8
  ('7f02d40a-3da9-4c5e-8dcc-7cbd6535cdcd', 'standard', 9, '9781718360464', '2026-12-08', null, null, 'imported', null, false), -- Isekai Tensei: Recruited to Another World 9
  ('7f02d40a-3da9-4c5e-8dcc-7cbd6535cdcd', 'standard', 10, '9781718360471', '2027-02-09', null, null, 'imported', null, false), -- Isekai Tensei: Recruited to Another World 10
  ('7f02d40a-3da9-4c5e-8dcc-7cbd6535cdcd', 'standard', 11, '9781718360488', '2027-04-13', null, null, 'imported', null, false), -- Isekai Tensei: Recruited to Another World 11
  ('c0d32a66-e3b5-4488-b2d7-bfbd7bb04835', 'standard', 2, '9798855447682', '2027-01-26', null, null, 'imported', null, false), -- Isshiki-san Wants to Know About Love 2
  ('a46fb5d8-a632-4cf4-8731-08ea6f5816e0', 'standard', 2, '9798855436440', '2027-04-27', null, null, 'imported', null, false), -- Izumi and the Dragon Encyclopedia 2
  ('2b88a863-2897-49cf-a7f6-9f7ba9c0bacc', 'standard', 1, '9781975332839', '2020-01-28', null, null, 'imported', null, false), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 1
  ('2b88a863-2897-49cf-a7f6-9f7ba9c0bacc', 'standard', 2, '9781975309169', '2020-05-26', null, null, 'imported', null, false), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 2
  ('2b88a863-2897-49cf-a7f6-9f7ba9c0bacc', 'standard', 3, '9781975309190', '2020-10-20', null, null, 'imported', null, false), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 3
  ('2b88a863-2897-49cf-a7f6-9f7ba9c0bacc', 'standard', 4, '9781975309220', '2021-02-09', null, null, 'imported', null, false), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 4
  ('2b88a863-2897-49cf-a7f6-9f7ba9c0bacc', 'standard', 7, '9781975335779', '2021-12-14', null, null, 'imported', null, false), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 7
  ('2b88a863-2897-49cf-a7f6-9f7ba9c0bacc', 'standard', 10, '9781975349905', '2023-03-21', null, null, 'imported', null, false), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 10
  ('2b88a863-2897-49cf-a7f6-9f7ba9c0bacc', 'standard', 12, '9781975375416', '2024-02-20', null, null, 'imported', null, false), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 12
  ('2b88a863-2897-49cf-a7f6-9f7ba9c0bacc', 'standard', 13, '9781975392840', '2024-07-23', null, null, 'imported', null, false), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 13
  ('2b88a863-2897-49cf-a7f6-9f7ba9c0bacc', 'standard', 14, '9798855410112', '2025-02-18', null, null, 'imported', null, false), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 14
  ('2b88a863-2897-49cf-a7f6-9f7ba9c0bacc', 'standard', 15, '9798855415919', '2025-08-26', null, null, 'imported', null, false), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 15
  ('2b88a863-2897-49cf-a7f6-9f7ba9c0bacc', 'standard', 16, '9798855426625', '2026-05-26', null, null, 'imported', null, false), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 16
  ('2b88a863-2897-49cf-a7f6-9f7ba9c0bacc', 'standard', 17, '9798855448481', '2027-02-23', null, null, 'imported', null, false), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 17
  ('900d967d-65c2-4bf5-8a5d-84efc2c13c4b', 'standard', 5, '9780316126755', '2011-04-26', null, null, 'imported', '9780316214896', false), -- Jack Frost 5
  ('69cbd689-8491-4a4d-988e-deb795b066e2', 'omnibus', 1, '9798855431605', '2026-09-22', null, null, 'manual', null, false), -- Judge (omnibus) 1
  ('69cbd689-8491-4a4d-988e-deb795b066e2', 'omnibus', 2, '9798855431599', '2027-06-22', null, null, 'manual', null, false), -- Judge (omnibus) 2
  ('e3aff762-b013-42c3-9197-c37057009c5f', 'standard', 8, '9798400905773', '2026-09-15', null, null, 'imported', null, false), -- Jungle Juice 8
  ('e3aff762-b013-42c3-9197-c37057009c5f', 'standard', 9, '9798400907852', '2027-05-18', null, null, 'imported', null, false), -- Jungle Juice 9
  ('4ccbf60b-5310-4ccc-9bcc-c33019680ac4', 'omnibus', 1, '9781975361747', '2022-12-13', null, null, 'manual', null, false), -- K-On! (omnibus) 1
  ('6cfccb63-8114-414e-9d82-9041a4dcce22', 'standard', 8, '9780316414074', '2017-12-19', null, null, 'imported', '9780316521239', false), -- Kagerou Daze 8
  ('c49831d4-3383-41d0-9680-1546aeea5069', 'standard', 1, '9781975334970', '2021-12-14', null, null, 'imported', null, false), -- Kaibutsu Maid no Kareinaru Oshigoto 1
  ('c49831d4-3383-41d0-9680-1546aeea5069', 'standard', 2, '9781975336295', '2022-03-22', null, null, 'imported', null, false), -- Kaibutsu Maid no Kareinaru Oshigoto 2
  ('c49831d4-3383-41d0-9680-1546aeea5069', 'standard', 3, '9781975342111', '2022-08-02', null, null, 'imported', null, false), -- Kaibutsu Maid no Kareinaru Oshigoto 3
  ('c49831d4-3383-41d0-9680-1546aeea5069', 'standard', 4, '9781975360061', '2022-12-13', null, null, 'imported', null, false), -- Kaibutsu Maid no Kareinaru Oshigoto 4
  ('c49831d4-3383-41d0-9680-1546aeea5069', 'standard', 5, '9781975367244', '2023-06-20', null, null, 'imported', null, false), -- Kaibutsu Maid no Kareinaru Oshigoto 5
  ('f065366e-ea58-4958-94ca-aa47c8408b7f', 'standard', 1, '9781975352141', '2022-11-22', null, null, 'imported', null, false), -- Kaijuu ni Natta Gay 1
  ('ef7df535-2d5d-44f3-b1f4-19358bb8f068', 'standard', 1, '9798855441130', '2027-05-25', null, null, 'imported', null, false), -- Kami e no Esa wa Kanojotachi 1
  ('1deb2b33-e369-47eb-adf6-db84a3408b53', 'standard', 1, '9798855404593', '2025-03-25', null, null, 'imported', null, false), -- Kami-sama Gakkou no Ochikobore 1
  ('1deb2b33-e369-47eb-adf6-db84a3408b53', 'standard', 2, '9798855404616', '2025-07-22', null, null, 'imported', null, false), -- Kami-sama Gakkou no Ochikobore 2
  ('1deb2b33-e369-47eb-adf6-db84a3408b53', 'standard', 3, '9798855404630', '2026-02-24', null, null, 'imported', null, false), -- Kami-sama Gakkou no Ochikobore 3
  ('1deb2b33-e369-47eb-adf6-db84a3408b53', 'standard', 4, '9798855404654', '2026-09-22', null, null, 'imported', null, false), -- Kami-sama Gakkou no Ochikobore 4
  ('1deb2b33-e369-47eb-adf6-db84a3408b53', 'standard', 5, '9798855404678', '2027-05-25', null, null, 'imported', null, false), -- Kami-sama Gakkou no Ochikobore 5
  ('47d8fa8b-0b86-4bbc-a56b-3388c58b310d', 'standard', 1, '9781975380021', '2024-05-21', null, null, 'imported', null, false), -- Kanojo ga Suki na Mono wa Homo deatte Boku de wa nai 1
  ('47d8fa8b-0b86-4bbc-a56b-3388c58b310d', 'standard', 2, '9781975380045', '2024-08-20', null, null, 'imported', null, false), -- Kanojo ga Suki na Mono wa Homo deatte Boku de wa nai 2
  ('47d8fa8b-0b86-4bbc-a56b-3388c58b310d', 'standard', 3, '9781975380069', '2024-11-26', null, null, 'imported', null, false), -- Kanojo ga Suki na Mono wa Homo deatte Boku de wa nai 3
  ('419a7ac5-5f48-4951-9fdd-844a8e188124', 'standard', 1, '9798855417722', '2026-02-24', null, null, 'imported', null, false), -- Keyaki Shopping District’s Sakura Bathhouse 1
  ('419a7ac5-5f48-4951-9fdd-844a8e188124', 'standard', 2, '9798855450699', '2027-06-22', null, null, 'imported', null, false), -- Keyaki Shopping District’s Sakura Bathhouse 2
  ('ce9d7d98-c33f-4071-b325-98db3c753daa', 'standard', 1, '9798855421804', '2026-08-25', null, null, 'imported', null, false), -- Kihi - "Aishiteru" wa, Kowai Koto 1
  ('ce9d7d98-c33f-4071-b325-98db3c753daa', 'standard', 2, '9798855438291', '2027-05-25', null, null, 'imported', null, false), -- Kihi - "Aishiteru" wa, Kowai Koto 2
  ('11e897ea-c60b-4016-adc6-1b38ba855a81', 'standard', 7, '9798400904882', '2026-08-18', null, null, 'imported', null, false), -- Kill the Villainess 7
  ('b83e0cc3-303e-47bc-b429-2aa51bbf06c3', 'standard', 5, '9798855409161', '2026-11-03', null, null, 'imported', null, false), -- Kindergarten Wars 5
  ('b83e0cc3-303e-47bc-b429-2aa51bbf06c3', 'standard', 6, '9798855409185', '2027-03-23', null, null, 'imported', null, false), -- Kindergarten Wars 6
  ('14c117d2-fbd6-428a-ad77-cf5f7ca315d0', 'standard', 1, '9781718319820', '2027-06-08', null, null, 'imported', null, false), -- Kon'yakusha ga Uwaki Aite to Kakeochi Shimashita. Ouji Denka ni Dekiai Sarete Shiawase nanode, Imasara Modoritai to Iwaretemo Komarimasu. 1
  ('6dfe0c93-8ceb-4b18-8a46-8a6d73a78be3', 'standard', 2, '9781975305970', '2019-09-24', null, null, 'imported', null, false), -- Konosuba: An Explosion on This Wonderful World! 2
  ('6dfe0c93-8ceb-4b18-8a46-8a6d73a78be3', 'standard', 3, '9781975306007', '2019-12-24', null, null, 'imported', null, false), -- Konosuba: An Explosion on This Wonderful World! 3
  ('49f342ee-d4b5-4eca-b884-a4c2adc876d2', 'standard', 4, '9798855417807', '2027-01-26', null, null, 'imported', null, false), -- Konosuba: Even More Explosions on This Wonderful World! 4
  ('a8ed9f5c-eae4-4b95-b499-f60cd729c8ea', 'standard', 22, '9798855448559', '2027-06-22', null, null, 'imported', null, false), -- Konosuba: God's Blessing on This Wonderful World! 22
  ('3324e61f-be1c-4400-bbf8-bca3180d599e', 'standard', 1, '9780316414197', '2017-12-19', null, null, 'imported', null, false), -- Kumo desuga, Nanika? 1
  ('3324e61f-be1c-4400-bbf8-bca3180d599e', 'standard', 4, '9781975302092', '2018-10-30', null, null, 'imported', null, false), -- Kumo desuga, Nanika? 4
  ('3324e61f-be1c-4400-bbf8-bca3180d599e', 'standard', 5, '9781975303501', '2019-03-19', null, null, 'imported', null, false), -- Kumo desuga, Nanika? 5
  ('3324e61f-be1c-4400-bbf8-bca3180d599e', 'standard', 6, '9781975358266', '2019-07-30', null, null, 'imported', null, false), -- Kumo desuga, Nanika? 6
  ('3324e61f-be1c-4400-bbf8-bca3180d599e', 'standard', 7, '9781975399566', '2020-03-24', null, null, 'imported', null, false), -- Kumo desuga, Nanika? 7
  ('3324e61f-be1c-4400-bbf8-bca3180d599e', 'standard', 8, '9781975315559', '2020-08-18', null, null, 'imported', null, false), -- Kumo desuga, Nanika? 8
  ('3324e61f-be1c-4400-bbf8-bca3180d599e', 'standard', 9, '9781975324230', '2021-04-20', null, null, 'imported', null, false), -- Kumo desuga, Nanika? 9
  ('3324e61f-be1c-4400-bbf8-bca3180d599e', 'standard', 10, '9781975339838', '2021-12-21', null, null, 'imported', null, false), -- Kumo desuga, Nanika? 10
  ('3324e61f-be1c-4400-bbf8-bca3180d599e', 'standard', 11, '9781975349769', '2022-08-23', null, null, 'imported', null, false), -- Kumo desuga, Nanika? 11
  ('3324e61f-be1c-4400-bbf8-bca3180d599e', 'standard', 12, '9781975369347', '2023-06-20', null, null, 'imported', null, false), -- Kumo desuga, Nanika? 12
  ('3324e61f-be1c-4400-bbf8-bca3180d599e', 'standard', 13, '9781975394707', '2024-06-18', null, null, 'imported', null, false), -- Kumo desuga, Nanika? 13
  ('3324e61f-be1c-4400-bbf8-bca3180d599e', 'standard', 14, '9798855412550', '2025-02-18', null, null, 'imported', null, false), -- Kumo desuga, Nanika? 14
  ('3324e61f-be1c-4400-bbf8-bca3180d599e', 'standard', 15, '9798855427776', '2026-04-28', null, null, 'imported', null, false), -- Kumo desuga, Nanika? 15
  ('3324e61f-be1c-4400-bbf8-bca3180d599e', 'standard', 16, '9798855455120', '2027-06-22', null, null, 'imported', null, false), -- Kumo desuga, Nanika? 16
  ('77e9140a-ff2e-4a1e-9821-806857d90aae', 'standard', 3, '9798855414783', '2026-10-27', null, null, 'imported', null, false), -- Kunon the Sorcerer Can See 3
  ('77e9140a-ff2e-4a1e-9821-806857d90aae', 'standard', 4, '9798855439397', '2027-06-22', null, null, 'imported', null, false), -- Kunon the Sorcerer Can See 4
  ('1652b7e1-524a-49ce-bdb9-7783c53e497c', 'standard', 6, '9798400905056', '2026-08-18', null, null, 'imported', null, false), -- Lady Devil 6
  ('1652b7e1-524a-49ce-bdb9-7783c53e497c', 'standard', 7, '9798400905070', '2026-11-17', null, null, 'imported', null, false), -- Lady Devil 7
  ('1652b7e1-524a-49ce-bdb9-7783c53e497c', 'standard', 8, '9798400905094', '2027-02-16', null, null, 'imported', null, false), -- Lady Devil 8
  ('1652b7e1-524a-49ce-bdb9-7783c53e497c', 'standard', 9, '9798400905117', '2027-05-18', null, null, 'imported', null, false), -- Lady Devil 9
  ('ccd3cf74-421a-47b4-933b-c3b875efeb24', 'standard', 12, '9798855450439', '2027-06-22', null, null, 'imported', null, false), -- Let This Grieving Soul Retire 12
  ('2e97b976-2f93-4909-bb54-01729ed67ef4', 'standard', 2, '9798855447002', '2027-03-23', null, null, 'imported', null, false), -- Let’s Go Nirvana! 2
  ('86baf363-ebf9-49e1-8901-c134b5810b02', 'standard', 3, '9798855413892', '2026-06-23', null, null, 'imported', null, false), -- Level Up with the Gods 3
  ('86baf363-ebf9-49e1-8901-c134b5810b02', 'standard', 4, '9798855446272', '2027-03-23', null, null, 'imported', null, false), -- Level Up with the Gods 4
  ('a1e4240d-b823-4ea4-9b3d-f0e5f8a7f068', 'standard', 1, '9781975357085', '2019-06-25', null, null, 'imported', null, false), -- Little Miss P 1
  ('a1e4240d-b823-4ea4-9b3d-f0e5f8a7f068', 'standard', 2, '9781975311568', '2020-06-23', null, null, 'imported', null, false), -- Little Miss P 2
  ('b15c85a5-50ed-45ab-b5d7-4c5da1dbfaae', 'standard', 1, '9781975327453', '2018-06-26', null, null, 'imported', null, false), -- Little Witch Academia (SATOU Keisuke) 1
  ('b15c85a5-50ed-45ab-b5d7-4c5da1dbfaae', 'standard', 2, '9781975328108', '2018-11-13', null, null, 'imported', null, false), -- Little Witch Academia (SATOU Keisuke) 2
  ('afa89b32-fcd8-4824-88b2-7ecbaedc9d4d', 'standard', 3, '9798855415025', '2026-11-03', null, null, 'imported', null, false), -- Lycoris Recoil Official Comic Anthology: Reload 3
  ('6e94e4b3-47db-4f9d-a01f-fc3437e4a340', 'standard', 3, '9798855414882', '2027-04-27', null, null, 'imported', null, false), -- Lycoris Recoil Official Comic Anthology: Repeat 3
  ('232ff3d0-0797-4467-b3d4-17c045c87b31', 'standard', 3, '9798855438437', '2027-06-22', null, null, 'imported', null, false), -- Mad Miniscape 3
  ('edb47f7d-0890-4f74-83c0-12845b8b00a1', 'standard', 1, '9798855423037', '2026-09-22', null, null, 'imported', null, false), -- Mage of Reda 1
  ('6d4a334a-cfbe-4686-b3d1-c6332d070a63', 'standard', 9, '9798855444223', '2027-05-25', null, null, 'imported', null, false), -- Magia Record: Puella Magi Madoka Magica Side Story 9
  ('a2a8e865-daa9-44c7-9b60-f1540c91914a', 'standard', 1, '9780316414180', '2017-12-19', null, null, 'imported', null, false), -- Magical Girl Raising Project 1
  ('a2a8e865-daa9-44c7-9b60-f1540c91914a', 'standard', 2, '9780316521314', '2018-04-24', null, null, 'imported', null, false), -- Magical Girl Raising Project 2
  ('b9422da0-2c51-4bd5-981e-585273e76c1e', 'standard', 3, '9798855408096', '2026-11-24', null, null, 'imported', null, false), -- Magical Midlifer 3
  ('b5b2bc8e-0489-4249-a69f-c68d4f1be56a', 'standard', 6, '9798855452556', '2027-06-22', null, null, 'imported', null, false), -- Maiden of the Needle 6
  ('42d899c6-977b-4dec-9d7a-431dde7b3eb8', 'standard', 1, '9798855434927', '2026-11-24', null, null, 'imported', null, false), -- Majo to Ryouken 1
  ('0a671044-f5db-4d5e-a8be-20f39dd14f81', 'omnibus', 1, '9798855425796', '2025-12-16', null, null, 'manual', null, false), -- Maou 2099 (2023) (omnibus) 1
  ('4587564f-399d-40d2-8a8a-5610abc1e3fc', 'standard', 5, '9798400905278', '2026-09-15', null, null, 'imported', null, false), -- Marriage of Convenience 5
  ('4587564f-399d-40d2-8a8a-5610abc1e3fc', 'standard', 6, '9798400905292', '2026-12-15', null, null, 'imported', null, false), -- Marriage of Convenience 6
  ('4587564f-399d-40d2-8a8a-5610abc1e3fc', 'standard', 7, '9798400905315', '2027-03-16', null, null, 'imported', null, false), -- Marriage of Convenience 7
  ('4587564f-399d-40d2-8a8a-5610abc1e3fc', 'standard', 8, '9798400905339', '2027-06-15', null, null, 'imported', null, false), -- Marriage of Convenience 8
  ('fa1ab3d4-6f1d-4e06-9a9a-a8797f4d2b6e', 'standard', 1, '9798855436488', '2026-12-01', null, null, 'imported', null, false), -- Meiji Juuzoku Tungsten 1
  ('fa1ab3d4-6f1d-4e06-9a9a-a8797f4d2b6e', 'standard', 2, '9798855436501', '2027-06-22', null, null, 'imported', null, false), -- Meiji Juuzoku Tungsten 2
  ('ba151fbf-4d09-4e59-b3ca-2bda0723e5fc', 'standard', 7, '9798400905636', '2026-09-15', null, null, 'imported', null, false), -- Men of the Harem 7
  ('ba151fbf-4d09-4e59-b3ca-2bda0723e5fc', 'standard', 8, '9798400905643', '2026-12-08', null, null, 'imported', null, false), -- Men of the Harem 8
  ('ba151fbf-4d09-4e59-b3ca-2bda0723e5fc', 'standard', 9, '9798400907913', '2027-05-18', null, null, 'imported', null, false), -- Men of the Harem 9
  ('69cef3be-cda6-494b-a656-f1968e8f328b', 'standard', 1, '9780316480963', '2018-04-10', null, null, 'imported', '9781975302313', true), -- Mermaid Boys 1
  ('69cef3be-cda6-494b-a656-f1968e8f328b', 'standard', 3, '9781975302313', '2018-11-13', null, null, 'imported', null, false), -- Mermaid Boys 3
  ('02dddf18-bb2d-4a4a-959c-1c0d5d5e5cc0', 'standard', 2, '9798400906015', '2027-03-16', null, null, 'imported', null, false), -- Merry Marbling 2
  ('02dddf18-bb2d-4a4a-959c-1c0d5d5e5cc0', 'standard', 3, '9798400906039', '2027-06-15', null, null, 'imported', null, false), -- Merry Marbling 3
  ('949e9ae2-ef28-4370-993b-71daa54f859e', 'omnibus', 1, '9781975397241', '2025-03-11', null, null, 'manual', null, false), -- meth-e-meth (omnibus) 1
  ('c9d9e14d-5ec4-43b5-8947-5d1e78725ab1', 'standard', 2, '9780316381581', '2015-01-20', null, null, 'imported', null, false), -- Milkyway Hitchhiking 2
  ('931f7121-183e-4d6f-8b9c-149b684f25ce', 'standard', 7, '9798855453188', '2027-06-22', null, null, 'imported', null, false), -- Minato's Laundromat 7
  ('e0d992af-7129-4726-810b-b2321bc33854', 'standard', 14, '9798855445480', '2027-03-23', null, null, 'imported', null, false), -- Mint Chocolate 14
  ('f6bd08e6-d786-4c53-a3c1-4269ceeb933c', 'standard', 1, '9781975336233', '2022-05-10', null, null, 'imported', null, false), -- Mizuno & Chayama 1
  ('15894c75-893b-4272-a0c4-99ce63bb307f', 'standard', 1, '9781975328665', '2019-01-22', null, null, 'imported', '9781975328672', false), -- Monster Wrestling: Interspecies Combat Girls 1
  ('15894c75-893b-4272-a0c4-99ce63bb307f', 'standard', 3, '9781975313982', '2020-07-21', null, null, 'imported', '9781975313975', false), -- Monster Wrestling: Interspecies Combat Girls 3
  ('9586d7f7-4df0-4140-995e-dfaa169df157', 'standard', 1, '9798855425598', '2027-06-22', null, null, 'imported', null, false), -- Mr. Mallow Blue 1
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 1, '9780316504607', '2017-01-24', null, null, 'imported', null, false), -- MURCIÉLAGO 1
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 3, '9780316473187', '2017-08-22', null, null, 'imported', null, false), -- MURCIÉLAGO 3
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 4, '9780316473194', '2017-11-07', null, null, 'imported', null, false), -- MURCIÉLAGO 4
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 5, '9780316473200', '2018-01-30', null, null, 'imported', null, false), -- MURCIÉLAGO 5
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 6, '9780316473217', '2018-04-24', null, null, 'imported', null, false), -- MURCIÉLAGO 6
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 7, '9780316473231', '2018-07-24', null, null, 'imported', null, false), -- MURCIÉLAGO 7
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 8, '9781975302474', '2018-10-30', null, null, 'imported', null, false), -- MURCIÉLAGO 8
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 9, '9781975302481', '2019-01-22', null, null, 'imported', null, false), -- MURCIÉLAGO 9
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 10, '9781975302498', '2019-04-30', null, null, 'imported', null, false), -- MURCIÉLAGO 10
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 11, '9781975302504', '2019-08-06', null, null, 'imported', null, false), -- MURCIÉLAGO 11
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 12, '9781975332020', '2019-11-12', null, null, 'imported', null, false), -- MURCIÉLAGO 12
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 13, '9781975332051', '2020-01-28', null, null, 'imported', null, false), -- MURCIÉLAGO 13
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 14, '9781975307936', '2020-05-05', null, null, 'imported', null, false), -- MURCIÉLAGO 14
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 15, '9781975308971', '2020-08-25', null, null, 'imported', null, false), -- MURCIÉLAGO 15
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 16, '9781975316723', '2020-12-01', null, null, 'imported', null, false), -- MURCIÉLAGO 16
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 17, '9781975335793', '2021-12-21', null, null, 'imported', null, false), -- MURCIÉLAGO 17
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 18, '9781975336417', '2022-01-18', null, null, 'imported', null, false), -- MURCIÉLAGO 18
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 19, '9781975344337', '2022-05-24', null, null, 'imported', null, false), -- MURCIÉLAGO 19
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 20, '9781975349707', '2022-11-22', null, null, 'imported', null, false), -- MURCIÉLAGO 20
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 21, '9781975364854', '2023-05-23', null, null, 'imported', null, false), -- MURCIÉLAGO 21
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 22, '9781975364878', '2023-10-17', null, null, 'imported', null, false), -- MURCIÉLAGO 22
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 23, '9781975379148', '2024-02-27', null, null, 'imported', null, false), -- MURCIÉLAGO 23
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 24, '9781975398644', '2024-09-17', null, null, 'imported', null, false), -- MURCIÉLAGO 24
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 25, '9798855414660', '2025-09-09', null, null, 'imported', null, false), -- MURCIÉLAGO 25
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 26, '9798855424638', '2026-02-24', null, null, 'imported', null, false), -- MURCIÉLAGO 26
  ('743ac317-d868-42c0-a1c9-40c919d3a02c', 'standard', 27, '9798855436082', '2026-09-22', null, null, 'imported', null, false), -- MURCIÉLAGO 27
  ('185c1143-515e-4b4d-8788-c5df76f7399a', 'standard', 8, '9798855436105', '2026-08-25', null, null, 'imported', null, false), -- My Dear Curse-Casting Vampiress 8
  ('d0912779-97e1-454e-8645-aaadb0c03278', 'standard', 2, '9798855425161', '2026-09-22', null, null, 'imported', null, false), -- My Lover Is Just Too Innocent to Handle 2
  ('0f446124-774e-42c9-b8c8-60348fdbcbd6', 'standard', 1, '9781975364519', '2023-07-18', null, null, 'imported', null, false), -- My Mate Is a Feline Gentleman 1
  ('0f446124-774e-42c9-b8c8-60348fdbcbd6', 'standard', 2, '9781975364533', '2023-12-12', null, null, 'imported', null, false), -- My Mate Is a Feline Gentleman 2
  ('0f446124-774e-42c9-b8c8-60348fdbcbd6', 'standard', 3, '9781975364557', '2024-04-16', null, null, 'imported', null, false), -- My Mate Is a Feline Gentleman 3
  ('0f446124-774e-42c9-b8c8-60348fdbcbd6', 'standard', 4, '9798855426892', '2026-03-24', null, null, 'imported', null, false), -- My Mate Is a Feline Gentleman 4
  ('cf6a00fc-0884-400b-8f8a-d9f4099fd6c0', 'standard', 6, '9798400905179', '2026-08-18', null, null, 'imported', null, false), -- My Secretly Hot Husband 6
  ('cf6a00fc-0884-400b-8f8a-d9f4099fd6c0', 'standard', 7, '9798400905193', '2026-11-24', null, null, 'imported', null, false), -- My Secretly Hot Husband 7
  ('56f44fc9-9a24-43d2-8bb0-61c676345198', 'standard', 3, '9798855418019', '2027-06-22', null, null, 'imported', null, false), -- My Super-Cute Black Mage! 3
  ('51d590d8-03f1-4164-a317-c48541d4d093', 'standard', 1, '9798855433272', '2026-12-15', null, null, 'imported', null, false), -- Naka Made Aishite 1
  ('05ef6eb4-e422-47e6-9b75-a9ad632aff11', 'standard', 1, '9781975381035', '2018-12-11', null, null, 'imported', '9781975304218', false), -- Ne Ne Ne 1
  ('b0ba200e-c2b0-4ded-a671-d04193c79b0a', 'standard', 2, '9798855452679', '2027-06-22', null, null, 'imported', null, false), -- Neighborhood Craftsmen: Stories From Kanda's Gokura-chou 2
  ('d1c6df0d-4e52-44ed-ab1a-da71175196c1', 'standard', 8, '9798855448535', '2027-02-23', null, null, 'imported', null, false), -- Nights With a Cat 8
  ('bbb88642-64b6-4263-8a46-ab7a1ef044e6', 'standard', 28, '9798855448320', '2027-06-22', null, null, 'imported', null, false), -- No Matter How I Look at It, It's You Guys' Fault I'm Not Popular! 28
  ('56e34695-90e4-408a-91cc-94f783b7ae05', 'standard', 3, '9798400905032', '2027-06-15', null, null, 'imported', null, false), -- Not Your Typical Reincarnation Story 3
  ('52f7f274-7460-4f63-9c34-a690a906ab8a', 'standard', 11, '9798400906725', '2027-06-15', null, null, 'imported', null, false), -- Not-Sew-Wicked Stepmom 11
  ('ddaa5fed-54ed-42de-af1c-4d418a361f4c', 'omnibus', 1, '9781718341517', '2027-02-23', null, null, 'manual', null, false), -- Now I'm a Demon Lord! Happily Ever After with Monster Girls in My Dungeon (omnibus) 1
  ('ddaa5fed-54ed-42de-af1c-4d418a361f4c', 'omnibus', 2, '9781718341531', '2027-05-25', null, null, 'manual', null, false), -- Now I'm a Demon Lord! Happily Ever After with Monster Girls in My Dungeon (omnibus) 2
  ('a6edda3d-84c0-4d14-aa04-0ccd7a6f6e52', 'standard', 1, '9798855438772', '2027-05-25', null, null, 'imported', null, false), -- Nubatama no Yume 1
  ('b86d2c05-bbfc-4d1f-b2c8-87513af91a50', 'standard', 1, '9780316209502', '2012-06-26', null, null, 'imported', null, false), -- Olympos 1
  ('e1f3599c-c965-4601-9320-c2935ec347be', 'standard', 14, '9798400904455', '2027-04-20', null, null, 'imported', null, false), -- Omniscient Reader 14
  ('638f747a-3200-47aa-9a16-95ca024ead9b', 'standard', 1, '9798855431544', '2026-05-26', null, null, 'imported', null, false), -- On the Boundary's Road: The Works of Suzuka Morino 1
  ('854abe9c-5722-40c6-8bf1-3a7ba4061abe', 'standard', 1, '9780759530560', '2010-01-26', null, null, 'imported', null, false), -- One Fine Day (Sirial) 1
  ('854abe9c-5722-40c6-8bf1-3a7ba4061abe', 'standard', 2, '9780759530577', '2010-05-18', null, null, 'imported', null, false), -- One Fine Day (Sirial) 2
  ('854abe9c-5722-40c6-8bf1-3a7ba4061abe', 'standard', 3, '9780316097611', '2010-09-28', null, null, 'imported', null, false), -- One Fine Day (Sirial) 3
  ('66e35b85-44af-469e-b661-735e8537261e', 'standard', 1, '9781975378660', '2024-06-18', null, null, 'imported', null, false), -- Onee-sama to Kyojin 1
  ('66e35b85-44af-469e-b661-735e8537261e', 'standard', 2, '9781975388874', '2024-09-17', null, null, 'imported', null, false), -- Onee-sama to Kyojin 2
  ('66e35b85-44af-469e-b661-735e8537261e', 'standard', 3, '9781975394684', '2025-03-25', null, null, 'imported', null, false), -- Onee-sama to Kyojin 3
  ('66e35b85-44af-469e-b661-735e8537261e', 'standard', 4, '9798855403831', '2025-07-22', null, null, 'imported', null, false), -- Onee-sama to Kyojin 4
  ('66e35b85-44af-469e-b661-735e8537261e', 'standard', 5, '9798855416718', '2026-01-20', null, null, 'imported', null, false), -- Onee-sama to Kyojin 5
  ('66e35b85-44af-469e-b661-735e8537261e', 'standard', 6, '9798855423297', '2026-08-25', null, null, 'imported', null, false), -- Onee-sama to Kyojin 6
  ('66e35b85-44af-469e-b661-735e8537261e', 'standard', 7, '9798855439250', '2027-04-27', null, null, 'imported', null, false), -- Onee-sama to Kyojin 7
  ('060d87b7-ef20-457f-b27c-e78234b3eefa', 'standard', 1, '9798855442168', '2027-06-22', null, null, 'imported', null, false), -- Onsen de Himitsu no Otomari, 241 Kaime 1
  ('6433b96d-ae01-4df7-a7ae-f9c64a4dd974', 'standard', 4, '9780316412872', '2017-11-14', null, null, 'imported', null, false), -- Oushitsu Kyoushi Heine 4
  ('9ce76dbd-90e8-4125-a8e7-7507435cdd0f', 'standard', 11, '9798400905452', '2026-08-18', null, null, 'imported', null, false), -- Overgeared 11
  ('9ce76dbd-90e8-4125-a8e7-7507435cdd0f', 'standard', 12, '9798400905476', '2026-11-24', null, null, 'imported', null, false), -- Overgeared 12
  ('9ce76dbd-90e8-4125-a8e7-7507435cdd0f', 'standard', 13, '9798400905490', '2027-03-09', null, null, 'imported', null, false), -- Overgeared 13
  ('a32cde22-334d-4974-b7b9-5c779708c2d3', 'standard', 15, '9798855447729', '2027-02-23', null, null, 'imported', null, false), -- Overlord: The Undead King Oh! 15
  ('bc56bbe2-8aea-4dc1-b43f-6252536cc817', 'standard', 1, '9781975390907', '2024-07-16', null, null, 'imported', null, false), -- Penguin Highway 1
  ('9c561224-180c-445e-a5e8-6c80826bd9e3', 'standard', 2, '9798400906947', '2027-04-20', null, null, 'imported', null, false), -- Philomel the Fake 2
  ('d97617bb-dd32-477b-a49f-3cb0139b777e', 'standard', 1, '9798855420876', '2026-08-25', null, null, 'imported', null, false), -- Playing Death Games to Put Food on the Table 1
  ('d97617bb-dd32-477b-a49f-3cb0139b777e', 'standard', 2, '9798855420890', '2026-12-15', null, null, 'imported', null, false), -- Playing Death Games to Put Food on the Table 2
  ('eed42abd-5d39-4996-a4ee-f41948d65f9d', 'standard', 3, '9798855423808', '2027-04-27', null, null, 'imported', null, false), -- Please Look After the Dragon 3
  ('d71b8731-c269-4ce8-b155-0d8b52b2e5e0', 'standard', 11, '9798855449945', '2027-06-22', null, null, 'imported', null, false), -- Please Put Them On, Takamine-san 11
  ('15416fb5-fdbe-4116-9048-8803f48db1b8', 'standard', 1, '9781975383466', '2019-03-26', null, null, 'imported', null, false), -- Plunderer 1
  ('15416fb5-fdbe-4116-9048-8803f48db1b8', 'standard', 2, '9781975383497', '2019-09-03', null, null, 'imported', null, false), -- Plunderer 2
  ('15416fb5-fdbe-4116-9048-8803f48db1b8', 'standard', 3, '9781975383527', '2019-12-24', null, null, 'imported', null, false), -- Plunderer 3
  ('15416fb5-fdbe-4116-9048-8803f48db1b8', 'standard', 4, '9781975383558', '2020-04-21', null, null, 'imported', null, false), -- Plunderer 4
  ('15416fb5-fdbe-4116-9048-8803f48db1b8', 'standard', 5, '9781975314125', '2020-09-22', null, null, 'imported', null, false), -- Plunderer 5
  ('15416fb5-fdbe-4116-9048-8803f48db1b8', 'standard', 6, '9781975314156', '2020-12-15', null, null, 'imported', null, false), -- Plunderer 6
  ('15416fb5-fdbe-4116-9048-8803f48db1b8', 'standard', 7, '9781975315863', '2021-04-20', null, null, 'imported', null, false), -- Plunderer 7
  ('15416fb5-fdbe-4116-9048-8803f48db1b8', 'standard', 8, '9781975335649', '2021-10-05', null, null, 'imported', null, false), -- Plunderer 8
  ('15416fb5-fdbe-4116-9048-8803f48db1b8', 'standard', 9, '9781975340865', '2022-04-26', null, null, 'imported', null, false), -- Plunderer 9
  ('15416fb5-fdbe-4116-9048-8803f48db1b8', 'standard', 10, '9781975351199', '2022-12-13', null, null, 'imported', null, false), -- Plunderer 10
  ('15416fb5-fdbe-4116-9048-8803f48db1b8', 'standard', 11, '9781975364755', '2023-10-24', null, null, 'imported', null, false), -- Plunderer 11
  ('5bb3a9bd-af65-4172-9125-e218046b3995', 'omnibus', 1, '9781975316273', '2020-08-18', 1, 3, 'imported', null, false), -- Puella Magi Madoka Magica (omnibus) 1
  ('47974b06-6f36-4a28-8256-eb9beb0db96d', 'omnibus', 1, '9781975317393', '2020-12-01', 1, 3, 'imported', null, false), -- Puella Magi Madoka Magica: The Different Story (omnibus) 1
  ('106f775d-5a0b-4064-9928-0adf0ec95fa9', 'omnibus', 1, '9781975360252', '2023-08-22', 1, 3, 'imported', null, false), -- Puella Magi Madoka Magica: The Movie -Rebellion- (omnibus) 1
  ('bcc9c34a-f6cd-45a0-bdb9-8b9647914de1', 'omnibus', 1, '9781975360238', '2022-12-13', null, null, 'manual', null, false), -- Puella Magi Oriko★Magica (omnibus) 1
  ('7e8e04ae-ae68-49cb-be80-176b1b9d3a0e', 'omnibus', 1, '9781975360245', '2023-05-23', 1, 3, 'imported', null, false), -- Puella Magi Suzune Magica (omnibus) 1
  ('fb8c8161-6d92-4997-a325-fe4b28832050', 'standard', 1, '9798855425772', '2026-01-20', null, null, 'imported', null, false), -- Rascal Does Not Dream of a Dreaming Girl 1
  ('372fd361-1ad5-4740-8330-dde5d18c9d3a', 'standard', 1, '9798855422795', '2025-12-09', null, null, 'imported', null, false), -- Rascal Does Not Dream of a Sister Home Alone 1
  ('d2e194c8-75e7-48f9-bd8e-a8d002c004b2', 'standard', 1, '9781975359621', '2020-08-18', null, null, 'imported', null, false), -- Rascal Does Not Dream of Bunny Girl Senpai 1
  ('12897f2a-f89b-4f30-a7b0-73544c13805e', 'standard', 1, '9781975373399', '2023-11-21', null, null, 'imported', null, false), -- Rascal Does Not Dream of Logical Witch 1
  ('44651f12-8d73-428f-bd85-bcc8104c605f', 'standard', 1, '9781975318017', '2020-12-15', null, null, 'imported', null, false), -- Rascal Does Not Dream of Petite Devil Kohai 1
  ('0b389fe6-dba5-4da7-b027-b0e241758e11', 'standard', 1, '9781975399245', '2020-02-25', null, null, 'imported', '9781975309381', false), -- RaW Hero 1
  ('0b389fe6-dba5-4da7-b027-b0e241758e11', 'standard', 3, '9781975314590', '2020-10-20', null, null, 'imported', '9781975314606', false), -- RaW Hero 3
  ('9a89a41d-5bef-4273-9de9-82df806b69f6', 'standard', 2, '9780316398541', '2016-10-25', null, null, 'imported', null, false), -- Re:ZERO -Starting Life in Another World- Chapter 1: A Day in the Capital 2
  ('df9d9b23-c716-440a-af3b-50a2ba82d905', 'standard', 1, '9781975320287', '2021-01-26', null, null, 'imported', null, false), -- Re:ZERO -Starting Life in Another World- Chapter 4: The Sanctuary and the Witch of Greed 1
  ('df9d9b23-c716-440a-af3b-50a2ba82d905', 'standard', 2, '9781975323110', '2021-12-28', null, null, 'imported', null, false), -- Re:ZERO -Starting Life in Another World- Chapter 4: The Sanctuary and the Witch of Greed 2
  ('df9d9b23-c716-440a-af3b-50a2ba82d905', 'standard', 3, '9781975339937', '2022-03-08', null, null, 'imported', null, false), -- Re:ZERO -Starting Life in Another World- Chapter 4: The Sanctuary and the Witch of Greed 3
  ('df9d9b23-c716-440a-af3b-50a2ba82d905', 'standard', 4, '9781975342081', '2022-07-05', null, null, 'imported', null, false), -- Re:ZERO -Starting Life in Another World- Chapter 4: The Sanctuary and the Witch of Greed 4
  ('df9d9b23-c716-440a-af3b-50a2ba82d905', 'standard', 5, '9781975349400', '2023-02-21', null, null, 'imported', null, false), -- Re:ZERO -Starting Life in Another World- Chapter 4: The Sanctuary and the Witch of Greed 5
  ('df9d9b23-c716-440a-af3b-50a2ba82d905', 'standard', 6, '9781975369330', '2023-06-27', null, null, 'imported', null, false), -- Re:ZERO -Starting Life in Another World- Chapter 4: The Sanctuary and the Witch of Greed 6
  ('df9d9b23-c716-440a-af3b-50a2ba82d905', 'standard', 7, '9781975375638', '2023-12-12', null, null, 'imported', null, false), -- Re:ZERO -Starting Life in Another World- Chapter 4: The Sanctuary and the Witch of Greed 7
  ('df9d9b23-c716-440a-af3b-50a2ba82d905', 'standard', 8, '9798855401875', '2024-09-17', null, null, 'imported', null, false), -- Re:ZERO -Starting Life in Another World- Chapter 4: The Sanctuary and the Witch of Greed 8
  ('df9d9b23-c716-440a-af3b-50a2ba82d905', 'standard', 9, '9798855414929', '2025-04-22', null, null, 'imported', null, false), -- Re:ZERO -Starting Life in Another World- Chapter 4: The Sanctuary and the Witch of Greed 9
  ('df9d9b23-c716-440a-af3b-50a2ba82d905', 'standard', 12, '9798855450712', '2027-06-22', null, null, 'imported', null, false), -- Re:ZERO -Starting Life in Another World- Chapter 4: The Sanctuary and the Witch of Greed 12
  ('87a67313-f83f-432c-813c-61e5ec87eee4', 'standard', 1, '9781975342555', '2022-05-31', null, null, 'imported', null, false), -- Re:ZERO -Starting Life in Another World-, The Frozen Bond 1
  ('87a67313-f83f-432c-813c-61e5ec87eee4', 'standard', 2, '9781975343873', '2022-09-27', null, null, 'imported', null, false), -- Re:ZERO -Starting Life in Another World-, The Frozen Bond 2
  ('87a67313-f83f-432c-813c-61e5ec87eee4', 'standard', 3, '9781975345556', '2023-03-21', null, null, 'imported', null, false), -- Re:ZERO -Starting Life in Another World-, The Frozen Bond 3
  ('70b2e677-8c4d-492b-92a7-8c4b1513255e', 'standard', 1, '9780316471886', '2017-05-23', null, null, 'imported', null, false), -- Re:Zero kara Hajimeru Isekai Seikatsu - Dainishou - Yashiki no Isshuukan Hen 1
  ('70b2e677-8c4d-492b-92a7-8c4b1513255e', 'standard', 2, '9780316472388', '2017-08-22', null, null, 'imported', null, false), -- Re:Zero kara Hajimeru Isekai Seikatsu - Dainishou - Yashiki no Isshuukan Hen 2
  ('70b2e677-8c4d-492b-92a7-8c4b1513255e', 'standard', 3, '9780316473163', '2017-10-31', null, null, 'imported', null, false), -- Re:Zero kara Hajimeru Isekai Seikatsu - Dainishou - Yashiki no Isshuukan Hen 3
  ('70b2e677-8c4d-492b-92a7-8c4b1513255e', 'standard', 4, '9780316414111', '2017-12-19', null, null, 'imported', null, false), -- Re:Zero kara Hajimeru Isekai Seikatsu - Dainishou - Yashiki no Isshuukan Hen 4
  ('70b2e677-8c4d-492b-92a7-8c4b1513255e', 'standard', 5, '9781975301798', '2018-09-18', null, null, 'imported', null, false), -- Re:Zero kara Hajimeru Isekai Seikatsu - Dainishou - Yashiki no Isshuukan Hen 5
  ('158b02c3-2273-4379-ab56-a3c4201aba46', 'standard', 2, '9798855423457', '2026-10-27', null, null, 'imported', null, false), -- Redeem: Only One Forever 2
  ('225681b5-c9aa-4de1-b4a2-09f7f6f1eae6', 'standard', 1, '9798400905650', '2026-10-20', null, null, 'imported', null, false), -- Reunion (2coin) 1
  ('225681b5-c9aa-4de1-b4a2-09f7f6f1eae6', 'standard', 2, '9798400905674', '2027-01-19', null, null, 'imported', null, false), -- Reunion (2coin) 2
  ('225681b5-c9aa-4de1-b4a2-09f7f6f1eae6', 'standard', 3, '9798400905698', '2027-06-15', null, null, 'imported', null, false), -- Reunion (2coin) 3
  ('300f1d7e-25ab-41aa-9cb4-eacfed173fce', 'standard', 3, '9798400904578', '2026-08-18', null, null, 'imported', null, false), -- Revenge of the Baskerville Bloodhound 3
  ('300f1d7e-25ab-41aa-9cb4-eacfed173fce', 'standard', 4, '9798400905834', '2026-11-17', null, null, 'imported', null, false), -- Revenge of the Baskerville Bloodhound 4
  ('300f1d7e-25ab-41aa-9cb4-eacfed173fce', 'standard', 5, '9798400905858', '2027-02-16', null, null, 'imported', null, false), -- Revenge of the Baskerville Bloodhound 5
  ('300f1d7e-25ab-41aa-9cb4-eacfed173fce', 'standard', 6, '9798400905872', '2027-05-18', null, null, 'imported', null, false), -- Revenge of the Baskerville Bloodhound 6
  ('03aad794-5fa4-467f-923a-2157530ae342', 'standard', 3, '9798855408010', '2026-08-25', null, null, 'imported', null, false), -- Rock is a Lady's Modesty 3
  ('03aad794-5fa4-467f-923a-2157530ae342', 'standard', 4, '9798855408034', '2027-03-23', null, null, 'imported', null, false), -- Rock is a Lady's Modesty 4
  ('69e3bb56-cb25-4331-9b9a-abf4ae91030d', 'omnibus', 1, '9780316073288', '2010-07-27', null, null, 'manual', null, false), -- RomeoxJuliet (omnibus) 1
  ('6316dd71-6a6b-4fec-83cd-f52edf34d161', 'standard', 3, '9780316416023', '2018-02-27', null, null, 'imported', '9780316416153', false), -- Rose Guns Days: Season 3 3
  ('54ed3dc7-dffe-43a1-8632-bf03dbb9f997', 'standard', 4, '9798855404852', '2027-03-23', null, null, 'imported', null, false), -- Sacrificial Princess and the King of Beasts Heir: White Rabbit and the Prince of Beasts 4
  ('bcee30e4-0928-4246-b939-424d320616fe', 'omnibus', 1, '9798855420654', '2026-05-26', null, null, 'manual', null, false), -- SAILOR ZOMBIE (omnibus) 1
  ('67d7f6c5-cce5-4a83-890f-abdbc74bf715', 'standard', 5, '9798855433722', '2026-10-27', null, null, 'imported', null, false), -- Sasaki & Peeps 5
  ('c7ad2725-d125-4aba-87e5-e93d765ae780', 'standard', 11, '9798855449037', '2027-06-22', null, null, 'imported', null, false), -- Sasaki and Miyano 11
  ('2a5b693c-31d5-401e-833d-53c86d3274e5', 'standard', 4, '9798855428964', '2027-06-22', null, null, 'imported', null, false), -- Scenes from Awajima 4
  ('2ff0ec36-5cfc-4184-84ec-278e1f8f5283', 'omnibus', 1, '9798855431582', '2027-04-27', null, null, 'manual', null, false), -- Secret (TONOGAI Yoshiki) (omnibus) 1
  ('2ff0ec36-5cfc-4184-84ec-278e1f8f5283', 'standard', 1, '9780316259453', '2015-01-20', null, null, 'imported', null, false), -- Secret (TONOGAI Yoshiki) 1
  ('2ff0ec36-5cfc-4184-84ec-278e1f8f5283', 'standard', 2, '9780316342094', '2015-06-23', null, null, 'imported', null, false), -- Secret (TONOGAI Yoshiki) 2
  ('2ff0ec36-5cfc-4184-84ec-278e1f8f5283', 'standard', 3, '9780316352123', '2015-11-17', null, null, 'imported', null, false), -- Secret (TONOGAI Yoshiki) 3
  ('282807ed-b31f-4469-b352-1132116e8c53', 'standard', 3, '9781975392741', '2024-09-17', null, null, 'imported', null, false), -- Secrets of the Silent Witch 3
  ('282807ed-b31f-4469-b352-1132116e8c53', 'standard', 4, '9798855413397', '2025-07-22', null, null, 'imported', null, false), -- Secrets of the Silent Witch 4
  ('282807ed-b31f-4469-b352-1132116e8c53', 'standard', 5, '9798855426120', '2026-03-24', null, null, 'imported', null, false), -- Secrets of the Silent Witch 5
  ('282807ed-b31f-4469-b352-1132116e8c53', 'standard', 6, '9798855439922', '2027-03-30', null, null, 'imported', null, false), -- Secrets of the Silent Witch 6
  ('84f140ca-8cf9-412e-99bc-44ff591aaf58', 'standard', 12, '9798400904769', '2026-11-24', null, null, 'imported', null, false), -- See You in My 19th Life 12
  ('02fdc4da-d77d-46a0-bddd-3bb2531b86ef', 'standard', 1, '9798855423518', '2026-06-23', null, null, 'imported', null, false), -- See You There, Beyond the Ocean 1
  ('658d01e2-8231-447c-9cf1-8d68d5bdc778', 'standard', 2, '9798855427226', '2026-12-15', null, null, 'imported', null, false), -- Seeds of Anxiety: Asterisk 2
  ('2e1ac1bf-8476-4f67-8659-6b2ff7acc9f2', 'standard', 1, '9781718353442', '2023-02-14', null, null, 'imported', null, false), -- Seirei Gensouki: Spirit Chronicles 1
  ('2e1ac1bf-8476-4f67-8659-6b2ff7acc9f2', 'standard', 2, '9781718353459', '2023-03-14', null, null, 'imported', null, false), -- Seirei Gensouki: Spirit Chronicles 2
  ('2e1ac1bf-8476-4f67-8659-6b2ff7acc9f2', 'standard', 3, '9781718353466', '2023-05-16', null, null, 'imported', null, false), -- Seirei Gensouki: Spirit Chronicles 3
  ('2e1ac1bf-8476-4f67-8659-6b2ff7acc9f2', 'standard', 4, '9781718353473', '2023-07-11', null, null, 'imported', null, false), -- Seirei Gensouki: Spirit Chronicles 4
  ('2e1ac1bf-8476-4f67-8659-6b2ff7acc9f2', 'standard', 5, '9781718353480', '2023-10-10', null, null, 'imported', null, false), -- Seirei Gensouki: Spirit Chronicles 5
  ('2e1ac1bf-8476-4f67-8659-6b2ff7acc9f2', 'standard', 6, '9781718353497', '2024-01-09', null, null, 'imported', null, false), -- Seirei Gensouki: Spirit Chronicles 6
  ('2e1ac1bf-8476-4f67-8659-6b2ff7acc9f2', 'standard', 7, '9781718353503', '2024-06-11', null, null, 'imported', null, false), -- Seirei Gensouki: Spirit Chronicles 7
  ('2e1ac1bf-8476-4f67-8659-6b2ff7acc9f2', 'standard', 9, '9781718353527', '2025-03-11', null, null, 'imported', '9781718353558', false), -- Seirei Gensouki: Spirit Chronicles 9
  ('2e1ac1bf-8476-4f67-8659-6b2ff7acc9f2', 'standard', 11, '9781718353541', '2026-01-13', null, null, 'imported', null, false), -- Seirei Gensouki: Spirit Chronicles 11
  ('2e1ac1bf-8476-4f67-8659-6b2ff7acc9f2', 'standard', 13, '9781718353572', '2027-06-08', null, null, 'imported', null, false), -- Seirei Gensouki: Spirit Chronicles 13
  ('70ef6ebc-7fd4-4c7f-a2c4-483d26369ceb', 'standard', 1, '9781975314293', '2020-06-23', null, null, 'imported', '9781975314309', false), -- Sekiro Side Story: Hanbei the Undying 1
  ('abcfeff5-af92-4d4d-9239-0d931bf99cea', 'standard', 1, '9798400902628', '2024-11-19', null, null, 'imported', null, false), -- Semantic Error 1
  ('abcfeff5-af92-4d4d-9239-0d931bf99cea', 'standard', 2, '9798400902642', '2025-03-18', null, null, 'imported', null, false), -- Semantic Error 2
  ('abcfeff5-af92-4d4d-9239-0d931bf99cea', 'standard', 3, '9798400902666', '2025-07-22', null, null, 'imported', null, false), -- Semantic Error 3
  ('abcfeff5-af92-4d4d-9239-0d931bf99cea', 'standard', 4, '9798400902680', '2025-11-18', null, null, 'imported', null, false), -- Semantic Error 4
  ('abcfeff5-af92-4d4d-9239-0d931bf99cea', 'standard', 5, '9798400902703', '2026-02-17', null, null, 'imported', null, false), -- Semantic Error 5
  ('9ccb8591-7922-4413-b736-c6a791ddfbf2', 'standard', 1, '9781975380083', '2024-06-18', null, null, 'imported', null, false), -- Senpai, This Can't Be Love! 1
  ('9ccb8591-7922-4413-b736-c6a791ddfbf2', 'standard', 2, '9781975380106', '2024-12-17', null, null, 'imported', '9798855402018', true), -- Senpai, This Can't Be Love! 2
  ('9ccb8591-7922-4413-b736-c6a791ddfbf2', 'standard', 3, '9798855402018', '2025-04-29', null, null, 'imported', null, false), -- Senpai, This Can't Be Love! 3
  ('9c91a11b-482c-4f78-bb0f-94447827fb0a', 'standard', 13, '9798855403534', '2027-06-22', null, null, 'imported', null, false), -- Shadows House 13
  ('81a0a857-f852-4c88-921a-052b04004407', 'standard', 6, '9798855452655', '2027-06-22', null, null, 'imported', null, false), -- She Loves to Cook, and She Loves to Eat 6
  ('1e7baf5f-18f6-4222-9b35-4e98a66a8844', 'standard', 3, '9798855451597', '2027-03-23', null, null, 'imported', null, false), -- Shino & Ren 3
  ('58fa5420-bbcf-47a2-a38d-33974db638bc', 'standard', 2, '9798855424812', '2027-04-27', null, null, 'imported', null, false), -- Shitasaki kara Koi 2
  ('13c89a18-ec48-4c9e-b97b-4f9ea583dd11', 'standard', 1, '9781975383671', '2019-02-26', null, null, 'imported', null, false), -- Shut-In Shoutarou Kominami Takes on the World 1
  ('d6e39adb-6c36-468d-89e8-8e06a6c604be', 'standard', 1, '9798855438994', '2026-12-15', null, null, 'imported', null, false), -- Sinful Is the Angel Who Loves 1
  ('23dd7126-b904-4090-80a6-499ea9fa6823', 'omnibus', 1, '9798855426847', '2026-06-23', 1, 4, 'imported', null, false), -- Skull-face Bookseller Honda-san (omnibus) 1
  ('6fb8ff1c-c295-47f6-a351-ee4dd4d88549', 'standard', 14, '9798855436143', '2026-10-27', null, null, 'imported', null, false), -- Slasher Maidens 14
  ('6fb8ff1c-c295-47f6-a351-ee4dd4d88549', 'standard', 15, '9798855451122', '2027-06-22', null, null, 'imported', null, false), -- Slasher Maidens 15
  ('7f295824-a146-40cc-93be-5c308b045aae', 'standard', 11, '9798855422337', '2027-04-27', null, null, 'imported', null, false), -- So What's Wrong with Getting Reborn as a Goblin? 11
  ('3643f54c-51ca-4a40-8db8-c15278c00b12', 'standard', 7, '9781975368487', '2025-01-21', null, null, 'imported', null, false), -- Sokushi Cheat ga Saikyousugite, Isekai no Yatsura ga Marude Aite ni Naranai ndesuga. -ΑΩ- 7
  ('3643f54c-51ca-4a40-8db8-c15278c00b12', 'standard', 11, '9798855447255', '2027-02-23', null, null, 'imported', null, false), -- Sokushi Cheat ga Saikyousugite, Isekai no Yatsura ga Marude Aite ni Naranai ndesuga. -ΑΩ- 11
  ('af5d60b0-5ce0-4c31-8ef2-aa1d76ff24fe', 'standard', 3, '9798400904813', '2027-01-19', null, null, 'imported', null, false), -- Solo Leveling: Ragnarok 3
  ('af5d60b0-5ce0-4c31-8ef2-aa1d76ff24fe', 'standard', 4, '9798400908002', '2027-05-18', null, null, 'imported', null, false), -- Solo Leveling: Ragnarok 4
  ('57536762-4d21-4363-b159-cc518e40d3fc', 'standard', 4, '9780316298162', '2014-11-18', null, null, 'imported', null, false), -- Soul Eater Not! 4
  ('57536762-4d21-4363-b159-cc518e40d3fc', 'standard', 5, '9780316305020', '2015-07-21', null, null, 'imported', null, false), -- Soul Eater Not! 5
  ('a7de2745-af03-470c-b702-bc73cbd99a11', 'collector', 4, '9798855425017', '2026-12-15', null, null, 'manual', null, false), -- Spice & Wolf (collector) 4
  ('a7de2745-af03-470c-b702-bc73cbd99a11', 'collector', 5, '9798855449822', '2027-02-23', null, null, 'manual', null, false), -- Spice & Wolf (collector) 5
  ('1bbb6f25-613b-4765-9e39-79da18d92c54', 'standard', 6, '9798855423396', '2026-11-10', null, null, 'imported', null, false), -- Spring Storm and Monster 6
  ('1bbb6f25-613b-4765-9e39-79da18d92c54', 'standard', 7, '9798855447286', '2027-03-23', null, null, 'imported', null, false), -- Spring Storm and Monster 7
  ('4d019933-49eb-4382-b499-0a48b3cdce84', 'standard', 6, '9798400904011', '2027-03-16', null, null, 'imported', null, false), -- SSS-Class Revival Hunter 6
  ('4d019933-49eb-4382-b499-0a48b3cdce84', 'standard', 7, '9798400904035', '2027-06-15', null, null, 'imported', null, false), -- SSS-Class Revival Hunter 7
  ('d41afc73-36de-47ee-8762-924073a26ed2', 'standard', 1, '9781975393465', '2025-05-27', null, null, 'imported', null, false), -- Stardust Family 1
  ('22c5b4a0-5c73-4578-bb36-8952b0da32ef', 'standard', 5, '9798855423532', '2026-12-15', null, null, 'imported', null, false), -- Stomp, Kick, Love 5
  ('60ac9f52-51e9-4833-9e38-c76e58d77b97', 'standard', 6, '9798855447309', '2027-03-23', null, null, 'imported', null, false), -- Stray Cat & Wolf 6
  ('8a6838c1-66f1-49cc-92b9-b537db21a44b', 'standard', 5, '9780316361859', '2016-12-20', null, null, 'imported', null, false), -- Strike the Blood 5
  ('8a6838c1-66f1-49cc-92b9-b537db21a44b', 'standard', 7, '9780316466097', '2017-06-20', null, null, 'imported', null, false), -- Strike the Blood 7
  ('8a6838c1-66f1-49cc-92b9-b537db21a44b', 'standard', 8, '9780316562669', '2017-09-19', null, null, 'imported', null, false), -- Strike the Blood 8
  ('8a6838c1-66f1-49cc-92b9-b537db21a44b', 'standard', 9, '9780316442039', '2017-12-19', null, null, 'imported', null, false), -- Strike the Blood 9
  ('8a6838c1-66f1-49cc-92b9-b537db21a44b', 'standard', 10, '9781975300135', '2018-04-17', null, null, 'imported', null, false), -- Strike the Blood 10
  ('35eb2929-d477-4613-bf24-af2a023ffa82', 'standard', 1, '9781975367329', '2023-04-18', null, null, 'imported', null, false), -- Sugar Apple Fairy Tale (MIKAWA Miri) 1
  ('35eb2929-d477-4613-bf24-af2a023ffa82', 'standard', 2, '9781975376604', '2023-11-21', null, null, 'imported', null, false), -- Sugar Apple Fairy Tale (MIKAWA Miri) 2
  ('35eb2929-d477-4613-bf24-af2a023ffa82', 'standard', 3, '9781975391935', '2024-09-17', null, null, 'imported', null, false), -- Sugar Apple Fairy Tale (MIKAWA Miri) 3
  ('35eb2929-d477-4613-bf24-af2a023ffa82', 'standard', 4, '9798855412062', '2025-02-18', null, null, 'imported', null, false), -- Sugar Apple Fairy Tale (MIKAWA Miri) 4
  ('9b25cd27-f561-4311-901c-5dbc5b4023d2', 'standard', 4, '9798855423761', '2026-07-28', null, null, 'imported', null, false), -- Super Ball Girls 4
  ('9b25cd27-f561-4311-901c-5dbc5b4023d2', 'standard', 5, '9798855439410', '2026-11-24', null, null, 'imported', null, false), -- Super Ball Girls 5
  ('d4dc9f97-d57d-4314-8279-7fc0563f89a7', 'standard', 3, '9798855411454', '2026-06-23', null, null, 'imported', null, false), -- Super String: Marco Polo’s Travel to the Multiverse 3
  ('d4dc9f97-d57d-4314-8279-7fc0563f89a7', 'standard', 4, '9798855411478', '2026-12-15', null, null, 'imported', null, false), -- Super String: Marco Polo’s Travel to the Multiverse 4
  ('722e1331-c87d-41e1-8665-b4fb91d598ff', 'standard', 1, '9798855439540', '2027-03-23', null, null, 'imported', null, false), -- Takane no Hana niwa Yoku ga Aru 1
  ('0d00b268-71d9-4fb8-961c-8a960b7e9005', 'standard', 6, '9798855447163', '2027-02-23', null, null, 'imported', null, false), -- Tales of the Kingdom 6
  ('4b42f445-94b9-47db-b150-000348386bf4', 'standard', 2, '9781975326548', '2018-05-22', null, null, 'imported', '9781975354114', false), -- Tales of Wedding Rings 2
  ('4b42f445-94b9-47db-b150-000348386bf4', 'standard', 8, '9781975306700', '2020-02-18', null, null, 'imported', '9781975306748', false), -- Tales of Wedding Rings 8
  ('2eb58b5b-2ed1-4bee-bb4b-bc220d71b9be', 'standard', 2, '9798855427523', '2027-04-27', null, null, 'imported', null, false), -- Thank You for Taking Care of Our Boy Banri 2
  ('60dd1e9f-4885-405a-850a-2b4fdd52b138', 'standard', 4, '9798855416343', '2027-02-23', null, null, 'imported', null, false), -- The 31st Consort 4
  ('d3800da5-fbaa-4f24-aacd-33de75619ab5', 'standard', 1, '9781975384272', '2019-07-30', null, null, 'imported', null, false), -- The Alchemist Who Survived Now Dreams of a Quiet City Life 1
  ('d3800da5-fbaa-4f24-aacd-33de75619ab5', 'standard', 2, '9781975308537', '2020-05-05', null, null, 'imported', null, false), -- The Alchemist Who Survived Now Dreams of a Quiet City Life 2
  ('b4c08976-85c5-44c5-b12f-984c6b9708c7', 'standard', 4, '9798855453713', '2027-06-22', null, null, 'imported', null, false), -- The Alchemist Who Survived Now Dreams of a Quiet City Life: Cycle of the Elixir 4
  ('5b9993c3-4707-4307-bdf9-e953d1744bc5', 'standard', 4, '9798855401011', '2027-01-26', null, null, 'imported', null, false), -- The Anemone Feels the Heat 4
  ('12cae7ef-c796-46bd-8978-f4e9cbfd0ae8', 'standard', 2, '9780316398763', '2016-10-25', null, null, 'imported', null, false), -- The Asterisk War 2
  ('12cae7ef-c796-46bd-8978-f4e9cbfd0ae8', 'standard', 5, '9780316473422', '2017-09-19', null, null, 'imported', null, false), -- The Asterisk War 5
  ('a6da831b-05d7-4e4e-b9a1-6582cfa089e7', 'standard', 3, '9798855449761', '2027-02-23', null, null, 'imported', null, false), -- The Boy Who Ruled the Monsters: Before I Knew It, the Ultimate Specialized Support Skill Led to the World’s Ultimate Party! 3
  ('2152ac3d-4cad-46be-bbe8-f70d43a336bb', 'standard', 2, '9798855439465', '2026-12-15', null, null, 'imported', null, false), -- The Bubble Love of the Mermaid 2
  ('e61628c1-cb63-408c-a4c1-18c81b20892d', 'standard', 3, '9798855438673', '2026-12-15', null, null, 'imported', null, false), -- The Demons Are Planning Something Good 3
  ('815d65a3-e1ca-4cf8-bb90-ba2ca75fa0ac', 'standard', 1, '9781975337414', '2021-12-14', null, null, 'imported', null, false), -- The Detective is Already Dead 1
  ('815d65a3-e1ca-4cf8-bb90-ba2ca75fa0ac', 'standard', 2, '9781975341985', '2022-07-12', null, null, 'imported', null, false), -- The Detective is Already Dead 2
  ('815d65a3-e1ca-4cf8-bb90-ba2ca75fa0ac', 'standard', 3, '9781975345303', '2022-11-01', null, null, 'imported', null, false), -- The Detective is Already Dead 3
  ('815d65a3-e1ca-4cf8-bb90-ba2ca75fa0ac', 'standard', 4, '9781975360191', '2023-02-21', null, null, 'imported', null, false), -- The Detective is Already Dead 4
  ('815d65a3-e1ca-4cf8-bb90-ba2ca75fa0ac', 'standard', 5, '9781975380397', '2024-06-18', null, null, 'imported', null, false), -- The Detective is Already Dead 5
  ('815d65a3-e1ca-4cf8-bb90-ba2ca75fa0ac', 'standard', 6, '9798855405484', '2024-12-10', null, null, 'imported', null, false), -- The Detective is Already Dead 6
  ('7e9f6640-5fb4-46b0-ba4b-2c5cae276064', 'standard', 1, '9781975360429', '2023-09-19', null, null, 'imported', null, false), -- The Do-Over Damsel Conquers the Dragon Emperor 1
  ('7e9f6640-5fb4-46b0-ba4b-2c5cae276064', 'standard', 2, '9781975360443', '2023-12-12', null, null, 'imported', null, false), -- The Do-Over Damsel Conquers the Dragon Emperor 2
  ('7e9f6640-5fb4-46b0-ba4b-2c5cae276064', 'standard', 8, '9798855430400', '2027-04-27', null, null, 'imported', null, false), -- The Do-Over Damsel Conquers the Dragon Emperor 8
  ('e9ce73b4-263f-457c-a0bb-98d2dbe8abf1', 'standard', 1, '9798855444759', '2026-10-27', null, null, 'imported', null, false), -- The Dragon School Is Atop the Mountain 1
  ('488a2458-961f-4ba8-9dbd-ba7e90356373', 'omnibus', 1, '9781718359307', '2021-08-17', 1, 2, 'imported', null, false), -- The Faraway Paladin (omnibus) 1
  ('488a2458-961f-4ba8-9dbd-ba7e90356373', 'omnibus', 2, '9781718359314', '2022-03-15', 3, 4, 'imported', null, false), -- The Faraway Paladin (omnibus) 2
  ('488a2458-961f-4ba8-9dbd-ba7e90356373', 'omnibus', 3, '9781718359321', '2022-07-19', 5, 6, 'imported', null, false), -- The Faraway Paladin (omnibus) 3
  ('488a2458-961f-4ba8-9dbd-ba7e90356373', 'omnibus', 4, '9781718359338', '2022-10-04', 7, 8, 'imported', null, false), -- The Faraway Paladin (omnibus) 4
  ('488a2458-961f-4ba8-9dbd-ba7e90356373', 'omnibus', 5, '9781718359345', '2024-05-14', 9, 10, 'imported', null, false), -- The Faraway Paladin (omnibus) 5
  ('6aed60aa-7bf3-4384-aa0e-09e1e34085e7', 'standard', 8, '9798855453201', '2027-06-22', null, null, 'imported', null, false), -- The Fiancée Chosen by the Ring 8
  ('eeef524e-13a7-4612-afe8-a230e0ff38dc', 'standard', 1, '9781718397408', '2027-01-12', null, null, 'imported', null, false), -- The Frontier Lord Begins with Zero Subjects: Tales of Blue Dias and the Onikin Alna 1
  ('eeef524e-13a7-4612-afe8-a230e0ff38dc', 'standard', 2, '9781718397415', '2027-02-23', null, null, 'imported', null, false), -- The Frontier Lord Begins with Zero Subjects: Tales of Blue Dias and the Onikin Alna 2
  ('eeef524e-13a7-4612-afe8-a230e0ff38dc', 'standard', 3, '9781718397422', '2027-03-23', null, null, 'imported', null, false), -- The Frontier Lord Begins with Zero Subjects: Tales of Blue Dias and the Onikin Alna 3
  ('eeef524e-13a7-4612-afe8-a230e0ff38dc', 'standard', 4, '9781718397439', '2027-04-27', null, null, 'imported', null, false), -- The Frontier Lord Begins with Zero Subjects: Tales of Blue Dias and the Onikin Alna 4
  ('eeef524e-13a7-4612-afe8-a230e0ff38dc', 'standard', 5, '9781718397446', '2027-05-25', null, null, 'imported', null, false), -- The Frontier Lord Begins with Zero Subjects: Tales of Blue Dias and the Onikin Alna 5
  ('eeef524e-13a7-4612-afe8-a230e0ff38dc', 'standard', 6, '9781718397453', '2027-06-22', null, null, 'imported', null, false), -- The Frontier Lord Begins with Zero Subjects: Tales of Blue Dias and the Onikin Alna 6
  ('1416ed38-7a7a-49d5-8d12-a41611ad5bb3', 'standard', 3, '9798855416411', '2027-05-25', null, null, 'imported', null, false), -- The Girl Past the Filters 3
  ('de27acb3-aab6-405c-be8e-97db0eae2d85', 'standard', 3, '9798855447705', '2027-02-23', null, null, 'imported', null, false), -- The Hachioji Specialty: Tengu's Love 3
  ('299c98c1-634b-4681-bff3-7b138855ce08', 'standard', 3, '9798855428193', '2026-07-28', null, null, 'imported', null, false), -- The Heroic Tale of the Villainous Prince 3
  ('c8577610-a331-412e-b1a1-f5301ee0c050', 'standard', 1, '9798855413113', '2026-02-24', null, null, 'imported', null, false), -- The Idol’s Escape 1
  ('0e252cbd-a54e-4842-904b-03d78cadfe1f', 'standard', 1, '9780316201032', '2011-11-22', null, null, 'imported', null, false), -- The Innocent 1
  ('78a80c25-1d84-43a7-9704-c87f849ed935', 'standard', 1, '9780316504645', '2017-01-24', null, null, 'imported', null, false), -- The Isolator 1
  ('78a80c25-1d84-43a7-9704-c87f849ed935', 'standard', 3, '9781975300166', '2018-04-17', null, null, 'imported', null, false), -- The Isolator 3
  ('78a80c25-1d84-43a7-9704-c87f849ed935', 'standard', 4, '9781975329167', '2018-12-11', null, null, 'imported', null, false), -- The Isolator 4
  ('45c808f8-a877-453c-9c17-886d7821f591', 'standard', 1, '9781975397067', '2024-05-21', null, null, 'imported', null, false), -- The Kept Man of the Princess Knight 1
  ('45c808f8-a877-453c-9c17-886d7821f591', 'standard', 3, '9798855424225', '2026-01-06', null, null, 'imported', null, false), -- The Kept Man of the Princess Knight 3
  ('8b15bf71-d27b-4aaf-b508-67671c1d2e54', 'standard', 1, '9798855444674', '2027-06-22', null, null, 'imported', null, false), -- The Level 999 Villager 1
  ('e320ff52-7475-4a1b-bf54-d596c83b4700', 'standard', 1, '9798855415223', '2025-11-25', null, null, 'imported', null, false), -- The Maid is a Vampire 1
  ('7fb08679-c5cb-4385-8f7a-4d22532d09f2', 'standard', 3, '9780316187633', '2011-08-16', null, null, 'imported', null, false), -- The Melancholy of Suzumiya Haruhi-chan: The Untold Adventures of the SOS Brigade 3
  ('7fb08679-c5cb-4385-8f7a-4d22532d09f2', 'standard', 5, '9780316209458', '2012-03-27', null, null, 'imported', null, false), -- The Melancholy of Suzumiya Haruhi-chan: The Untold Adventures of the SOS Brigade 5
  ('7fb08679-c5cb-4385-8f7a-4d22532d09f2', 'standard', 6, '9780316229142', '2012-11-20', null, null, 'imported', null, false), -- The Melancholy of Suzumiya Haruhi-chan: The Untold Adventures of the SOS Brigade 6
  ('7fb08679-c5cb-4385-8f7a-4d22532d09f2', 'standard', 10, '9780316351911', '2015-12-15', null, null, 'imported', null, false), -- The Melancholy of Suzumiya Haruhi-chan: The Untold Adventures of the SOS Brigade 10
  ('7fb08679-c5cb-4385-8f7a-4d22532d09f2', 'standard', 12, '9781975310790', '2020-05-26', null, null, 'imported', null, false), -- The Melancholy of Suzumiya Haruhi-chan: The Untold Adventures of the SOS Brigade 12
  ('967427bb-b6ba-416f-bf38-aefffc9d5995', 'standard', 3, '9798400907784', '2027-01-19', null, null, 'imported', null, false), -- The Merman Trapped in My Lake 3
  ('967427bb-b6ba-416f-bf38-aefffc9d5995', 'standard', 4, '9798400907883', '2027-05-18', null, null, 'imported', null, false), -- The Merman Trapped in My Lake 4
  ('c4711c0e-9ff6-4b19-877b-46bfaa99e5a7', 'standard', 7, '9798400904905', '2026-04-21', null, null, 'imported', null, false), -- The Perks of Being an S-Class Heroine 7
  ('c4711c0e-9ff6-4b19-877b-46bfaa99e5a7', 'standard', 8, '9798400904912', '2026-07-21', null, null, 'imported', null, false), -- The Perks of Being an S-Class Heroine 8
  ('c4711c0e-9ff6-4b19-877b-46bfaa99e5a7', 'standard', 9, '9798400907890', '2027-05-18', null, null, 'imported', null, false), -- The Perks of Being an S-Class Heroine 9
  ('c929279f-249d-4550-8efc-816a9086c04f', 'standard', 1, '9781975348748', '2023-02-21', null, null, 'imported', null, false), -- The Princess of Convenient Plot Devices 1
  ('c929279f-249d-4550-8efc-816a9086c04f', 'standard', 2, '9781975348762', '2023-06-20', null, null, 'imported', null, false), -- The Princess of Convenient Plot Devices 2
  ('c929279f-249d-4550-8efc-816a9086c04f', 'standard', 4, '9781975362775', '2024-01-30', null, null, 'imported', null, false), -- The Princess of Convenient Plot Devices 4
  ('2c4e8838-d7cc-4f4b-a4e6-5fa85fc72a88', 'standard', 4, '9798855425932', '2027-05-25', null, null, 'imported', null, false), -- The Ragnarok System of the Desperate Reincarnated Demon Lord and the Seven Aggressive Maidens 4
  ('045d5b63-57ff-4e03-ac9d-39da5dd5377c', 'standard', 9, '9798855426205', '2027-02-23', null, null, 'imported', null, false), -- The Reformation of the World as Overseen by a Realist Demon King 9
  ('3cdd4250-1fe5-45ce-b23a-942e7f1ffc6b', 'standard', 11, '9798400905957', '2026-10-20', null, null, 'imported', null, false), -- The Remarried Empress 11
  ('3cdd4250-1fe5-45ce-b23a-942e7f1ffc6b', 'standard', 12, '9798400906770', '2027-04-20', null, null, 'imported', null, false), -- The Remarried Empress 12
  ('e19e7ba3-b31c-44d8-abd4-516eb571cf3d', 'standard', 5, '9798855423075', '2026-07-28', null, null, 'imported', null, false), -- The Small-Animallike Lady Is Adored by the Ice Prince 5
  ('e19e7ba3-b31c-44d8-abd4-516eb571cf3d', 'standard', 6, '9798855427790', '2027-01-26', null, null, 'imported', null, false), -- The Small-Animallike Lady Is Adored by the Ice Prince 6
  ('1b58509d-c5bc-4678-92ad-0685d1e5fa99', 'standard', 5, '9798855438598', '2027-04-27', null, null, 'imported', null, false), -- The Teen Exorcist 5
  ('b6df3968-c68c-4127-9635-50adfb35c4d7', 'standard', 5, '9798855401363', '2026-07-28', null, null, 'imported', null, false), -- The Three-Body Problem 5
  ('b6df3968-c68c-4127-9635-50adfb35c4d7', 'standard', 6, '9798855401370', '2026-12-15', null, null, 'imported', null, false), -- The Three-Body Problem 6
  ('c8c8b475-7d05-45a3-8323-67bb319290b9', 'standard', 5, '9798855435313', '2027-02-23', null, null, 'imported', null, false), -- The Tiger Won't Eat the Dragon Yet 5
  ('29255821-6933-4d3d-a434-f6a8a9049c82', 'standard', 1, '9781718358201', '2021-09-21', null, null, 'imported', null, false), -- The Unwanted Undead Adventurer 1
  ('29255821-6933-4d3d-a434-f6a8a9049c82', 'standard', 2, '9781718358218', '2021-12-07', null, null, 'imported', null, false), -- The Unwanted Undead Adventurer 2
  ('29255821-6933-4d3d-a434-f6a8a9049c82', 'standard', 3, '9781718358225', '2022-02-15', null, null, 'imported', null, false), -- The Unwanted Undead Adventurer 3
  ('29255821-6933-4d3d-a434-f6a8a9049c82', 'standard', 4, '9781718358232', '2022-03-15', null, null, 'imported', null, false), -- The Unwanted Undead Adventurer 4
  ('29255821-6933-4d3d-a434-f6a8a9049c82', 'standard', 5, '9781718358249', '2022-05-24', null, null, 'imported', null, false), -- The Unwanted Undead Adventurer 5
  ('29255821-6933-4d3d-a434-f6a8a9049c82', 'standard', 6, '9781718358256', '2022-07-19', null, null, 'imported', null, false), -- The Unwanted Undead Adventurer 6
  ('29255821-6933-4d3d-a434-f6a8a9049c82', 'standard', 7, '9781718358263', '2022-09-06', null, null, 'imported', null, false), -- The Unwanted Undead Adventurer 7
  ('29255821-6933-4d3d-a434-f6a8a9049c82', 'standard', 8, '9781718358270', '2023-01-17', null, null, 'imported', null, false), -- The Unwanted Undead Adventurer 8
  ('29255821-6933-4d3d-a434-f6a8a9049c82', 'standard', 9, '9781718358287', '2023-09-12', null, null, 'imported', null, false), -- The Unwanted Undead Adventurer 9
  ('29255821-6933-4d3d-a434-f6a8a9049c82', 'standard', 10, '9781718358294', '2024-09-10', null, null, 'imported', null, false), -- The Unwanted Undead Adventurer 10
  ('29255821-6933-4d3d-a434-f6a8a9049c82', 'standard', 12, '9781718358317', '2025-12-09', null, null, 'imported', null, false), -- The Unwanted Undead Adventurer 12
  ('41d1b06b-2781-42ea-a0d5-e8aa04b0af49', 'standard', 7, '9798855435467', '2027-01-26', null, null, 'imported', null, false), -- The Vampire and His Pleasant Companions 7
  ('7c17e102-b44d-40fe-8b92-1128263d6fa3', 'standard', 1, '9798855438796', '2027-06-22', null, null, 'imported', null, false), -- The View at 133 Centimeters 1
  ('ff53e146-259a-4ef1-8888-26867b7efae8', 'standard', 4, '9798400907920', '2027-04-20', null, null, 'imported', null, false), -- The Villainess is a Marionette 4
  ('4c612914-fd6d-4431-977a-ee473b1fba2f', 'standard', 14, '9798400905353', '2026-07-21', null, null, 'imported', null, false), -- The World After the Fall 14
  ('4c612914-fd6d-4431-977a-ee473b1fba2f', 'standard', 15, '9798400905360', '2026-10-20', null, null, 'imported', null, false), -- The World After the Fall 15
  ('4c612914-fd6d-4431-977a-ee473b1fba2f', 'standard', 16, '9798400906749', '2027-01-19', null, null, 'imported', null, false), -- The World After the Fall 16
  ('4c612914-fd6d-4431-977a-ee473b1fba2f', 'standard', 17, '9798400906756', '2027-04-20', null, null, 'imported', null, false), -- The World After the Fall 17
  ('39b7f37f-76c4-4136-a885-f0046ac27ea7', 'standard', 7, '9798855410921', '2025-02-18', null, null, 'imported', null, false), -- The World's Finest Assassin Gets Reincarnated in Another World as an Aristocrat 7
  ('39b7f37f-76c4-4136-a885-f0046ac27ea7', 'standard', 9, '9798855451146', '2027-06-22', null, null, 'imported', null, false), -- The World's Finest Assassin Gets Reincarnated in Another World as an Aristocrat 9
  ('225ff0a1-562c-49ac-b2b3-b3bbc8314bd4', 'standard', 5, '9781975351786', '2023-02-21', null, null, 'imported', null, false), -- The World's Strongest Rearguard: Labyrinth Country's Novice Seeker 5
  ('e025735b-81ae-43de-9c2d-8ee3ff854978', 'standard', 1, '9798855427028', '2026-08-25', null, null, 'imported', null, false), -- Then Shall I Kill in Your Stead? 1
  ('e025735b-81ae-43de-9c2d-8ee3ff854978', 'standard', 2, '9798855427042', '2026-12-15', null, null, 'imported', null, false), -- Then Shall I Kill in Your Stead? 2
  ('1ed914de-04a4-4ea4-a50b-08538c93ec5e', 'omnibus', 1, '9781975348533', '2022-11-01', 1, 3, 'imported', null, false), -- Thermae Romae (omnibus) 1
  ('1ed914de-04a4-4ea4-a50b-08538c93ec5e', 'standard', 2, '9780316232197', '2013-05-28', null, null, 'imported', '9780316247498', false), -- Thermae Romae 2
  ('70ec15c2-2f33-4767-9b8d-76cac9f25862', 'standard', 1, '9798855442243', '2027-06-22', null, null, 'imported', null, false), -- This Love Has No Future 1
  ('07b557df-082a-4cbe-b9f1-6c6d89255cf7', 'standard', 2, '9798855447187', '2027-03-23', null, null, 'imported', null, false), -- Thus Spoke the Rabbit 2
  ('3119272d-35ed-44ba-8cbf-9330e7edc450', 'standard', 2, '9798400901881', '2024-08-20', null, null, 'imported', null, false), -- Tied to You 2
  ('73bea25b-e069-4c90-b97d-b15c1edfa88a', 'standard', 4, '9798855438338', '2027-03-23', null, null, 'imported', null, false), -- To Sir, Without Love: I'm Divorcing You 4
  ('16a33029-f150-40ad-be51-1f24bebdec7a', 'standard', 1, '9781975357306', '2019-07-30', null, null, 'imported', null, false), -- Torture Princess: Fremd Torturchen 1
  ('ec5ed37f-150a-4704-9ca0-0a02811cbcef', 'standard', 6, '9798855400014', '2026-11-24', null, null, 'imported', null, false), -- Tougen Anki: Legend of the Cursed Blood 6
  ('ec5ed37f-150a-4704-9ca0-0a02811cbcef', 'standard', 7, '9798855400038', '2027-06-22', null, null, 'imported', null, false), -- Tougen Anki: Legend of the Cursed Blood 7
  ('0a743d18-8b53-4099-a9eb-64228874d802', 'standard', 2, '9798855418552', '2027-04-27', null, null, 'imported', null, false), -- Toxy Noxy Foresty Forest 2
  ('df83c6df-0af7-48e4-bbee-94334edfca87', 'standard', 1, '9780316225472', '2012-10-30', null, null, 'imported', '9780316247443', false), -- Triage X 1
  ('df83c6df-0af7-48e4-bbee-94334edfca87', 'standard', 19, '9781975399580', '2020-03-24', null, null, 'imported', '9781975311162', false), -- Triage X 19
  ('8d2d7af7-39aa-4cb5-8e1e-18e142c7c828', 'standard', 14, '9780316470827', '2018-08-21', null, null, 'imported', null, false), -- Trinity Seven: The Seven Magicians 14
  ('8d2d7af7-39aa-4cb5-8e1e-18e142c7c828', 'standard', 19, '9781975358761', '2020-02-25', null, null, 'imported', '9781975359164', false), -- Trinity Seven: The Seven Magicians 19
  ('8d2d7af7-39aa-4cb5-8e1e-18e142c7c828', 'standard', 32, '9798855427851', '2026-06-23', null, null, 'imported', null, false), -- Trinity Seven: The Seven Magicians 32
  ('8d2d7af7-39aa-4cb5-8e1e-18e142c7c828', 'standard', 33, '9798855438536', '2026-12-01', null, null, 'imported', null, false), -- Trinity Seven: The Seven Magicians 33
  ('da45b9b7-9f45-4e66-9a7e-98ddb172e3e9', 'standard', 1, '9781975385248', '2019-09-03', null, null, 'imported', null, false), -- Tsuujou Kougeki ga Zentai Kougeki de Ni-kai Kougeki no Okaa-san wa Suki desu ka? 1
  ('da45b9b7-9f45-4e66-9a7e-98ddb172e3e9', 'standard', 2, '9781975387457', '2020-01-14', null, null, 'imported', null, false), -- Tsuujou Kougeki ga Zentai Kougeki de Ni-kai Kougeki no Okaa-san wa Suki desu ka? 2
  ('da45b9b7-9f45-4e66-9a7e-98ddb172e3e9', 'standard', 3, '9781975311063', '2020-06-23', null, null, 'imported', null, false), -- Tsuujou Kougeki ga Zentai Kougeki de Ni-kai Kougeki no Okaa-san wa Suki desu ka? 3
  ('da45b9b7-9f45-4e66-9a7e-98ddb172e3e9', 'standard', 4, '9781975322502', '2021-03-30', null, null, 'imported', null, false), -- Tsuujou Kougeki ga Zentai Kougeki de Ni-kai Kougeki no Okaa-san wa Suki desu ka? 4
  ('da45b9b7-9f45-4e66-9a7e-98ddb172e3e9', 'standard', 5, '9781975338039', '2022-01-18', null, null, 'imported', null, false), -- Tsuujou Kougeki ga Zentai Kougeki de Ni-kai Kougeki no Okaa-san wa Suki desu ka? 5
  ('d0608e2e-ae1c-4712-8166-8d8fa3d149bd', 'deluxe', 2, '9798855413922', '2025-04-22', null, null, 'manual', null, false), -- Ubel Blatt (deluxe) 2
  ('d0608e2e-ae1c-4712-8166-8d8fa3d149bd', 'deluxe', 3, '9798855413939', '2025-07-22', null, null, 'manual', null, false), -- Ubel Blatt (deluxe) 3
  ('d0608e2e-ae1c-4712-8166-8d8fa3d149bd', 'deluxe', 4, '9798855413946', '2025-10-28', null, null, 'manual', null, false), -- Ubel Blatt (deluxe) 4
  ('d0608e2e-ae1c-4712-8166-8d8fa3d149bd', 'deluxe', 5, '9798855413953', '2026-02-24', null, null, 'manual', null, false), -- Ubel Blatt (deluxe) 5
  ('d0608e2e-ae1c-4712-8166-8d8fa3d149bd', 'deluxe', 6, '9798855413960', '2026-06-23', null, null, 'manual', null, false), -- Ubel Blatt (deluxe) 6
  ('d0608e2e-ae1c-4712-8166-8d8fa3d149bd', 'deluxe', 7, '9798855413977', '2026-12-15', null, null, 'manual', null, false), -- Ubel Blatt (deluxe) 7
  ('d0608e2e-ae1c-4712-8166-8d8fa3d149bd', 'standard', 1, '9780316336161', '2014-10-28', null, null, 'imported', null, false), -- Ubel Blatt 1
  ('f0e54f48-41f6-4f54-ba19-66a3edd18031', 'standard', 2, '9780316447164', '2019-08-06', null, null, 'imported', null, false), -- Umineko When They Cry Episode 8: Twilight of the Golden Witch 2
  ('f0e54f48-41f6-4f54-ba19-66a3edd18031', 'standard', 3, '9780316447171', '2020-06-23', null, null, 'imported', null, false), -- Umineko When They Cry Episode 8: Twilight of the Golden Witch 3
  ('533ec426-34ff-4a54-a504-f834a921eedb', 'standard', 6, '9781975387617', '2019-12-24', null, null, 'imported', '9781975306120', false), -- Vanitas no Karte 6
  ('6ee70c90-ecaa-4027-b16f-34847f7445ce', 'standard', 3, '9798855445541', '2027-02-23', null, null, 'imported', null, false), -- Void: No. Nine 3
  ('71b75604-814c-4782-89ef-be97e698ae6d', 'standard', 1, '9798855416213', '2025-09-23', null, null, 'imported', null, false), -- What Do You Call This Trash? 1
  ('3e201ee5-a575-4df8-9c13-6af0acbb3a28', 'standard', 1, '9781975321673', '2021-03-30', null, null, 'imported', null, false), -- When a Magician's Pupil Smiles 1
  ('e464a682-cf0b-4fad-8236-edcde830389c', 'standard', 7, '9798855433999', '2027-02-23', null, null, 'imported', null, false), -- When I Became a Commoner, They Broke Off Our Engagement! 7
  ('6c767cb6-ecfe-4f63-95ff-d0ecacb215e9', 'standard', 1, '9798855438178', '2027-05-25', null, null, 'imported', null, false), -- Who Killed the Hero? 1
  ('2f9c9164-f7a7-4bd7-936f-4b2d9c64f5ba', 'standard', 1, '9798855438154', '2026-12-15', null, null, 'imported', null, false), -- Witches Can’t Be Collared 1
  ('6a71f9a5-79d5-4e2a-a964-2ab8b133e8d8', 'standard', 6, '9780316077330', '2010-03-23', null, null, 'imported', null, false), -- With the Light: Raising an Autistic Child 6
  ('1fea50c4-be0e-44fd-ab1b-de3e27fbb93c', 'standard', 1, '9780316401654', '2014-03-25', null, null, 'imported', null, false), -- Wolf Children: Ame & Yuki 1
  ('749fabcd-c911-4b29-a399-dbb7d0451d4c', 'standard', 3, '9798855422399', '2026-12-29', null, null, 'imported', null, false), -- Wonder Boy 3
  ('bc3cb14d-6d1a-4503-921a-56000211c020', 'standard', 2, '9798855417531', '2026-10-27', null, null, 'imported', null, false), -- You Can't Escape from Mizudako-chan! 2
  ('bc3cb14d-6d1a-4503-921a-56000211c020', 'standard', 3, '9798855447200', '2027-03-23', null, null, 'imported', null, false), -- You Can't Escape from Mizudako-chan! 3
  ('778efe22-60f5-4e32-a190-f1bfd8044067', 'standard', 2, '9781975353421', '2019-01-22', null, null, 'imported', null, false), -- Zo Zo Zo Zombie-kun 2
  ('778efe22-60f5-4e32-a190-f1bfd8044067', 'standard', 3, '9781975353438', '2019-04-30', null, null, 'imported', null, false), -- Zo Zo Zo Zombie-kun 3
  ('778efe22-60f5-4e32-a190-f1bfd8044067', 'standard', 4, '9781975353445', '2019-07-30', null, null, 'imported', null, false), -- Zo Zo Zo Zombie-kun 4
  ('778efe22-60f5-4e32-a190-f1bfd8044067', 'standard', 5, '9781975353452', '2019-11-12', null, null, 'imported', null, false), -- Zo Zo Zo Zombie-kun 5
  ('778efe22-60f5-4e32-a190-f1bfd8044067', 'standard', 6, '9781975353469', '2020-01-28', null, null, 'imported', null, false), -- Zo Zo Zo Zombie-kun 6
  ('778efe22-60f5-4e32-a190-f1bfd8044067', 'standard', 7, '9781975353476', '2020-04-21', null, null, 'imported', null, false), -- Zo Zo Zo Zombie-kun 7
  ('778efe22-60f5-4e32-a190-f1bfd8044067', 'standard', 8, '9781975353483', '2020-08-18', null, null, 'imported', null, false), -- Zo Zo Zo Zombie-kun 8
  ('778efe22-60f5-4e32-a190-f1bfd8044067', 'standard', 9, '9781975353490', '2020-10-20', null, null, 'imported', null, false), -- Zo Zo Zo Zombie-kun 9
  ('778efe22-60f5-4e32-a190-f1bfd8044067', 'standard', 10, '9781975358778', '2021-04-20', null, null, 'imported', null, false), -- Zo Zo Zo Zombie-kun 10
  ('778efe22-60f5-4e32-a190-f1bfd8044067', 'standard', 11, '9781975359591', '2021-08-10', null, null, 'imported', null, false), -- Zo Zo Zo Zombie-kun 11
  ('68907070-2f6b-4a8c-9ebd-0787be027b4c', 'standard', 8, '9780759530973', '2010-02-23', null, null, 'imported', '9780759530997', true), -- ZOMBIE-LOAN 8
  ('68907070-2f6b-4a8c-9ebd-0787be027b4c', 'standard', 10, '9780759530997', '2010-10-26', null, null, 'imported', null, false), -- ZOMBIE-LOAN 10
  ('3765e085-5bc0-4d60-830d-2e9509dbe762', 'standard', 1, '9781975326166', '2018-06-05', null, null, 'imported', null, false), -- Éclair: A Girls' Love Anthology That Resonates in Your Heart 1
  ('3765e085-5bc0-4d60-830d-2e9509dbe762', 'standard', 2, '9781975359096', '2020-05-05', null, null, 'imported', null, false), -- Éclair: A Girls' Love Anthology That Resonates in Your Heart 2
  ('3765e085-5bc0-4d60-830d-2e9509dbe762', 'standard', 3, '9781975384913', '2020-06-23', null, null, 'imported', null, false); -- Éclair: A Girls' Love Anthology That Resonates in Your Heart 3
delete from yen_books b
where not exists (select 1 from public.series s where s.id = b.series_id)
   or exists (select 1 from public.isbn_checks c where c.series_id = b.series_id and c.isbn = b.isbn and c.verdict = 'refused');
insert into public.ebook_isbns (isbn) select wrong from yen_books where wrong is not null and not other on conflict do nothing;
-- Numbers another row holds are freed first, so they can move to their own book.
update public.volumes v
set isbn = null, cover_url = null, cover_path = null, cover_link = null, cover_copy = null, cover_copy_bytes = null, cover_checked_at = null
from yen_books b
where v.series_id = b.series_id and v.edition = b.edition and v.number = b.number and v.isbn = b.wrong
  and not exists (select 1 from public.volumes o where o.isbn = b.isbn and not exists (select 1 from yen_books w where w.wrong = b.isbn));
delete from yen_books b where exists (select 1 from public.volumes o where o.isbn = b.isbn);
update public.volumes v
set isbn = b.isbn, source = case when v.source = 'manual' then 'manual' else b.source end, cover_url = null, cover_checked_at = null,
    release_date = b.released, date_approximate = false,
    covers_from = coalesce(v.covers_from, b.cfrom), covers_to = coalesce(v.covers_to, b.cto)
from yen_books b
where v.series_id = b.series_id and v.edition = b.edition and v.number = b.number and v.isbn is null;
insert into public.volumes (series_id, edition, number, isbn, release_date, covers_from, covers_to, source)
select series_id, edition, number, isbn, released, cfrom, cto, source from yen_books
on conflict (series_id, number, edition) do nothing;
drop table yen_books;

-- Yen Press's own printing of volumes listed under ADV's.
insert into public.volume_printings (volume_id, isbn, publisher, release_date)
select v.id, p.isbn, 'yen', p.released::date
from (values
  ('42a34103-e587-4725-bff2-8cf8c88eb20f'::uuid, 'standard', 1, '9780316073875', '2009-09-15'), -- Yotsuba&! 1
  ('42a34103-e587-4725-bff2-8cf8c88eb20f'::uuid, 'standard', 2, '9780316073899', '2009-09-15'), -- Yotsuba&! 2
  ('42a34103-e587-4725-bff2-8cf8c88eb20f'::uuid, 'standard', 3, '9780316073905', '2009-09-15'), -- Yotsuba&! 3
  ('42a34103-e587-4725-bff2-8cf8c88eb20f'::uuid, 'standard', 4, '9780316073912', '2009-09-15'), -- Yotsuba&! 4
  ('42a34103-e587-4725-bff2-8cf8c88eb20f'::uuid, 'standard', 5, '9780316073929', '2009-09-15'), -- Yotsuba&! 5
  ('b3e47ba8-9306-4272-82b1-0aab12504277'::uuid, 'omnibus', 1, '9780316077385', '2009-12-15')  -- Azumanga Daioh (omnibus) 1
) p (series_id, edition, number, isbn, released)
join public.volumes v on v.series_id = p.series_id and v.edition = p.edition and v.number = p.number
where not exists (select 1 from public.volumes o where o.isbn = p.isbn)
on conflict (isbn) do nothing;
