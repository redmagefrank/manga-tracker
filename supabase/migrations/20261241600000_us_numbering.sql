-- US books saved under Japanese volume numbers (Frank, Dec 29, 2026: "US numbering everywhere").
-- Wikipedia's and AniList's lists count the Japanese volumes, and the US book was put in that slot:
-- "Pokémon Adventures 43" held the ISBN of Black & White 1. Each book moves to the series name and
-- number on its US cover, with its marks; a US line with no entry gets one. The check on new ISBNs
-- (20261240500000) already keeps a book whose number is another one out. Safe to run again.

create temp table us_series (key text, anilist_id integer, title text, romaji text, native text,
  cover text, color text, genres text[], publisher text, format text, status text, id uuid);
insert into us_series (key, anilist_id, title, romaji, native, cover, color, genres, publisher, format, status)
  values
    ('dp', 118234::integer, 'Pokémon Adventures: Diamond & Pearl/Platinum', 'Pocket Monsters SPECIAL: Diamond & Pearl', 'ポケットモンスターSPECIALダイヤモンド・パール', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/large/bx118234-Y2pIO8KfchZa.png', '#f1ae0d', array['Action','Adventure','Comedy','Drama']::text[], 'VIZ Media', 'MANGA', 'FINISHED'),
    ('hg', 121165, 'Pokémon Adventures: HeartGold & SoulSilver', 'Pocket Monsters SPECIAL: HeartGold & SoulSilver', 'ポケットモンスターSPECIAL ハートゴールド・ソウルシルバー', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/large/bx121165-tJMzEVkPSGCJ.png', '#6b351a', array['Action','Adventure','Comedy','Drama','Fantasy'], 'VIZ Media', 'MANGA', 'FINISHED'),
    ('b2', 121167, 'Pokémon Adventures: Black 2 & White 2', 'Pocket Monsters SPECIAL: Black 2 & White 2', 'ポケットモンスターSPECIAL ブラック２ ・ ホワイト２', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/large/bx121167-gP8b70ADFR8W.png', '#e4c943', array['Action','Adventure','Comedy','Drama','Fantasy'], 'VIZ Media', 'MANGA', 'FINISHED'),
    ('xy', 116166, 'Pokémon Adventures: X•Y', 'Pocket Monsters SPECIAL: X & Y', 'ポケットモンスターSPECIAL X・Y', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/large/bx116166-4uhys5MIIHGo.png', '#e4ae28', array['Adventure'], 'VIZ Media', 'MANGA', 'FINISHED'),
    ('du', null, 'Yu-Gi-Oh! Duelist', null, null, null, null, null, 'VIZ Media', 'ISBN_LIST', 'FINISHED'),
    ('mw', null, 'Yu-Gi-Oh! Millennium World', null, null, null, null, null, 'VIZ Media', 'ISBN_LIST', 'FINISHED'),
    ('ch', null, 'Peach Girl: Change of Heart', null, null, null, null, null, 'TOKYOPOP', 'ISBN_LIST', 'FINISHED'),
    ('ss', null, 'Sailor Moon SuperS', null, null, null, null, null, 'TOKYOPOP', 'ISBN_LIST', 'FINISHED'),
    ('st', null, 'Sailor Moon StarS', null, null, null, null, null, 'TOKYOPOP', 'ISBN_LIST', 'FINISHED');
create temp table us_title (key text, title text, normalized text, lang text);
insert into us_title
  values
    ('dp', 'Pokémon Adventures: Diamond & Pearl/Platinum', 'pokemon adventures diamond and pearl platinum', 'en'),
    ('dp', 'Pocket Monsters SPECIAL: Diamond & Pearl', 'pocket monsters special diamond and pearl', 'romaji'),
    ('dp', 'ポケットモンスターSPECIALダイヤモンド・パール', 'pokettomonsutaaspecialdaiyamondo paaru', 'ja'),
    ('hg', 'Pokémon Adventures: HeartGold & SoulSilver', 'pokemon adventures heartgold and soulsilver', 'en'),
    ('hg', 'Pokémon Adventures: HeartGold & SoulSilver', 'pokemon adventures heartgold and solsilver', 'en'),
    ('hg', 'Pocket Monsters SPECIAL: HeartGold & SoulSilver', 'pocket monsters special heartgold and soulsilver', 'romaji'),
    ('hg', 'Pocket Monsters SPECIAL: HeartGold & SoulSilver', 'pocket monsters special heartgold and solsilver', 'romaji'),
    ('hg', 'ポケットモンスターSPECIAL ハートゴールド・ソウルシルバー', 'pokettomonsutaaspecial haatogoorudo sourushirubaa', 'ja'),
    ('hg', 'ポケットモンスターSPECIAL ハートゴールド・ソウルシルバー', 'pokettomonsutaaspecial haatogorudo sorushirubaa', 'ja'),
    ('b2', 'Pokémon Adventures: Black 2 & White 2', 'pokemon adventures black 2 and white 2', 'en'),
    ('b2', 'Pocket Monsters SPECIAL: Black 2 & White 2', 'pocket monsters special black 2 and white 2', 'romaji'),
    ('b2', 'ポケットモンスターSPECIAL ブラック２ ・ ホワイト２', 'pokettomonsutaaspecial burakku2 howaito2', 'ja'),
    ('xy', 'Pokémon Adventures: X•Y', 'pokemon adventures x y', 'en'),
    ('xy', 'Pocket Monsters SPECIAL: X & Y', 'pocket monsters special x and y', 'romaji'),
    ('xy', 'ポケットモンスターSPECIAL X・Y', 'pokettomonsutaaspecial x y', 'ja'),
    ('du', 'Yu-Gi-Oh! Duelist', 'yu gi oh duelist', 'en'),
    ('du', 'Yu-Gi-Oh!: The Duelist', 'yu gi oh the duelist', 'synonym'),
    ('mw', 'Yu-Gi-Oh! Millennium World', 'yu gi oh millennium world', 'en'),
    ('mw', 'Yu-Gi-Oh! Millenium World', 'yu gi oh millenium world', 'synonym'),
    ('ch', 'Peach Girl: Change of Heart', 'peach girl change of heart', 'en'),
    ('ss', 'Sailor Moon SuperS', 'sailor moon supers', 'en'),
    ('ss', 'Sailor Moon SuperS', 'sailor mon supers', 'en'),
    ('st', 'Sailor Moon StarS', 'sailor moon stars', 'en'),
    ('st', 'Sailor Moon StarS', 'sailor mon stars', 'en'),
    ('st', 'Sailor Moon Stars', 'sailor moon stars', 'synonym'),
    ('st', 'Sailor Moon Stars', 'sailor mon stars', 'synonym');
create temp table us_move (n integer, from_series uuid, from_edition text, from_number integer, isbn text,
  new_key text, to_series uuid, to_edition text, to_number integer);
insert into us_move
  values
    (1, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1'::uuid, 'standard', 30, '9781421538167', 'dp', null::uuid, 'standard', 1), -- Pokémon Adventures 30 = Pokémon Adventures: Diamond & Pearl/Platinum 1
    (2, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 31, '9781421538174', 'dp', null, 'standard', 2), -- Pokémon Adventures 31 = Pokémon Adventures: Diamond & Pearl/Platinum 2
    (3, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 32, '9781421538181', 'dp', null, 'standard', 3), -- Pokémon Adventures 32 = Pokémon Adventures: Diamond & Pearl/Platinum 3
    (4, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 33, '9781421539126', 'dp', null, 'standard', 4), -- Pokémon Adventures 33 = Pokémon Adventures: Diamond & Pearl/Platinum 4
    (5, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 34, '9781421539133', 'dp', null, 'standard', 5), -- Pokémon Adventures 34 = Pokémon Adventures: Diamond & Pearl/Platinum 5
    (6, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 35, '9781421539140', 'dp', null, 'standard', 6), -- Pokémon Adventures 35 = Pokémon Adventures: Diamond & Pearl/Platinum 6
    (7, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 36, '9781421542478', 'dp', null, 'standard', 7), -- Pokémon Adventures 36 = Pokémon Adventures: Diamond & Pearl/Platinum 7
    (8, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 37, '9781421554044', 'dp', null, 'standard', 8), -- Pokémon Adventures 37 = Pokémon Adventures: Diamond & Pearl/Platinum 8
    (9, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 38, '9781421554051', 'dp', null, 'standard', 9), -- Pokémon Adventures 38 = Pokémon Adventures: Diamond & Pearl/Platinum 9
    (10, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 39, '9781421554068', 'dp', null, 'standard', 10), -- Pokémon Adventures 39 = Pokémon Adventures: Diamond & Pearl/Platinum 10
    (11, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 40, '9781421561790', 'dp', null, 'standard', 11), -- Pokémon Adventures 40 = Pokémon Adventures: Diamond & Pearl/Platinum 11
    (12, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 41, '9781421559001', 'hg', null, 'standard', 1), -- Pokémon Adventures 41 = Pokémon Adventures: HeartGold & SoulSilver 1
    (13, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 42, '9781421559018', 'hg', null, 'standard', 2), -- Pokémon Adventures 42 = Pokémon Adventures: HeartGold & SoulSilver 2
    (14, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 43, '9781421558981', null, '9804890f-6804-4603-b11b-c96cb36aeb32', 'standard', 1), -- Pokémon Adventures 43 = Pokémon Adventures: Black & White 1
    (15, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 44, '9781421558998', null, '9804890f-6804-4603-b11b-c96cb36aeb32', 'standard', 2), -- Pokémon Adventures 44 = Pokémon Adventures: Black & White 2
    (16, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 45, '9781421561783', null, '9804890f-6804-4603-b11b-c96cb36aeb32', 'standard', 3), -- Pokémon Adventures 45 = Pokémon Adventures: Black & White 3
    (17, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 46, '9781421561806', null, '9804890f-6804-4603-b11b-c96cb36aeb32', 'standard', 4), -- Pokémon Adventures 46 = Pokémon Adventures: Black & White 4
    (18, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 47, '9781421561813', null, '9804890f-6804-4603-b11b-c96cb36aeb32', 'standard', 5), -- Pokémon Adventures 47 = Pokémon Adventures: Black & White 5
    (19, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 48, '9781421571812', null, '9804890f-6804-4603-b11b-c96cb36aeb32', 'standard', 6), -- Pokémon Adventures 48 = Pokémon Adventures: Black & White 6
    (20, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 49, '9781421578361', null, '9804890f-6804-4603-b11b-c96cb36aeb32', 'standard', 7), -- Pokémon Adventures 49 = Pokémon Adventures: Black & White 7
    (21, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 50, '9781421578378', null, '9804890f-6804-4603-b11b-c96cb36aeb32', 'standard', 8), -- Pokémon Adventures 50 = Pokémon Adventures: Black & White 8
    (22, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 51, '9781421579610', null, '9804890f-6804-4603-b11b-c96cb36aeb32', 'standard', 9), -- Pokémon Adventures 51 = Pokémon Adventures: Black & White 9
    (23, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 52, '9781421584379', 'b2', null, 'standard', 1), -- Pokémon Adventures 52 = Pokémon Adventures: Black 2 & White 2 1
    (24, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 53, '9781421584386', 'b2', null, 'standard', 2), -- Pokémon Adventures 53 = Pokémon Adventures: Black 2 & White 2 2
    (25, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 54, '9781974721085', 'b2', null, 'standard', 3), -- Pokémon Adventures 54 = Pokémon Adventures: Black 2 & White 2 3
    (26, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 55, '9781974721092', 'b2', null, 'standard', 4), -- Pokémon Adventures 55 = Pokémon Adventures: Black 2 & White 2 4
    (27, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 56, '9781974725854', 'xy', null, 'standard', 1), -- Pokémon Adventures 56 = Pokémon Adventures: X•Y 1
    (28, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 57, '9781974726639', 'xy', null, 'standard', 2), -- Pokémon Adventures 57 = Pokémon Adventures: X•Y 2
    (29, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 58, '9781974727261', 'xy', null, 'standard', 3), -- Pokémon Adventures 58 = Pokémon Adventures: X•Y 3
    (30, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 59, '9781974729975', 'xy', null, 'standard', 4), -- Pokémon Adventures 59 = Pokémon Adventures: X•Y 4
    (31, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 60, '9781974734603', 'xy', null, 'standard', 5), -- Pokémon Adventures 60 = Pokémon Adventures: X•Y 5
    (32, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 61, '9781974736409', 'xy', null, 'standard', 6), -- Pokémon Adventures 61 = Pokémon Adventures: X•Y 6
    (33, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 62, null, null, 'fed51ed0-a4cf-4076-a33f-7b00c7c7cc5a', 'standard', 1), -- Pokémon Adventures 62 = Pokémon Adventures: Omega Ruby and Alpha Sapphire 1
    (34, '7805b074-2d26-4e0e-85d5-1d8d54fb6cc1', 'standard', 63, '9781974743261', null, 'fed51ed0-a4cf-4076-a33f-7b00c7c7cc5a', 'standard', 2), -- Pokémon Adventures 63 = Pokémon Adventures: Omega Ruby and Alpha Sapphire 2
    (35, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 8, '9781591166146', 'du', null, 'standard', 1), -- Yu-Gi-Oh! 8 = Yu-Gi-Oh! Duelist 1
    (36, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 9, '9781591167167', 'du', null, 'standard', 2), -- Yu-Gi-Oh! 9 = Yu-Gi-Oh! Duelist 2
    (37, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 10, '9781591167716', 'du', null, 'standard', 3), -- Yu-Gi-Oh! 10 = Yu-Gi-Oh! Duelist 3
    (38, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 11, '9781591167594', 'du', null, 'standard', 4), -- Yu-Gi-Oh! 11 = Yu-Gi-Oh! Duelist 4
    (39, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 12, '9781591168119', 'du', null, 'standard', 5), -- Yu-Gi-Oh! 12 = Yu-Gi-Oh! Duelist 5
    (40, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 13, '9781591168560', 'du', null, 'standard', 6), -- Yu-Gi-Oh! 13 = Yu-Gi-Oh! Duelist 6
    (41, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 14, '9781591168775', 'du', null, 'standard', 7), -- Yu-Gi-Oh! 14 = Yu-Gi-Oh! Duelist 7
    (42, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 15, '9781591169987', 'du', null, 'standard', 8), -- Yu-Gi-Oh! 15 = Yu-Gi-Oh! Duelist 8
    (43, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 16, '9781421500522', 'du', null, 'standard', 9), -- Yu-Gi-Oh! 16 = Yu-Gi-Oh! Duelist 9
    (44, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 17, '9781421500782', 'du', null, 'standard', 10), -- Yu-Gi-Oh! 17 = Yu-Gi-Oh! Duelist 10
    (45, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 18, '9781421501505', 'du', null, 'standard', 11), -- Yu-Gi-Oh! 18 = Yu-Gi-Oh! Duelist 11
    (46, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 19, '9781421502076', 'du', null, 'standard', 12), -- Yu-Gi-Oh! 19 = Yu-Gi-Oh! Duelist 12
    (47, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 20, '9781421502779', 'du', null, 'standard', 13), -- Yu-Gi-Oh! 20 = Yu-Gi-Oh! Duelist 13
    (48, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 21, '9781421503394', 'du', null, 'standard', 14), -- Yu-Gi-Oh! 21 = Yu-Gi-Oh! Duelist 14
    (49, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 22, '9781421504087', 'du', null, 'standard', 15), -- Yu-Gi-Oh! 22 = Yu-Gi-Oh! Duelist 15
    (50, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 23, '9781421506906', 'du', null, 'standard', 16), -- Yu-Gi-Oh! 23 = Yu-Gi-Oh! Duelist 16
    (51, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 24, '9781421506913', 'du', null, 'standard', 17), -- Yu-Gi-Oh! 24 = Yu-Gi-Oh! Duelist 17
    (52, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 25, '9781421506920', 'du', null, 'standard', 18), -- Yu-Gi-Oh! 25 = Yu-Gi-Oh! Duelist 18
    (53, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 26, '9781421511122', 'du', null, 'standard', 19), -- Yu-Gi-Oh! 26 = Yu-Gi-Oh! Duelist 19
    (54, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 27, '9781421511139', 'du', null, 'standard', 20), -- Yu-Gi-Oh! 27 = Yu-Gi-Oh! Duelist 20
    (55, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 28, '9781421511146', 'du', null, 'standard', 21), -- Yu-Gi-Oh! 28 = Yu-Gi-Oh! Duelist 21
    (56, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 29, '9781421511153', 'du', null, 'standard', 22), -- Yu-Gi-Oh! 29 = Yu-Gi-Oh! Duelist 22
    (57, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 30, '9781421511160', 'du', null, 'standard', 23), -- Yu-Gi-Oh! 30 = Yu-Gi-Oh! Duelist 23
    (58, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 31, '9781421511177', 'du', null, 'standard', 24), -- Yu-Gi-Oh! 31 = Yu-Gi-Oh! Duelist 24
    (59, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 32, '9781591168782', 'mw', null, 'standard', 1), -- Yu-Gi-Oh! 32 = Yu-Gi-Oh! Millennium World 1
    (60, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 33, '9781421501512', 'mw', null, 'standard', 2), -- Yu-Gi-Oh! 33 = Yu-Gi-Oh! Millennium World 2
    (61, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 34, '9781421504094', 'mw', null, 'standard', 3), -- Yu-Gi-Oh! 34 = Yu-Gi-Oh! Millennium World 3
    (62, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 35, '9781421506937', 'mw', null, 'standard', 4), -- Yu-Gi-Oh! 35 = Yu-Gi-Oh! Millennium World 4
    (63, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 36, '9781421506944', 'mw', null, 'standard', 5), -- Yu-Gi-Oh! 36 = Yu-Gi-Oh! Millennium World 5
    (64, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 37, '9781421513287', 'mw', null, 'standard', 6), -- Yu-Gi-Oh! 37 = Yu-Gi-Oh! Millennium World 6
    (65, '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard', 38, '9781421515151', 'mw', null, 'standard', 7), -- Yu-Gi-Oh! 38 = Yu-Gi-Oh! Millennium World 7
    (66, '06f64cc0-b4ad-43c6-b086-14653e9731c2', 'standard', 9, '9781931514194', 'ch', null, 'standard', 1), -- Peach Girl 9 = Peach Girl: Change of Heart 1
    (67, '06f64cc0-b4ad-43c6-b086-14653e9731c2', 'standard', 10, '9781591821953', 'ch', null, 'standard', 2), -- Peach Girl 10 = Peach Girl: Change of Heart 2
    (68, '06f64cc0-b4ad-43c6-b086-14653e9731c2', 'standard', 11, '9781591825005', 'ch', null, 'standard', 3), -- Peach Girl 11 = Peach Girl: Change of Heart 3
    (69, '06f64cc0-b4ad-43c6-b086-14653e9731c2', 'standard', 12, '9781591821977', 'ch', null, 'standard', 4), -- Peach Girl 12 = Peach Girl: Change of Heart 4
    (70, '06f64cc0-b4ad-43c6-b086-14653e9731c2', 'standard', 13, '9781591821984', 'ch', null, 'standard', 5), -- Peach Girl 13 = Peach Girl: Change of Heart 5
    (71, '06f64cc0-b4ad-43c6-b086-14653e9731c2', 'standard', 14, '9781591824954', 'ch', null, 'standard', 6), -- Peach Girl 14 = Peach Girl: Change of Heart 6
    (72, '06f64cc0-b4ad-43c6-b086-14653e9731c2', 'standard', 15, '9781591824961', 'ch', null, 'standard', 7), -- Peach Girl 15 = Peach Girl: Change of Heart 7
    (73, '06f64cc0-b4ad-43c6-b086-14653e9731c2', 'standard', 16, '9781591824978', 'ch', null, 'standard', 8), -- Peach Girl 16 = Peach Girl: Change of Heart 8
    (74, '06f64cc0-b4ad-43c6-b086-14653e9731c2', 'standard', 17, '9781591824985', 'ch', null, 'standard', 9), -- Peach Girl 17 = Peach Girl: Change of Heart 9
    (75, '06f64cc0-b4ad-43c6-b086-14653e9731c2', 'standard', 18, '9781591824992', 'ch', null, 'standard', 10), -- Peach Girl 18 = Peach Girl: Change of Heart 10
    (76, '6e5eddaa-1329-4aab-9503-f09233844880', 'standard', 12, '9781892213129', 'ss', null, 'standard', 1), -- Sailor Moon 12 = Sailor Moon SuperS 1
    (77, '6e5eddaa-1329-4aab-9503-f09233844880', 'standard', 13, '9781892213242', 'ss', null, 'standard', 2), -- Sailor Moon 13 = Sailor Moon SuperS 2
    (78, '6e5eddaa-1329-4aab-9503-f09233844880', 'standard', 14, '9781892213266', 'ss', null, 'standard', 3), -- Sailor Moon 14 = Sailor Moon SuperS 3
    (79, '6e5eddaa-1329-4aab-9503-f09233844880', 'standard', 15, '9781892213396', 'ss', null, 'standard', 4), -- Sailor Moon 15 = Sailor Moon SuperS 4
    (80, '6e5eddaa-1329-4aab-9503-f09233844880', 'standard', 16, '9781892213488', 'st', null, 'standard', 1), -- Sailor Moon 16 = Sailor Moon StarS 1
    (81, '6e5eddaa-1329-4aab-9503-f09233844880', 'standard', 17, '9781892213709', 'st', null, 'standard', 2), -- Sailor Moon 17 = Sailor Moon StarS 2
    (82, '6e5eddaa-1329-4aab-9503-f09233844880', 'standard', 18, '9781892213976', 'st', null, 'standard', 3), -- Sailor Moon 18 = Sailor Moon StarS 3
    (83, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'standard', 13, '9781591167549', null, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'named:2005 Edition', 1), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 13 = JoJo's Bizarre Adventure Part 3: Stardust Crusaders 1
    (84, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'standard', 14, '9781591168508', null, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'named:2005 Edition', 2), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 14 = JoJo's Bizarre Adventure Part 3: Stardust Crusaders 2
    (85, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'standard', 15, '9781421503363', null, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'named:2005 Edition', 3), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 15 = JoJo's Bizarre Adventure Part 3: Stardust Crusaders 3
    (86, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'standard', 16, '9781421506531', null, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'named:2005 Edition', 4), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 16 = JoJo's Bizarre Adventure Part 3: Stardust Crusaders 4
    (87, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'standard', 17, '9781421506548', null, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'named:2005 Edition', 5), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 17 = JoJo's Bizarre Adventure Part 3: Stardust Crusaders 5
    (88, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'standard', 18, '9781421506555', null, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'named:2005 Edition', 6), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 18 = JoJo's Bizarre Adventure Part 3: Stardust Crusaders 6
    (89, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'standard', 19, '9781421510781', null, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'named:2005 Edition', 7), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 19 = JoJo's Bizarre Adventure Part 3: Stardust Crusaders 7
    (90, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'standard', 20, '9781421510798', null, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'named:2005 Edition', 8), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 20 = JoJo's Bizarre Adventure Part 3: Stardust Crusaders 8
    (91, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'standard', 21, '9781421510804', null, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'named:2005 Edition', 9), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 21 = JoJo's Bizarre Adventure Part 3: Stardust Crusaders 9
    (92, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'standard', 22, '9781421510811', null, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'named:2005 Edition', 10), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 22 = JoJo's Bizarre Adventure Part 3: Stardust Crusaders 10
    (93, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'standard', 23, '9781421516325', null, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'named:2005 Edition', 11), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 23 = JoJo's Bizarre Adventure Part 3: Stardust Crusaders 11
    (94, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'standard', 24, '9781421516332', null, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'named:2005 Edition', 12), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 24 = JoJo's Bizarre Adventure Part 3: Stardust Crusaders 12
    (95, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'standard', 25, '9781421524061', null, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'named:2005 Edition', 13), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 25 = JoJo's Bizarre Adventure Part 3: Stardust Crusaders 13
    (96, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'standard', 26, '9781421524078', null, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'named:2005 Edition', 14), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 26 = JoJo's Bizarre Adventure Part 3: Stardust Crusaders 14
    (97, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'standard', 27, '9781421524085', null, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'named:2005 Edition', 15), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 27 = JoJo's Bizarre Adventure Part 3: Stardust Crusaders 15
    (98, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'standard', 28, '9781421530840', null, '8b41dd92-dcd7-4317-8551-e3ada08433e1', 'named:2005 Edition', 16), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 28 = JoJo's Bizarre Adventure Part 3: Stardust Crusaders 16
    (99, 'bcc9c34a-f6cd-45a0-bdb9-8b9647914de1', 'standard', 3, '9780316439800', null, '2ed29012-dd9b-465c-bf42-e2ca8cd1e643', 'standard', 3), -- Puella Magi Oriko★Magica 3 = Puella Magi Oriko Magica Sadness Prayer 3
    (100, 'bcc9c34a-f6cd-45a0-bdb9-8b9647914de1', 'standard', 4, '9781975353247', null, '2ed29012-dd9b-465c-bf42-e2ca8cd1e643', 'standard', 4), -- Puella Magi Oriko★Magica 4 = Puella Magi Oriko Magica Sadness Prayer 4
    (101, '669eac63-fdf2-4f35-86c3-160820aff853', 'standard', 13, '9781975363154', null, '59e3bc0e-d2d7-46e2-befb-ada8aa7ae590', 'standard', 1), -- School-Live! 13 = School-Live! Letters 1
    (102, '7cf91fa5-c375-4514-8c7f-5e138bd84349', 'standard', 3, '9781974758425', null, '5d3dbea8-b938-4675-aa0a-62fadb6b0ac2', 'standard', 5), -- Splatoon 3 = Splatoon 3: Splatlands 5
    (103, 'a811dfad-591b-4039-924b-3663070e1b46', 'standard', 2, '9781638585732', null, '80bb54f6-fc8c-417f-b7b1-3f39d62db551', 'standard', 1), -- Go For It, Nakamura! 2 = Go for It Again, Nakamura! 1
    (104, 'b88bfece-8e8d-44e1-8334-7d670c284e58', 'standard', 8, '9781975317539', null, '5bf16b33-f160-4545-a36b-6b9e2e31e6d4', 'standard', 1), -- Sword Art Online Progressive 8 = Sword Art Online Progressive Barcarolle of Froth 1
    (105, 'b88bfece-8e8d-44e1-8334-7d670c284e58', 'standard', 9, '9781975317553', null, '5bf16b33-f160-4545-a36b-6b9e2e31e6d4', 'standard', 2), -- Sword Art Online Progressive 9 = Sword Art Online Progressive Barcarolle of Froth 2
    (106, 'b88bfece-8e8d-44e1-8334-7d670c284e58', 'standard', 10, '9781975361099', null, '1abc7b85-3e5a-43b5-b649-9b3e8fa33b1b', 'standard', 1), -- Sword Art Online Progressive 10 = Sword Art Online Progressive Scherzo of Deep Night 1
    (107, 'b88bfece-8e8d-44e1-8334-7d670c284e58', 'standard', 11, '9781975361112', null, '1abc7b85-3e5a-43b5-b649-9b3e8fa33b1b', 'standard', 2), -- Sword Art Online Progressive 11 = Sword Art Online Progressive Scherzo of Deep Night 2
    (108, 'b88bfece-8e8d-44e1-8334-7d670c284e58', 'standard', 12, '9781975361136', null, '1abc7b85-3e5a-43b5-b649-9b3e8fa33b1b', 'standard', 3), -- Sword Art Online Progressive 12 = Sword Art Online Progressive Scherzo of Deep Night 3
    (109, 'b88bfece-8e8d-44e1-8334-7d670c284e58', 'standard', 13, '9781975391003', null, '7791f734-c1aa-4ab5-8276-899d66839369', 'standard', 1), -- Sword Art Online Progressive 13 = Sword Art Online: Progressive Canon of the Golden Rule 1
    (110, 'b88bfece-8e8d-44e1-8334-7d670c284e58', 'standard', 14, '9781975391027', null, '7791f734-c1aa-4ab5-8276-899d66839369', 'standard', 2), -- Sword Art Online Progressive 14 = Sword Art Online: Progressive Canon of the Golden Rule 2
    (111, 'dcdee314-5d5b-4c8b-adbc-23896b4aec02', 'standard', 11, '9781439576106', null, '6755bd71-597c-45c2-bf57-9c2286dcda69', 'standard', 11), -- Battle Angel Alita 11 = Battle Angel Alita: Last Order 11
    (112, 'dcdee314-5d5b-4c8b-adbc-23896b4aec02', 'standard', 12, '9781421529189', null, '6755bd71-597c-45c2-bf57-9c2286dcda69', 'standard', 12), -- Battle Angel Alita 12 = Battle Angel Alita: Last Order 12
    (113, 'dcdee314-5d5b-4c8b-adbc-23896b4aec02', 'standard', 14, '9781421537955', null, '6755bd71-597c-45c2-bf57-9c2286dcda69', 'standard', 14), -- Battle Angel Alita 14 = Battle Angel Alita: Last Order 14
    (114, '5bf72e4f-cd73-4492-a9fb-d82fd9298232', 'standard', 1, '9781632369659', null, '71ade4cc-be47-4fb2-a69e-81b786e25f6c', 'standard', 3), -- Farewell, My Dear Cramer 1 = Sayonara, Football 3
    (115, '5bf72e4f-cd73-4492-a9fb-d82fd9298232', 'standard', 2, '9781632369857', null, '71ade4cc-be47-4fb2-a69e-81b786e25f6c', 'standard', 4), -- Farewell, My Dear Cramer 2 = Sayonara, Football 4
    (116, '5bf72e4f-cd73-4492-a9fb-d82fd9298232', 'standard', 3, '9781646510993', null, '71ade4cc-be47-4fb2-a69e-81b786e25f6c', 'standard', 5), -- Farewell, My Dear Cramer 3 = Sayonara, Football 5
    (117, '5bf72e4f-cd73-4492-a9fb-d82fd9298232', 'standard', 4, '9781646511006', null, '71ade4cc-be47-4fb2-a69e-81b786e25f6c', 'standard', 6), -- Farewell, My Dear Cramer 4 = Sayonara, Football 6
    (118, '5bf72e4f-cd73-4492-a9fb-d82fd9298232', 'standard', 5, '9781646511013', null, '71ade4cc-be47-4fb2-a69e-81b786e25f6c', 'standard', 7), -- Farewell, My Dear Cramer 5 = Sayonara, Football 7
    (119, '5bf72e4f-cd73-4492-a9fb-d82fd9298232', 'standard', 6, '9781646511020', null, '71ade4cc-be47-4fb2-a69e-81b786e25f6c', 'standard', 8), -- Farewell, My Dear Cramer 6 = Sayonara, Football 8
    (120, '5bf72e4f-cd73-4492-a9fb-d82fd9298232', 'standard', 7, '9781646511037', null, '71ade4cc-be47-4fb2-a69e-81b786e25f6c', 'standard', 9), -- Farewell, My Dear Cramer 7 = Sayonara, Football 9
    (121, '5bf72e4f-cd73-4492-a9fb-d82fd9298232', 'standard', 8, '9781646511044', null, '71ade4cc-be47-4fb2-a69e-81b786e25f6c', 'standard', 10), -- Farewell, My Dear Cramer 8 = Sayonara, Football 10
    (122, '5bf72e4f-cd73-4492-a9fb-d82fd9298232', 'standard', 9, '9781646511051', null, '71ade4cc-be47-4fb2-a69e-81b786e25f6c', 'standard', 11), -- Farewell, My Dear Cramer 9 = Sayonara, Football 11
    (123, '5bf72e4f-cd73-4492-a9fb-d82fd9298232', 'standard', 10, '9781646514298', null, '71ade4cc-be47-4fb2-a69e-81b786e25f6c', 'standard', 12), -- Farewell, My Dear Cramer 10 = Sayonara, Football 12
    (124, '5bf72e4f-cd73-4492-a9fb-d82fd9298232', 'standard', 11, '9781646515929', null, '71ade4cc-be47-4fb2-a69e-81b786e25f6c', 'standard', 13), -- Farewell, My Dear Cramer 11 = Sayonara, Football 13
    (125, '5bf72e4f-cd73-4492-a9fb-d82fd9298232', 'standard', 12, '9781646515936', null, '71ade4cc-be47-4fb2-a69e-81b786e25f6c', 'standard', 14), -- Farewell, My Dear Cramer 12 = Sayonara, Football 14
    (126, '5bf72e4f-cd73-4492-a9fb-d82fd9298232', 'standard', 13, '9781646515943', null, '71ade4cc-be47-4fb2-a69e-81b786e25f6c', 'standard', 15), -- Farewell, My Dear Cramer 13 = Sayonara, Football 15
    (127, '5bf72e4f-cd73-4492-a9fb-d82fd9298232', 'standard', 14, '9781646517190', null, '71ade4cc-be47-4fb2-a69e-81b786e25f6c', 'standard', 16), -- Farewell, My Dear Cramer 14 = Sayonara, Football 16
    (128, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 10, '9781612622378', null, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 1), -- Genshiken: Second Season 10 = Genshiken: Second Season 1
    (129, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 11, '9781612622422', null, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 2), -- Genshiken: Second Season 11 = Genshiken: Second Season 2
    (130, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 12, '9781612622996', null, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 3), -- Genshiken: Second Season 12 = Genshiken: Second Season 3
    (131, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 13, null, null, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 4), -- Genshiken: Second Season 13 = Genshiken: Second Season 4
    (132, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 14, null, null, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 5), -- Genshiken: Second Season 14 = Genshiken: Second Season 5
    (133, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 15, null, null, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 6), -- Genshiken: Second Season 15 = Genshiken: Second Season 6
    (134, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 16, '9781632361165', null, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 7), -- Genshiken: Second Season 16 = Genshiken: Second Season 7
    (135, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 17, null, null, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 8), -- Genshiken: Second Season 17 = Genshiken: Second Season 8
    (136, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 18, '9781632363169', null, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 9), -- Genshiken: Second Season 18 = Genshiken: Second Season 9
    (137, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 19, '9781632363411', null, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 10), -- Genshiken: Second Season 19 = Genshiken: Second Season 10
    (138, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 20, '9781632364821', null, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 11), -- Genshiken: Second Season 20 = Genshiken: Second Season 11
    (139, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 21, '9781632365514', null, '2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard', 12), -- Genshiken: Second Season 21 = Genshiken: Second Season 12
    (140, '95f08b49-7954-4b10-9844-2c395372f3cb', 'omnibus', 1, '9781421502359', null, '95f08b49-7954-4b10-9844-2c395372f3cb', 'named:2005 Edition', 1), -- Bobobo-bo Bo-bobo 1 = Bobobo-bo Bo-bobo 1
    (141, '95f08b49-7954-4b10-9844-2c395372f3cb', 'standard', 11, '9781421502724', null, '95f08b49-7954-4b10-9844-2c395372f3cb', 'standard', 1), -- Bobobo-bo Bo-bobo 11 = Bobobo-bo Bo-bobo 1
    (142, '95f08b49-7954-4b10-9844-2c395372f3cb', 'standard', 12, '9781421521947', null, '95f08b49-7954-4b10-9844-2c395372f3cb', 'standard', 2), -- Bobobo-bo Bo-bobo 12 = Bobobo-bo Bo-bobo 2
    (143, '95f08b49-7954-4b10-9844-2c395372f3cb', 'standard', 13, '9781421531274', null, '95f08b49-7954-4b10-9844-2c395372f3cb', 'standard', 3), -- Bobobo-bo Bo-bobo 13 = Bobobo-bo Bo-bobo 3
    (144, '95f08b49-7954-4b10-9844-2c395372f3cb', 'standard', 14, '9781421531281', null, '95f08b49-7954-4b10-9844-2c395372f3cb', 'standard', 4), -- Bobobo-bo Bo-bobo 14 = Bobobo-bo Bo-bobo 4
    (145, '95f08b49-7954-4b10-9844-2c395372f3cb', 'standard', 15, '9781421533520', null, '95f08b49-7954-4b10-9844-2c395372f3cb', 'standard', 5) -- Bobobo-bo Bo-bobo 15 = Bobobo-bo Bo-bobo 5
;

do $$
declare
  m record;
  src public.volumes%rowtype;
  dst public.volumes%rowtype;
begin
  -- Only where the books are (an empty database, or one that never had them, gets nothing).
  delete from us_move x where not exists (select 1 from public.series s where s.id = x.from_series)
    or (x.to_series is not null and not exists (select 1 from public.series s where s.id = x.to_series));
  delete from us_series n where not exists (select 1 from us_move x where x.new_key = n.key);

  -- 1. The US lines without an entry. One AniList doesn't list is complete here, so it's kept as a
  --    list of ISBNs and nothing is looked up for it.
  update us_series n set id = s.id from public.series s
  where (n.anilist_id is not null and s.anilist_id = n.anilist_id)
     or (n.anilist_id is null and s.anilist_id is null and s.title_display = n.title);
  insert into public.series (anilist_id, title_display, title_english, title_romaji, title_native, cover_url,
    cover_color, genres, publisher_en, format, status, country, volumes_synced_at)
  select n.anilist_id, n.title, n.title, n.romaji, n.native, n.cover, n.color, n.genres, n.publisher, n.format, n.status,
    'JP', case when n.format = 'ISBN_LIST' then now() else '2000-01-01' end
  from us_series n where n.id is null;
  update us_series n set id = s.id from public.series s
  where n.id is null and ((n.anilist_id is not null and s.anilist_id = n.anilist_id)
     or (n.anilist_id is null and s.anilist_id is null and s.title_display = n.title));
  insert into public.series_titles (series_id, title, normalized, lang)
  select n.id, t.title, t.normalized, t.lang from us_title t join us_series n on n.key = t.key
  on conflict (series_id, normalized) do nothing;
  update us_move x set to_series = n.id from us_series n where n.key = x.new_key;
  -- The longer series no longer answers to the names of the lines that left it.
  delete from public.series_titles t using us_move x, us_title u
  where t.series_id = x.from_series and u.key = x.new_key and t.normalized = u.normalized and x.new_key not in ('dp', 'hg', 'b2', 'xy');

  -- Bobobo's first try in English (2005) isn't volume 1 of the five printed later.
  update public.volumes set isbn = null, cover_url = null, cover_path = null
  where series_id = '95f08b49-7954-4b10-9844-2c395372f3cb' and edition = 'standard' and number = 1 and isbn = '9781421502359';

  -- 2. The books, in order: a number that is taken is free by the time the next one needs it.
  for m in select * from us_move order by n loop
    select * into src from public.volumes v
    where v.series_id = m.from_series and v.edition = m.from_edition and v.number = m.from_number;
    -- Gone already, or another book by now.
    if not found or (src.isbn is not null and src.isbn is distinct from m.isbn) then continue; end if;

    if src.isbn is not null then
      if m.from_series <> m.to_series then
        insert into public.isbn_checks (series_id, isbn, edition, number, verdict, checked_by, rules)
        values (m.from_series, src.isbn, m.from_edition, m.from_number, 'refused', 'person', 2)
        on conflict (series_id, isbn) do update set verdict = 'refused', why = null, checked_by = 'person', checked_at = now();
      end if;
    end if;
    -- Whoever has the longer series has the lines that left it; for a book that had both entries,
    -- only whoever marked that book.
    insert into public.user_series (user_id, series_id, reading_status, collects_physical, alerts_enabled, alerts_baselined_at, wishlist, alerts_chosen)
    select u.user_id, m.to_series, u.reading_status, u.collects_physical, u.alerts_enabled, u.alerts_baselined_at, u.wishlist, u.alerts_chosen
    from public.user_series u
    where u.series_id = m.from_series and m.from_series <> m.to_series
      and (m.new_key is not null or exists (select 1 from public.user_volumes k where k.volume_id = src.id and k.user_id = u.user_id))
    on conflict do nothing;

    select * into dst from public.volumes v
    where v.series_id = m.to_series and v.edition = m.to_edition and v.number = m.to_number;
    if found and dst.isbn is not null then
      -- That book is there: only the marks move.
      insert into public.user_volumes (user_id, volume_id, owned, read, wishlist, preordered)
      select user_id, dst.id, owned, read, wishlist, preordered from public.user_volumes where volume_id = src.id
      on conflict (user_id, volume_id) do update
      set owned = public.user_volumes.owned or excluded.owned, read = public.user_volumes.read or excluded.read,
          wishlist = public.user_volumes.wishlist or excluded.wishlist, preordered = public.user_volumes.preordered or excluded.preordered;
      delete from public.volumes where id = src.id;
      continue;
    end if;
    if src.isbn is null and m.from_series <> m.to_series then
      -- An empty slot: nothing to move.
      delete from public.volumes v where v.id = src.id and not exists (select 1 from public.user_volumes k where k.volume_id = v.id);
      continue;
    end if;
    if found then
      insert into public.user_volumes (user_id, volume_id, owned, read, wishlist, preordered)
      select user_id, src.id, owned, read, wishlist, preordered from public.user_volumes where volume_id = dst.id
      on conflict (user_id, volume_id) do nothing;
      delete from public.volumes where id = dst.id;
    end if;
    update public.volumes set series_id = m.to_series, edition = m.to_edition, number = m.to_number where id = src.id;
    if src.isbn is not null then
      insert into public.isbn_checks (series_id, isbn, edition, number, verdict, checked_by, rules)
      values (m.to_series, src.isbn, m.to_edition, m.to_number, 'confirmed', 'person', 2)
      on conflict (series_id, isbn) do update
      set verdict = 'confirmed', why = null, checked_by = 'person', edition = excluded.edition, number = excluded.number, checked_at = now();
    end if;
  end loop;
end;
$$;
drop table us_move;
drop table us_title;
drop table us_series;

-- 3. Where the US numbers stop, so no lookup starts the Japanese ones again, and the empty slots past it.
with ended (id, line) as (
  values
    ('7805b074-2d26-4e0e-85d5-1d8d54fb6cc1'::uuid, 'standard:29'),
    ('9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 'standard:7'),
    ('06f64cc0-b4ad-43c6-b086-14653e9731c2', 'standard:8'),
    ('6e5eddaa-1329-4aab-9503-f09233844880', 'standard:11'),
    ('8b41dd92-dcd7-4317-8551-e3ada08433e1', 'standard:10'),
    ('bcc9c34a-f6cd-45a0-bdb9-8b9647914de1', 'standard:2'),
    ('669eac63-fdf2-4f35-86c3-160820aff853', 'standard:12'),
    ('a811dfad-591b-4039-924b-3663070e1b46', 'standard:1'),
    ('b88bfece-8e8d-44e1-8334-7d670c284e58', 'standard:7'),
    ('dcdee314-5d5b-4c8b-adbc-23896b4aec02', 'standard:9'),
    ('2a1e752e-c920-4e30-8c1f-299f00d2d252', 'standard:12'),
    ('95f08b49-7954-4b10-9844-2c395372f3cb', 'standard:5')
)
update public.series s set line_ends = array_append(s.line_ends, e.line)
from ended e
where s.id = e.id and not e.line = any (s.line_ends);
with ended (id, last) as (
  values
    ('7805b074-2d26-4e0e-85d5-1d8d54fb6cc1'::uuid, 29),
    ('9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e', 7),
    ('06f64cc0-b4ad-43c6-b086-14653e9731c2', 8),
    ('6e5eddaa-1329-4aab-9503-f09233844880', 11),
    ('8b41dd92-dcd7-4317-8551-e3ada08433e1', 10),
    ('bcc9c34a-f6cd-45a0-bdb9-8b9647914de1', 2),
    ('669eac63-fdf2-4f35-86c3-160820aff853', 12),
    ('a811dfad-591b-4039-924b-3663070e1b46', 1),
    ('b88bfece-8e8d-44e1-8334-7d670c284e58', 7),
    ('dcdee314-5d5b-4c8b-adbc-23896b4aec02', 9),
    ('2a1e752e-c920-4e30-8c1f-299f00d2d252', 12),
    ('95f08b49-7954-4b10-9844-2c395372f3cb', 5)
)
delete from public.volumes v using ended e
where v.series_id = e.id and v.edition = 'standard' and v.number > e.last and v.isbn is null
  and v.source is distinct from 'manual'
  and not exists (select 1 from public.user_volumes u where u.volume_id = v.id);

-- 4. Collected books that hold more than one US line: the 3-in-1s past Yu-Gi-Oh! 7 hold Duelist and
--    Millennium World, so they stand for no Yu-Gi-Oh! single; the third holds only its last one.
update public.volumes set source = 'manual', covers_from = null, covers_to = null
where series_id = '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e' and edition = 'omnibus' and number > 3;
update public.volumes set source = 'manual', covers_to = 7
where series_id = '9d7eba51-a0bd-43e3-aa64-cb8b9fdf430e' and edition = 'omnibus' and number = 3 and covers_from = 7;
update public.volumes set source = 'manual', covers_to = 9
where series_id = 'dcdee314-5d5b-4c8b-adbc-23896b4aec02' and edition = 'deluxe' and number = 5 and covers_from = 9;
update public.volumes set covers_from = null, covers_to = null
where series_id = '95f08b49-7954-4b10-9844-2c395372f3cb' and edition = 'named:2005 Edition';

-- 5. Splatoon 4 held a library copy of volume 3; both are looked up again.
update public.volumes set isbn = null, cover_url = null, cover_path = null
where series_id = '7cf91fa5-c375-4514-8c7f-5e138bd84349' and edition = 'standard' and number = 4 and isbn = '9781536441901';
update public.series set volumes_synced_at = '2000-01-01', health_retry_after = null
where id = '7cf91fa5-c375-4514-8c7f-5e138bd84349' and not exists (
  select 1 from public.volumes v where v.series_id = '7cf91fa5-c375-4514-8c7f-5e138bd84349' and v.edition = 'standard' and v.number = 3 and v.isbn is not null);

update public.series set title_display = 'Genshiken: Second Season', title_english = 'Genshiken: Second Season'
where id = '2a1e752e-c920-4e30-8c1f-299f00d2d252';

-- 6. Farewell, My Dear Cramer came out in the US only as Sayonara, Football 3-16: its entry is empty
--    now, so it goes, and searching for its name finds Sayonara, Football.
insert into public.series_titles (series_id, title, normalized, lang)
select '71ade4cc-be47-4fb2-a69e-81b786e25f6c', t.title, t.normalized, t.lang
from (values
    ('Farewell, My Dear Cramer', 'farewell my dear cramer', 'synonym'),
    ('Sayonara Watashi no Cramer', 'sayonara watashi no cramer', 'synonym'),
    ('さよなら私のクラマー', 'sayonara私nokuramaa', 'synonym')
) t (title, normalized, lang)
where exists (select 1 from public.series where id = '71ade4cc-be47-4fb2-a69e-81b786e25f6c')
on conflict (series_id, normalized) do nothing;
update public.english_index set print = false, series_id = '71ade4cc-be47-4fb2-a69e-81b786e25f6c', add_note = 'in the catalogue as Sayonara, Football 3-16'
where anilist_id = 87440 and exists (select 1 from public.series where id = '71ade4cc-be47-4fb2-a69e-81b786e25f6c');
update public.title_index set english_print = false where anilist_id = 87440;
delete from public.series s
where s.id = '5bf72e4f-cd73-4492-a9fb-d82fd9298232' and not exists (select 1 from public.volumes v where v.series_id = s.id)
  and not exists (select 1 from public.user_series u where u.series_id = s.id);
