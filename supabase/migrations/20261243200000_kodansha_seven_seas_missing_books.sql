-- Books Seven Seas and Kodansha print that the catalog lacked, from the publishers' own pages (Dec 31; Frank
-- approved the list, linked in the pull request). 701 are new rows; 59 were listed without an ISBN and get theirs,
-- so any owned, read and wishlist marks on them stay. Numbers and names are the US cover's. covers_from/to are set only
-- where the publisher says which volumes a book holds, or by a plain 3-in-1 run; a collected book whose contents
-- nobody lists is 'manual' with no range, so it counts no single volumes. Safe to run again.
drop table if exists pub_books;
create temp table pub_books (series_id uuid, edition text, number int, isbn text, released date, cfrom int, cto int, source text);
insert into pub_books values
  ('bd43ed7a-4337-493a-93e0-69768ebc0f71', 'standard', 3, '9798898638887', '2027-04-20', null, null, 'imported'), -- 10 Things I Want to Do Before I Turn 40 3
  ('88afcfed-6399-40e9-97ab-31ead947a195', 'standard', 6, '9798897653232', '2027-04-13', null, null, 'imported'), -- 25ji, Akasaka de 6
  ('740acffa-0e33-4404-bedf-44726aa26df2', 'collector', 1, '9781647293253', '2023-11-07', null, null, 'imported'), -- 5 Centimeters Per Second (collector) 1
  ('740acffa-0e33-4404-bedf-44726aa26df2', 'standard', 1, '9781932234961', '2012-06-26', null, null, 'imported'), -- 5 Centimeters Per Second 1
  ('3ae5d26e-bde4-449d-b46a-264a5edf38d5', 'standard', 21, '9798898638894', '2027-06-22', null, null, 'imported'), -- A Certain Scientific Railgun 21
  ('ad139e66-f146-4c73-a1ff-588ac0ee218d', 'standard', 6, '9798898636517', '2027-03-30', null, null, 'imported'), -- A Ninja and an Assassin Under One Roof 6
  ('8eef8368-173a-4228-a6ea-41c3efb60def', 'omnibus', 1, '9798888771938', '2024-05-14', 1, 3, 'imported'), -- A Sign of Affection (omnibus) 1
  ('8eef8368-173a-4228-a6ea-41c3efb60def', 'omnibus', 2, '9798888771945', '2024-06-25', 4, 6, 'imported'), -- A Sign of Affection (omnibus) 2
  ('8eef8368-173a-4228-a6ea-41c3efb60def', 'omnibus', 3, '9798888773192', '2025-07-08', 7, 9, 'imported'), -- A Sign of Affection (omnibus) 3
  ('8eef8368-173a-4228-a6ea-41c3efb60def', 'omnibus', 4, '9798888779101', '2026-06-09', 10, 12, 'imported'), -- A Sign of Affection (omnibus) 4
  ('0f0034ef-32b2-4a12-af3a-a0f0999c344c', 'collector', 1, '9781646512492', '2022-05-24', null, null, 'imported'), -- A Silent Voice (collector) 1
  ('0f0034ef-32b2-4a12-af3a-a0f0999c344c', 'collector', 2, '9781646514069', '2022-09-13', null, null, 'imported'), -- A Silent Voice (collector) 2
  ('bd97abbf-a2b4-423d-b16f-0998f6b56249', 'standard', 1, '9798888430019', '2023-10-17', null, null, 'imported'), -- A Stepmother’s Märchen 1
  ('bd97abbf-a2b4-423d-b16f-0998f6b56249', 'standard', 2, '9798888430866', '2023-11-28', null, null, 'imported'), -- A Stepmother’s Märchen 2
  ('bd97abbf-a2b4-423d-b16f-0998f6b56249', 'standard', 3, '9798888432051', '2024-02-20', null, null, 'imported'), -- A Stepmother’s Märchen 3
  ('bd97abbf-a2b4-423d-b16f-0998f6b56249', 'standard', 4, '9798888435991', '2024-07-02', null, null, 'imported'), -- A Stepmother’s Märchen 4
  ('bd97abbf-a2b4-423d-b16f-0998f6b56249', 'standard', 5, '9798891601307', '2024-12-10', null, null, 'imported'), -- A Stepmother’s Märchen 5
  ('bd97abbf-a2b4-423d-b16f-0998f6b56249', 'standard', 6, '9798893730234', '2026-06-30', null, null, 'imported'), -- A Stepmother’s Märchen 6
  ('6b7fe739-5732-4dce-bf61-d0cbde629658', 'standard', 1, '9798888774281', '2025-04-29', null, null, 'imported'), -- A Vampire in the Bathhouse 1
  ('909e8125-041e-47ee-b1ee-2c202c6229de', 'standard', 1, '9798895615355', '2026-01-13', null, null, 'imported'), -- A Yuri Love Story That Begins with Getting Dumped in a Dream 1
  ('909e8125-041e-47ee-b1ee-2c202c6229de', 'standard', 2, '9798895615362', '2026-05-19', null, null, 'imported'), -- A Yuri Love Story That Begins with Getting Dumped in a Dream 2
  ('909e8125-041e-47ee-b1ee-2c202c6229de', 'standard', 3, '9798895615379', '2026-09-15', null, null, 'imported'), -- A Yuri Love Story That Begins with Getting Dumped in a Dream 3
  ('909e8125-041e-47ee-b1ee-2c202c6229de', 'standard', 4, '9798898631642', '2027-05-18', null, null, 'imported'), -- A Yuri Love Story That Begins with Getting Dumped in a Dream 4
  ('83623c50-d32e-41c7-9868-f986d540a6e9', 'standard', 1, '9798900742014', '2026-12-08', null, null, 'imported'), -- Abe-kun's Got Me Now! 1
  ('83623c50-d32e-41c7-9868-f986d540a6e9', 'standard', 2, '9798900742021', '2027-02-02', null, null, 'imported'), -- Abe-kun's Got Me Now! 2
  ('a3bd6e14-bbe4-4613-beb0-d22b5ed68f53', 'standard', 3, '9798893735987', '2025-12-23', null, null, 'imported'), -- Adored By an Elite Officer: Could This Be Love? 3
  ('756ca05a-e10a-4fcb-90e0-b75248d621f1', 'standard', 4, '9798895616536', '2027-12-28', null, null, 'imported'), -- After School Etude 4
  ('1cf9bebb-ef25-453a-ad0e-4b1ec0576b0b', 'omnibus', 1, '9798897651108', '2026-02-10', 1, 2, 'imported'), -- Aharen-san is Indecipherable (omnibus) 1
  ('1cf9bebb-ef25-453a-ad0e-4b1ec0576b0b', 'omnibus', 2, '9798897651115', '2026-06-16', 3, 4, 'imported'), -- Aharen-san is Indecipherable (omnibus) 2
  ('1cf9bebb-ef25-453a-ad0e-4b1ec0576b0b', 'omnibus', 3, '9798897651122', '2026-11-03', 5, 6, 'imported'), -- Aharen-san is Indecipherable (omnibus) 3
  ('1cf9bebb-ef25-453a-ad0e-4b1ec0576b0b', 'omnibus', 4, '9798897655861', '2027-02-09', 7, 8, 'imported'), -- Aharen-san is Indecipherable (omnibus) 4
  ('1cf9bebb-ef25-453a-ad0e-4b1ec0576b0b', 'omnibus', 5, '9798897655878', '2027-06-15', 9, 10, 'imported'), -- Aharen-san is Indecipherable (omnibus) 5
  ('cc2b485d-7343-41d4-8a00-32d369e6b585', 'standard', 1, '9798898633882', '2026-11-17', null, null, 'imported'), -- Ai wa Kane Nari 1
  ('cc2b485d-7343-41d4-8a00-32d369e6b585', 'standard', 2, '9798898633899', '2027-04-06', null, null, 'imported'), -- Ai wa Kane Nari 2
  ('ac576638-17dd-4de6-a41e-90ae87c58172', 'standard', 1, '9798898635091', '2027-01-26', null, null, 'imported'), -- Ai, Sei 1
  ('8470d59e-f98b-4fee-9cc9-df67a1217c3a', 'omnibus', 2, '9781612624013', '2013-11-05', null, null, 'manual'), -- Air Gear (omnibus) 2
  ('8470d59e-f98b-4fee-9cc9-df67a1217c3a', 'omnibus', 3, '9781612624020', '2014-05-20', null, null, 'manual'), -- Air Gear (omnibus) 3
  ('8470d59e-f98b-4fee-9cc9-df67a1217c3a', 'omnibus', 4, '9781612624037', '2014-11-11', null, null, 'manual'), -- Air Gear (omnibus) 4
  ('8470d59e-f98b-4fee-9cc9-df67a1217c3a', 'omnibus', 5, '9781612624044', '2015-05-26', null, null, 'manual'), -- Air Gear (omnibus) 5
  ('8470d59e-f98b-4fee-9cc9-df67a1217c3a', 'omnibus', 6, '9781612624051', '2016-02-23', null, null, 'manual'), -- Air Gear (omnibus) 6
  ('b375345a-04b6-4964-b190-05c7c4c7715b', 'standard', 1, '9798895619421', '2026-02-03', null, null, 'imported'), -- Akujo (to Gokai Sareru Watashi) ga Haraguro Outaishi-sama no Aisare Kisaki ni Narisou desu!? 1
  ('97dddb65-160a-4d41-9b46-06ea015759d7', 'standard', 1, '9798905682438', '2027-07-20', null, null, 'imported'), -- Alice, All the Way to Outer Space 1
  ('9e790507-f076-4c34-82fd-86ee5c3b7dec', 'standard', 1, '9798898636999', '2027-01-26', null, null, 'imported'), -- Ano Hi no Koi to Kurashitara 1
  ('455777bd-2483-4834-aa16-a679dca6bd79', 'standard', 1, '9781626927421', '2017-11-28', null, null, 'imported'), -- Anti-Magic Academy: The 35th Test Platoon 1
  ('c1ec0810-bfd5-4fd3-a635-15bb3032e610', 'standard', 12, '9798888778692', '2027-02-23', null, null, 'imported'), -- Anyway, I'm Falling in Love with You. 12
  ('0ba227c2-aa88-4a68-bd35-c0ddf81ad565', 'standard', 1, '9798898632960', '2026-10-13', null, null, 'imported'), -- Are You a Landmine, Chihara-san? 1
  ('0ba227c2-aa88-4a68-bd35-c0ddf81ad565', 'standard', 2, '9798898632977', '2026-12-29', null, null, 'imported'), -- Are You a Landmine, Chihara-san? 2
  ('0ba227c2-aa88-4a68-bd35-c0ddf81ad565', 'standard', 3, '9798898632984', '2027-03-23', null, null, 'imported'), -- Are You a Landmine, Chihara-san? 3
  ('eb7d832c-cbfb-4c85-9b29-3d0477fb5c52', 'standard', 1, '9781626927698', '2018-03-13', null, null, 'imported'), -- Arifureta: From Commonplace to World’s Strongest 1
  ('eb7d832c-cbfb-4c85-9b29-3d0477fb5c52', 'standard', 2, '9781626928213', '2018-07-03', null, null, 'imported'), -- Arifureta: From Commonplace to World’s Strongest 2
  ('eb7d832c-cbfb-4c85-9b29-3d0477fb5c52', 'standard', 4, '9781642750072', '2019-06-25', null, null, 'imported'), -- Arifureta: From Commonplace to World’s Strongest 4
  ('eb7d832c-cbfb-4c85-9b29-3d0477fb5c52', 'standard', 5, '9781645051831', '2020-01-21', null, null, 'imported'), -- Arifureta: From Commonplace to World’s Strongest 5
  ('eb7d832c-cbfb-4c85-9b29-3d0477fb5c52', 'standard', 6, '9781645057307', '2021-03-09', null, null, 'imported'), -- Arifureta: From Commonplace to World’s Strongest 6
  ('eb7d832c-cbfb-4c85-9b29-3d0477fb5c52', 'standard', 7, '9781648279102', '2021-08-17', null, null, 'imported'), -- Arifureta: From Commonplace to World’s Strongest 7
  ('eb7d832c-cbfb-4c85-9b29-3d0477fb5c52', 'standard', 8, '9781638581970', '2022-04-12', null, null, 'imported'), -- Arifureta: From Commonplace to World’s Strongest 8
  ('eb7d832c-cbfb-4c85-9b29-3d0477fb5c52', 'standard', 9, '9781638587705', '2022-12-06', null, null, 'imported'), -- Arifureta: From Commonplace to World’s Strongest 9
  ('eb7d832c-cbfb-4c85-9b29-3d0477fb5c52', 'standard', 10, '9781685794835', '2023-03-21', null, null, 'imported'), -- Arifureta: From Commonplace to World’s Strongest 10
  ('eb7d832c-cbfb-4c85-9b29-3d0477fb5c52', 'standard', 13, '9798891606241', '2024-12-31', null, null, 'imported'), -- Arifureta: From Commonplace to World’s Strongest 13
  ('eb7d832c-cbfb-4c85-9b29-3d0477fb5c52', 'standard', 17, '9798898639013', '2027-06-15', null, null, 'imported'), -- Arifureta: From Commonplace to World’s Strongest 17
  ('d8095669-5c6d-4f88-85d3-96f7521e5327', 'standard', 35, '9798888774359', '2025-06-03', null, null, 'imported'), -- Attack on Titan 35
  ('9b6e62c4-5ab1-40ef-bb06-f2fce2bd7c3f', 'standard', 1, '9781647291570', '2022-11-08', null, null, 'imported'), -- Avant-Garde Yumeko 1
  ('095a7e33-e56f-4865-a9e0-cf8cdf90b7fa', 'standard', 14, '9798897655885', '2027-04-20', null, null, 'imported'), -- Backstabbed in a Backwater Dungeon: My Party Tried to Kill Me, But Thanks to an Infinite Gacha I Got LVL 9999 Friends and Am Out For Revenge 14
  ('8af2f14e-a8ec-4e96-9904-c2a0d31d7216', 'standard', 1, '9781638589525', '2023-01-17', null, null, 'imported'), -- Barbarities 1
  ('8af2f14e-a8ec-4e96-9904-c2a0d31d7216', 'standard', 4, '9798888430231', '2024-09-24', null, null, 'imported'), -- Barbarities 4
  ('9d681abe-165f-4063-834a-7d368878f96c', 'standard', 1, '9798893733860', '2025-05-06', null, null, 'imported'), -- Bastard 1
  ('9d681abe-165f-4063-834a-7d368878f96c', 'standard', 2, '9798893735321', '2025-08-26', null, null, 'imported'), -- Bastard 2
  ('9d681abe-165f-4063-834a-7d368878f96c', 'standard', 3, '9798893735338', '2025-12-30', null, null, 'imported'), -- Bastard 3
  ('9d681abe-165f-4063-834a-7d368878f96c', 'standard', 4, '9798893735345', '2026-04-14', null, null, 'imported'), -- Bastard 4
  ('9d681abe-165f-4063-834a-7d368878f96c', 'standard', 5, '9798895612002', '2026-09-01', null, null, 'imported'), -- Bastard 5
  ('2238db91-e166-481f-91c8-ffbbbf26471a', 'standard', 1, '9798891607361', '2024-12-17', null, null, 'imported'), -- Beautiful Things: The Complete Manga Collection 1
  ('59057460-468d-476e-88d3-264576049b7b', 'standard', 15, '9798898631673', '2027-02-16', null, null, 'imported'), -- Berserk of Gluttony 15
  ('a7e61cfa-f24d-420f-9505-b40d2a9d7222', 'standard', 2, '9798893734041', '2025-10-07', null, null, 'imported'), -- BL Game Rebirth: My New Life as the Hero's Younger Brother 2
  ('a7e61cfa-f24d-420f-9505-b40d2a9d7222', 'standard', 3, '9798893734058', '2026-01-13', null, null, 'imported'), -- BL Game Rebirth: My New Life as the Hero's Younger Brother 3
  ('a7e61cfa-f24d-420f-9505-b40d2a9d7222', 'standard', 4, '9798897651313', '2026-06-09', null, null, 'imported'), -- BL Game Rebirth: My New Life as the Hero's Younger Brother 4
  ('b32ad7c4-5d3a-4ceb-a662-90f7755a78aa', 'deluxe', 2, '9781647296162', '2026-12-01', null, null, 'imported'), -- Black Jack (deluxe) 2
  ('414067bc-0f37-4078-99f5-2a403c31fe83', 'standard', 1, '9781947194540', '2019-04-02', null, null, 'imported'), -- Blame! Movie Edition: The Electrofishers' Escape 1
  ('468b8785-0a6c-42ff-9c2e-122795e46609', 'omnibus', 1, '9781934876985', '2011-05-03', 1, 3, 'imported'), -- Blood Alone (omnibus) 1
  ('6f97e7eb-25c0-458d-95a7-82422d72581a', 'standard', 37, '9798900740966', '2026-12-15', null, null, 'imported'), -- Blue Lock 37
  ('6f97e7eb-25c0-458d-95a7-82422d72581a', 'standard', 38, '9798900740973', '2027-01-12', null, null, 'imported'), -- Blue Lock 38
  ('6eddb0fc-90a8-49ce-8551-cf1dfd96d4a7', 'standard', 2, '9798895614327', '2026-04-07', null, null, 'imported'), -- BOSS, BXTCH, BABY! 2
  ('6eddb0fc-90a8-49ce-8551-cf1dfd96d4a7', 'standard', 3, '9798895614334', '2026-08-04', null, null, 'imported'), -- BOSS, BXTCH, BABY! 3
  ('6eddb0fc-90a8-49ce-8551-cf1dfd96d4a7', 'standard', 4, '9798895614341', '2026-12-08', null, null, 'imported'), -- BOSS, BXTCH, BABY! 4
  ('6eddb0fc-90a8-49ce-8551-cf1dfd96d4a7', 'standard', 5, '9798897651283', '2027-04-06', null, null, 'imported'), -- BOSS, BXTCH, BABY! 5
  ('c4f440c9-3f03-44ba-942f-3552eded9f9c', 'standard', 13, '9798898639068', '2027-06-08', null, null, 'imported'), -- Bouken-ka ni Narou!: Skill Board de Dungeon Kouryaku 13
  ('8cf6783a-b9d9-4734-a6a4-6db966f69f01', 'standard', 4, '9798897653256', '2026-05-26', null, null, 'imported'), -- Breakfast with My Two-Tailed Cat 4
  ('8cf6783a-b9d9-4734-a6a4-6db966f69f01', 'standard', 5, '9798898639051', '2027-04-27', null, null, 'imported'), -- Breakfast with My Two-Tailed Cat 5
  ('735bda2e-b143-4a97-b64f-4dc3442871fd', 'standard', 1, '9781626927704', '2018-06-12', null, null, 'imported'), -- Captain Harlock 1
  ('735bda2e-b143-4a97-b64f-4dc3442871fd', 'standard', 2, '9781626928497', '2018-10-02', null, null, 'imported'), -- Captain Harlock 2
  ('3e9d1450-9ca5-4ae0-bfe7-42da0ff39f2d', 'standard', 1, '9798893732825', '2025-04-29', null, null, 'imported'), -- Cat Man 1
  ('853a9f7e-c9de-4a96-85a1-43c56a983046', 'standard', 1, '9798897654581', '2026-07-14', null, null, 'imported'), -- Catnaps, Catnaps, Everywhere! 1
  ('2e8b0b81-60cd-437b-bb23-78e5d6dde4b4', 'standard', 1, '9781646512027', '2021-02-23', null, null, 'imported'), -- Cells at Work: Baby! 1
  ('2e8b0b81-60cd-437b-bb23-78e5d6dde4b4', 'standard', 2, '9781646512034', '2021-06-22', null, null, 'imported'), -- Cells at Work: Baby! 2
  ('326ce6cd-1295-46a0-9ed4-636a4806a5e9', 'standard', 4, '9798898633233', '2026-08-04', null, null, 'imported'), -- Checkmate (Tan) 4
  ('326ce6cd-1295-46a0-9ed4-636a4806a5e9', 'standard', 5, '9798898633240', '2026-12-22', null, null, 'imported'), -- Checkmate (Tan) 5
  ('a897643f-f598-4929-91a0-987691554cbe', 'standard', 5, '9798897651139', '2026-05-19', null, null, 'imported'), -- Choking on Love 5
  ('a897643f-f598-4929-91a0-987691554cbe', 'standard', 6, '9798897658985', '2026-11-24', null, null, 'imported'), -- Choking on Love 6
  ('a897643f-f598-4929-91a0-987691554cbe', 'standard', 7, '9798898639105', '2027-02-02', null, null, 'imported'), -- Choking on Love 7
  ('5d81d2aa-a502-4d3a-8b65-b59b5bf79e7b', 'standard', 1, '9781626921405', '2014-12-16', null, null, 'imported'), -- Citrus (Saburouta) 1
  ('5d81d2aa-a502-4d3a-8b65-b59b5bf79e7b', 'standard', 2, '9781626921412', '2015-04-07', null, null, 'imported'), -- Citrus (Saburouta) 2
  ('5d81d2aa-a502-4d3a-8b65-b59b5bf79e7b', 'standard', 3, '9781626921641', '2015-08-18', null, null, 'imported'), -- Citrus (Saburouta) 3
  ('5d81d2aa-a502-4d3a-8b65-b59b5bf79e7b', 'standard', 4, '9781626922174', '2015-12-29', null, null, 'imported'), -- Citrus (Saburouta) 4
  ('5d81d2aa-a502-4d3a-8b65-b59b5bf79e7b', 'standard', 5, '9781626922679', '2016-09-06', null, null, 'imported'), -- Citrus (Saburouta) 5
  ('5d81d2aa-a502-4d3a-8b65-b59b5bf79e7b', 'standard', 6, '9781626925120', '2017-08-22', null, null, 'imported'), -- Citrus (Saburouta) 6
  ('5d81d2aa-a502-4d3a-8b65-b59b5bf79e7b', 'standard', 7, '9781626926851', '2018-02-13', null, null, 'imported'), -- Citrus (Saburouta) 7
  ('5d81d2aa-a502-4d3a-8b65-b59b5bf79e7b', 'standard', 8, '9781626928947', '2018-08-28', null, null, 'imported'), -- Citrus (Saburouta) 8
  ('5d81d2aa-a502-4d3a-8b65-b59b5bf79e7b', 'standard', 9, '9781642750119', '2019-03-19', null, null, 'imported'), -- Citrus (Saburouta) 9
  ('5d81d2aa-a502-4d3a-8b65-b59b5bf79e7b', 'standard', 10, '9781642751031', '2019-07-23', null, null, 'imported'), -- Citrus (Saburouta) 10
  ('9e7e0d77-b5a3-43e2-afd8-a6c76cd9c277', 'standard', 7, '9798895616642', '2027-01-26', null, null, 'imported'), -- Citrus+ 7
  ('0f24bac2-57dc-4eba-b7a3-82b4538e7ed9', 'standard', 1, '9798893734010', '2025-07-15', null, null, 'imported'), -- Contrast 1
  ('472a0068-300f-408e-adab-cd2037cf85bd', 'standard', 16, '9798897652600', '2027-01-12', null, null, 'imported'), -- Creature Girls: A Hands-On Field Journal in Another World 16
  ('472a0068-300f-408e-adab-cd2037cf85bd', 'standard', 17, '9798898633875', '2027-06-29', null, null, 'imported'), -- Creature Girls: A Hands-On Field Journal in Another World 17
  ('fd5c43a1-14a2-46ca-9a58-120803388bb7', 'standard', 1, '9798893738025', '2025-11-04', null, null, 'imported'), -- Cupid is Struck by Lightning 1
  ('fd5c43a1-14a2-46ca-9a58-120803388bb7', 'standard', 2, '9798893738032', '2026-02-24', null, null, 'imported'), -- Cupid is Struck by Lightning 2
  ('c0911bd6-9413-4c0e-a696-908a27891f6d', 'standard', 6, '9798897653270', '2027-08-03', null, null, 'imported'), -- Daily Report About My Witch Senpai 6
  ('7e67048a-8983-42ad-ad98-e707197dafb5', 'named:Forgotten Tales', 1, '9781626920514', '2014-06-17', null, null, 'imported'), -- Dance in the Vampire Bund (Forgotten Tales) 1
  ('7e67048a-8983-42ad-ad98-e707197dafb5', 'omnibus', 1, '9781937867041', '2012-12-11', null, null, 'manual'), -- Dance in the Vampire Bund (omnibus) 1
  ('df7b759c-8f16-49db-8e5b-bffd7079077a', 'standard', 19, '9798897659012', '2027-01-26', null, null, 'imported'), -- Dance in the Vampire Bund: Age of Scarlet Order 19
  ('df7b759c-8f16-49db-8e5b-bffd7079077a', 'standard', 20, '9798898635923', '2027-05-11', null, null, 'imported'), -- Dance in the Vampire Bund: Age of Scarlet Order 20
  ('cda73925-d4f8-42ac-ad88-0b7f6d4fcd43', 'standard', 7, '9798897659418', '2026-10-27', null, null, 'imported'), -- Danzai Sareta Akuyaku Reijou wa, Gyakkou Shite Kanpeki na Akujo o Mezasu @COMIC 7
  ('cda73925-d4f8-42ac-ad88-0b7f6d4fcd43', 'standard', 8, '9798902090366', '2027-04-20', null, null, 'imported'), -- Danzai Sareta Akuyaku Reijou wa, Gyakkou Shite Kanpeki na Akujo o Mezasu @COMIC 8
  ('854b1b80-7bdf-4ebc-bf4a-e6b5ff76ae02', 'omnibus', 1, '9781638581437', '2022-04-05', 1, 2, 'imported'), -- DARLING in the FRANXX (omnibus) 1
  ('854b1b80-7bdf-4ebc-bf4a-e6b5ff76ae02', 'omnibus', 2, '9781638582977', '2022-06-14', 3, 4, 'imported'), -- DARLING in the FRANXX (omnibus) 2
  ('854b1b80-7bdf-4ebc-bf4a-e6b5ff76ae02', 'omnibus', 3, '9781638586746', '2022-09-20', 5, 6, 'imported'), -- DARLING in the FRANXX (omnibus) 3
  ('854b1b80-7bdf-4ebc-bf4a-e6b5ff76ae02', 'omnibus', 4, '9781638588528', '2022-12-13', 7, 8, 'imported'), -- DARLING in the FRANXX (omnibus) 4
  ('f58d3388-15b8-4255-9b08-f60f9d14bc89', 'standard', 2, '9781626928954', '2018-11-13', null, null, 'imported'), -- Devilman 2
  ('a8781d6f-ec40-4f41-abfa-b5ed981a58e2', 'standard', 6, '9798893736137', '2026-04-14', null, null, 'imported'), -- Diary of a Female Lead: Shujinkou Nikki 6
  ('a8781d6f-ec40-4f41-abfa-b5ed981a58e2', 'standard', 7, '9798895613535', '2026-08-11', null, null, 'imported'), -- Diary of a Female Lead: Shujinkou Nikki 7
  ('a8781d6f-ec40-4f41-abfa-b5ed981a58e2', 'standard', 8, '9798895613542', '2026-12-08', null, null, 'imported'), -- Diary of a Female Lead: Shujinkou Nikki 8
  ('a8781d6f-ec40-4f41-abfa-b5ed981a58e2', 'standard', 9, '9798897655991', '2027-04-27', null, null, 'imported'), -- Diary of a Female Lead: Shujinkou Nikki 9
  ('59c06188-6743-4893-a612-3d2187dbea18', 'omnibus', 1, '9781626921733', '2015-09-08', null, null, 'manual'), -- Dictatorial Grimoire (omnibus) 1
  ('59c06188-6743-4893-a612-3d2187dbea18', 'standard', 1, '9781937867935', '2013-09-24', null, null, 'imported'), -- Dictatorial Grimoire 1
  ('59c06188-6743-4893-a612-3d2187dbea18', 'standard', 2, '9781937867942', '2014-01-07', null, null, 'imported'), -- Dictatorial Grimoire 2
  ('59c06188-6743-4893-a612-3d2187dbea18', 'standard', 3, '9781937867959', '2014-04-01', null, null, 'imported'), -- Dictatorial Grimoire 3
  ('3ab25936-6e2d-4c9c-b114-e324ad7749b7', 'standard', 9, '9798898639181', '2027-03-02', null, null, 'imported'), -- Dinosaur Sanctuary 9
  ('36278eca-f18a-43da-ab17-e07396775400', 'standard', 1, '9781642757538', '2019-12-17', null, null, 'imported'), -- Dirty Pair 1
  ('7813c0f2-5a64-4a38-8ef4-644a18d98968', 'collector', 1, '9781647291600', '2022-10-25', null, null, 'imported'), -- Dissolving Classroom (collector) 1
  ('bc3a4952-f506-4a5b-9a4a-279db3f2251b', 'standard', 2, '9798897652723', '2026-08-18', null, null, 'imported'), -- DOGGO 2
  ('bc3a4952-f506-4a5b-9a4a-279db3f2251b', 'standard', 3, '9798897655458', '2026-12-08', null, null, 'imported'), -- DOGGO 3
  ('bc3a4952-f506-4a5b-9a4a-279db3f2251b', 'standard', 4, '9798897659029', '2027-04-20', null, null, 'imported'), -- DOGGO 4
  ('6f27c87e-7790-422f-be36-2c393a5ebd3b', 'standard', 1, '9781647293994', '2025-01-21', null, null, 'imported'), -- Dogs and Punching Bags 1
  ('7d4334f7-da4c-40ae-96df-8223d8382b63', 'omnibus', 8, '9798897653300', '2027-03-30', 15, 16, 'imported'), -- Don't Call it Mystery (omnibus) 8
  ('fd496a45-c4db-44dd-a7aa-62b418e15295', 'omnibus', 2, '9781647294953', '2026-03-24', null, null, 'manual'), -- Dragon Head (omnibus) 2
  ('fd496a45-c4db-44dd-a7aa-62b418e15295', 'omnibus', 3, '9781647295127', '2026-09-29', null, null, 'manual'), -- Dragon Head (omnibus) 3
  ('1971a295-688b-40b5-ba79-472dfcb0d53e', 'standard', 3, '9798897659050', '2027-02-02', null, null, 'imported'), -- Draw This, Then Die! 3
  ('1971a295-688b-40b5-ba79-472dfcb0d53e', 'standard', 4, '9798897659067', '2027-05-04', null, null, 'imported'), -- Draw This, Then Die! 4
  ('73b0ad3d-87b3-420b-849c-767e4039ddc1', 'standard', 4, '9798888776926', '2027-01-12', null, null, 'imported'), -- Drawing From Your Memory 4
  ('f319fabd-ac6f-4ae5-88d2-d9aa38b21d24', 'standard', 4, '9781638585633', '2022-03-08', null, null, 'imported'), -- Drugstore in Another World: The Slow Life of a Cheat Pharmacist 4
  ('f319fabd-ac6f-4ae5-88d2-d9aa38b21d24', 'standard', 7, '9781685796853', '2023-07-25', null, null, 'imported'), -- Drugstore in Another World: The Slow Life of a Cheat Pharmacist 7
  ('f319fabd-ac6f-4ae5-88d2-d9aa38b21d24', 'standard', 14, '9798898636548', '2027-03-16', null, null, 'imported'), -- Drugstore in Another World: The Slow Life of a Cheat Pharmacist 14
  ('29bd7762-564d-4f9e-b100-e5ad14775752', 'standard', 1, '9798905685323', '2027-11-02', null, null, 'imported'), -- Dumbass Zombies!!! An Intermediate-Level Survival Guide for a World Where You Can Die Just Going to Borrow Soy Sauce 1
  ('1625b419-6768-418e-bf85-580278fc7b54', 'standard', 9, '9798898631758', '2027-04-06', null, null, 'imported'), -- DUNGEON DIVE: Aim for the Deepest Level 9
  ('fa301735-38a2-47c7-b574-d0ab9bc1acc6', 'standard', 7, '9798898631789', '2027-07-13', null, null, 'imported'), -- Dungeon People 7
  ('dd50534d-37a3-4487-9892-b8f74c40a9d8', 'standard', 2, '9798888435854', '2024-04-30', null, null, 'imported'), -- Easygoing Territory Defense by the Optimistic Lord: Production Magic Turns a Nameless Village into the Strongest Fortified City 2
  ('dd50534d-37a3-4487-9892-b8f74c40a9d8', 'standard', 4, '9798891605527', '2025-02-04', null, null, 'imported'), -- Easygoing Territory Defense by the Optimistic Lord: Production Magic Turns a Nameless Village into the Strongest Fortified City 4
  ('acfb94e6-7b67-49d4-b4e7-0991545204dd', 'standard', 1, '9798905681240', '2027-07-20', null, null, 'imported'), -- Enslaved By My Cats 1
  ('1662b7fe-9903-443b-a911-cc99dcecc459', 'standard', 1, '9798893738087', '2025-12-23', null, null, 'imported'), -- Ero-kamisama no Eromusubi 1
  ('7ad41c21-3fd6-41fc-91f0-8f22e9d15c82', 'standard', 2, '9798897654079', '2026-09-15', null, null, 'imported'), -- Exotic Animal Doctor 2
  ('7ad41c21-3fd6-41fc-91f0-8f22e9d15c82', 'standard', 3, '9798897655700', '2027-01-12', null, null, 'imported'), -- Exotic Animal Doctor 3
  ('7ad41c21-3fd6-41fc-91f0-8f22e9d15c82', 'standard', 4, '9798897659081', '2027-05-04', null, null, 'imported'), -- Exotic Animal Doctor 4
  ('fad89b37-95ec-4cf8-b805-21c6bfc3c796', 'standard', 3, '9781648275715', '2021-12-14', null, null, 'imported'), -- Failure Frame: I Became the Strongest and Annihilated Everything With Low-Level Spells 3
  ('fad89b37-95ec-4cf8-b805-21c6bfc3c796', 'standard', 4, '9781638583677', '2022-08-23', null, null, 'imported'), -- Failure Frame: I Became the Strongest and Annihilated Everything With Low-Level Spells 4
  ('fad89b37-95ec-4cf8-b805-21c6bfc3c796', 'standard', 5, '9781638588283', '2022-12-20', null, null, 'imported'), -- Failure Frame: I Became the Strongest and Annihilated Everything With Low-Level Spells 5
  ('fad89b37-95ec-4cf8-b805-21c6bfc3c796', 'standard', 6, '9781685796105', '2023-07-11', null, null, 'imported'), -- Failure Frame: I Became the Strongest and Annihilated Everything With Low-Level Spells 6
  ('fad89b37-95ec-4cf8-b805-21c6bfc3c796', 'standard', 9, '9798891606326', '2025-01-14', null, null, 'imported'), -- Failure Frame: I Became the Strongest and Annihilated Everything With Low-Level Spells 9
  ('fad89b37-95ec-4cf8-b805-21c6bfc3c796', 'standard', 10, '9798893733174', '2025-06-17', null, null, 'imported'), -- Failure Frame: I Became the Strongest and Annihilated Everything With Low-Level Spells 10
  ('fad89b37-95ec-4cf8-b805-21c6bfc3c796', 'standard', 11, '9798895613337', '2025-11-11', null, null, 'imported'), -- Failure Frame: I Became the Strongest and Annihilated Everything With Low-Level Spells 11
  ('fad89b37-95ec-4cf8-b805-21c6bfc3c796', 'standard', 14, '9798898639242', '2027-05-25', null, null, 'imported'), -- Failure Frame: I Became the Strongest and Annihilated Everything With Low-Level Spells 14
  ('da6b44f2-1c90-4ccd-b979-7377b5f10ad1', 'standard', 4, '9798888772119', '2025-07-22', null, null, 'imported'), -- Fate/Grand Order -mortalis:stella- 4
  ('da6b44f2-1c90-4ccd-b979-7377b5f10ad1', 'standard', 5, '9798888775899', '2025-12-30', null, null, 'imported'), -- Fate/Grand Order -mortalis:stella- 5
  ('87e99501-5fff-4f67-8f24-8ff6b7766cc7', 'standard', 1, '9798888775721', '2025-12-16', null, null, 'imported'), -- Flip Flip Slowly 1
  ('961f2080-e25c-40e0-8ba8-2c11ab9572a0', 'standard', 4, '9798897651665', '2026-12-08', null, null, 'imported'), -- Fluffy Café in Another World 4
  ('961f2080-e25c-40e0-8ba8-2c11ab9572a0', 'standard', 5, '9798897655717', '2027-03-30', null, null, 'imported'), -- Fluffy Café in Another World 5
  ('a5c033fc-59cb-4935-8660-0a3eb350f68f', 'standard', 1, '9798898634063', '2026-11-17', null, null, 'imported'), -- Follow That Kiss 1
  ('357d3b6a-a73d-4f8c-a7ca-2677ab0b51f2', 'standard', 1, '9781638586579', '2022-10-04', null, null, 'imported'), -- Free Life Fantasy Online: Immortal Princess 1
  ('357d3b6a-a73d-4f8c-a7ca-2677ab0b51f2', 'standard', 2, '9781638588139', '2022-11-08', null, null, 'imported'), -- Free Life Fantasy Online: Immortal Princess 2
  ('357d3b6a-a73d-4f8c-a7ca-2677ab0b51f2', 'standard', 3, '9781638589907', '2023-04-25', null, null, 'imported'), -- Free Life Fantasy Online: Immortal Princess 3
  ('357d3b6a-a73d-4f8c-a7ca-2677ab0b51f2', 'standard', 4, '9781685795993', '2023-06-06', null, null, 'imported'), -- Free Life Fantasy Online: Immortal Princess 4
  ('357d3b6a-a73d-4f8c-a7ca-2677ab0b51f2', 'standard', 5, '9781685799205', '2023-09-05', null, null, 'imported'), -- Free Life Fantasy Online: Immortal Princess 5
  ('357d3b6a-a73d-4f8c-a7ca-2677ab0b51f2', 'standard', 6, '9781685799625', '2024-01-09', null, null, 'imported'), -- Free Life Fantasy Online: Immortal Princess 6
  ('357d3b6a-a73d-4f8c-a7ca-2677ab0b51f2', 'standard', 7, '9798888433294', '2024-05-07', null, null, 'imported'), -- Free Life Fantasy Online: Immortal Princess 7
  ('357d3b6a-a73d-4f8c-a7ca-2677ab0b51f2', 'standard', 8, '9798888438763', '2024-10-01', null, null, 'imported'), -- Free Life Fantasy Online: Immortal Princess 8
  ('357d3b6a-a73d-4f8c-a7ca-2677ab0b51f2', 'standard', 9, '9798891602298', '2025-01-21', null, null, 'imported'), -- Free Life Fantasy Online: Immortal Princess 9
  ('07d6f1af-93e5-4c90-83b4-3a776a45af25', 'standard', 6, '9798888434246', '2027-01-05', null, null, 'imported'), -- GAME: Between the Suits 6
  ('c8b7a032-3ec5-45d1-9ca2-4229fad90111', 'standard', 6, '9798897653355', '2026-05-26', null, null, 'imported'), -- Gap Papa: Daddy at Work and at Home 6
  ('e3371232-94be-4f44-806d-6246d3703b09', 'standard', 9, '9798888779897', '2026-11-24', null, null, 'imported'), -- Gazing at the Star Next Door 9
  ('6e34a8c3-6d51-4b61-80a2-df36da5c2077', 'standard', 4, '9798898639273', '2027-06-22', null, null, 'imported'), -- Get Married So I Can Curse Your Firstborn and Finally Be Free! 4
  ('a8a79926-903b-43d8-8287-3ce18bf3e97a', 'standard', 1, '9781935934899', '2012-10-12', null, null, 'imported'), -- GIRL FRIENDS 1
  ('a8a79926-903b-43d8-8287-3ce18bf3e97a', 'standard', 2, '9781937867096', '2013-01-08', null, null, 'imported'), -- GIRL FRIENDS 2
  ('9fa7aca1-d20a-4bd3-b6ef-77765a2cef72', 'standard', 1, '9798898630737', '2026-09-22', null, null, 'imported'), -- Give Me a Hug, Mr. Frog! 1
  ('3e75987d-6040-457d-94da-ecf78d0abf50', 'standard', 3, '9798897653379', '2026-07-21', null, null, 'imported'), -- Grand Metal Organs 3
  ('3e75987d-6040-457d-94da-ecf78d0abf50', 'standard', 4, '9798898631840', '2027-01-12', null, null, 'imported'), -- Grand Metal Organs 4
  ('e1e88a68-98d0-4b2d-91bd-a05ab3c6cef1', 'collector', 1, '9798888437537', '2024-06-25', null, null, 'imported'), -- Gravitation (collector) 1
  ('e1e88a68-98d0-4b2d-91bd-a05ab3c6cef1', 'collector', 2, '9798888437544', '2024-08-27', null, null, 'imported'), -- Gravitation (collector) 2
  ('e1e88a68-98d0-4b2d-91bd-a05ab3c6cef1', 'collector', 3, '9798891600430', '2024-11-19', null, null, 'imported'), -- Gravitation (collector) 3
  ('e1e88a68-98d0-4b2d-91bd-a05ab3c6cef1', 'collector', 4, '9798891600447', '2025-02-11', null, null, 'imported'), -- Gravitation (collector) 4
  ('e1e88a68-98d0-4b2d-91bd-a05ab3c6cef1', 'collector', 5, '9798891600454', '2025-04-22', null, null, 'imported'), -- Gravitation (collector) 5
  ('e1e88a68-98d0-4b2d-91bd-a05ab3c6cef1', 'collector', 6, '9798891600461', '2025-07-29', null, null, 'imported'), -- Gravitation (collector) 6
  ('248aa895-0e89-4aef-884f-de22ad434ee8', 'omnibus', 1, '9781934876909', '2010-11-09', null, null, 'manual'), -- Hayate x Blade (omnibus) 1
  ('c239d767-98f2-4033-9dd9-a1464fa5408e', 'standard', 12, '9798898639358', '2027-04-06', null, null, 'imported'), -- Headhunted to Another World: From Salaryman to Big Four! 12
  ('85b0daea-893b-41cf-8467-60ed206f712c', 'standard', 3, '9798891606340', '2025-07-22', null, null, 'imported'), -- Healer for the Shadow Hero 3
  ('85b0daea-893b-41cf-8467-60ed206f712c', 'standard', 4, '9798897653911', '2026-06-02', null, null, 'imported'), -- Healer for the Shadow Hero 4
  ('d1cb57eb-0913-4bdc-bdaf-74444c093f88', 'standard', 1, '9781648275913', '2021-09-28', null, null, 'imported'), -- HELLO WORLD: The Manga 1
  ('ce2842b1-a06b-4f9e-853d-671a175157f0', 'standard', 1, '9781935654834', '2013-08-20', null, null, 'imported'), -- Helter Skelter: Fashion Unfriendly 1
  ('b2823e0f-2d97-42e8-8f73-d80cca119c5f', 'standard', 1, '9798895616758', '2026-02-17', null, null, 'imported'), -- Hibana 1
  ('5fb7eae5-f978-45e7-a565-afd8bdb3636f', 'omnibus', 3, '9798893733501', '2025-09-30', 5, 6, 'imported'), -- HIKARI-MAN (omnibus) 3
  ('5fb7eae5-f978-45e7-a565-afd8bdb3636f', 'omnibus', 4, '9798893733518', '2026-01-20', 7, 8, 'imported'), -- HIKARI-MAN (omnibus) 4
  ('7ba7f1ce-a39a-4fac-862b-4dbd323f1041', 'standard', 13, '9781648270994', '2021-03-30', null, null, 'imported'), -- Himouto! Umaru-chan 13
  ('6fba19ce-327f-46c1-a468-e4dbea165803', 'standard', 1, '9781632367594', '2018-10-30', null, null, 'imported'), -- Hiro Mashima's Playground 1
  ('08b8b1bb-e880-4fad-bc66-632eb96888b2', 'standard', 13, '9798898631888', '2027-01-26', null, null, 'imported'), -- His Majesty the Demon King’s Housekeeper 13
  ('73196edc-ffdd-4de2-a1f1-4633e9b28dd3', 'standard', 3, '9798893731026', '2025-09-16', null, null, 'imported'), -- Home Sweet Home 3
  ('72407580-c725-41b0-9d6a-216887eecae4', 'standard', 2, '9798888777619', '2026-07-14', null, null, 'imported'), -- Honey Bee & Lemon Balm 2
  ('72407580-c725-41b0-9d6a-216887eecae4', 'standard', 3, '9798888777626', '2026-10-13', null, null, 'imported'), -- Honey Bee & Lemon Balm 3
  ('6c854094-cc90-40f6-8985-5c205bb672d8', 'standard', 2, '9798897652082', '2026-03-24', null, null, 'imported'), -- HOOL!GAN'S 2
  ('2801e85a-47b7-40a1-a0c0-486e340d9659', 'standard', 3, '9798897659166', '2027-03-16', null, null, 'imported'), -- Hotel Inhumans 3
  ('2801e85a-47b7-40a1-a0c0-486e340d9659', 'standard', 4, '9798897659173', '2027-05-04', null, null, 'imported'), -- Hotel Inhumans 4
  ('a0a9c13d-62ea-4bad-a30b-96636e5139e5', 'standard', 26, '9798897652099', '2027-03-16', null, null, 'imported'), -- How NOT to Summon a Demon Lord 26
  ('e33be69b-6900-4a56-832d-cff8598da404', 'standard', 8, '9798898639419', '2027-05-11', null, null, 'imported'), -- Hunting in Another World With My Elf Wife 8
  ('f151ed96-50b1-49f8-bb71-b5cd9a05112f', 'standard', 5, '9798897653393', '2027-05-18', null, null, 'imported'), -- I Abandoned My Engagement Because My Sister is a Tragic Heroine, but Somehow I Became Entangled with a Righteous Prince 5
  ('a040bfd9-f624-4dc7-af6c-25542f9d544b', 'standard', 3, '9781626921146', '2015-02-10', null, null, 'imported'), -- I Am Alice: Body Swap in Wonderland 3
  ('cdea069f-24ea-495b-a7da-69712c2c25ba', 'standard', 1, '9798902093718', '2027-02-23', null, null, 'imported'), -- I Became a Necromancer After Beating Up My Angel Guide and Accidentally Triggered the Apocalypse 1
  ('cdea069f-24ea-495b-a7da-69712c2c25ba', 'standard', 2, '9798902094432', '2027-06-22', null, null, 'imported'), -- I Became a Necromancer After Beating Up My Angel Guide and Accidentally Triggered the Apocalypse 2
  ('8321ab01-aed3-445c-b9cc-2be8869c9a8a', 'standard', 5, '9798891602403', '2025-01-14', null, null, 'imported'), -- I Can't Refuse S 5
  ('91024997-3201-4e8e-acac-de87d2a8ac4e', 'omnibus', 1, '9781935934813', '2012-08-07', 1, 2, 'imported'), -- I Don’t Like You At All, Big Brother!! (omnibus) 1
  ('91024997-3201-4e8e-acac-de87d2a8ac4e', 'omnibus', 2, '9781935934998', '2013-01-08', 3, 4, 'imported'), -- I Don’t Like You At All, Big Brother!! (omnibus) 2
  ('91024997-3201-4e8e-acac-de87d2a8ac4e', 'omnibus', 3, '9781937867119', '2013-07-02', 5, 6, 'imported'), -- I Don’t Like You At All, Big Brother!! (omnibus) 3
  ('91024997-3201-4e8e-acac-de87d2a8ac4e', 'omnibus', 4, '9781626921030', '2015-01-20', 7, 8, 'imported'), -- I Don’t Like You At All, Big Brother!! (omnibus) 4
  ('91024997-3201-4e8e-acac-de87d2a8ac4e', 'omnibus', 5, '9781626922426', '2016-11-22', 9, 10, 'imported'), -- I Don’t Like You At All, Big Brother!! (omnibus) 5
  ('91024997-3201-4e8e-acac-de87d2a8ac4e', 'omnibus', 6, '9781626927216', '2019-03-05', 11, 12, 'imported'), -- I Don’t Like You At All, Big Brother!! (omnibus) 6
  ('8d742d0e-056a-448e-8b27-56344dd272da', 'standard', 8, '9798897659876', '2027-01-19', null, null, 'imported'), -- I Got Married to the Girl I Hate Most in Class 8
  ('8d742d0e-056a-448e-8b27-56344dd272da', 'standard', 9, '9798898639440', '2027-04-13', null, null, 'imported'), -- I Got Married to the Girl I Hate Most in Class 9
  ('f24d800d-9a0c-480e-9077-12d8a09a6080', 'standard', 1, '9798888777749', '2026-03-24', null, null, 'imported'), -- I Have a Crush at Work 1
  ('f24d800d-9a0c-480e-9077-12d8a09a6080', 'standard', 2, '9798888777756', '2026-04-28', null, null, 'imported'), -- I Have a Crush at Work 2
  ('f24d800d-9a0c-480e-9077-12d8a09a6080', 'standard', 3, '9798888777763', '2026-05-26', null, null, 'imported'), -- I Have a Crush at Work 3
  ('f24d800d-9a0c-480e-9077-12d8a09a6080', 'standard', 4, '9798888779323', '2026-06-30', null, null, 'imported'), -- I Have a Crush at Work 4
  ('f24d800d-9a0c-480e-9077-12d8a09a6080', 'standard', 5, '9798888779330', '2026-07-28', null, null, 'imported'), -- I Have a Crush at Work 5
  ('f24d800d-9a0c-480e-9077-12d8a09a6080', 'standard', 6, '9798900740737', '2026-08-25', null, null, 'imported'), -- I Have a Crush at Work 6
  ('f24d800d-9a0c-480e-9077-12d8a09a6080', 'standard', 7, '9798900740744', '2026-09-29', null, null, 'imported'), -- I Have a Crush at Work 7
  ('f24d800d-9a0c-480e-9077-12d8a09a6080', 'standard', 8, '9798900740751', '2026-10-27', null, null, 'imported'), -- I Have a Crush at Work 8
  ('f24d800d-9a0c-480e-9077-12d8a09a6080', 'standard', 9, '9798900740768', '2026-11-24', null, null, 'imported'), -- I Have a Crush at Work 9
  ('f24d800d-9a0c-480e-9077-12d8a09a6080', 'standard', 10, '9798900740775', '2026-12-29', null, null, 'imported'), -- I Have a Crush at Work 10
  ('f24d800d-9a0c-480e-9077-12d8a09a6080', 'standard', 11, '9798900740782', '2027-01-26', null, null, 'imported'), -- I Have a Crush at Work 11
  ('f24d800d-9a0c-480e-9077-12d8a09a6080', 'standard', 12, '9798900740799', '2027-02-23', null, null, 'imported'), -- I Have a Crush at Work 12
  ('f24d800d-9a0c-480e-9077-12d8a09a6080', 'standard', 13, '9798900740805', '2027-03-30', null, null, 'imported'), -- I Have a Crush at Work 13
  ('3be2eed1-cd4e-4d2e-93e5-00ece5877a1a', 'omnibus', 1, '9798897654314', '2026-05-12', null, null, 'manual'), -- I Have a Secret (omnibus) 1
  ('3be2eed1-cd4e-4d2e-93e5-00ece5877a1a', 'omnibus', 2, '9798897654321', '2026-10-27', null, null, 'manual'), -- I Have a Secret (omnibus) 2
  ('52b50d24-3a9f-41d5-962d-4e9528514f1e', 'standard', 2, '9798898630751', '2026-12-15', null, null, 'imported'), -- I Like Cat Butts 2
  ('c9194cf5-3d25-4b2a-8d5a-3b39f770f992', 'standard', 5, '9798895619346', '2026-03-10', null, null, 'imported'), -- I Quit My Apprenticeship as a Royal Court Wizard to Become a Magic Item Craftswoman 5
  ('c9194cf5-3d25-4b2a-8d5a-3b39f770f992', 'standard', 6, '9798898630300', '2026-09-08', null, null, 'imported'), -- I Quit My Apprenticeship as a Royal Court Wizard to Become a Magic Item Craftswoman 6
  ('c9194cf5-3d25-4b2a-8d5a-3b39f770f992', 'standard', 7, '9798898639464', '2027-03-16', null, null, 'imported'), -- I Quit My Apprenticeship as a Royal Court Wizard to Become a Magic Item Craftswoman 7
  ('bb65ae49-a4cd-4723-991b-0ee156b404b5', 'standard', 11, '9798898631925', '2026-12-01', null, null, 'imported'), -- I Think I Turned My Childhood Friend Into a Girl 11
  ('bb65ae49-a4cd-4723-991b-0ee156b404b5', 'standard', 12, '9798898639488', '2027-06-29', null, null, 'imported'), -- I Think I Turned My Childhood Friend Into a Girl 12
  ('041b721e-d04b-4a31-9af6-2ecab6a8f79b', 'standard', 1, '9798898635510', '2026-12-08', null, null, 'imported'), -- I Thought My Childhood Friend Was a Guy… Now She’s My Wife and It’s Going Too Well! 1
  ('041b721e-d04b-4a31-9af6-2ecab6a8f79b', 'standard', 2, '9798898635916', '2027-05-18', null, null, 'imported'), -- I Thought My Childhood Friend Was a Guy… Now She’s My Wife and It’s Going Too Well! 2
  ('162cfa04-4b60-4133-8363-c6c65e12166a', 'standard', 6, '9798895614457', '2026-11-10', null, null, 'imported'), -- I Want to Escape from Princess Lessons 6
  ('162cfa04-4b60-4133-8363-c6c65e12166a', 'standard', 7, '9798898630317', '2027-04-27', null, null, 'imported'), -- I Want to Escape from Princess Lessons 7
  ('747a7c4b-3cdd-439c-879c-89f208e875c2', 'standard', 3, '9798900742373', '2027-02-16', null, null, 'imported'), -- I Want to Hold Aono-kun so Badly I Could Die 3
  ('747a7c4b-3cdd-439c-879c-89f208e875c2', 'standard', 4, '9798900742380', '2027-03-16', null, null, 'imported'), -- I Want to Hold Aono-kun so Badly I Could Die 4
  ('201b9553-910b-41ed-a613-e9caf03d180c', 'standard', 1, '9798905681233', '2027-07-13', null, null, 'imported'), -- I Wish it Had Just Been Love 1
  ('9ed249e7-637e-4e2a-9de0-86f4cb283c47', 'standard', 4, '9798893734645', '2026-03-17', null, null, 'imported'), -- I'm in Love with the Older Girl Next Door 4
  ('11f30e86-70b7-45b9-8cb9-f380a34ba1ff', 'standard', 5, '9798895613412', '2027-01-05', null, null, 'imported'), -- I'm Running for Crown Princess, but All I Want is a Steady Paycheck! 5
  ('11f30e86-70b7-45b9-8cb9-f380a34ba1ff', 'standard', 6, '9798895613429', '2027-05-04', null, null, 'imported'), -- I'm Running for Crown Princess, but All I Want is a Steady Paycheck! 6
  ('40613c8c-3930-423c-95a0-3df081bc89fc', 'standard', 4, '9798897659197', '2026-11-17', null, null, 'imported'), -- I'm the Heroic Knight of an Intergalactic Empire! 4
  ('200b4700-8816-4b29-afa7-3d6746a51f8d', 'omnibus', 1, '9798898634049', '2026-10-20', 1, 2, 'imported'), -- Ichaicha Shiyou yo, Kumakei Kareshi-kun. (omnibus) 1
  ('200b4700-8816-4b29-afa7-3d6746a51f8d', 'omnibus', 2, '9798898634056', '2027-01-12', 3, 4, 'imported'), -- Ichaicha Shiyou yo, Kumakei Kareshi-kun. (omnibus) 2
  ('49443660-4a86-4a1b-8517-f643d5c7b3b1', 'standard', 0, '9798895613597', '2026-12-29', null, null, 'imported'), -- Ichi the Killer 0
  ('fd9a4d85-f08c-4e64-8d70-3a0c1d001613', 'standard', 1, '9781632363558', '2017-03-07', null, null, 'imported'), -- Ichi-F: A Worker's Graphic Memoir of the Fukushima Nuclear Power Plant 1
  ('ccfdf2ff-eb40-4e8d-ae74-5b681eb384e5', 'standard', 4, '9798893736403', '2026-01-13', null, null, 'imported'), -- IDOL x IDOL STORY! 4
  ('ccfdf2ff-eb40-4e8d-ae74-5b681eb384e5', 'standard', 5, '9798893736410', '2026-04-14', null, null, 'imported'), -- IDOL x IDOL STORY! 5
  ('ccfdf2ff-eb40-4e8d-ae74-5b681eb384e5', 'standard', 6, '9798895613610', '2026-08-04', null, null, 'imported'), -- IDOL x IDOL STORY! 6
  ('ccfdf2ff-eb40-4e8d-ae74-5b681eb384e5', 'standard', 7, '9798895619957', '2026-12-08', null, null, 'imported'), -- IDOL x IDOL STORY! 7
  ('ccfdf2ff-eb40-4e8d-ae74-5b681eb384e5', 'standard', 8, '9798897657407', '2027-04-06', null, null, 'imported'), -- IDOL x IDOL STORY! 8
  ('17e7c473-332a-4e18-bc28-ad29f6f0439d', 'standard', 8, '9798898631529', '2027-03-09', null, null, 'imported'), -- Imaizumi Brings All the Gals to His House 8
  ('1d71486c-e0e6-4172-908f-8288deb602ea', 'omnibus', 1, '9781626927476', '2017-10-31', null, null, 'manual'), -- In This Corner of the World (omnibus) 1
  ('d1693bf1-7cdc-4649-babb-5698a94adaf6', 'omnibus', 1, '9798888770986', '2024-03-19', null, null, 'manual'), -- Initial D (omnibus) 1
  ('d1693bf1-7cdc-4649-babb-5698a94adaf6', 'omnibus', 2, '9798888770993', '2024-06-25', null, null, 'manual'), -- Initial D (omnibus) 2
  ('d1693bf1-7cdc-4649-babb-5698a94adaf6', 'omnibus', 4, '9798888771013', '2024-12-03', null, null, 'manual'), -- Initial D (omnibus) 4
  ('d1693bf1-7cdc-4649-babb-5698a94adaf6', 'omnibus', 5, '9798888771020', '2025-03-04', null, null, 'manual'), -- Initial D (omnibus) 5
  ('d1693bf1-7cdc-4649-babb-5698a94adaf6', 'omnibus', 8, '9798888771051', '2025-12-02', null, null, 'manual'), -- Initial D (omnibus) 8
  ('d1693bf1-7cdc-4649-babb-5698a94adaf6', 'omnibus', 9, '9798888776018', '2026-03-03', null, null, 'manual'), -- Initial D (omnibus) 9
  ('d1693bf1-7cdc-4649-babb-5698a94adaf6', 'omnibus', 10, '9798888776025', '2026-06-02', null, null, 'manual'), -- Initial D (omnibus) 10
  ('1fd576db-989d-4d94-ad49-9580d6bd1e48', 'standard', 15, '9798895616598', '2027-01-26', null, null, 'imported'), -- Into the Deepest, Most Unknowable Dungeon 15
  ('1fd576db-989d-4d94-ad49-9580d6bd1e48', 'standard', 16, '9798897656110', '2027-04-20', null, null, 'imported'), -- Into the Deepest, Most Unknowable Dungeon 16
  ('ef0d656e-1edf-4835-9066-7cb736c6532a', 'omnibus', 1, '9781934876916', '2010-11-09', 1, 3, 'imported'), -- Inukami! (omnibus) 1
  ('ef0d656e-1edf-4835-9066-7cb736c6532a', 'omnibus', 2, '9781934876954', '2011-03-01', 4, 6, 'imported'), -- Inukami! (omnibus) 2
  ('2f643d02-bba7-4eec-936a-accafa4d3119', 'standard', 8, '9798895613641', '2026-12-08', null, null, 'imported'), -- It Takes More than a Pretty Face to Fall in Love 8
  ('2f643d02-bba7-4eec-936a-accafa4d3119', 'standard', 9, '9798897656127', '2027-03-09', null, null, 'imported'), -- It Takes More than a Pretty Face to Fall in Love 9
  ('2f643d02-bba7-4eec-936a-accafa4d3119', 'standard', 10, '9798897656134', '2027-06-22', null, null, 'imported'), -- It Takes More than a Pretty Face to Fall in Love 10
  ('a3ad68e9-9059-4acc-af79-2e7e630fe105', 'standard', 4, '9798897659883', '2026-09-08', null, null, 'imported'), -- I’ll Never Be Your Crown Princess! – Betrothed 4
  ('6fc392b7-494c-45d9-92d3-7df8185fe301', 'standard', 5, '9781937867713', '2013-10-15', null, null, 'imported'), -- Jack the Ripper: Hell Blade 5
  ('1f569b50-884a-4803-823f-246d256adc42', 'standard', 16, '9798895614181', '2027-03-16', null, null, 'imported'), -- Jikan Teishi Yuusha - Yomei 3-ka no Settei ja Sekai o Sukuu ni wa Mijika Sugiru 16
  ('45603f6a-3904-46af-8a7a-023f7343227f', 'collector', 2, '9781646512515', '2021-11-09', null, null, 'imported'), -- Junji Ito's Cat Diary: Yon & Mu (collector) 2
  ('6d7c8fed-a2ef-46b3-b24a-fba3f0d87aa4', 'standard', 2, '9798897651184', '2026-02-03', null, null, 'imported'), -- Kaiju Kamui 2
  ('6d7c8fed-a2ef-46b3-b24a-fba3f0d87aa4', 'standard', 3, '9798897653423', '2026-07-14', null, null, 'imported'), -- Kaiju Kamui 3
  ('0ed91393-dabc-4d16-b51a-641cad3ad469', 'omnibus', 2, '9781937867362', '2013-08-06', 3, 4, 'imported'), -- Kanokon (omnibus) 2
  ('0ed91393-dabc-4d16-b51a-641cad3ad469', 'omnibus', 3, '9781937867829', '2013-12-03', 5, 6, 'imported'), -- Kanokon (omnibus) 3
  ('207a3708-e539-4d1a-89b1-3cd7c940c4a7', 'standard', 10, '9798897659241', '2026-08-11', null, null, 'imported'), -- Karate Survivor in Another World 10
  ('207a3708-e539-4d1a-89b1-3cd7c940c4a7', 'standard', 11, '9798898631956', '2027-01-26', null, null, 'imported'), -- Karate Survivor in Another World 11
  ('ad950a8e-6aa0-4bcd-b126-24f79079511c', 'standard', 1, '9781626924703', '2017-02-28', null, null, 'imported'), -- Kase-san and... 1
  ('ad950a8e-6aa0-4bcd-b126-24f79079511c', 'standard', 2, '9781626924871', '2017-05-23', null, null, 'imported'), -- Kase-san and... 2
  ('ad950a8e-6aa0-4bcd-b126-24f79079511c', 'standard', 3, '9781626925496', '2017-09-12', null, null, 'imported'), -- Kase-san and... 3
  ('ad950a8e-6aa0-4bcd-b126-24f79079511c', 'standard', 4, '9781626927438', '2018-02-20', null, null, 'imported'), -- Kase-san and... 4
  ('ad950a8e-6aa0-4bcd-b126-24f79079511c', 'standard', 5, '9781642750546', '2019-02-12', null, null, 'imported'), -- Kase-san and... 5
  ('978ad63b-891b-4a90-a3b1-1f6f71d0dce5', 'omnibus', 1, '9781934876701', '2009-05-26', null, null, 'manual'), -- Kashimashi ~Girl Meets Girl~ (omnibus) 1
  ('978ad63b-891b-4a90-a3b1-1f6f71d0dce5', 'omnibus', 2, '9781934876763', '2009-12-08', null, null, 'manual'), -- Kashimashi ~Girl Meets Girl~ (omnibus) 2
  ('74a98594-b2c0-484f-8759-db5cfd49e3c2', 'standard', 1, '9798898630799', '2026-08-04', null, null, 'imported'), -- Kashita Maryoku wa "Ribobarai" de Kyousei Choushuu - Youzumi to Party Tsuihousareta Ore wa, Kawaii Support Yousei to Issho ni Toritateta Maryoku wo Unyou shite Saikyou wo Mezasu. 1
  ('74a98594-b2c0-484f-8759-db5cfd49e3c2', 'standard', 2, '9798898630805', '2026-10-27', null, null, 'imported'), -- Kashita Maryoku wa "Ribobarai" de Kyousei Choushuu - Youzumi to Party Tsuihousareta Ore wa, Kawaii Support Yousei to Issho ni Toritateta Maryoku wo Unyou shite Saikyou wo Mezasu. 2
  ('74a98594-b2c0-484f-8759-db5cfd49e3c2', 'standard', 3, '9798898630812', '2026-12-15', null, null, 'imported'), -- Kashita Maryoku wa "Ribobarai" de Kyousei Choushuu - Youzumi to Party Tsuihousareta Ore wa, Kawaii Support Yousei to Issho ni Toritateta Maryoku wo Unyou shite Saikyou wo Mezasu. 3
  ('74a98594-b2c0-484f-8759-db5cfd49e3c2', 'standard', 4, '9798898636807', '2027-02-09', null, null, 'imported'), -- Kashita Maryoku wa "Ribobarai" de Kyousei Choushuu - Youzumi to Party Tsuihousareta Ore wa, Kawaii Support Yousei to Issho ni Toritateta Maryoku wo Unyou shite Saikyou wo Mezasu. 4
  ('74a98594-b2c0-484f-8759-db5cfd49e3c2', 'standard', 5, '9798898638108', '2027-04-13', null, null, 'imported'), -- Kashita Maryoku wa "Ribobarai" de Kyousei Choushuu - Youzumi to Party Tsuihousareta Ore wa, Kawaii Support Yousei to Issho ni Toritateta Maryoku wo Unyou shite Saikyou wo Mezasu. 5
  ('18b52165-ad01-4b0b-b499-2804a665ea6c', 'standard', 7, '9798897656141', '2027-01-05', null, null, 'imported'), -- Kaya-chan Isn’t Scary 7
  ('18b52165-ad01-4b0b-b499-2804a665ea6c', 'standard', 8, '9798898639624', '2027-05-04', null, null, 'imported'), -- Kaya-chan Isn’t Scary 8
  ('165d9d0c-5549-4de5-8215-7aff12de7212', 'standard', 8, '9798895613696', '2027-01-12', null, null, 'imported'), -- Killer Shark in Another World 8
  ('165d9d0c-5549-4de5-8215-7aff12de7212', 'standard', 9, '9798897656158', '2027-06-29', null, null, 'imported'), -- Killer Shark in Another World 9
  ('6e67df1a-d921-4d13-b879-68e432f5d5c5', 'standard', 3, '9798897652754', '2026-11-17', null, null, 'imported'), -- KILLING ME / KILLING YOU 3
  ('6e67df1a-d921-4d13-b879-68e432f5d5c5', 'standard', 4, '9798897655731', '2027-02-02', null, null, 'imported'), -- KILLING ME / KILLING YOU 4
  ('6e67df1a-d921-4d13-b879-68e432f5d5c5', 'standard', 5, '9798897656165', '2027-06-01', null, null, 'imported'), -- KILLING ME / KILLING YOU 5
  ('ef6f82fd-2ade-42bb-8c8e-748a2149d8c3', 'standard', 1, '9798888436233', '2024-04-16', null, null, 'imported'), -- Kimi no Te de Kawaiku Naritai! ~Genderless Danshi to no H na Gisou Renai~ 1
  ('29187c04-f917-4cea-bbe4-be65130c21ee', 'standard', 1, '9798893731873', '2025-03-25', null, null, 'imported'), -- Kimi wa Alpha 1
  ('491c61cd-db32-4e6b-b081-e43240644402', 'standard', 1, '9798893733990', '2025-07-22', null, null, 'imported'), -- Kimi wa Ore no Tsuma ni Naru no Dakara 1
  ('34ac3fde-12e2-488a-8739-c403b17d8c3e', 'omnibus', 3, '9798888770139', '2024-07-23', null, null, 'manual'), -- King in Limbo (omnibus) 3
  ('5cab3743-5f11-4a06-95c1-c47ac7e80de9', 'standard', 5, '9781647295325', '2026-12-29', null, null, 'imported'), -- Kirio Fan Club 5
  ('6c0f9cbf-daf5-43a2-a590-402752385af8', 'standard', 4, '9798897657414', '2027-01-19', null, null, 'imported'), -- Kitayama and Minamiya 4
  ('6c0f9cbf-daf5-43a2-a590-402752385af8', 'standard', 5, '9798897657421', '2027-05-25', null, null, 'imported'), -- Kitayama and Minamiya 5
  ('4df62251-59d3-41ee-b1cc-fe609782ebc0', 'standard', 4, '9798898639662', '2027-04-20', null, null, 'imported'), -- Koharu and Minato: Happy Life with My Girlfriend 4
  ('05a5fbb6-f1d4-4c43-85f0-04934a63d284', 'standard', 1, '9798893735291', '2025-06-10', null, null, 'imported'), -- Koi o Suru Tsumori wa Nakatta: double 1
  ('45701d43-bdeb-443b-b79b-21d1cf42d707', 'standard', 1, '9781647293963', '2024-12-17', null, null, 'imported'), -- Kokuhaku (KAWAGUCHI Kaiji) 1
  ('a7ee6ca3-d5b8-4c13-b49f-00cb550003ce', 'standard', 1, '9798905681493', '2027-08-03', null, null, 'imported'), -- Konyaku Haki sareta Akuratsu Omega wa Gikei Koushaku ni Shuuchaku sareru 1
  ('ea0429bc-609b-48b3-8441-7d94c86080ca', 'standard', 3, '9798900740010', '2027-01-12', null, null, 'imported'), -- Kowamote no Rinjin ga Ω datta Toki no Taishohou 3
  ('7e916a5f-6fb3-411b-8785-50af7d07d3ef', 'standard', 2, '9781645055297', '2020-09-08', null, null, 'imported'), -- Kuma Kuma Kuma Bear 2
  ('7e916a5f-6fb3-411b-8785-50af7d07d3ef', 'standard', 4, '9781645059929', '2021-01-19', null, null, 'imported'), -- Kuma Kuma Kuma Bear 4
  ('7e916a5f-6fb3-411b-8785-50af7d07d3ef', 'standard', 14, '9798898631963', '2027-01-26', null, null, 'imported'), -- Kuma Kuma Kuma Bear 14
  ('1481b551-bafc-4572-9853-0df07796361e', 'standard', 1, '9798902090946', '2027-01-19', null, null, 'imported'), -- Kuro no Senki: Isekai Teni Shita Boku ga Saikyou na no wa Bed no Ue dake no You desu 1
  ('1481b551-bafc-4572-9853-0df07796361e', 'standard', 2, '9798902091059', '2027-06-08', null, null, 'imported'), -- Kuro no Senki: Isekai Teni Shita Boku ga Saikyou na no wa Bed no Ue dake no You desu 2
  ('db20baad-3053-4491-ae3f-3e9cf0d5e4e2', 'standard', 2, '9798895613160', '2026-01-13', null, null, 'imported'), -- Kuso Onna ni Sachiare 2
  ('db20baad-3053-4491-ae3f-3e9cf0d5e4e2', 'standard', 3, '9798895613177', '2026-05-19', null, null, 'imported'), -- Kuso Onna ni Sachiare 3
  ('db20baad-3053-4491-ae3f-3e9cf0d5e4e2', 'standard', 4, '9798895613580', '2026-09-15', null, null, 'imported'), -- Kuso Onna ni Sachiare 4
  ('db20baad-3053-4491-ae3f-3e9cf0d5e4e2', 'standard', 5, '9798897656080', '2027-01-12', null, null, 'imported'), -- Kuso Onna ni Sachiare 5
  ('db20baad-3053-4491-ae3f-3e9cf0d5e4e2', 'standard', 6, '9798897656097', '2027-05-11', null, null, 'imported'), -- Kuso Onna ni Sachiare 6
  ('5aedd41c-bc7c-4496-9b55-60625f1c054b', 'standard', 6, '9798888777480', '2026-05-19', null, null, 'imported'), -- Kusunoki’s Flunking Her High School Glow-Up 6
  ('5aedd41c-bc7c-4496-9b55-60625f1c054b', 'standard', 7, '9798900740027', '2027-01-19', null, null, 'imported'), -- Kusunoki’s Flunking Her High School Glow-Up 7
  ('c4d8356f-398c-4e6c-8be6-81d194485fe4', 'standard', 1, '9798902091950', '2027-02-02', null, null, 'imported'), -- Kyou Senshi na Mob, Mujikaku ni Honpen wo Hakaisuru 1
  ('c4d8356f-398c-4e6c-8be6-81d194485fe4', 'standard', 2, '9798902091967', '2027-06-01', null, null, 'imported'), -- Kyou Senshi na Mob, Mujikaku ni Honpen wo Hakaisuru 2
  ('939f7f61-e922-4792-9ea6-e71e160a0d1b', 'standard', 1, '9798897654468', '2026-05-12', null, null, 'imported'), -- Laughter in the Sunshine 1
  ('7cee8489-22a8-40a8-bce4-85b9333212e4', 'standard', 13, '9798898631970', '2027-03-23', null, null, 'imported'), -- Lazy Dungeon Master 13
  ('6ff35abe-7bed-4f18-88d5-c430846e7099', 'standard', 1, '9798905685552', '2027-11-09', null, null, 'imported'), -- Led by Stars 1
  ('a4f3bd78-51ff-402d-ab2e-75f61fc45dbd', 'omnibus', 1, '9781638589952', '2022-12-20', 1, 2, 'imported'), -- Les Miserables (ARAI Takahiro) (omnibus) 1
  ('a4f3bd78-51ff-402d-ab2e-75f61fc45dbd', 'omnibus', 2, '9781638589969', '2023-03-28', 3, 4, 'imported'), -- Les Miserables (ARAI Takahiro) (omnibus) 2
  ('a4f3bd78-51ff-402d-ab2e-75f61fc45dbd', 'omnibus', 3, '9781685796037', '2023-07-25', 5, 6, 'imported'), -- Les Miserables (ARAI Takahiro) (omnibus) 3
  ('a4f3bd78-51ff-402d-ab2e-75f61fc45dbd', 'omnibus', 4, '9781685799458', '2023-12-05', 7, 8, 'imported'), -- Les Miserables (ARAI Takahiro) (omnibus) 4
  ('30d1473a-8cb7-4c9e-90a3-883c3786f8d7', 'standard', 11, '9798898639686', '2027-03-30', null, null, 'imported'), -- Let's Buy the Land and Cultivate It in a Different World 11
  ('6c63392c-f826-44c4-b58d-e3a1b4909adc', 'omnibus', 1, '9798897657476', '2026-06-09', 1, 2, 'imported'), -- Let’s Run an Inn on Dungeon Island! (In a World Ruled by Women) (omnibus) 1
  ('6c63392c-f826-44c4-b58d-e3a1b4909adc', 'omnibus', 2, '9798897657483', '2026-11-10', 3, 4, 'imported'), -- Let’s Run an Inn on Dungeon Island! (In a World Ruled by Women) (omnibus) 2
  ('6c63392c-f826-44c4-b58d-e3a1b4909adc', 'omnibus', 3, '9798898630775', '2027-02-16', 5, 6, 'imported'), -- Let’s Run an Inn on Dungeon Island! (In a World Ruled by Women) (omnibus) 3
  ('6c63392c-f826-44c4-b58d-e3a1b4909adc', 'omnibus', 4, '9798898630782', '2027-06-15', 7, 8, 'imported'), -- Let’s Run an Inn on Dungeon Island! (In a World Ruled by Women) (omnibus) 4
  ('7406311a-8771-4baf-a9f4-592584a42c32', 'standard', 12, '9798897656172', '2027-04-06', null, null, 'imported'), -- Life with an Ordinary Guy Who Reincarnated into a Total Fantasy Knockout 12
  ('0442644f-45cf-44b7-aa89-662e5f5196bd', 'standard', 4, '9798895613740', '2026-09-08', null, null, 'imported'), -- Lost in the Cloud 4
  ('0442644f-45cf-44b7-aa89-662e5f5196bd', 'standard', 5, '9798895617311', '2027-01-05', null, null, 'imported'), -- Lost in the Cloud 5
  ('0442644f-45cf-44b7-aa89-662e5f5196bd', 'standard', 6, '9798898639723', '2027-04-27', null, null, 'imported'), -- Lost in the Cloud 6
  ('86ecb5e0-3656-428e-9445-185791a0b94b', 'standard', 4, '9798888777176', '2026-11-10', null, null, 'imported'), -- Love at First Memory 4
  ('41a23035-009f-4d81-bf30-ae87c078ec75', 'omnibus', 1, '9781626922037', '2015-10-13', null, null, 'manual'), -- Love in Hell (omnibus) 1
  ('1efa393a-a87b-4fa8-8ec4-ed17756c53b4', 'standard', 7, '9798891609938', '2025-06-17', null, null, 'imported'), -- Love Is an Illusion! 7
  ('eee44a03-2e20-41e3-aea6-1cce9effa594', 'standard', 1, '9798895615232', '2025-12-16', null, null, 'imported'), -- Lovers on the Last Train 1
  ('7b543af0-e0da-4031-b878-b3f5f7284447', 'standard', 1, '9781646513178', '2022-01-11', null, null, 'imported'), -- Lovesick Ellie 1
  ('7b543af0-e0da-4031-b878-b3f5f7284447', 'standard', 2, '9781646513185', '2022-02-08', null, null, 'imported'), -- Lovesick Ellie 2
  ('7b543af0-e0da-4031-b878-b3f5f7284447', 'standard', 3, '9781646513192', '2022-04-05', null, null, 'imported'), -- Lovesick Ellie 3
  ('7b543af0-e0da-4031-b878-b3f5f7284447', 'standard', 4, '9781646513208', '2022-06-07', null, null, 'imported'), -- Lovesick Ellie 4
  ('7b543af0-e0da-4031-b878-b3f5f7284447', 'standard', 5, '9781646513215', '2022-08-30', null, null, 'imported'), -- Lovesick Ellie 5
  ('7b543af0-e0da-4031-b878-b3f5f7284447', 'standard', 6, '9781646513222', '2022-10-11', null, null, 'imported'), -- Lovesick Ellie 6
  ('7b543af0-e0da-4031-b878-b3f5f7284447', 'standard', 7, '9781646513239', '2022-12-13', null, null, 'imported'), -- Lovesick Ellie 7
  ('7b543af0-e0da-4031-b878-b3f5f7284447', 'standard', 8, '9781646513246', '2023-02-07', null, null, 'imported'), -- Lovesick Ellie 8
  ('7b543af0-e0da-4031-b878-b3f5f7284447', 'standard', 9, '9781646513253', '2023-04-04', null, null, 'imported'), -- Lovesick Ellie 9
  ('7b543af0-e0da-4031-b878-b3f5f7284447', 'standard', 10, '9781646513260', '2023-06-06', null, null, 'imported'), -- Lovesick Ellie 10
  ('7b543af0-e0da-4031-b878-b3f5f7284447', 'standard', 11, '9781646513277', '2023-08-08', null, null, 'imported'), -- Lovesick Ellie 11
  ('7b543af0-e0da-4031-b878-b3f5f7284447', 'standard', 12, '9781646513284', '2023-10-03', null, null, 'imported'), -- Lovesick Ellie 12
  ('f144f754-f0ee-4b67-a7bf-c06735954125', 'standard', 5, '9798893736724', '2026-02-17', null, null, 'imported'), -- Loving Moon Dog 5
  ('f144f754-f0ee-4b67-a7bf-c06735954125', 'standard', 6, '9798893736731', '2026-07-28', null, null, 'imported'), -- Loving Moon Dog 6
  ('f144f754-f0ee-4b67-a7bf-c06735954125', 'standard', 7, '9798895613771', '2027-01-26', null, null, 'imported'), -- Loving Moon Dog 7
  ('f144f754-f0ee-4b67-a7bf-c06735954125', 'standard', 8, '9798895613788', '2027-05-25', null, null, 'imported'), -- Loving Moon Dog 8
  ('cd81494d-c2d7-47a4-a075-f76e30c88b33', 'standard', 3, '9798898632007', '2027-05-04', null, null, 'imported'), -- Low Tide in Twilight 3
  ('c5f9f8d1-9b84-488e-95bc-7d093e41de95', 'standard', 1, '9781935654063', '2011-04-26', null, null, 'imported'), -- Lychee Light Club 1
  ('be3063ca-58c5-4638-9a90-32a375bc385a', 'standard', 14, '9798898632014', '2027-06-22', null, null, 'imported'), -- Machimaho: I Messed Up and Made the Wrong Person Into a Magical Girl! 14
  ('7ea46ad5-4194-419f-a3cf-0fce496b57d4', 'standard', 15, '9798898639747', '2027-05-04', null, null, 'imported'), -- Made in Abyss 15
  ('cbeba1cc-9030-42a7-b2db-8651a2d58068', 'standard', 1, '9781645057376', '2020-10-06', null, null, 'imported'), -- Made in Abyss Official Anthology 1
  ('cbeba1cc-9030-42a7-b2db-8651a2d58068', 'standard', 3, '9781648275647', '2021-11-02', null, null, 'imported'), -- Made in Abyss Official Anthology 3
  ('cbeba1cc-9030-42a7-b2db-8651a2d58068', 'standard', 4, '9781638583691', '2022-07-19', null, null, 'imported'), -- Made in Abyss Official Anthology 4
  ('cbeba1cc-9030-42a7-b2db-8651a2d58068', 'standard', 5, '9798888430415', '2023-11-07', null, null, 'imported'), -- Made in Abyss Official Anthology 5
  ('25a4639b-42d7-448a-894d-a6fb659c8223', 'standard', 9, '9798898639754', '2027-02-16', null, null, 'imported'), -- Magic Artisan Dahlia Wilts No More 9
  ('b9950f51-8910-4c02-ad78-1c33b40578fc', 'standard', 2, '9798891605275', '2025-01-28', null, null, 'imported'), -- Magical Buffs: The Support Caster is Stronger Than He Realized! 2
  ('b9950f51-8910-4c02-ad78-1c33b40578fc', 'standard', 8, '9798897656257', '2027-01-19', null, null, 'imported'), -- Magical Buffs: The Support Caster is Stronger Than He Realized! 8
  ('b9950f51-8910-4c02-ad78-1c33b40578fc', 'standard', 9, '9798897659289', '2027-05-11', null, null, 'imported'), -- Magical Buffs: The Support Caster is Stronger Than He Realized! 9
  ('5e3ef383-10d0-4160-82e9-eb77308396ee', 'standard', 20, '9798898632021', '2027-04-06', null, null, 'imported'), -- Magika Swordsman and Summoner 20
  ('ce3c21b6-aa1b-46a9-ab34-b0bfb0a96629', 'standard', 1, '9781648270796', '2021-03-23', null, null, 'imported'), -- Mahou no Tenshi Creamy Mami: Fukigen na o Hime-sama 1
  ('ce3c21b6-aa1b-46a9-ab34-b0bfb0a96629', 'standard', 2, '9781648272455', '2021-08-17', null, null, 'imported'), -- Mahou no Tenshi Creamy Mami: Fukigen na o Hime-sama 2
  ('ce3c21b6-aa1b-46a9-ab34-b0bfb0a96629', 'standard', 3, '9781648273711', '2021-12-14', null, null, 'imported'), -- Mahou no Tenshi Creamy Mami: Fukigen na o Hime-sama 3
  ('ce3c21b6-aa1b-46a9-ab34-b0bfb0a96629', 'standard', 4, '9781638582717', '2022-12-27', null, null, 'imported'), -- Mahou no Tenshi Creamy Mami: Fukigen na o Hime-sama 4
  ('ce3c21b6-aa1b-46a9-ab34-b0bfb0a96629', 'standard', 6, '9798888431214', '2024-01-30', null, null, 'imported'), -- Mahou no Tenshi Creamy Mami: Fukigen na o Hime-sama 6
  ('621986ee-9f08-467c-9678-34b4627ab303', 'standard', 6, '9781647296391', '2026-11-17', null, null, 'imported'), -- Mairimashita! Iruma-kun: If Episode of Ma-fia 6
  ('8472f57a-5310-4519-af7a-67f7e690e2fa', 'standard', 6, '9798898639778', '2027-06-22', null, null, 'imported'), -- Makina-san’s a Love Bot?! 6
  ('841667ae-8d41-4725-aa66-4a0b94981ceb', 'collector', 2, '9781638585350', '2023-05-16', null, null, 'imported'), -- Marmalade Boy (collector) 2
  ('841667ae-8d41-4725-aa66-4a0b94981ceb', 'collector', 3, '9781638585367', '2023-08-15', null, null, 'imported'), -- Marmalade Boy (collector) 3
  ('841667ae-8d41-4725-aa66-4a0b94981ceb', 'collector', 4, '9781638585374', '2023-12-12', null, null, 'imported'), -- Marmalade Boy (collector) 4
  ('7fa57743-d209-451c-bbbf-0a0f030251b5', 'standard', 3, '9798897657636', '2027-03-16', null, null, 'imported'), -- Marriage to the Wolf: An Interspecies Union 3
  ('3ea67969-bd6a-4e46-94db-dfbbd104e5f6', 'standard', 1, '9798893739862', '2025-11-04', null, null, 'imported'), -- Matsuyoi no Oni 1
  ('e79eaa2b-221c-4de1-912b-973aa6df0ec0', 'standard', 17, '9781647296452', '2026-12-01', null, null, 'imported'), -- Medaka Kuroiwa is Impervious to My Charms 17
  ('80f8f7d0-006d-4057-9faf-40cad6884896', 'standard', 14, '9798888779958', '2027-02-02', null, null, 'imported'), -- Medalist 14
  ('8d5e2de6-5c75-4c96-acaf-6944d3bc7660', 'standard', 2, '9798900740577', '2026-05-26', null, null, 'imported'), -- MF Ghost 2
  ('8d5e2de6-5c75-4c96-acaf-6944d3bc7660', 'standard', 3, '9798900740843', '2026-07-07', null, null, 'imported'), -- MF Ghost 3
  ('8d5e2de6-5c75-4c96-acaf-6944d3bc7660', 'standard', 4, '9798900740850', '2026-08-04', null, null, 'imported'), -- MF Ghost 4
  ('8d5e2de6-5c75-4c96-acaf-6944d3bc7660', 'standard', 5, '9798900740867', '2026-08-18', null, null, 'imported'), -- MF Ghost 5
  ('8d5e2de6-5c75-4c96-acaf-6944d3bc7660', 'standard', 6, '9798900741505', '2026-09-01', null, null, 'imported'), -- MF Ghost 6
  ('8d5e2de6-5c75-4c96-acaf-6944d3bc7660', 'standard', 7, '9798900741512', '2026-09-15', null, null, 'imported'), -- MF Ghost 7
  ('8d5e2de6-5c75-4c96-acaf-6944d3bc7660', 'standard', 8, '9798900741529', '2026-10-06', null, null, 'imported'), -- MF Ghost 8
  ('8d5e2de6-5c75-4c96-acaf-6944d3bc7660', 'standard', 9, '9798900741536', '2026-10-20', null, null, 'imported'), -- MF Ghost 9
  ('8d5e2de6-5c75-4c96-acaf-6944d3bc7660', 'standard', 10, '9798900741543', '2026-11-03', null, null, 'imported'), -- MF Ghost 10
  ('8d5e2de6-5c75-4c96-acaf-6944d3bc7660', 'standard', 11, '9798900741550', '2026-11-17', null, null, 'imported'), -- MF Ghost 11
  ('8d5e2de6-5c75-4c96-acaf-6944d3bc7660', 'standard', 12, '9798900741567', '2026-12-01', null, null, 'imported'), -- MF Ghost 12
  ('8d5e2de6-5c75-4c96-acaf-6944d3bc7660', 'standard', 13, '9798900741574', '2026-12-15', null, null, 'imported'), -- MF Ghost 13
  ('8d5e2de6-5c75-4c96-acaf-6944d3bc7660', 'standard', 14, '9798900741710', '2027-01-05', null, null, 'imported'), -- MF Ghost 14
  ('8d5e2de6-5c75-4c96-acaf-6944d3bc7660', 'standard', 15, '9798900741727', '2027-01-19', null, null, 'imported'), -- MF Ghost 15
  ('8d5e2de6-5c75-4c96-acaf-6944d3bc7660', 'standard', 16, '9798900741734', '2027-02-02', null, null, 'imported'), -- MF Ghost 16
  ('8d5e2de6-5c75-4c96-acaf-6944d3bc7660', 'standard', 17, '9798900741741', '2027-02-16', null, null, 'imported'), -- MF Ghost 17
  ('8d5e2de6-5c75-4c96-acaf-6944d3bc7660', 'standard', 18, '9798900741758', '2027-03-02', null, null, 'imported'), -- MF Ghost 18
  ('8d5e2de6-5c75-4c96-acaf-6944d3bc7660', 'standard', 19, '9798900741765', '2027-03-16', null, null, 'imported'), -- MF Ghost 19
  ('c696368d-0552-4abb-bf7f-fe93b7559937', 'standard', 4, '9798897653461', '2026-04-28', null, null, 'imported'), -- Mii-chan Wants to Be Kept 4
  ('dcf02599-d3a1-4ced-81d4-c6a8fb723215', 'standard', 3, '9798895616468', '2026-12-22', null, null, 'imported'), -- Minami-kun wa Sono Koe ni Jirasaretai 3
  ('f529df8b-9cf9-419c-8be0-0036d3455a6e', 'standard', 1, '9798905681455', '2027-07-20', null, null, 'imported'), -- Miotsukushi 1
  ('80cd1dfd-e8c8-4ec2-b58b-2d82e9bed5db', 'standard', 15, '9798898632069', '2027-01-26', null, null, 'imported'), -- Miss Kobayashi's Dragon Maid: Kanna's Daily Life 15
  ('f8d4e3f3-f4e2-4e10-ad3a-d5362e8fe194', 'standard', 11, '9798898632045', '2027-01-12', null, null, 'imported'), -- Miss Kobayashi’s Dragon Maid: Elma’s Office Lady Diary 11
  ('45f515ec-dda1-44da-97f0-5dd5e466a496', 'standard', 6, '9798898632052', '2027-01-05', null, null, 'imported'), -- Miss Kobayashi’s Dragon Maid: Fafnir the Recluse 6
  ('37b62273-09f5-4531-9b22-b8274f63ff3e', 'standard', 2, '9798898639822', '2027-07-06', null, null, 'imported'), -- Miss Kobayashi’s Dragon Maid: Ilulu Doesn’t Understand Love 2
  ('306b3a1e-b1a6-4456-9b33-17d8a7ebcb95', 'deluxe', 3, '9781647294878', '2025-12-09', null, null, 'imported'), -- Mobile Suit Gundam: The Origin (deluxe) 3
  ('306b3a1e-b1a6-4456-9b33-17d8a7ebcb95', 'deluxe', 4, '9781647295523', '2026-02-10', null, null, 'imported'), -- Mobile Suit Gundam: The Origin (deluxe) 4
  ('306b3a1e-b1a6-4456-9b33-17d8a7ebcb95', 'deluxe', 5, '9781647295530', '2026-04-14', null, null, 'imported'), -- Mobile Suit Gundam: The Origin (deluxe) 5
  ('306b3a1e-b1a6-4456-9b33-17d8a7ebcb95', 'deluxe', 6, '9781647295547', '2026-06-09', null, null, 'imported'), -- Mobile Suit Gundam: The Origin (deluxe) 6
  ('2f669811-dbf1-44fa-ac53-c1933821adc6', 'standard', 3, '9798895613269', '2026-07-07', null, null, 'imported'), -- Mocha the Cat and His Forever Family 3
  ('2f669811-dbf1-44fa-ac53-c1933821adc6', 'standard', 4, '9798895613948', '2026-11-03', null, null, 'imported'), -- Mocha the Cat and His Forever Family 4
  ('2f669811-dbf1-44fa-ac53-c1933821adc6', 'standard', 5, '9798897651276', '2027-03-02', null, null, 'imported'), -- Mocha the Cat and His Forever Family 5
  ('be2f0bde-6e44-4ab9-80fb-3f0b4916ea0d', 'standard', 4, '9798897653478', '2026-10-06', null, null, 'imported'), -- Monster Cats 4
  ('be2f0bde-6e44-4ab9-80fb-3f0b4916ea0d', 'standard', 5, '9798898632076', '2027-06-29', null, null, 'imported'), -- Monster Cats 5
  ('f6e6d008-851d-47ff-9253-b1b3295dbb63', 'standard', 8, '9798891608948', '2025-03-04', null, null, 'imported'), -- Monster Guild: The Dark Lord’s (No-Good) Comeback! 8
  ('f6e6d008-851d-47ff-9253-b1b3295dbb63', 'standard', 9, '9798893736847', '2025-09-23', null, null, 'imported'), -- Monster Guild: The Dark Lord’s (No-Good) Comeback! 9
  ('f6e6d008-851d-47ff-9253-b1b3295dbb63', 'standard', 10, '9798895611029', '2026-03-03', null, null, 'imported'), -- Monster Guild: The Dark Lord’s (No-Good) Comeback! 10
  ('f6e6d008-851d-47ff-9253-b1b3295dbb63', 'standard', 11, '9798897652273', '2026-09-01', null, null, 'imported'), -- Monster Guild: The Dark Lord’s (No-Good) Comeback! 11
  ('f6e6d008-851d-47ff-9253-b1b3295dbb63', 'standard', 12, '9798898635947', '2027-03-02', null, null, 'imported'), -- Monster Guild: The Dark Lord’s (No-Good) Comeback! 12
  ('49fd61d5-c70c-4ea6-bace-3a7ff3c82cda', 'standard', 1, '9798905684067', '2027-08-31', null, null, 'imported'), -- Mouse Royale 1
  ('c737620d-fafd-4ed2-b07d-880cf03b3699', 'collector', 1, '9798888776346', '2025-11-04', null, null, 'imported'), -- Mushishi (collector) 1
  ('c737620d-fafd-4ed2-b07d-880cf03b3699', 'collector', 2, '9798888776353', '2026-04-14', null, null, 'imported'), -- Mushishi (collector) 2
  ('c737620d-fafd-4ed2-b07d-880cf03b3699', 'collector', 3, '9798888776360', '2026-09-22', null, null, 'imported'), -- Mushishi (collector) 3
  ('c737620d-fafd-4ed2-b07d-880cf03b3699', 'collector', 4, '9798888776377', '2026-12-15', null, null, 'imported'), -- Mushishi (collector) 4
  ('5fb02de2-08da-4ed6-953d-69741dc7b962', 'standard', 10, '9798902090892', '2027-06-08', null, null, 'imported'), -- Musume Janakute, Watashi ga Suki Nano!? 10
  ('16a363fd-5954-4d3f-9b4b-6eafa09dc761', 'standard', 2, '9798895615768', '2026-04-07', null, null, 'imported'), -- My Bias Is Showing?! 2
  ('16a363fd-5954-4d3f-9b4b-6eafa09dc761', 'standard', 3, '9798895615775', '2026-08-18', null, null, 'imported'), -- My Bias Is Showing?! 3
  ('5f08282e-a389-4120-88f7-5ef3653b43f0', 'omnibus', 1, '9781935934110', '2011-09-27', 1, 2, 'imported'), -- My Boyfriend is a Vampire (omnibus) 1
  ('5f08282e-a389-4120-88f7-5ef3653b43f0', 'omnibus', 3, '9781935934776', '2012-07-03', 5, 6, 'imported'), -- My Boyfriend is a Vampire (omnibus) 3
  ('5f08282e-a389-4120-88f7-5ef3653b43f0', 'omnibus', 4, '9781937867270', '2013-04-02', 7, 8, 'imported'), -- My Boyfriend is a Vampire (omnibus) 4
  ('5f08282e-a389-4120-88f7-5ef3653b43f0', 'omnibus', 5, '9781937867454', '2013-09-03', 9, 10, 'imported'), -- My Boyfriend is a Vampire (omnibus) 5
  ('5f08282e-a389-4120-88f7-5ef3653b43f0', 'omnibus', 6, '9781937867874', '2014-01-21', 11, 12, 'imported'), -- My Boyfriend is a Vampire (omnibus) 6
  ('5f08282e-a389-4120-88f7-5ef3653b43f0', 'omnibus', 7, '9781626920101', '2014-05-20', 13, 14, 'imported'), -- My Boyfriend is a Vampire (omnibus) 7
  ('ee32e49b-1718-4ea2-aa0c-6506c724ab42', 'standard', 1, '9798897655489', '2026-05-26', null, null, 'imported'), -- My Cat's Aura is Strong Today 1
  ('ee32e49b-1718-4ea2-aa0c-6506c724ab42', 'standard', 2, '9798898634155', '2026-12-01', null, null, 'imported'), -- My Cat's Aura is Strong Today 2
  ('d76a20d4-083c-4189-848d-394b89ce1bf0', 'standard', 9, '9798898639907', '2027-07-27', null, null, 'imported'), -- My Deer Friend Nokotan 9
  ('8c0ce5c0-1cc8-4659-849f-eed887798af8', 'standard', 1, '9798897654611', '2026-12-15', null, null, 'imported'), -- My Girlfriend Cheated on Me, and Now My Flirty Underclassman Won’t Leave Me Alone 1
  ('8c0ce5c0-1cc8-4659-849f-eed887798af8', 'standard', 2, '9798897654628', '2027-04-06', null, null, 'imported'), -- My Girlfriend Cheated on Me, and Now My Flirty Underclassman Won’t Leave Me Alone 2
  ('6c81c3fc-db82-4444-b4b3-6811536a93f3', 'standard', 4, '9798895613825', '2026-08-11', null, null, 'imported'), -- My Girlfriend is 8 Meters Tall 4
  ('6c81c3fc-db82-4444-b4b3-6811536a93f3', 'standard', 5, '9798895613832', '2026-12-08', null, null, 'imported'), -- My Girlfriend is 8 Meters Tall 5
  ('6c81c3fc-db82-4444-b4b3-6811536a93f3', 'standard', 6, '9798897656295', '2027-04-27', null, null, 'imported'), -- My Girlfriend is 8 Meters Tall 6
  ('65e4efb7-7799-4fb5-b2f8-63e40ad910aa', 'standard', 7, '9798898632120', '2026-10-27', null, null, 'imported'), -- My Girlfriend’s Not Here Today 7
  ('1221a0f3-da9a-4deb-819e-76c64178e0f4', 'standard', 11, '9798897656301', '2027-03-16', null, null, 'imported'), -- My Kitten is a Picky Eater 11
  ('1221a0f3-da9a-4deb-819e-76c64178e0f4', 'standard', 12, '9798897656318', '2027-05-04', null, null, 'imported'), -- My Kitten is a Picky Eater 12
  ('85e8867c-bc36-4534-8a27-10fe52be2c83', 'special', 1, '9798888432099', '2023-11-07', null, null, 'imported'), -- My Lesbian Experience With Loneliness (special) 1
  ('0cbae81e-d89a-4bba-860f-3bfdb109bfc2', 'standard', 7, '9798891606463', '2025-05-13', null, null, 'imported'), -- My Lovey-Dovey Wife is a Stone Cold Killer 7
  ('0cbae81e-d89a-4bba-860f-3bfdb109bfc2', 'standard', 8, '9798895616963', '2026-04-28', null, null, 'imported'), -- My Lovey-Dovey Wife is a Stone Cold Killer 8
  ('0cbae81e-d89a-4bba-860f-3bfdb109bfc2', 'standard', 9, '9798898632137', '2027-06-08', null, null, 'imported'), -- My Lovey-Dovey Wife is a Stone Cold Killer 9
  ('272e16c5-b420-4878-823d-f2fa4e6793b8', 'standard', 4, '9781645057659', '2020-10-13', null, null, 'imported'), -- My Next Life as a Villainess: All Routes Lead to Doom! 4
  ('272e16c5-b420-4878-823d-f2fa4e6793b8', 'standard', 5, '9781648271076', '2021-04-13', null, null, 'imported'), -- My Next Life as a Villainess: All Routes Lead to Doom! 5
  ('272e16c5-b420-4878-823d-f2fa4e6793b8', 'standard', 8, '9781638588979', '2023-08-22', null, null, 'imported'), -- My Next Life as a Villainess: All Routes Lead to Doom! 8
  ('272e16c5-b420-4878-823d-f2fa4e6793b8', 'standard', 9, '9798888437643', '2024-04-23', null, null, 'imported'), -- My Next Life as a Villainess: All Routes Lead to Doom! 9
  ('272e16c5-b420-4878-823d-f2fa4e6793b8', 'standard', 10, '9798891606470', '2024-12-24', null, null, 'imported'), -- My Next Life as a Villainess: All Routes Lead to Doom! 10
  ('272e16c5-b420-4878-823d-f2fa4e6793b8', 'standard', 11, '9798895616987', '2025-08-26', null, null, 'imported'), -- My Next Life as a Villainess: All Routes Lead to Doom! 11
  ('272e16c5-b420-4878-823d-f2fa4e6793b8', 'standard', 12, '9798897653508', '2026-06-30', null, null, 'imported'), -- My Next Life as a Villainess: All Routes Lead to Doom! 12
  ('272e16c5-b420-4878-823d-f2fa4e6793b8', 'standard', 13, '9798898639914', '2027-04-27', null, null, 'imported'), -- My Next Life as a Villainess: All Routes Lead to Doom! 13
  ('dab52d81-10da-4a0e-a6dc-94cdbf267add', 'standard', 9, '9798898632151', '2027-01-05', null, null, 'imported'), -- My Stepmother and Stepsisters Aren’t Wicked 9
  ('b577a18f-1608-40ca-b17c-7d6ff1832067', 'standard', 1, '9798889330110', null, null, null, 'imported'), -- My Unique Skill Makes Me OP even at Level 1 1
  ('49b4c2fa-d2e5-4ceb-a6c9-752d756ed010', 'standard', 1, '9798898630829', '2026-09-15', null, null, 'imported'), -- My Useless Cuddle Skill Awakened, and Now I’m Building the Ultimate Harem! 1
  ('49b4c2fa-d2e5-4ceb-a6c9-752d756ed010', 'standard', 2, '9798898630836', '2027-01-19', null, null, 'imported'), -- My Useless Cuddle Skill Awakened, and Now I’m Building the Ultimate Harem! 2
  ('49b4c2fa-d2e5-4ceb-a6c9-752d756ed010', 'standard', 3, '9798898630843', '2027-05-11', null, null, 'imported'), -- My Useless Cuddle Skill Awakened, and Now I’m Building the Ultimate Harem! 3
  ('ac3572de-bc5d-4ea3-aa95-3c24519f54d4', 'standard', 9, '9798895617014', '2027-08-31', null, null, 'imported'), -- My Wife Has No Emotion 9
  ('56abf47e-0980-47e5-b5ab-bde455b06e66', 'standard', 11, '9798898635251', '2027-06-29', null, null, 'imported'), -- Mysterious Disappearances 11
  ('52325e85-aa9a-4600-b958-6f84ac558c04', 'standard', 1, '9798898634735', '2026-12-08', null, null, 'imported'), -- Märchen 1
  ('88baebba-b820-49ad-93fc-946070349ebe', 'standard', 1, '9781645055327', '2020-07-14', null, null, 'imported'), -- Nagabe Tanpenshuu: Henteko na Ai 1
  ('040e4d23-df84-4c70-a5be-3d9ded3199d2', 'standard', 1, '9798891601031', '2024-04-02', null, null, 'imported'), -- Nagahama to Be, or Not to Be 1
  ('040e4d23-df84-4c70-a5be-3d9ded3199d2', 'standard', 2, '9798898636050', '2026-10-13', null, null, 'imported'), -- Nagahama to Be, or Not to Be 2
  ('9f7bbdbf-1b78-4542-8a5d-23e61d54a741', 'standard', 7, '9798898632175', '2027-01-19', null, null, 'imported'), -- Nakamura-san, the Uninvited Gyaru 7
  ('2d2c3722-8089-4c71-b06c-94fc612c6f47', 'standard', 13, '9798893736991', '2026-04-28', null, null, 'imported'), -- Neko, Hajimemashita: Nyantomo Ki ni Naru Nyao 13
  ('2d2c3722-8089-4c71-b06c-94fc612c6f47', 'standard', 14, '9798897652815', '2026-07-28', null, null, 'imported'), -- Neko, Hajimemashita: Nyantomo Ki ni Naru Nyao 14
  ('2d2c3722-8089-4c71-b06c-94fc612c6f47', 'standard', 15, '9798898632144', '2027-05-11', null, null, 'imported'), -- Neko, Hajimemashita: Nyantomo Ki ni Naru Nyao 15
  ('abd4e41d-4cdf-4bfd-916d-a40ddeb2c9c1', 'standard', 8, '9798898639969', '2027-03-16', null, null, 'imported'), -- Night of the Living Cat 8
  ('b54b69d1-31ec-4f75-ba96-99f955fe174f', 'standard', 3, '9798895617038', '2027-12-28', null, null, 'imported'), -- Nightfall Travelers: Leave Only Footprints 3
  ('744c3d60-83f2-4626-9d4e-b8158034d9b2', 'standard', 1, '9798905685316', '2027-10-19', null, null, 'imported'), -- Nighthawk, Once Again 1
  ('3f92aaed-598c-49c0-aac2-c4b15accc2a8', 'standard', 1, '9781647296209', '2026-11-10', null, null, 'imported'), -- Nmeneko 1
  ('6c68b372-d18f-48c7-9513-59df8ffb4a82', 'standard', 5, '9781612623597', '2014-02-18', null, null, 'imported'), -- No. 6 5
  ('6c68b372-d18f-48c7-9513-59df8ffb4a82', 'standard', 6, '9781612623603', '2014-04-15', null, null, 'imported'), -- No. 6 6
  ('6c68b372-d18f-48c7-9513-59df8ffb4a82', 'standard', 7, '9781612625539', '2014-06-17', null, null, 'imported'), -- No. 6 7
  ('6c68b372-d18f-48c7-9513-59df8ffb4a82', 'standard', 8, '9781612625782', '2014-08-26', null, null, 'imported'), -- No. 6 8
  ('6c68b372-d18f-48c7-9513-59df8ffb4a82', 'standard', 9, '9781612627946', '2014-10-21', null, null, 'imported'), -- No. 6 9
  ('53a80190-4091-4451-9e41-6457f37e24c8', 'standard', 1, '9781647291396', '2022-11-29', null, null, 'imported'), -- NOiSE (NIHEI Tsutomu) 1
  ('09c1a919-f605-475e-a91e-f26fe86d8183', 'omnibus', 9, '9798888773123', '2025-08-19', 25, 27, 'imported'), -- Noragami: Stray God (omnibus) 9
  ('dca3ff51-84ad-4a76-90ee-93faae4ecc95', 'standard', 1, '9798898630850', '2026-10-27', null, null, 'imported'), -- Noumi-senpai no Benmei 1
  ('e0ee9df1-9d60-4fa0-8c8a-baa796a577e1', 'standard', 1, '9781632368188', '2019-04-23', null, null, 'imported'), -- O Maidens in Your Savage Season 1
  ('53b4f49d-1173-484c-95cf-4e18b65e7b19', 'omnibus', 1, '9781626929685', '2018-12-24', 1, 2, 'imported'), -- Ojojojo (omnibus) 1
  ('53b4f49d-1173-484c-95cf-4e18b65e7b19', 'omnibus', 2, '9781642750300', '2019-05-28', 3, 4, 'imported'), -- Ojojojo (omnibus) 2
  ('ed6cd624-68d0-473c-84de-bbdc4013044e', 'standard', 5, '9798893737080', '2026-05-12', null, null, 'imported'), -- Only I Know the World Is Ending And Getting Killed by Rampaging Beasts Only Makes Me Stronger 5
  ('ed6cd624-68d0-473c-84de-bbdc4013044e', 'standard', 6, '9798895613870', '2026-08-04', null, null, 'imported'), -- Only I Know the World Is Ending And Getting Killed by Rampaging Beasts Only Makes Me Stronger 6
  ('ed6cd624-68d0-473c-84de-bbdc4013044e', 'standard', 7, '9798895613887', '2026-11-10', null, null, 'imported'), -- Only I Know the World Is Ending And Getting Killed by Rampaging Beasts Only Makes Me Stronger 7
  ('ed6cd624-68d0-473c-84de-bbdc4013044e', 'standard', 8, '9798897656332', '2027-03-16', null, null, 'imported'), -- Only I Know the World Is Ending And Getting Killed by Rampaging Beasts Only Makes Me Stronger 8
  ('ed6cd624-68d0-473c-84de-bbdc4013044e', 'standard', 9, '9798897656349', '2027-05-11', null, null, 'imported'), -- Only I Know the World Is Ending And Getting Killed by Rampaging Beasts Only Makes Me Stronger 9
  ('a7e2c13c-a089-436c-b856-466a2fc4cac7', 'omnibus', 1, '9781626923027', '2016-01-26', null, null, 'manual'), -- Orange (TAKANO Ichigo) (omnibus) 1
  ('a7e2c13c-a089-436c-b856-466a2fc4cac7', 'omnibus', 2, '9781626922716', '2016-05-31', null, null, 'manual'), -- Orange (TAKANO Ichigo) (omnibus) 2
  ('b8bf604e-886a-418c-ad4d-99a3470fb41b', 'standard', 21, '9798888774106', '2026-12-22', null, null, 'imported'), -- Orient 21
  ('875aaf1f-b926-4fba-9d25-bad5d7cf34be', 'standard', 1, '9798895611845', '2025-10-07', null, null, 'imported'), -- Our Dining Table: Seconds, Please! 1
  ('875aaf1f-b926-4fba-9d25-bad5d7cf34be', 'standard', 2, '9798897653539', '2026-05-19', null, null, 'imported'), -- Our Dining Table: Seconds, Please! 2
  ('68e7226b-3719-44ae-bdbf-a4e964743147', 'omnibus', 1, '9781685793197', '2022-12-06', 1, 2, 'imported'), -- Our Torsos Align: Human x Monster Love (omnibus) 1
  ('b30ee4af-1b1d-4e40-9068-476300c87a92', 'standard', 24, '9798897656356', '2027-06-29', null, null, 'imported'), -- Pandora In The Crimson Shell: Ghost Urn 24
  ('08d20a2f-650a-494d-bb6d-e914c9006d4e', 'standard', 1, '9798902093732', '2027-03-09', null, null, 'imported'), -- Pendulum: Kemonohito Omegaverse 1
  ('99987237-af02-4bc3-bba8-5c14d0f92955', 'standard', 1, '9781642757576', '2019-12-03', null, null, 'imported'), -- PENGUINDRUM 1
  ('99987237-af02-4bc3-bba8-5c14d0f92955', 'standard', 2, '9781645052227', '2020-03-10', null, null, 'imported'), -- PENGUINDRUM 2
  ('99987237-af02-4bc3-bba8-5c14d0f92955', 'standard', 3, '9781645055099', '2020-11-24', null, null, 'imported'), -- PENGUINDRUM 3
  ('d3460b33-5a20-4ed3-ab4e-756dc36e82ec', 'collector', 3, '9798893734324', '2025-08-05', null, null, 'imported'), -- Pet Shop of Horrors (collector) 3
  ('d3460b33-5a20-4ed3-ab4e-756dc36e82ec', 'collector', 4, '9798893734331', '2025-11-11', null, null, 'imported'), -- Pet Shop of Horrors (collector) 4
  ('d3460b33-5a20-4ed3-ab4e-756dc36e82ec', 'collector', 5, '9798893734348', '2026-02-03', null, null, 'imported'), -- Pet Shop of Horrors (collector) 5
  ('d3460b33-5a20-4ed3-ab4e-756dc36e82ec', 'collector', 6, '9798893734355', '2026-05-05', null, null, 'imported'), -- Pet Shop of Horrors (collector) 6
  ('d3460b33-5a20-4ed3-ab4e-756dc36e82ec', 'collector', 7, '9798895613931', '2026-08-11', null, null, 'imported'), -- Pet Shop of Horrors (collector) 7
  ('ecf345b7-5006-4f3b-8455-8ac3c81f5a07', 'standard', 6, '9798902090076', '2027-04-20', null, null, 'imported'), -- Plus-Sized Elf: Second Helping! 6
  ('323e83c1-300c-44b4-b45e-7683a5b142f8', 'collector', 1, '9781685793340', '2023-01-24', null, null, 'imported'), -- Polar Bear Café (collector) 1
  ('323e83c1-300c-44b4-b45e-7683a5b142f8', 'collector', 3, '9781685799045', '2023-10-03', null, null, 'imported'), -- Polar Bear Café (collector) 3
  ('323e83c1-300c-44b4-b45e-7683a5b142f8', 'collector', 4, '9781685799052', '2024-03-12', null, null, 'imported'), -- Polar Bear Café (collector) 4
  ('038e96f4-ede9-4b0f-9905-a0bbc8744f52', 'standard', 3, '9781638586104', '2023-02-28', null, null, 'imported'), -- Pompo: The Cinéphile 3
  ('cea1e6b3-f5fd-4d25-a5e0-7564dfb9c5a1', 'standard', 13, '9798897653553', '2026-09-01', null, null, 'imported'), -- Precarious Woman Executive Miss Black General 13
  ('6a161300-7aae-43e1-9149-5b00d8b162af', 'standard', 2, '9781939130778', '2015-02-10', null, null, 'imported'), -- Prophecy 2
  ('d020ae48-13bb-4f27-a09c-59d75e177c34', 'standard', 7, '9798902090083', '2027-06-08', null, null, 'imported'), -- Punch Drunk Love 7
  ('2a7adcba-4d4b-4d94-b952-dd2523c21093', 'omnibus', 3, '9798897659326', '2027-03-09', 5, 6, 'imported'), -- Puniru is a Kawaii Slime (omnibus) 3
  ('22092b72-4f4e-40fc-99d3-af82f6f7be88', 'standard', 5, '9798900740003', '2026-11-17', null, null, 'imported'), -- Pupposites Attract 5
  ('73a87dd4-aed7-4efe-bb4c-3e59751b71a6', 'standard', 1, '9781638585619', '2023-06-13', null, null, 'imported'), -- Qualia the Purple 1
  ('ddbc6207-3284-42ee-bdc1-5da573ab7557', 'standard', 7, '9798898632250', '2026-11-24', null, null, 'imported'), -- Re-Living My Life with a Boyfriend Who Doesn't Remember Me 7
  ('90ba0a64-3d19-4a8e-b8b2-9892cc843cb9', 'standard', 11, '9798893731651', '2025-06-10', null, null, 'imported'), -- Re:Monster 11
  ('90ba0a64-3d19-4a8e-b8b2-9892cc843cb9', 'standard', 12, '9798895612378', '2026-01-06', null, null, 'imported'), -- Re:Monster 12
  ('90ba0a64-3d19-4a8e-b8b2-9892cc843cb9', 'standard', 13, '9798897653560', '2026-09-08', null, null, 'imported'), -- Re:Monster 13
  ('90ba0a64-3d19-4a8e-b8b2-9892cc843cb9', 'standard', 14, '9798898634124', '2027-06-08', null, null, 'imported'), -- Re:Monster 14
  ('b2897cfd-548b-4dc9-af02-2213eb338500', 'standard', 4, '9798898632267', '2026-12-08', null, null, 'imported'), -- Rebel Hero: I Will Use My Skills to Control the Scheming Princess’s Heart and Body 4
  ('fd349d1e-0fcb-4a0a-be4d-7b84293d04bb', 'standard', 10, '9798902090120', '2027-05-18', null, null, 'imported'), -- Reborn as a Barrier Master 10
  ('d7813039-dc8d-41e1-ba23-7c8e316eef88', 'standard', 4, '9781638587859', '2022-12-06', null, null, 'imported'), -- Reborn as a Space Mercenary: I Woke Up Piloting the Strongest Starship! 4
  ('d7813039-dc8d-41e1-ba23-7c8e316eef88', 'standard', 12, '9798902095309', '2027-05-25', null, null, 'imported'), -- Reborn as a Space Mercenary: I Woke Up Piloting the Strongest Starship! 12
  ('c8707fbe-ffe9-4adf-8dde-4b51c089a00f', 'standard', 3, '9798902090137', '2027-05-18', null, null, 'imported'), -- Reborn as an Aristocratic Scoundrel, I Broke the Game and Mastered Magic Beyond Limits! 3
  ('16f8959c-c5b0-4b40-b7ae-40dd2b76090f', 'standard', 3, '9798891600904', '2025-04-01', null, null, 'imported'), -- Reborn Rich 3
  ('16f8959c-c5b0-4b40-b7ae-40dd2b76090f', 'standard', 4, '9798891609839', '2025-10-14', null, null, 'imported'), -- Reborn Rich 4
  ('d23603a4-2ab2-4ff6-92c0-729f2cf5ff2f', 'standard', 19, '9798902090168', '2027-04-13', null, null, 'imported'), -- Reincarnated as a Sword 19
  ('c67bb7ea-225c-4433-9bcc-494ff54e90b8', 'standard', 3, '9798891605152', '2024-12-10', null, null, 'imported'), -- Reincarnated Into a Game as the Hero’s Friend: Running the Kingdom Behind the Scenes 3
  ('175e6cc4-6b47-4082-b591-ec6fe3a7e78c', 'standard', 1, '9781648276767', '2021-11-23', null, null, 'imported'), -- Restart wa Tadaima no Ato de 1
  ('d8aea44d-e76c-4379-bc12-eeb3588d25a4', 'standard', 3, '9798893739855', '2026-06-23', null, null, 'imported'), -- Ripples in the River 3
  ('d8aea44d-e76c-4379-bc12-eeb3588d25a4', 'standard', 4, '9798895613955', '2026-12-01', null, null, 'imported'), -- Ripples in the River 4
  ('d8aea44d-e76c-4379-bc12-eeb3588d25a4', 'standard', 5, '9798897656387', '2027-03-30', null, null, 'imported'), -- Ripples in the River 5
  ('d8aea44d-e76c-4379-bc12-eeb3588d25a4', 'standard', 6, '9798902090199', '2027-06-29', null, null, 'imported'), -- Ripples in the River 6
  ('cabdd7e6-1b09-42b8-8e72-360bc0e7ad0b', 'standard', 1, '9781647291839', '2023-06-27', null, null, 'imported'), -- River's Edge 1
  ('ae6dd784-e6e2-4a19-8f32-2908a47e5c26', 'standard', 4, '9798888775776', '2026-05-12', null, null, 'imported'), -- Roar: A Star in the Abyss 4
  ('3528f3ca-fdaf-4158-b0bb-f52cc73e9263', 'standard', 1, '9781648275982', '2021-12-07', null, null, 'imported'), -- Robo Sapiens: Tales of Tomorrow 1
  ('ace8ab6a-3e63-46be-bfb9-3e407229007e', 'standard', 1, '9781648270710', '2021-03-30', null, null, 'imported'), -- ROLL OVER AND DIE: I Will Fight for an Ordinary Life with My Love and Cursed Sword! 1
  ('ace8ab6a-3e63-46be-bfb9-3e407229007e', 'standard', 3, '9781648279003', '2023-02-28', null, null, 'imported'), -- ROLL OVER AND DIE: I Will Fight for an Ordinary Life with My Love and Cursed Sword! 3
  ('ace8ab6a-3e63-46be-bfb9-3e407229007e', 'standard', 4, '9781648272493', '2023-09-19', null, null, 'imported'), -- ROLL OVER AND DIE: I Will Fight for an Ordinary Life with My Love and Cursed Sword! 4
  ('ace8ab6a-3e63-46be-bfb9-3e407229007e', 'standard', 5, '9798888433799', '2024-04-30', null, null, 'imported'), -- ROLL OVER AND DIE: I Will Fight for an Ordinary Life with My Love and Cursed Sword! 5
  ('ace8ab6a-3e63-46be-bfb9-3e407229007e', 'standard', 8, '9798898632335', '2027-01-19', null, null, 'imported'), -- ROLL OVER AND DIE: I Will Fight for an Ordinary Life with My Love and Cursed Sword! 8
  ('2f6cf6e0-095f-485c-bc01-0562d1087f17', 'standard', 1, '9798895615416', '2026-01-13', null, null, 'imported'), -- Romelia War Chronicle: The Count's Daughter Rallies an Army in the Wake of Mankind’s Victory 1
  ('2f6cf6e0-095f-485c-bc01-0562d1087f17', 'standard', 2, '9798895615423', '2026-04-28', null, null, 'imported'), -- Romelia War Chronicle: The Count's Daughter Rallies an Army in the Wake of Mankind’s Victory 2
  ('2f6cf6e0-095f-485c-bc01-0562d1087f17', 'standard', 3, '9798895615430', '2026-08-11', null, null, 'imported'), -- Romelia War Chronicle: The Count's Daughter Rallies an Army in the Wake of Mankind’s Victory 3
  ('2f6cf6e0-095f-485c-bc01-0562d1087f17', 'standard', 4, '9798895615447', '2026-12-08', null, null, 'imported'), -- Romelia War Chronicle: The Count's Daughter Rallies an Army in the Wake of Mankind’s Victory 4
  ('2f6cf6e0-095f-485c-bc01-0562d1087f17', 'standard', 5, '9798898633264', '2027-04-06', null, null, 'imported'), -- Romelia War Chronicle: The Count's Daughter Rallies an Army in the Wake of Mankind’s Victory 5
  ('02c7937c-481e-4ef6-a256-a28e7068e0da', 'standard', 1, '9798895619476', '2026-03-10', null, null, 'imported'), -- Sadouka Danshi no Nouko Ecchi na Otemae: Gokujou na Yubizukai de Dekai Sarechaou 1
  ('ede79cce-39d6-4581-9fae-5fea0d7cb6f0', 'standard', 12, '9798898632526', '2027-04-06', null, null, 'imported'), -- Saikyou no Shienshoku [Wajutsushi] de aru Ore wa Sekai Saikyou Clan o Shitagaeru 12
  ('b57754d5-c09e-46ce-a9a0-7b43c466e955', 'standard', 1, '9781645052999', '2020-09-15', null, null, 'imported'), -- Sazan & Comet Girl 1
  ('1e614a96-094b-45ba-b02b-1f937f6d58a8', 'standard', 1, '9798893733105', '2025-10-14', null, null, 'imported'), -- Sensei’s Mail-Order Food 1
  ('2c533ab5-9c98-4f5d-8afb-3060d3d2485e', 'standard', 24, '9798895617755', '2026-12-01', null, null, 'imported'), -- Servamp 24
  ('966b7736-5c1c-4eff-b2df-4dd20c7b6207', 'standard', 14, '9798897653607', '2026-05-19', null, null, 'imported'), -- She Professed Herself Pupil of the Wise Man 14
  ('966b7736-5c1c-4eff-b2df-4dd20c7b6207', 'standard', 15, '9798902090243', '2027-03-23', null, null, 'imported'), -- She Professed Herself Pupil of the Wise Man 15
  ('d78d800c-d975-47b4-9f06-7975fe961587', 'standard', 3, '9798888775493', '2026-01-20', null, null, 'imported'), -- Sheeta's Little Big World 3
  ('ce2fd3ba-c169-4fe3-819e-579c8e5d2e87', 'standard', 6, '9798888779910', '2027-01-19', null, null, 'imported'), -- Sheltering Eaves 6
  ('f42c174c-a967-41ba-9522-020c7bb2833b', 'standard', 6, '9798898632359', '2027-01-05', null, null, 'imported'), -- She’s the Strongest Bride, But I’m Stronger in Night Battles: A Harem Chronicle of Advancing Through Cunning Tactics 6
  ('0ba3a0f5-7537-47de-8509-ef2c8e726d42', 'standard', 1, '9781647292751', '2023-11-07', null, null, 'imported'), -- Shojo Koi. - Shojo no Shouko-san 1
  ('0ba3a0f5-7537-47de-8509-ef2c8e726d42', 'standard', 2, '9781647292768', '2024-02-06', null, null, 'imported'), -- Shojo Koi. - Shojo no Shouko-san 2
  ('0ba3a0f5-7537-47de-8509-ef2c8e726d42', 'standard', 3, '9781647293284', '2024-05-14', null, null, 'imported'), -- Shojo Koi. - Shojo no Shouko-san 3
  ('0ba3a0f5-7537-47de-8509-ef2c8e726d42', 'standard', 4, '9781647293598', '2024-09-10', null, null, 'imported'), -- Shojo Koi. - Shojo no Shouko-san 4
  ('61b9e020-e0d0-44bf-b215-4544ea8ca65e', 'standard', 1, '9781626923218', '2016-05-03', null, null, 'imported'), -- Shomin Sample: I Was Abducted by an Elite All-Girls School as a Sample Commoner 1
  ('61b9e020-e0d0-44bf-b215-4544ea8ca65e', 'standard', 3, '9781626923553', '2016-11-08', null, null, 'imported'), -- Shomin Sample: I Was Abducted by an Elite All-Girls School as a Sample Commoner 3
  ('a4154db3-1363-46aa-87db-0f319673258a', 'standard', 3, '9798888779903', '2027-01-05', null, null, 'imported'), -- Shugo Chara! Jewel Joker 3
  ('47bc1946-be55-4f52-9456-a16d05580da4', 'omnibus', 1, '9798893733969', '2025-06-17', null, null, 'manual'), -- SHWD (omnibus) 1
  ('be36d88e-5922-48e0-bb04-ae60256b33de', 'standard', 15, '9798902090250', '2027-05-04', null, null, 'imported'), -- Skeleton Knight in Another World 15
  ('659a4dfe-90a7-4a7c-8161-3c8576e2b01d', 'standard', 1, '9798898634971', '2026-12-22', null, null, 'imported'), -- Sleeping Dead 1
  ('0b9f1790-8ac5-4a67-afc3-17b6da9e9984', 'standard', 1, '9781647295585', '2026-07-21', null, null, 'imported'), -- Smells Like Green Spirit 1
  ('09db09cc-1f2e-46e3-bf5f-e85296fc2885', 'standard', 6, '9798897653621', '2026-05-26', null, null, 'imported'), -- Soara and the House of Monsters 6
  ('09db09cc-1f2e-46e3-bf5f-e85296fc2885', 'standard', 7, '9798902090274', '2027-05-25', null, null, 'imported'), -- Soara and the House of Monsters 7
  ('33c63065-160a-4bcd-991c-f04aee60c8d5', 'standard', 8, '9798898636609', '2027-03-16', null, null, 'imported'), -- Someone's Girlfriend 8
  ('b965927a-a4aa-4eb1-ba0c-9ceaadacf284', 'deluxe', 2, '9781638587491', '2022-12-06', null, null, 'imported'), -- SPRIGGAN (deluxe) 2
  ('b965927a-a4aa-4eb1-ba0c-9ceaadacf284', 'deluxe', 3, '9781638589174', '2023-02-28', null, null, 'imported'), -- SPRIGGAN (deluxe) 3
  ('b965927a-a4aa-4eb1-ba0c-9ceaadacf284', 'deluxe', 4, '9781685795276', '2023-06-27', null, null, 'imported'), -- SPRIGGAN (deluxe) 4
  ('755e1d6a-a821-4c4e-8382-c5896986c492', 'omnibus', 1, '9781934876831', '2010-09-28', null, null, 'manual'), -- Strawberry Panic (omnibus) 1
  ('755e1d6a-a821-4c4e-8382-c5896986c492', 'standard', 2, '9781933164892', '2008-03-18', null, null, 'imported'), -- Strawberry Panic 2
  ('3f1d095b-c076-4144-8ca7-925db1c8e077', 'standard', 10, '9798888436752', '2024-07-30', null, null, 'imported'), -- Sundome!! Milky Way 10
  ('0c155c9c-5512-4fe8-9193-81db61995312', 'standard', 10, '9798898631567', '2027-03-30', null, null, 'imported'), -- Survival in Another World with My Mistress! 10
  ('4b67c874-b046-4014-a644-0c359106f5c1', 'standard', 1, '9781632369703', '2020-02-25', null, null, 'imported'), -- Sweat and Soap 1
  ('4b67c874-b046-4014-a644-0c359106f5c1', 'standard', 2, '9781632369710', '2020-04-03', null, null, 'imported'), -- Sweat and Soap 2
  ('4b67c874-b046-4014-a644-0c359106f5c1', 'standard', 3, '9781646510054', '2020-08-18', null, null, 'imported'), -- Sweat and Soap 3
  ('4b67c874-b046-4014-a644-0c359106f5c1', 'standard', 5, '9781646510726', '2021-01-05', null, null, 'imported'), -- Sweat and Soap 5
  ('4b67c874-b046-4014-a644-0c359106f5c1', 'standard', 6, '9781646510733', '2021-06-01', null, null, 'imported'), -- Sweat and Soap 6
  ('4b67c874-b046-4014-a644-0c359106f5c1', 'standard', 7, '9781646511662', '2021-07-27', null, null, 'imported'), -- Sweat and Soap 7
  ('4b67c874-b046-4014-a644-0c359106f5c1', 'standard', 8, '9781646511679', '2021-08-31', null, null, 'imported'), -- Sweat and Soap 8
  ('edaba534-2622-44e5-8fdf-dd74988118ac', 'standard', 3, '9798888430217', '2023-10-03', null, null, 'imported'), -- Sword of the Demon Hunter: Kijin Gentosho 3
  ('edaba534-2622-44e5-8fdf-dd74988118ac', 'standard', 4, '9798888433843', '2024-03-19', null, null, 'imported'), -- Sword of the Demon Hunter: Kijin Gentosho 4
  ('edaba534-2622-44e5-8fdf-dd74988118ac', 'standard', 6, '9798891606616', '2025-02-04', null, null, 'imported'), -- Sword of the Demon Hunter: Kijin Gentosho 6
  ('edaba534-2622-44e5-8fdf-dd74988118ac', 'standard', 7, '9798893733297', '2025-09-16', null, null, 'imported'), -- Sword of the Demon Hunter: Kijin Gentosho 7
  ('edaba534-2622-44e5-8fdf-dd74988118ac', 'standard', 9, '9798897653638', '2026-07-07', null, null, 'imported'), -- Sword of the Demon Hunter: Kijin Gentosho 9
  ('edaba534-2622-44e5-8fdf-dd74988118ac', 'standard', 10, '9798898632397', '2027-07-06', null, null, 'imported'), -- Sword of the Demon Hunter: Kijin Gentosho 10
  ('c262dba1-f324-4fd8-b0ed-36d443289873', 'standard', 1, '9798902098997', '2027-06-08', null, null, 'imported'), -- Synchronicity Obsession 1
  ('4c419008-1292-4fe5-bab2-52c1507ffcde', 'standard', 6, '9798897656417', '2027-01-26', null, null, 'imported'), -- Tamamori’s Fantasies Never Stop! 6
  ('4c419008-1292-4fe5-bab2-52c1507ffcde', 'standard', 7, '9798897656424', '2027-05-25', null, null, 'imported'), -- Tamamori’s Fantasies Never Stop! 7
  ('b957bd8f-be95-40af-8f85-938c69245439', 'standard', 3, '9798895615263', '2026-07-14', null, null, 'imported'), -- Tease Me Harder: A Sweet and Kinky Romance 3
  ('b957bd8f-be95-40af-8f85-938c69245439', 'standard', 4, '9798895615270', '2026-11-10', null, null, 'imported'), -- Tease Me Harder: A Sweet and Kinky Romance 4
  ('b957bd8f-be95-40af-8f85-938c69245439', 'standard', 5, '9798897656431', '2027-02-02', null, null, 'imported'), -- Tease Me Harder: A Sweet and Kinky Romance 5
  ('b957bd8f-be95-40af-8f85-938c69245439', 'standard', 6, '9798897656448', '2027-06-15', null, null, 'imported'), -- Tease Me Harder: A Sweet and Kinky Romance 6
  ('dc872751-bdcf-4c28-8c9e-73f2e3e3da35', 'standard', 1, '9798893732801', '2025-04-08', null, null, 'imported'), -- Tensei Shitara Maou-sama ni Dekiai Saremashita 1
  ('dc872751-bdcf-4c28-8c9e-73f2e3e3da35', 'standard', 2, '9798893733303', '2025-07-15', null, null, 'imported'), -- Tensei Shitara Maou-sama ni Dekiai Saremashita 2
  ('dc872751-bdcf-4c28-8c9e-73f2e3e3da35', 'standard', 3, '9798893737301', '2025-11-11', null, null, 'imported'), -- Tensei Shitara Maou-sama ni Dekiai Saremashita 3
  ('dc872751-bdcf-4c28-8c9e-73f2e3e3da35', 'standard', 4, '9798893737318', '2026-03-17', null, null, 'imported'), -- Tensei Shitara Maou-sama ni Dekiai Saremashita 4
  ('587c21a4-8fb2-4d6a-ae0a-a127a71e5ce3', 'standard', 1, '9781632363732', '2016-08-16', null, null, 'imported'), -- That Wolf-Boy Is Mine! 1
  ('587c21a4-8fb2-4d6a-ae0a-a127a71e5ce3', 'standard', 2, '9781632363749', '2016-11-01', null, null, 'imported'), -- That Wolf-Boy Is Mine! 2
  ('587c21a4-8fb2-4d6a-ae0a-a127a71e5ce3', 'standard', 3, '9781632363756', '2017-01-10', null, null, 'imported'), -- That Wolf-Boy Is Mine! 3
  ('587c21a4-8fb2-4d6a-ae0a-a127a71e5ce3', 'standard', 4, '9781632364036', '2017-03-21', null, null, 'imported'), -- That Wolf-Boy Is Mine! 4
  ('8536cf83-01c2-4d34-9550-fb1cd040968e', 'standard', 24, '9798898630935', '2027-04-27', null, null, 'imported'), -- The Ancient Magus' Bride 24
  ('f6d4a4f2-ecfb-4e40-a3cb-d643fcfa6d61', 'standard', 3, '9798898634070', '2027-02-09', null, null, 'imported'), -- The Babe at My Back Has Her Eye on Me. I'm Done For. 3
  ('f6d4a4f2-ecfb-4e40-a3cb-d643fcfa6d61', 'standard', 4, '9798902090335', '2027-08-03', null, null, 'imported'), -- The Babe at My Back Has Her Eye on Me. I'm Done For. 4
  ('3ea776ae-0b20-414d-9cf5-33b187e8121c', 'standard', 8, '9798895614082', '2026-11-10', null, null, 'imported'), -- The Barbarian’s Bride 8
  ('3ea776ae-0b20-414d-9cf5-33b187e8121c', 'standard', 9, '9798897656479', '2027-03-02', null, null, 'imported'), -- The Barbarian’s Bride 9
  ('6a869653-ad58-4180-ac35-eb6a37973464', 'standard', 7, '9798895617199', '2027-05-04', null, null, 'imported'), -- The Case Files of Jeweler Richard 7
  ('91e1e48d-57ef-427e-aff4-b8e7df39a6c0', 'standard', 1, '9781645058373', '2021-01-26', null, null, 'imported'), -- The Conditions of Paradise: Azure Dreams 1
  ('5b585646-f549-4cf4-918d-a6c30d0d96e3', 'named:The Carp on the Chopping Block Jumps Twice', 1, '9781642757606', '2020-02-11', null, null, 'imported'), -- The Cornered Mouse Dreams of Cheese (The Carp on the Chopping Block Jumps Twice) 1
  ('037c21cd-9672-478a-a33a-e10e0fb3ea05', 'standard', 8, '9798898632427', '2027-01-12', null, null, 'imported'), -- The Cursed Sword Master’s Harem Life: By the Sword, For the Sword 8
  ('52bbab27-14fd-4d87-a61c-c9cdc8d6d89d', 'standard', 3, '9798897652846', '2026-12-15', null, null, 'imported'), -- The Delinquent and the Transfer Student 3
  ('b08941bd-3392-4bd7-a31e-45247f706998', 'standard', 14, '9798897653669', '2026-10-27', null, null, 'imported'), -- The Dungeon of Black Company 14
  ('8b91636a-b38e-49bc-8555-aea897477180', 'standard', 15, '9798902090427', '2027-03-23', null, null, 'imported'), -- The Eccentric Doctor of the Moon Flower Kingdom 15
  ('52b6e58e-f023-4346-ba80-812e41dddc46', 'standard', 7, '9798902090434', '2027-03-16', null, null, 'imported'), -- The Elf Sisters Can’t Wait for the Night 7
  ('6f3c8279-c89e-441f-b555-4040b4965d01', 'standard', 4, '9798888433904', '2026-07-28', null, null, 'imported'), -- The Evil Secret Society of Cats 4
  ('41ff1fd9-4439-442f-818f-edca4ee8a175', 'deluxe', 3, '9781632364234', '2017-02-21', null, null, 'imported'), -- The Ghost in the Shell (deluxe) 3
  ('41ff1fd9-4439-442f-818f-edca4ee8a175', 'named:Human-Error Processor', 1, '9781935429968', '2012-09-25', null, null, 'imported'), -- The Ghost in the Shell (Human-Error Processor) 1
  ('41ff1fd9-4439-442f-818f-edca4ee8a175', 'standard', 2, '9781935429036', '2010-08-10', null, null, 'imported'), -- The Ghost in the Shell 2
  ('36bb9f2a-3340-4216-960e-301b8347c4de', 'deluxe', 1, '9781638581901', '2022-08-02', 1, 3, 'imported'), -- The Girl From the Other Side: Siúil, a Rún (deluxe) 1
  ('36bb9f2a-3340-4216-960e-301b8347c4de', 'deluxe', 2, '9781638583820', '2022-10-11', 4, 6, 'imported'), -- The Girl From the Other Side: Siúil, a Rún (deluxe) 2
  ('36bb9f2a-3340-4216-960e-301b8347c4de', 'deluxe', 3, '9781638588092', '2023-04-25', 7, 9, 'imported'), -- The Girl From the Other Side: Siúil, a Rún (deluxe) 3
  ('36bb9f2a-3340-4216-960e-301b8347c4de', 'deluxe', 4, '9781685794538', '2023-09-26', 10, 11, 'imported'), -- The Girl From the Other Side: Siúil, a Rún (deluxe) 4
  ('57927c63-4a71-4563-9576-ff158d39784e', 'standard', 8, '9798898632465', '2027-01-26', null, null, 'imported'), -- The Great Snake’s Bride 8
  ('0899dfe4-fef6-48d7-8bc2-a42a3c65802a', 'standard', 1, '9798895610909', '2025-09-16', null, null, 'imported'), -- The Handsome Catboy Wants to be His Pet 1
  ('182ddf4d-97e8-41ba-8d18-663670ae6eea', 'standard', 16, '9781646514380', '2022-09-06', null, null, 'imported'), -- The Heroic Legend of Arslan 16
  ('182ddf4d-97e8-41ba-8d18-663670ae6eea', 'standard', 23, '9798888778944', '2026-09-08', null, null, 'imported'), -- The Heroic Legend of Arslan 23
  ('703ca9d7-ced6-41be-9485-2577293b1756', 'standard', 24, '9798898633912', '2027-04-13', null, null, 'imported'), -- The Ideal Sponger Life 24
  ('11e54b89-aa35-42f9-a86a-71f04099e3a8', 'standard', 1, '9781648274282', '2021-07-13', null, null, 'imported'), -- The Invincible Shovel 1
  ('11e54b89-aa35-42f9-a86a-71f04099e3a8', 'standard', 2, '9781648274459', '2021-11-16', null, null, 'imported'), -- The Invincible Shovel 2
  ('2b94ff1a-34c1-464b-9e06-2a37bf241eb6', 'standard', 8, '9798898632472', '2026-12-22', null, null, 'imported'), -- The Invisible Man and His Soon-to-Be Wife 8
  ('2b94ff1a-34c1-464b-9e06-2a37bf241eb6', 'standard', 9, '9798902090489', '2027-06-22', null, null, 'imported'), -- The Invisible Man and His Soon-to-Be Wife 9
  ('0faaaf9e-895b-405c-9158-2bc5d09f08f9', 'standard', 13, '9798897651238', '2026-10-13', null, null, 'imported'), -- The Kingdoms of Ruin 13
  ('0faaaf9e-895b-405c-9158-2bc5d09f08f9', 'standard', 14, '9798902090496', '2027-04-13', null, null, 'imported'), -- The Kingdoms of Ruin 14
  ('fb26f4c4-0b45-4412-b3c3-c7dc8dfb0a78', 'standard', 7, '9798898632489', '2027-03-02', null, null, 'imported'), -- The Lady Knight and the Beast-Eared Child 7
  ('ab85a8ff-9d08-4a3d-b411-2f3008f6da67', 'standard', 13, '9798902090526', '2027-07-27', null, null, 'imported'), -- The Masterful Cat Is Depressed Again Today 13
  ('52f14a63-554b-45f2-86f1-257cb85c04be', 'standard', 1, '9798905684609', '2027-10-19', null, null, 'imported'), -- The Mercenary Bomber Explodes All Cheaters 1
  ('3424b6b2-99ed-426a-b06c-92fad8cbf8c9', 'standard', 2, '9798897658947', '2026-11-10', null, null, 'imported'), -- The Oblivious Girl and the Maidenly Man 2
  ('3424b6b2-99ed-426a-b06c-92fad8cbf8c9', 'standard', 3, '9798902090540', '2027-04-20', null, null, 'imported'), -- The Oblivious Girl and the Maidenly Man 3
  ('fc6cb7ba-9f8a-477f-9e43-833853064b3a', 'standard', 3, '9798895619971', '2026-05-19', null, null, 'imported'), -- The Princess I Loved in My Past Life is Now a Middle-Aged Dad 3
  ('1f1511a6-940b-4ec7-9139-3f8edbc8cdd1', 'standard', 2, '9798897654598', '2026-10-27', null, null, 'imported'), -- The Scum Laugh 2
  ('d97b7709-b2ee-4899-b992-acbe26b718a0', 'omnibus', 8, '9781646516032', '2023-02-07', 22, 24, 'imported'), -- The Seven Deadly Sins (omnibus) 8
  ('d97b7709-b2ee-4899-b992-acbe26b718a0', 'omnibus', 9, '9781646517251', '2023-03-21', 25, 27, 'imported'), -- The Seven Deadly Sins (omnibus) 9
  ('d97b7709-b2ee-4899-b992-acbe26b718a0', 'omnibus', 10, '9781646517268', '2023-06-13', 28, 30, 'imported'), -- The Seven Deadly Sins (omnibus) 10
  ('d97b7709-b2ee-4899-b992-acbe26b718a0', 'omnibus', 11, '9781646517275', '2023-08-15', 31, 33, 'imported'), -- The Seven Deadly Sins (omnibus) 11
  ('d97b7709-b2ee-4899-b992-acbe26b718a0', 'omnibus', 12, '9781646519088', '2023-10-17', 34, 36, 'imported'), -- The Seven Deadly Sins (omnibus) 12
  ('d97b7709-b2ee-4899-b992-acbe26b718a0', 'omnibus', 13, '9781646519095', '2023-12-19', 37, 39, 'imported'), -- The Seven Deadly Sins (omnibus) 13
  ('d97b7709-b2ee-4899-b992-acbe26b718a0', 'omnibus', 14, '9798888774267', '2025-01-14', 40, 41, 'imported'), -- The Seven Deadly Sins (omnibus) 14
  ('9abadd2e-d42c-4530-9d6c-e2e468ff9aa6', 'standard', 24, '9798888779736', '2026-12-29', null, null, 'imported'), -- The Seven Deadly Sins: Four Knights of the Apocalypse 24
  ('b99a87ce-c902-42dd-bdd6-92342b9807a0', 'standard', 6, '9798897659463', '2026-12-01', null, null, 'imported'), -- The Skull Dragon's Precious Daughter 6
  ('58bff247-2839-4438-95f0-17a3f5b8416b', 'standard', 1, '9781638586401', '2022-10-04', null, null, 'imported'), -- The Summer You Were There 1
  ('58bff247-2839-4438-95f0-17a3f5b8416b', 'standard', 2, '9781638587798', '2022-12-13', null, null, 'imported'), -- The Summer You Were There 2
  ('58bff247-2839-4438-95f0-17a3f5b8416b', 'standard', 3, '9781685795818', '2023-06-13', null, null, 'imported'), -- The Summer You Were There 3
  ('58bff247-2839-4438-95f0-17a3f5b8416b', 'standard', 4, '9781685799595', '2024-01-23', null, null, 'imported'), -- The Summer You Were There 4
  ('58bff247-2839-4438-95f0-17a3f5b8416b', 'standard', 5, '9798888436738', '2024-07-30', null, null, 'imported'), -- The Summer You Were There 5
  ('58bff247-2839-4438-95f0-17a3f5b8416b', 'standard', 6, '9798891606678', '2025-01-28', null, null, 'imported'), -- The Summer You Were There 6
  ('ca384c71-904c-4525-bf3a-2ef2e6e8b6bd', 'standard', 1, '9798902091073', '2027-01-26', null, null, 'imported'), -- The Tomorrow I Want to See with Kako: A Time-Loop Romantic Comedy 1
  ('ca384c71-904c-4525-bf3a-2ef2e6e8b6bd', 'standard', 2, '9798902091080', '2027-05-04', null, null, 'imported'), -- The Tomorrow I Want to See with Kako: A Time-Loop Romantic Comedy 2
  ('14b4a13e-9141-4512-b54e-e289a425fee2', 'standard', 8, '9798898632588', '2027-04-27', null, null, 'imported'), -- The Too-Perfect Saint: Tossed Aside by My Fiancé and Sold To Another Kingdom 8
  ('2ceb02f1-3670-4cb2-a4f5-0d2d070b8fd6', 'standard', 1, '9781939130013', '2013-07-30', null, null, 'imported'), -- The Twin Knights 1
  ('71f78f78-8941-495a-bda5-fb1bb79c9b86', 'standard', 7, '9798895619483', '2026-08-18', null, null, 'imported'), -- The Valiant Must Fall 7
  ('71f78f78-8941-495a-bda5-fb1bb79c9b86', 'standard', 8, '9798898632595', '2027-01-26', null, null, 'imported'), -- The Valiant Must Fall 8
  ('71f78f78-8941-495a-bda5-fb1bb79c9b86', 'standard', 9, '9798902090649', '2027-06-29', null, null, 'imported'), -- The Valiant Must Fall 9
  ('a9567821-07a9-4472-ad80-5260b6d42bc5', 'standard', 9, '9798902090663', '2027-08-31', null, null, 'imported'), -- The Weakest Tamer Began a Journey to Pick Up Trash 9
  ('9e9279d4-2ebf-4ef6-b0e5-52e952c82bf9', 'standard', 9, '9798902090670', '2027-04-06', null, null, 'imported'), -- The World's Fastest Level Up 9
  ('1f796a46-9d70-4213-b00c-bc2f73e60d55', 'standard', 4, '9798902090700', '2027-04-27', null, null, 'imported'), -- They Are Still Being Shaken This Morning 4
  ('6ce95cf3-931a-43f7-8195-7174cc9fc0c5', 'standard', 21, '9798897656578', '2027-02-16', null, null, 'imported'), -- This is Screwed Up, but I Was Reincarnated as a GIRL in Another World! 21
  ('6ce95cf3-931a-43f7-8195-7174cc9fc0c5', 'standard', 22, '9798897656585', '2027-06-08', null, null, 'imported'), -- This is Screwed Up, but I Was Reincarnated as a GIRL in Another World! 22
  ('d1e65745-34b4-4594-b58f-dd46f72e9e45', 'standard', 1, '9798902095255', '2027-03-23', null, null, 'imported'), -- This Time Around, My Lovesick Hero Will Keep Me Alive… If I’m Lucky 1
  ('41daeb91-0495-45c9-918a-9fd248e2ec2d', 'standard', 1, '9781638586869', '2022-11-08', null, null, 'imported'), -- Though I Am an Inept Villainess: Tale of the Butterfly-Rat Body Swap in the Maiden Court 1
  ('41daeb91-0495-45c9-918a-9fd248e2ec2d', 'standard', 3, '9781685795825', '2023-06-20', null, null, 'imported'), -- Though I Am an Inept Villainess: Tale of the Butterfly-Rat Body Swap in the Maiden Court 3
  ('41daeb91-0495-45c9-918a-9fd248e2ec2d', 'standard', 4, '9798888430750', '2023-12-26', null, null, 'imported'), -- Though I Am an Inept Villainess: Tale of the Butterfly-Rat Body Swap in the Maiden Court 4
  ('41daeb91-0495-45c9-918a-9fd248e2ec2d', 'standard', 5, '9798888437704', '2024-05-21', null, null, 'imported'), -- Though I Am an Inept Villainess: Tale of the Butterfly-Rat Body Swap in the Maiden Court 5
  ('41daeb91-0495-45c9-918a-9fd248e2ec2d', 'standard', 6, '9798891606708', '2024-12-17', null, null, 'imported'), -- Though I Am an Inept Villainess: Tale of the Butterfly-Rat Body Swap in the Maiden Court 6
  ('41daeb91-0495-45c9-918a-9fd248e2ec2d', 'standard', 10, '9798898632649', '2027-02-09', null, null, 'imported'), -- Though I Am an Inept Villainess: Tale of the Butterfly-Rat Body Swap in the Maiden Court 10
  ('f6433ed7-6502-4fc5-8b65-ae15d0827e77', 'standard', 3, '9798891609327', '2025-04-22', null, null, 'imported'), -- Tiger and Dragon 3
  ('f6433ed7-6502-4fc5-8b65-ae15d0827e77', 'standard', 4, '9798893731040', '2025-08-19', null, null, 'imported'), -- Tiger and Dragon 4
  ('b92c2a01-00cb-4e69-9c54-4c351e26e23a', 'named:Brilliant Full Color Edition', 1, '9798893731811', '2025-07-01', 1, 2, 'imported'), -- Tokyo Revengers (Brilliant Full Color Edition) 1
  ('b92c2a01-00cb-4e69-9c54-4c351e26e23a', 'named:Brilliant Full Color Edition', 2, '9798893735413', '2025-10-28', 3, 4, 'imported'), -- Tokyo Revengers (Brilliant Full Color Edition) 2
  ('b92c2a01-00cb-4e69-9c54-4c351e26e23a', 'named:Noble Exclusive Edition', 1, '9781685793395', '2022-07-26', 1, 2, 'imported'), -- Tokyo Revengers (Noble Exclusive Edition) 1
  ('97491c4a-6d54-4c41-9bcc-5721104634df', 'standard', 12, '9798888770757', '2024-03-26', null, null, 'imported'), -- Toppu GP 12
  ('97491c4a-6d54-4c41-9bcc-5721104634df', 'standard', 13, '9798888773284', '2025-01-28', null, null, 'imported'), -- Toppu GP 13
  ('97491c4a-6d54-4c41-9bcc-5721104634df', 'standard', 14, '9798888775417', '2026-04-28', null, null, 'imported'), -- Toppu GP 14
  ('72c8a88f-5985-48c7-8717-7ca28778e51b', 'standard', 1, '9798902098973', '2027-05-18', null, null, 'imported'), -- Tosca no Inu 1
  ('b6b2f5ce-1481-491b-a775-a61372a46894', 'omnibus', 1, '9798893733952', '2025-07-22', null, null, 'manual'), -- Tough Love at the Office (omnibus) 1
  ('e85b64a2-ac92-46c9-a94e-fae6bf3dde7c', 'standard', 6, '9781647296483', '2026-11-24', null, null, 'imported'), -- Tower Dungeon 6
  ('7ed6e51b-9a82-417b-b421-37d149f3a7bc', 'standard', 13, '9798895612255', '2025-11-18', null, null, 'imported'), -- Trapped in a Dating Sim: The World of Otome Games is Tough for Mobs 13
  ('85ebbbc7-ce13-4776-bc21-c17fddc2b5ef', 'standard', 10, '9798888779644', '2026-12-22', null, null, 'imported'), -- Tune In to the Midnight Heart 10
  ('e24ab135-50c8-4bab-a8f1-e575db3bf67a', 'standard', 1, '9798905681509', '2027-08-24', null, null, 'imported'), -- Twinkling Secrets Told Us Tonight Is the Night 1
  ('594cd70d-0ff1-4ceb-870c-fdd01d527bc3', 'standard', 1, '9798893734065', '2025-07-22', null, null, 'imported'), -- Two Guys at the Vet Clinic 1
  ('064a3814-dcec-4fcf-880b-2bc2374b8dda', 'standard', 1, '9781647295806', '2026-05-05', null, null, 'imported'), -- Voices in the Sea Foam 1
  ('c40e41b9-9b9b-4b26-8cfc-29c8f6333fec', 'omnibus', 1, '9781626923348', '2017-07-04', 1, 2, 'imported'), -- Wadanohara and the Great Blue Sea (omnibus) 1
  ('cabd2871-e480-4a5f-91db-7fc97c96baff', 'standard', 1, '9798893734706', '2025-08-05', null, null, 'imported'), -- Werewolves Going Crazy Over Me 1
  ('cabd2871-e480-4a5f-91db-7fc97c96baff', 'standard', 2, '9798893737936', '2025-12-16', null, null, 'imported'), -- Werewolves Going Crazy Over Me 2
  ('069a4be0-bb11-43cd-b3da-97e5c34fc42c', 'standard', 5, '9798895614204', '2026-09-22', null, null, 'imported'), -- What It Means to Be You 5
  ('e8b31c36-f133-49c5-b457-d2772c7944f3', 'standard', 1, '9781647295721', '2026-05-26', null, null, 'imported'), -- Wicked Spot 1
  ('4342894a-977d-4b89-8517-33819c8bbb53', 'standard', 1, '9798897657452', '2026-06-16', null, null, 'imported'), -- Wild Love: A BL Guide to the Animal Kingdom 1
  ('3ca2675f-51ea-481b-96d7-ca17e894e5e9', 'standard', 1, '9798905685217', '2027-10-12', null, null, 'imported'), -- Will You Take a Bath With Me? 1
  ('e0e08a71-68f5-414a-8c61-c5f516ffc22b', 'omnibus', 1, '9781626920224', '2013-07-16', 1, 2, 'imported'), -- Witch Hunter (omnibus) 1
  ('e0e08a71-68f5-414a-8c61-c5f516ffc22b', 'omnibus', 2, '9781626920231', '2013-07-16', 3, 4, 'imported'), -- Witch Hunter (omnibus) 2
  ('e0e08a71-68f5-414a-8c61-c5f516ffc22b', 'omnibus', 3, '9781626920248', '2013-10-15', 5, 6, 'imported'), -- Witch Hunter (omnibus) 3
  ('e0e08a71-68f5-414a-8c61-c5f516ffc22b', 'omnibus', 4, '9781626920255', '2013-11-26', 7, 8, 'imported'), -- Witch Hunter (omnibus) 4
  ('e0e08a71-68f5-414a-8c61-c5f516ffc22b', 'omnibus', 5, '9781937867775', '2014-03-18', 9, 10, 'imported'), -- Witch Hunter (omnibus) 5
  ('e0e08a71-68f5-414a-8c61-c5f516ffc22b', 'omnibus', 6, '9781626920095', '2014-08-05', 11, 12, 'imported'), -- Witch Hunter (omnibus) 6
  ('e0e08a71-68f5-414a-8c61-c5f516ffc22b', 'omnibus', 7, '9781626920873', '2014-12-16', 13, 14, 'imported'), -- Witch Hunter (omnibus) 7
  ('e0e08a71-68f5-414a-8c61-c5f516ffc22b', 'omnibus', 8, '9781626923003', '2015-11-24', 15, 16, 'imported'), -- Witch Hunter (omnibus) 8
  ('e0e08a71-68f5-414a-8c61-c5f516ffc22b', 'omnibus', 9, '9781626922624', '2016-10-25', 17, 18, 'imported'), -- Witch Hunter (omnibus) 9
  ('f204784b-38d7-4649-8d87-b89ce34f6660', 'standard', 5, '9798898632724', '2027-06-29', null, null, 'imported'), -- World End Solte 5
  ('21d09fd0-89b7-477b-b639-f1e13495916a', 'standard', 5, '9781612625874', '2027-02-02', null, null, 'imported'), -- xxxHOLiC Rei 5
  ('8561d3e2-8612-4853-9b97-9a6c63984223', 'standard', 17, '9798897656646', '2027-05-04', null, null, 'imported'), -- Yakuza Reincarnation 17
  ('fbf6c5b4-5a90-45b4-b862-1457bae861be', 'standard', 1, '9798898634841', '2026-12-01', null, null, 'imported'), -- Yoichi & Tsugumo 1
  ('fbf6c5b4-5a90-45b4-b862-1457bae861be', 'standard', 2, '9798898634858', '2027-03-23', null, null, 'imported'), -- Yoichi & Tsugumo 2
  ('d2d892cc-6bd8-48b0-b9cc-751aa83ee30a', 'deluxe', 2, '9781638585459', '2023-05-23', null, null, 'imported'), -- Yokohama Kaidashi Kikou (deluxe) 2
  ('d2d892cc-6bd8-48b0-b9cc-751aa83ee30a', 'deluxe', 4, '9781638585473', '2024-02-27', null, null, 'imported'), -- Yokohama Kaidashi Kikou (deluxe) 4
  ('d2d892cc-6bd8-48b0-b9cc-751aa83ee30a', 'deluxe', 5, '9781638585480', '2024-08-06', null, null, 'imported'), -- Yokohama Kaidashi Kikou (deluxe) 5
  ('02aef0d9-ee16-42c2-9cab-36b40d7a6d93', 'standard', 5, '9798893738278', '2026-04-28', null, null, 'imported'), -- Yonoi Tsukihiko's Happy Hell 5
  ('02aef0d9-ee16-42c2-9cab-36b40d7a6d93', 'standard', 6, '9798895617816', '2026-08-18', null, null, 'imported'), -- Yonoi Tsukihiko's Happy Hell 6
  ('02aef0d9-ee16-42c2-9cab-36b40d7a6d93', 'standard', 7, '9798897655540', '2027-01-19', null, null, 'imported'), -- Yonoi Tsukihiko's Happy Hell 7
  ('02aef0d9-ee16-42c2-9cab-36b40d7a6d93', 'standard', 8, '9798902090885', '2027-05-25', null, null, 'imported'), -- Yonoi Tsukihiko's Happy Hell 8
  ('3a256c67-cf66-4f65-96a6-7a1147e91c8f', 'standard', 1, '9798888775202', '2025-12-23', null, null, 'imported'), -- You're All Mine Tonight 1
  ('6dd5444c-be66-4b8e-aeb4-86914f60e172', 'standard', 11, '9798902090908', '2027-06-22', null, null, 'imported'), -- Young Ladies Don’t Play Fighting Games 11
  ('64bd035c-3ba9-4b44-931d-f87a6c0bffed', 'omnibus', 1, '9781935934868', '2012-03-13', 1, 2, 'imported'), -- Young Miss Holmes (omnibus) 1
  ('64bd035c-3ba9-4b44-931d-f87a6c0bffed', 'omnibus', 2, '9781935934943', '2012-11-13', 3, 4, 'imported'), -- Young Miss Holmes (omnibus) 2
  ('64bd035c-3ba9-4b44-931d-f87a6c0bffed', 'omnibus', 3, '9781937867423', '2013-09-03', 5, 7, 'imported'), -- Young Miss Holmes (omnibus) 3
  ('b7a8379b-2dc0-4761-9fe0-dfca931f031f', 'standard', 7, '9798888776582', '2026-12-08', null, null, 'imported'), -- Yuki to Sumi (UNOHANA Miyuki) 7
  ('bd699dc7-15d8-490b-af75-4b82180d147f', 'omnibus', 1, '9781934876077', '2013-05-07', 1, 3, 'imported'), -- Zero's Familiar (omnibus) 1
  ('bd699dc7-15d8-490b-af75-4b82180d147f', 'omnibus', 2, '9781937867676', '2013-09-03', 4, 5, 'imported'), -- Zero's Familiar (omnibus) 2
  ('bd699dc7-15d8-490b-af75-4b82180d147f', 'omnibus', 3, '9781937867881', '2014-01-07', 6, 7, 'imported'); -- Zero's Familiar (omnibus) 3
-- Left out: a book saved in the meantime, or one the ISBN check turned down for that series.
delete from pub_books b
where exists (select 1 from public.volumes o where o.isbn = b.isbn)
   or not exists (select 1 from public.series s where s.id = b.series_id)
   or exists (select 1 from public.isbn_checks c where c.series_id = b.series_id and c.isbn = b.isbn and c.verdict = 'refused');
update public.volumes v
set isbn = b.isbn, source = case when v.source = 'manual' then 'manual' else b.source end, cover_url = null, cover_checked_at = null,
    release_date = coalesce(b.released, v.release_date), date_approximate = case when b.released is null then v.date_approximate else false end,
    covers_from = coalesce(v.covers_from, b.cfrom), covers_to = coalesce(v.covers_to, b.cto)
from pub_books b
where v.series_id = b.series_id and v.edition = b.edition and v.number = b.number and v.isbn is null;
insert into public.volumes (series_id, edition, number, isbn, release_date, covers_from, covers_to, source)
select series_id, edition, number, isbn, released, cfrom, cto, source from pub_books
on conflict (series_id, number, edition) do nothing;
drop table pub_books;
