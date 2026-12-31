-- Gaps against three publishers' own sites (Frank approved the list, 31 Dec 2026): 93 books for 45 series already
-- here, 12 Yen Press series with 26 books, and 35 Kodansha series out that were only ever sold as ebooks (all 290
-- volume pages show a digital edition and no print one). ISBNs, numbers and dates are from the publishers' pages.
-- A collected book is 'manual' with no range, so it marks no single volumes. What is removed or renamed is copied
-- first to admin.publisher_gaps_20261231. Readers' marks aren't touched. Safe to run again.
create temp table pg_books (series_id uuid, edition text, number int, isbn text, released date, source text);
insert into pg_books values
  ('9a288f47-565a-4be7-b84d-da2914ed1326'::uuid, 'standard', 1, '9798855425697', '2026-10-27', 'imported'), -- -N 1
  ('f67201a0-c901-43a8-9e6a-7f189c845ba4', 'omnibus', 1, '9798855414417', '2026-05-26', 'manual'), -- Kuro 1
  ('bce764f0-b22c-41f3-a8ac-5ab3cf175e33', 'omnibus', 1, '9798855444520', '2026-12-29', 'manual'), -- In Such a Small World 1
  ('bfe9dce4-22f8-44dc-934c-7e0eb603e7dd', 'omnibus', 1, '9798855420630', '2026-12-15', 'manual'), -- Non and Akari 1
  ('b8e2771f-ab99-4c5d-9101-4b102e1b71b5', 'omnibus', 1, '9798855432947', '2027-03-23', 'manual'), -- Planarian Humans 1
  ('ed0ecccb-fabf-4dec-89d0-9552e1a1ee68', 'omnibus', 1, '9798855429053', '2026-09-22', 'manual'), -- Three Days of Happiness 1
  ('40f02c65-2790-4c88-ac73-f393301eb8d8', 'standard', 1, '9798855439779', '2027-05-25', 'imported'), -- Bungo Stray Dogs: The Untold Origins of the Detective Agency 1
  ('bed8ad8a-078a-4292-baae-7062c3006b70', 'standard', 1, '9780316334853', '2014-12-16', 'imported'), -- High School DxD: Asia & Koneko's Secret Contract!? 1
  ('aadb506c-9db4-4062-b9fd-ddbebf7ca639', 'standard', 1, '9798855424836', '2026-05-26', 'imported'), -- Every Adventure Needs a Weapon! 1
  ('aadb506c-9db4-4062-b9fd-ddbebf7ca639', 'standard', 2, '9798855428766', '2027-04-27', 'imported'), -- Every Adventure Needs a Weapon! 2
  ('9d7d9a2e-61a4-40a2-90ef-950f77243eb0', 'standard', 1, '9781975379940', '2024-02-20', 'imported'), -- If the Villainess and Villain Met and Fell in Love 1
  ('9d7d9a2e-61a4-40a2-90ef-950f77243eb0', 'standard', 2, '9798855402032', '2024-11-26', 'imported'), -- If the Villainess and Villain Met and Fell in Love 2
  ('9d7d9a2e-61a4-40a2-90ef-950f77243eb0', 'standard', 3, '9798855413359', '2025-04-22', 'imported'), -- If the Villainess and Villain Met and Fell in Love 3
  ('9d7d9a2e-61a4-40a2-90ef-950f77243eb0', 'standard', 4, '9798855418231', '2025-09-23', 'imported'), -- If the Villainess and Villain Met and Fell in Love 4
  ('9d7d9a2e-61a4-40a2-90ef-950f77243eb0', 'standard', 5, '9798855427424', '2026-04-28', 'imported'), -- If the Villainess and Villain Met and Fell in Love 5
  ('9d7d9a2e-61a4-40a2-90ef-950f77243eb0', 'standard', 6, '9798855439489', '2027-05-25', 'imported'), -- If the Villainess and Villain Met and Fell in Love 6
  ('47395b46-fac8-41b9-918b-0f1f2d3dce23', 'standard', 1, '9781975379827', '2024-08-27', 'imported'), -- Riviere and the Land of Prayer 1
  ('47395b46-fac8-41b9-918b-0f1f2d3dce23', 'standard', 2, '9798855400632', '2025-02-18', 'imported'), -- Riviere and the Land of Prayer 2
  ('47395b46-fac8-41b9-918b-0f1f2d3dce23', 'standard', 3, '9798855413335', '2025-06-24', 'imported'), -- Riviere and the Land of Prayer 3
  ('f6447bd0-6d9e-47c9-8664-54d75ea63ce0', 'standard', 1, '9798855437911', '2026-06-23', 'imported'), -- Sentenced to Be a Hero: The Prison Records of Penal Hero Unit 9004 1
  ('f6447bd0-6d9e-47c9-8664-54d75ea63ce0', 'standard', 2, '9798855440188', '2026-09-22', 'imported'), -- Sentenced to Be a Hero: The Prison Records of Penal Hero Unit 9004 2
  ('3fadee9f-4f89-4621-87c1-3a1d1870dda9', 'standard', 1, '9798855440409', '2026-10-27', 'imported'), -- Fate Rewinder: All Great Achievements Require Time 1
  ('3fadee9f-4f89-4621-87c1-3a1d1870dda9', 'standard', 2, '9798855440423', '2027-01-26', 'imported'), -- Fate Rewinder: All Great Achievements Require Time 2
  ('3fadee9f-4f89-4621-87c1-3a1d1870dda9', 'standard', 3, '9798855440447', '2027-05-25', 'imported'), -- Fate Rewinder: All Great Achievements Require Time 3
  ('07ef5e50-1366-4993-9982-ab1517589697', 'standard', 1, '9798855404876', '2025-06-03', 'imported'), -- The Skeleton Enchanted by the Cursed Blade 1
  ('07ef5e50-1366-4993-9982-ab1517589697', 'standard', 2, '9798855404890', '2025-11-25', 'imported'), -- The Skeleton Enchanted by the Cursed Blade 2
  ('07ef5e50-1366-4993-9982-ab1517589697', 'standard', 3, '9798855404913', '2026-06-23', 'imported'), -- The Skeleton Enchanted by the Cursed Blade 3
  ('07ef5e50-1366-4993-9982-ab1517589697', 'standard', 4, '9798855404937', '2027-05-25', 'imported'), -- The Skeleton Enchanted by the Cursed Blade 4
  ('f73e5b7b-dca9-42df-86d2-a11ef8a0eb31', 'standard', 1, '9798855431568', '2027-03-23', 'imported'), -- The Summer Romance Bloomed from a Lie -squall- 1
  ('690b1749-1888-4620-974d-442193084297', 'standard', 1, '9798855401899', '2024-09-17', 'imported'), -- From Old Country Bumpkin to Master Swordsman 1
  ('690b1749-1888-4620-974d-442193084297', 'standard', 2, '9798855401912', '2025-01-21', 'imported'), -- From Old Country Bumpkin to Master Swordsman 2
  ('690b1749-1888-4620-974d-442193084297', 'standard', 3, '9798855401936', '2025-05-27', 'imported'), -- From Old Country Bumpkin to Master Swordsman 3
  ('690b1749-1888-4620-974d-442193084297', 'standard', 4, '9798855401950', '2025-10-28', 'imported'), -- From Old Country Bumpkin to Master Swordsman 4
  ('690b1749-1888-4620-974d-442193084297', 'standard', 5, '9798855415056', '2026-04-28', 'imported'), -- From Old Country Bumpkin to Master Swordsman 5
  ('690b1749-1888-4620-974d-442193084297', 'standard', 6, '9798855422498', '2026-09-22', 'imported'), -- From Old Country Bumpkin to Master Swordsman 6
  ('690b1749-1888-4620-974d-442193084297', 'standard', 7, '9798855425895', '2027-04-27', 'imported'), -- From Old Country Bumpkin to Master Swordsman 7
  ('69fe3a7c-e8f9-48d7-9691-ca022065c499', 'standard', 2, '9798855438451', '2026-11-24', 'imported'), -- Liste Rouge 2
  ('edb47f7d-0890-4f74-83c0-12845b8b00a1', 'standard', 2, '9798855447668', '2027-02-23', 'imported'), -- Mage of Leda 2
  ('302e3026-6e45-4255-a798-9fae052623f6', 'standard', 1, '9780316480611', '2018-02-06', 'imported'), -- Kemono Friends: Welcome to Japari Park 1
  ('fd4e0d7b-9920-48e0-9d9a-5d2651802ce7', 'named:New Edition', 1, '9798855419955', '2025-11-11', 'manual'), -- D.N.Angel 1
  ('fd4e0d7b-9920-48e0-9d9a-5d2651802ce7', 'named:New Edition', 2, '9798855419979', '2026-02-24', 'manual'), -- D.N.Angel 2
  ('fd4e0d7b-9920-48e0-9d9a-5d2651802ce7', 'named:New Edition', 3, '9798855419993', '2026-07-28', 'manual'), -- D.N.Angel 3
  ('fd4e0d7b-9920-48e0-9d9a-5d2651802ce7', 'named:New Edition', 4, '9798855420012', '2026-12-15', 'manual'), -- D.N.Angel 4
  ('fd4e0d7b-9920-48e0-9d9a-5d2651802ce7', 'named:New Edition', 5, '9798855420036', '2027-04-27', 'manual'), -- D.N.Angel 5
  ('24c25157-e35a-49d2-9a40-d8175f1f32db', 'collector', 1, '9798855426915', '2026-08-25', 'manual'), -- Girls' Last Tour 1
  ('24c25157-e35a-49d2-9a40-d8175f1f32db', 'collector', 2, '9798855426922', '2027-05-25', 'manual'), -- Girls' Last Tour 2
  ('d26492f2-e221-47f9-a4e1-153bca3170bb', 'named:Color Omnibus', 1, '9780316201049', '2011-11-22', 'manual'), -- Highschool of the Dead 1
  ('d26492f2-e221-47f9-a4e1-153bca3170bb', 'named:Color Omnibus', 2, '9780316250863', '2013-12-17', 'manual'), -- Highschool of the Dead 2
  ('013c574d-03ae-4f4f-9514-880e142ad794', 'omnibus', 1, '9781638588269', '2023-05-23', 'manual'), -- A Story of Seven Lives 1
  ('e2ab5f89-eec9-4677-97d0-2f96a6bfbad5', 'omnibus', 1, '9798898630768', '2026-10-20', 'manual'), -- Crow Hill: Don’t Be Shy!! 1
  ('86285f55-830a-4a8a-85a3-e87b837dfe03', 'named:Classic Collection', 1, '9781626928251', '2018-08-28', 'manual'), -- Cutie Honey 1
  ('37050745-0ff8-4379-a5f3-c5a26b6c6752', 'standard', 1, '9781685797027', '2023-05-23', 'imported'), -- Even Dogs Go to Other Worlds: Life in Another World with My Beloved Ho 1
  ('37050745-0ff8-4379-a5f3-c5a26b6c6752', 'standard', 2, '9798888430163', '2023-09-26', 'imported'), -- Even Dogs Go to Other Worlds: Life in Another World with My Beloved Ho 2
  ('37050745-0ff8-4379-a5f3-c5a26b6c6752', 'standard', 3, '9798888431191', '2024-01-23', 'imported'), -- Even Dogs Go to Other Worlds: Life in Another World with My Beloved Ho 3
  ('37050745-0ff8-4379-a5f3-c5a26b6c6752', 'standard', 4, '9798888438084', '2024-10-22', 'imported'), -- Even Dogs Go to Other Worlds: Life in Another World with My Beloved Ho 4
  ('37050745-0ff8-4379-a5f3-c5a26b6c6752', 'standard', 5, '9798893733273', '2025-07-08', 'imported'), -- Even Dogs Go to Other Worlds: Life in Another World with My Beloved Ho 5
  ('37050745-0ff8-4379-a5f3-c5a26b6c6752', 'standard', 6, '9798897653324', '2026-05-26', 'imported'), -- Even Dogs Go to Other Worlds: Life in Another World with My Beloved Ho 6
  ('37050745-0ff8-4379-a5f3-c5a26b6c6752', 'standard', 7, '9798898639228', '2027-06-08', 'imported'), -- Even Dogs Go to Other Worlds: Life in Another World with My Beloved Ho 7
  ('a3e37919-8f0d-4d20-8d09-4bb7fe6ed677', 'omnibus', 1, '9798891608801', '2025-02-18', 'manual'), -- Fate/Kaleid Liner Prisma Illya 1
  ('a811dfad-591b-4039-924b-3663070e1b46', 'named:New Edition', 1, '9798893738063', '2025-09-23', 'manual'), -- Go For It, Nakamura! 1
  ('a811dfad-591b-4039-924b-3663070e1b46', 'named:New Edition', 2, '9798893738070', '2026-01-06', 'manual'), -- Go For It, Nakamura! 2
  ('27fb64e0-6a80-4ba9-8b40-3e82077559ca', 'omnibus', 1, '9798891604902', '2024-09-24', 'manual'), -- Handsome Girl and Sheltered Girl 1
  ('3fca14e1-6dc7-4028-80b7-d5cf191496f7', 'standard', 1, '9798897654376', '2026-07-07', 'imported'), -- History of the Kingdom of Orcsen: How the Barbarian Orcish Nation Came 1
  ('3fca14e1-6dc7-4028-80b7-d5cf191496f7', 'standard', 2, '9798897654383', '2026-12-08', 'imported'), -- History of the Kingdom of Orcsen: How the Barbarian Orcish Nation Came 2
  ('3fca14e1-6dc7-4028-80b7-d5cf191496f7', 'standard', 3, '9798897656042', '2027-03-09', 'imported'), -- History of the Kingdom of Orcsen: How the Barbarian Orcish Nation Came 3
  ('6511041f-98ef-4438-b86c-dab32404a20c', 'omnibus', 1, '9781645054917', '2020-07-07', 'manual'), -- I Had That Same Dream Again 1
  ('af76de2b-2863-45a5-85b8-306cc474d24b', 'omnibus', 1, '9781642750324', '2019-01-22', 'manual'), -- I Want to Eat Your Pancreas 1
  ('8bf5dc69-a2de-4380-8565-728efd70bd57', 'omnibus', 1, '9781626924680', '2017-01-31', 'manual'), -- Kindred Spirits on the Roof 1
  ('d9609e0d-884f-4480-9c3a-c29a1a910cdb', 'named:Classic Manga Collection', 1, '9781648275630', '2021-12-21', 'manual'), -- Lupin the 3rd 1
  ('d9609e0d-884f-4480-9c3a-c29a1a910cdb', 'named:Classic Manga Collection', 2, '9781685797058', '2023-08-01', 'manual'), -- Lupin the 3rd 2
  ('3f6c691f-40e4-4a44-86a7-84ee3711b47b', 'standard', 1, '9798891602625', '2024-12-24', 'imported'), -- Our Sweet One-Room Apartment 1
  ('0e767a6b-5677-4a38-b06b-cc58f1ab724c', 'standard', 1, '9798898634827', '2026-12-01', 'imported'), -- Stranger: A BL Western 1
  ('74954051-a490-491f-9cd0-57f96ab7cc49', 'standard', 1, '9781626920286', '2014-02-18', 'imported'), -- Strike Witches: Maidens in the Sky 1
  ('74954051-a490-491f-9cd0-57f96ab7cc49', 'standard', 2, '9781626920293', '2014-04-01', 'imported'), -- Strike Witches: Maidens in the Sky 2
  ('f0c90d73-c616-4d4d-b512-5c940872bb39', 'standard', 2, '9781626920804', '2014-10-07', 'imported'), -- Strike Witches: 1937 Fuso Sea Incident 2
  ('9216ad5a-b283-48f8-ba05-d249201edd28', 'omnibus', 1, '9798888431900', '2023-08-08', 'manual'), -- Summer Ghost 1
  ('3f37ad74-7449-49a4-899f-499b1e43f542', 'standard', 1, '9781645059417', '2021-04-20', 'imported'), -- SUPER SENTAI: Himitsu Sentai Gorenger 1
  ('a815bfcb-9589-4a0f-8bc7-697eeeed531d', 'omnibus', 1, '9781648275975', '2022-01-25', 'manual'), -- The Girl I Want is so Handsome 1
  ('bb33e4ec-1e83-48b3-b44d-02b8009d63a2', 'standard', 1, '9798893731743', '2025-04-01', 'imported'), -- The Long Summer of August 31 1
  ('bb33e4ec-1e83-48b3-b44d-02b8009d63a2', 'standard', 2, '9798893731750', '2025-07-08', 'imported'), -- The Long Summer of August 31 2
  ('bb33e4ec-1e83-48b3-b44d-02b8009d63a2', 'standard', 3, '9798893735406', '2025-11-04', 'imported'), -- The Long Summer of August 31 3
  ('bb33e4ec-1e83-48b3-b44d-02b8009d63a2', 'standard', 4, '9798893737684', '2026-02-03', 'imported'), -- The Long Summer of August 31 4
  ('bb33e4ec-1e83-48b3-b44d-02b8009d63a2', 'standard', 5, '9798893739657', '2026-05-12', 'imported'), -- The Long Summer of August 31 5
  ('bb33e4ec-1e83-48b3-b44d-02b8009d63a2', 'standard', 6, '9798895614549', '2026-08-25', 'imported'), -- The Long Summer of August 31 6
  ('bb33e4ec-1e83-48b3-b44d-02b8009d63a2', 'standard', 7, '9798895619834', '2026-12-01', 'imported'), -- The Long Summer of August 31 7
  ('bb33e4ec-1e83-48b3-b44d-02b8009d63a2', 'standard', 8, '9798897656530', '2027-02-02', 'imported'), -- The Long Summer of August 31 8
  ('bb33e4ec-1e83-48b3-b44d-02b8009d63a2', 'standard', 9, '9798898630324', '2027-05-25', 'imported'), -- The Long Summer of August 31 9
  ('663157ea-c8ca-4d17-b159-6b7887129bb5', 'standard', 1, '9798898635473', '2027-01-26', 'imported'), -- The One-Eyed, One-Armed, One-Legged Sorcerer 1
  ('663157ea-c8ca-4d17-b159-6b7887129bb5', 'standard', 2, '9798898635480', '2027-05-11', 'imported'), -- The One-Eyed, One-Armed, One-Legged Sorcerer 2
  ('6a3ddc1d-44cc-459a-b9c3-28c8991b38bf', 'standard', 1, '9798898635497', '2027-02-23', 'imported'), -- Working as a Goddess in Another World! 1
  ('6a3ddc1d-44cc-459a-b9c3-28c8991b38bf', 'standard', 2, '9798902090854', '2027-06-29', 'imported'), -- Working as a Goddess in Another World! 2
  ('9feb143b-44ec-48aa-bec4-e6fc79ccb569', 'standard', 1, '9798898631024', '2026-09-22', 'imported'), -- Yuri Yuri Panic: A Case of Extreme Cuteness Has Occurred! 1
  ('9feb143b-44ec-48aa-bec4-e6fc79ccb569', 'standard', 2, '9798898632762', '2027-01-26', 'imported'); -- Yuri Yuri Panic: A Case of Extreme Cuteness Has Occurred! 2
create temp table pg_names (series_id uuid, title text);
insert into pg_names values
  ('9a288f47-565a-4be7-b84d-da2914ed1326', '-N'),
  ('f67201a0-c901-43a8-9e6a-7f189c845ba4', 'Kuro'),
  ('40f02c65-2790-4c88-ac73-f393301eb8d8', 'Bungo Stray Dogs: The Untold Origins of the Detective Agency'),
  ('bed8ad8a-078a-4292-baae-7062c3006b70', 'High School DxD: Asia & Koneko''s Secret Contract!?'),
  ('aadb506c-9db4-4062-b9fd-ddbebf7ca639', 'Every Adventure Needs a Weapon!'),
  ('9d7d9a2e-61a4-40a2-90ef-950f77243eb0', 'If the Villainess and Villain Met and Fell in Love'),
  ('47395b46-fac8-41b9-918b-0f1f2d3dce23', 'Riviere and the Land of Prayer'),
  ('3fadee9f-4f89-4621-87c1-3a1d1870dda9', 'Fate Rewinder: All Great Achievements Require Time'),
  ('f73e5b7b-dca9-42df-86d2-a11ef8a0eb31', 'The Summer Romance Bloomed from a Lie -squall-'),
  ('69fe3a7c-e8f9-48d7-9691-ca022065c499', 'Liste Rouge'),
  ('edb47f7d-0890-4f74-83c0-12845b8b00a1', 'Mage of Leda'),
  ('37050745-0ff8-4379-a5f3-c5a26b6c6752', 'Even Dogs Go to Other Worlds: Life in Another World with My Beloved Hound'),
  ('3fca14e1-6dc7-4028-80b7-d5cf191496f7', 'History of the Kingdom of Orcsen: How the Barbarian Orcish Nation Came to Burn Down the Peaceful Elfland'),
  ('8bf5dc69-a2de-4380-8565-728efd70bd57', 'Kindred Spirits on the Roof'),
  ('3f6c691f-40e4-4a44-86a7-84ee3711b47b', 'Our Sweet One-Room Apartment'),
  ('0e767a6b-5677-4a38-b06b-cc58f1ab724c', 'Stranger: A BL Western'),
  ('74954051-a490-491f-9cd0-57f96ab7cc49', 'Strike Witches: Maidens in the Sky'),
  ('3f37ad74-7449-49a4-899f-499b1e43f542', 'SUPER SENTAI: Himitsu Sentai Gorenger'),
  ('bb33e4ec-1e83-48b3-b44d-02b8009d63a2', 'The Long Summer of August 31'),
  ('663157ea-c8ca-4d17-b159-6b7887129bb5', 'The One-Eyed, One-Armed, One-Legged Sorcerer'),
  ('6a3ddc1d-44cc-459a-b9c3-28c8991b38bf', 'Working as a Goddess in Another World!'),
  ('9feb143b-44ec-48aa-bec4-e6fc79ccb569', 'Yuri Yuri Panic: A Case of Extreme Cuteness Has Occurred!');
create temp table pg_ebook_only (series_id uuid);
insert into pg_ebook_only values
  ('2f5401ca-9580-4a07-9a55-d894ca2e49a4'), -- 1122: For a Happy Marriage
  ('295513ac-c8d5-42ed-9417-0d984481332f'), -- A Couple of Cuckoos
  ('04a5b7f1-831a-46a2-8135-e0ef66c91e88'), -- A-Rank Party o Ridatsu Shita Ore wa, Moto Oshiego-tachi to Meikyuu Shinbu o Mezasu.
  ('d0dbed91-1cb7-40c4-b432-fa192bdb2a5b'), -- As the Gods Will
  ('955ecfd7-bea7-4f6a-a08c-f5515b66c0c4'), -- Bootsleg
  ('1bf827bf-f478-42a2-8217-56f901302bcd'), -- Boss Bride Days
  ('dff314e4-736c-42aa-8fad-91ef904bc44d'), -- Boss Wife
  ('c7dc5532-060d-403d-ba99-9be037aa5aa1'), -- Cells at Work and Friends!
  ('a78ba42c-29fc-4ebf-8c01-435646d8e0d3'), -- Cells at Work: Neo Bacteria!
  ('2e127ecb-329f-4556-a997-b8a6e0136176'), -- Cells at Work: Platelets!
  ('76a2a7c8-b3cb-46fe-b012-b79d300ce5af'), -- Cells NOT at Work!
  ('7e4f50ef-385c-4e6e-aded-08a41f2a8769'), -- Chihiro-kun Only Has Eyes For Me
  ('80f1df37-43ca-47b4-9dbf-842bfc93e253'), -- Dr. Ramune: Mysterious Disease Specialist
  ('2bd63e4e-0620-4ec9-b05d-9a0688b3c495'), -- Hakozume: Koban Joshi no Gyakushuu
  ('2f2d0f3d-4531-4294-b820-29ea54ae8b94'), -- How Do You Do, Koharu?
  ('5e2e697b-7537-421b-a882-725e5f042dcc'), -- I Fell in Love After School
  ('0c72abab-5010-4f38-8318-f0f31ebc07d1'), -- I Was Reincarnated with OP Invincibility, so I'll Beat 'em Up My Way as an Action-Adventurer
  ('2af6e7cc-f9f2-44a7-bc54-e41de2eccf19'), -- Mermaid Melody Pichi Pichi Pitch: Aqua
  ('1d4b6452-ae98-4f76-b763-ca1a97f9425c'), -- Messiah -CODE EDGE-
  ('31909fa5-9f14-4915-858a-3c4c90b4f73d'), -- My Master Has No Tail
  ('b0018e1f-f454-416b-aaca-f1fa9b15fc8d'), -- My Wonderful World
  ('467a5d1e-94c3-44b5-ae32-514c0021e6cb'), -- Peach Heaven
  ('54886835-cf25-44f7-b8cf-7c50f0a2841c'), -- Raised by the Demon Kings!
  ('f57b22ab-f451-436c-8eed-b92a84930ba8'), -- Rocopon
  ('57e1d9e0-14b3-419f-afb8-b65129977ba9'), -- Sayabito: Swords of Destiny
  ('260e330b-9aff-499e-bf42-49b18e13eb3f'), -- She, Her Camera and Her Seasons
  ('f1448c67-eaf9-4f42-b486-28c3dffa562b'), -- Such a Treacherous Piano Sonata
  ('8969b659-8f97-442a-a361-8db5284ca204'), -- Sugar Dog Life
  ('8029dbb1-8960-4a1d-8a70-9d245eb6b5e2'), -- That Time the Manga Editor Started a New Life in the Countryside
  ('0a5a016c-c6ae-4abe-96a2-aa19a57ec45d'), -- The Dawn of the Witch
  ('c99bd9a1-df5c-41cb-b0c9-18987709a765'), -- We're New at This
  ('d126ff30-ff6d-481e-b1f3-ba4b252a5257'), -- Will It Be the World or Her?
  ('59de82cd-afd1-45b4-b574-fb16c82f4b69'), -- With the Sheikh in His Harem
  ('0fea58f5-1b65-4e97-b552-48eb071eef76'), -- Yamaguchi-kun Isn't So Bad
  ('74fa594d-b957-4f01-8409-515690c87b8b'); -- Zatsuki: Make Me a Star
-- Only series that are here (an empty database gets nothing). One a reader has added since, or marked a book of, stays,
-- and so does one that has since got a paper book's ISBN.
delete from pg_books b where not exists (select 1 from public.series s where s.id = b.series_id);
delete from pg_names n where not exists (select 1 from public.series s where s.id = n.series_id);
delete from pg_ebook_only e where not exists (select 1 from public.series s where s.id = e.series_id)
  or exists (select 1 from public.user_series u where u.series_id = e.series_id)
  or exists (select 1 from public.volumes v where v.series_id = e.series_id and v.isbn is not null)
  or exists (select 1 from public.user_volumes u join public.volumes v on v.id = u.volume_id where v.series_id = e.series_id);

insert into admin.publisher_gaps_20261231 (id, series_row, volumes, titles, isbn_checks)
select s.id, to_jsonb(s),
  (select jsonb_agg(to_jsonb(v)) from public.volumes v where v.series_id = s.id),
  (select jsonb_agg(to_jsonb(t)) from public.series_titles t where t.series_id = s.id),
  (select jsonb_agg(to_jsonb(c)) from public.isbn_checks c where c.series_id = s.id)
from public.series s
where s.id in (select series_id from pg_books union select series_id from pg_names union select series_id from pg_ebook_only)
on conflict (id) do nothing;

-- 1. Books for series already here. Kemono Friends: the saved number isn't on Yen Press's site.
update public.volumes set isbn = null, cover_url = null, cover_path = null, cover_link = null, cover_copy = null, cover_copy_bytes = null, cover_checked_at = null
where series_id = '302e3026-6e45-4255-a798-9fae052623f6' and isbn = '9781975326159';
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, why, checked_by, rules)
select s.id, '9781975326159', 'standard', 1, 'refused', 'not on Yen Press''s site', 'person', 2 from public.series s where s.id = '302e3026-6e45-4255-a798-9fae052623f6'
on conflict (series_id, isbn) do update set verdict = excluded.verdict, why = excluded.why, checked_by = 'person', checked_at = now();
-- A book saved meanwhile (here or under another series) stays where it is.
delete from pg_books b where exists (select 1 from public.volumes o where o.isbn = b.isbn);
update public.volumes v set isbn = b.isbn, release_date = b.released, date_approximate = false,
  source = case when v.source = 'manual' then 'manual' else b.source end, cover_url = null, cover_checked_at = null
from pg_books b where v.series_id = b.series_id and v.edition = b.edition and v.number = b.number and v.isbn is null;
insert into public.volumes (series_id, edition, number, isbn, release_date, source)
select series_id, edition, number, isbn, released, source from pg_books
on conflict (series_id, number, edition) do nothing;
-- The publisher's own page names each book, so a later search can't swap it.
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, checked_by, rules)
select b.series_id, b.isbn, b.edition, b.number, 'confirmed', 'person', 2 from pg_books b
join public.volumes v on v.series_id = b.series_id and v.isbn = b.isbn
on conflict (series_id, isbn) do update set verdict = 'confirmed', why = null, checked_by = 'person', checked_at = now();
-- Fate/Kaleid Liner Prisma Illya was printed only as the one collection: its two empty volumes go.
delete from public.volumes v where v.series_id = 'a3e37919-8f0d-4d20-8d09-4bb7fe6ed677' and v.edition = 'standard' and v.number in (1, 2) and v.isbn is null
  and exists (select 1 from public.volumes o where o.isbn = '9798891608801' and o.series_id = v.series_id)
  and not exists (select 1 from public.user_volumes u where u.volume_id = v.id);

-- 2. The name on the US cover. The old one stays as another name, so a search still finds it.
insert into public.series_titles (series_id, title, normalized, lang)
select x.series_id, x.title, x.normalized, 'en' from (values
  ('9a288f47-565a-4be7-b84d-da2914ed1326'::uuid, '-N', 'n'),
  ('f67201a0-c901-43a8-9e6a-7f189c845ba4', 'Kuro', 'kuro'),
  ('40f02c65-2790-4c88-ac73-f393301eb8d8', 'Bungo Stray Dogs: The Untold Origins of the Detective Agency', 'bungo stray dogs the untold origins of the detective agency'),
  ('bed8ad8a-078a-4292-baae-7062c3006b70', 'High School DxD: Asia & Koneko''s Secret Contract!?', 'high school dxd asia and konekos secret contract'),
  ('bed8ad8a-078a-4292-baae-7062c3006b70', 'High School DxD: Asia & Koneko''s Secret Contract!?', 'high schol dxd asia and konekos secret contract'),
  ('aadb506c-9db4-4062-b9fd-ddbebf7ca639', 'Every Adventure Needs a Weapon!', 'every adventure needs a weapon'),
  ('9d7d9a2e-61a4-40a2-90ef-950f77243eb0', 'If the Villainess and Villain Met and Fell in Love', 'if the villainess and villain met and fell in love'),
  ('47395b46-fac8-41b9-918b-0f1f2d3dce23', 'Riviere and the Land of Prayer', 'riviere and the land of prayer'),
  ('3fadee9f-4f89-4621-87c1-3a1d1870dda9', 'Fate Rewinder: All Great Achievements Require Time', 'fate rewinder all great achievements require time'),
  ('f73e5b7b-dca9-42df-86d2-a11ef8a0eb31', 'The Summer Romance Bloomed from a Lie -squall-', 'the summer romance bloomed from a lie squall'),
  ('f73e5b7b-dca9-42df-86d2-a11ef8a0eb31', 'The Summer Romance Bloomed from a Lie -squall-', 'the summer romance blomed from a lie squall'),
  ('69fe3a7c-e8f9-48d7-9691-ca022065c499', 'Liste Rouge', 'liste rouge'),
  ('69fe3a7c-e8f9-48d7-9691-ca022065c499', 'Liste Rouge', 'liste roge'),
  ('edb47f7d-0890-4f74-83c0-12845b8b00a1', 'Mage of Leda', 'mage of leda'),
  ('37050745-0ff8-4379-a5f3-c5a26b6c6752', 'Even Dogs Go to Other Worlds: Life in Another World with My Beloved Hound', 'even dogs go to other worlds life in another world with my beloved hound'),
  ('37050745-0ff8-4379-a5f3-c5a26b6c6752', 'Even Dogs Go to Other Worlds: Life in Another World with My Beloved Hound', 'even dogs go to other worlds life in another world with my beloved hond'),
  ('3fca14e1-6dc7-4028-80b7-d5cf191496f7', 'History of the Kingdom of Orcsen: How the Barbarian Orcish Nation Came to Burn Down the Peaceful Elfland', 'history of the kingdom of orcsen how the barbarian orcish nation came to burn down the peaceful elfland'),
  ('8bf5dc69-a2de-4380-8565-728efd70bd57', 'Kindred Spirits on the Roof', 'kindred spirits on the roof'),
  ('8bf5dc69-a2de-4380-8565-728efd70bd57', 'Kindred Spirits on the Roof', 'kindred spirits on the rof'),
  ('3f6c691f-40e4-4a44-86a7-84ee3711b47b', 'Our Sweet One-Room Apartment', 'our sweet one room apartment'),
  ('3f6c691f-40e4-4a44-86a7-84ee3711b47b', 'Our Sweet One-Room Apartment', 'or sweet one rom apartment'),
  ('0e767a6b-5677-4a38-b06b-cc58f1ab724c', 'Stranger: A BL Western', 'stranger a bl western'),
  ('74954051-a490-491f-9cd0-57f96ab7cc49', 'Strike Witches: Maidens in the Sky', 'strike witches maidens in the sky'),
  ('3f37ad74-7449-49a4-899f-499b1e43f542', 'SUPER SENTAI: Himitsu Sentai Gorenger', 'super sentai himitsu sentai gorenger'),
  ('bb33e4ec-1e83-48b3-b44d-02b8009d63a2', 'The Long Summer of August 31', 'the long summer of august 31'),
  ('663157ea-c8ca-4d17-b159-6b7887129bb5', 'The One-Eyed, One-Armed, One-Legged Sorcerer', 'the one eyed one armed one legged sorcerer'),
  ('6a3ddc1d-44cc-459a-b9c3-28c8991b38bf', 'Working as a Goddess in Another World!', 'working as a goddess in another world'),
  ('9feb143b-44ec-48aa-bec4-e6fc79ccb569', 'Yuri Yuri Panic: A Case of Extreme Cuteness Has Occurred!', 'yuri yuri panic a case of extreme cuteness has occurred')
) x (series_id, title, normalized) join pg_names n on n.series_id = x.series_id
on conflict (series_id, normalized) do nothing;
update public.series s set title_display = n.title, title_english = n.title, updated_at = now() from pg_names n where s.id = n.series_id and s.title_display <> n.title;
-- Fate Rewinder was tied to the one-chapter original; the series Yen Press prints is AniList 144688.
update public.title_index set english_print = false where anilist_id = 144689;
update public.english_index set anilist_id = 144688 where mu_id = 63201632320 and anilist_id = 144689;
update public.series s set anilist_id = 144688, format = 'MANGA' where s.id = '3fadee9f-4f89-4621-87c1-3a1d1870dda9' and s.anilist_id = 144689
  and not exists (select 1 from public.series o where o.anilist_id = 144688);

-- 3. Yen Press series that weren't here under any name.
create temp table pg_new (k int, anilist_id int, title_display text, title_romaji text, title_native text, cover_url text, cover_color text, status text, format text, country text, genres text[], id uuid default gen_random_uuid());
insert into pg_new (k, anilist_id, title_display, title_romaji, title_native, cover_url, cover_color, status, format, country, genres) values
  (1, 155396, 'Alone Together in the Nurse’s Office', 'Hokenshitsu wa Futarikiri', '保健室はふたりきり', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/medium/bx155396-4WuC8iOQpP96.jpg', null, 'FINISHED', 'MANGA', 'JP', '{"Romance","Slice of Life"}'),
  (2, 180686, 'Chihaya Re:Start!', 'Chihaya Restart!', 'チハヤリスタート！', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/medium/bx180686-8voCyiPH2Mio.jpg', '#d6e450', 'RELEASING', 'MANGA', 'JP', '{"Drama","Sports"}'),
  (3, 186348, 'Exchange Parties with Anthropomorphic Figures', 'Ishu Kouryuukai', '異種交流会', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/medium/bx186348-vNMJxDfbj1Vg.jpg', null, 'FINISHED', 'MANGA', 'JP', '{}'),
  (4, 109017, 'Gushing over Magical Girls', 'Mahou Shoujo ni Akogarete', '魔法少女にあこがれて', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/medium/bx109017-bT3qVhgii0Xy.png', '#fff100', 'RELEASING', 'MANGA', 'JP', '{"Comedy","Ecchi","Mahou Shoujo","Slice of Life"}'),
  (5, 175172, 'Re:ZERO -Starting Life in Another World-, Chapter 5: The City of Water and the Ode on Heroes', 'Re:Zero kara Hajimeru Isekai Seikatsu: Dai-5 Shou - Mizu no Machi to Eiyuu no Uta', 'Re:ゼロから始める異世界生活 第五章 水の都と英雄の詩', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/medium/b175172-IKPQAVERtLTx.jpg', '#1aaed6', 'RELEASING', 'MANGA', 'JP', '{"Action","Adventure","Fantasy","Psychological","Thriller"}'),
  (6, 185744, 'Singularity Love: A Kenji Tsurubuchi Collection', 'Singularity Love', 'シンギュラリティ・ラブ', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/medium/bx185744-cZankyQXexWz.jpg', '#f1a15d', 'FINISHED', 'MANGA', 'JP', '{"Fantasy","Sci-Fi"}'),
  (7, 183801, 'Spice and Wolf Diner: Gourmet Exploration', 'Ookami to Koushinryoutei: Gourmet Tanbouki', '狼と香辛料亭　グルメ探訪記', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/medium/bx183801-pZEt3febc3iH.jpg', '#e4781a', 'FINISHED', 'MANGA', 'JP', '{"Adventure","Fantasy","Romance","Slice of Life"}'),
  (8, 159148, 'Spy Classroom 3rd Period: Forgetter', 'Spy Kyoushitsu 3-bu: Bouga', 'スパイ教室 3部 忘我', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/medium/bx159148-mSNXEjQ57opy.jpg', '#f1935d', 'FINISHED', 'MANGA', 'JP', '{"Action","Comedy","Drama"}'),
  (9, 187932, 'Spy Classroom 4th Period: Bonfire', 'Spy Kyoushitsu 4-bu: Ryouka', 'スパイ教室 4部 燎火', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/medium/bx187932-XWF7qTdCZ0ve.jpg', null, 'RELEASING', 'MANGA', 'JP', '{"Action","Comedy","Drama"}'),
  (10, 198000, 'The Heir to Amagiri Exorcisms', 'Haraiya Amagiri no Koukeisha', '祓屋天霧の後継者', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/medium/bx198000-Nkxh6HpB8CvT.jpg', '#d61a1a', 'FINISHED', 'MANGA', 'JP', '{"Action","Horror","Supernatural"}'),
  (11, 212138, 'Tokujo-chan: The Girls Who Brighten Your Day', 'Deatte Tokusuru Onnanoko Tokujo-chan', '出会って得する女の子 トクジョちゃん', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/medium/bx212138-QaY4eFsxWuoN.jpg', '#e4c90d', 'FINISHED', 'MANGA', 'JP', '{"Comedy","Romance","Slice of Life"}'),
  (12, 136510, 'What''s with the Bag, Kamiyama-san?', 'Kamiyama-san no Kamibukuro no Naka ni wa', '紙山さんの紙袋の中には', 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/medium/bx136510-RbaIKjTKjzsU.jpg', '#f1a135', 'FINISHED', 'MANGA', 'JP', '{"Comedy","Ecchi","Romance","Slice of Life"}');
create temp table pg_new_titles (k int, title text, normalized text, lang text);
insert into pg_new_titles values
  (1, 'Alone Together in the Nurse’s Office', 'alone together in the nurses office', 'en'),
  (1, 'Hokenshitsu wa Futarikiri', 'hokenshitsu wa futarikiri', 'romaji'),
  (1, '保健室はふたりきり', '保健室hafutarikiri', 'ja'),
  (1, 'Just The Two of Them in The Nurse''s Office', 'just the two of them in the nurses office', 'synonym'),
  (1, '妳我獨處的保健室', '妳我獨處的保健室', 'synonym'),
  (2, 'Chihaya Re:Start!', 'chihaya re start', 'en'),
  (2, 'Chihaya Restart!', 'chihaya restart', 'romaji'),
  (2, 'チハヤリスタート！', 'chihayarisutaato', 'ja'),
  (3, 'Exchange Parties with Anthropomorphic Figures', 'exchange parties with anthropomorphic figures', 'en'),
  (3, 'Ishu Kouryuukai', 'ishu kouryuukai', 'romaji'),
  (3, 'Ishu Kouryuukai', 'ishu koryukai', 'romaji'),
  (3, '異種交流会', '異種交流会', 'ja'),
  (4, 'Gushing over Magical Girls', 'gushing over magical girls', 'en'),
  (4, 'Mahou Shoujo ni Akogarete', 'mahou shoujo ni akogarete', 'romaji'),
  (4, 'Mahou Shoujo ni Akogarete', 'maho shojo ni akogarete', 'romaji'),
  (4, '魔法少女にあこがれて', '魔法少女niakogarete', 'ja'),
  (4, 'Looking up to Magical Girls', 'looking up to magical girls', 'synonym'),
  (4, 'Looking up to Magical Girls', 'loking up to magical girls', 'synonym'),
  (4, 'Mahoako', 'mahoako', 'synonym'),
  (4, 'I Admire Magical Girls, and...', 'i admire magical girls and', 'synonym'),
  (4, 'Le mie adorate maghette', 'le mie adorate maghette', 'synonym'),
  (4, '마법소녀를 동경해서', '마법소녀를 동경해서', 'synonym'),
  (5, 'Re:ZERO -Starting Life in Another World-, Chapter 5: The City of Water and the Ode on Heroes', 're zero starting life in another world chapter 5 the city of water and the ode on heroes', 'en'),
  (5, 'Re:Zero kara Hajimeru Isekai Seikatsu: Dai-5 Shou - Mizu no Machi to Eiyuu no Uta', 're zero kara hajimeru isekai seikatsu dai 5 shou mizu no machi to eiyuu no uta', 'romaji'),
  (5, 'Re:Zero kara Hajimeru Isekai Seikatsu: Dai-5 Shou - Mizu no Machi to Eiyuu no Uta', 're zero kara hajimeru isekai seikatsu dai 5 sho mizu no machi to eiyu no uta', 'romaji'),
  (5, 'Re:ゼロから始める異世界生活 第五章 水の都と英雄の詩', 're zerokara始meru異世界生活 第五章 水no都to英雄no詩', 'ja'),
  (6, 'Singularity Love: A Kenji Tsurubuchi Collection', 'singularity love a kenji tsurubuchi collection', 'en'),
  (6, 'Singularity Love', 'singularity love', 'romaji'),
  (6, 'シンギュラリティ・ラブ', 'shingyurariti rabu', 'ja'),
  (7, 'Spice and Wolf Diner: Gourmet Exploration', 'spice and wolf diner gourmet exploration', 'en'),
  (7, 'Spice and Wolf Diner: Gourmet Exploration', 'spice and wolf diner gormet exploration', 'en'),
  (7, 'Ookami to Koushinryoutei: Gourmet Tanbouki', 'ookami to koushinryoutei gourmet tanbouki', 'romaji'),
  (7, 'Ookami to Koushinryoutei: Gourmet Tanbouki', 'okami to koshinryotei gormet tanboki', 'romaji'),
  (7, '狼と香辛料亭　グルメ探訪記', '狼to香辛料亭 gurume探訪記', 'ja'),
  (7, 'Spice & Wolf Restaurant: Gourmet Exploration', 'spice and wolf restaurant gourmet exploration', 'synonym'),
  (7, 'Spice & Wolf Restaurant: Gourmet Exploration', 'spice and wolf restaurant gormet exploration', 'synonym'),
  (8, 'Spy Classroom 3rd Period: Forgetter', 'spy classroom 3rd period forgetter', 'en'),
  (8, 'Spy Classroom 3rd Period: Forgetter', 'spy classrom 3rd period forgetter', 'en'),
  (8, 'Spy Kyoushitsu 3-bu: Bouga', 'spy kyoushitsu 3 bu bouga', 'romaji'),
  (8, 'Spy Kyoushitsu 3-bu: Bouga', 'spy kyoshitsu 3 bu boga', 'romaji'),
  (8, 'スパイ教室 3部 忘我', 'supai教室 3部 忘我', 'ja'),
  (9, 'Spy Classroom 4th Period: Bonfire', 'spy classroom 4th period bonfire', 'en'),
  (9, 'Spy Classroom 4th Period: Bonfire', 'spy classrom 4th period bonfire', 'en'),
  (9, 'Spy Classroom 4th Period: Blazing Fire', 'spy classroom 4th period blazing fire', 'en'),
  (9, 'Spy Classroom 4th Period: Blazing Fire', 'spy classrom 4th period blazing fire', 'en'),
  (9, 'Spy Kyoushitsu 4-bu: Ryouka', 'spy kyoushitsu 4 bu ryouka', 'romaji'),
  (9, 'Spy Kyoushitsu 4-bu: Ryouka', 'spy kyoshitsu 4 bu ryoka', 'romaji'),
  (9, 'スパイ教室 4部 燎火', 'supai教室 4部 燎火', 'ja'),
  (10, 'The Heir to Amagiri Exorcisms', 'the heir to amagiri exorcisms', 'en'),
  (10, 'Haraiya Amagiri no Koukeisha', 'haraiya amagiri no koukeisha', 'romaji'),
  (10, 'Haraiya Amagiri no Koukeisha', 'haraiya amagiri no kokeisha', 'romaji'),
  (10, '祓屋天霧の後継者', '祓屋天霧no後継者', 'ja'),
  (11, 'Tokujo-chan: The Girls Who Brighten Your Day', 'tokujo chan the girls who brighten your day', 'en'),
  (11, 'Tokujo-chan: The Girls Who Brighten Your Day', 'tokujo chan the girls who brighten yor day', 'en'),
  (11, 'Deatte Tokusuru Onnanoko Tokujo-chan', 'deatte tokusuru onnanoko tokujo chan', 'romaji'),
  (11, '出会って得する女の子 トクジョちゃん', '出会tte得suru女no子 tokujochan', 'ja'),
  (12, 'What''s with the Bag, Kamiyama-san?', 'whats with the bag kamiyama san', 'en'),
  (12, 'Kamiyama-san no Kamibukuro no Naka ni wa', 'kamiyama san no kamibukuro no naka ni wa', 'romaji'),
  (12, '紙山さんの紙袋の中には', '紙山sanno紙袋no中niha', 'ja'),
  (12, 'What''s inside Kamiyama''s Paper Bag', 'whats inside kamiyamas paper bag', 'synonym'),
  (12, 'What''s Underneath Kamiyama''s Paper Bag', 'whats underneath kamiyamas paper bag', 'synonym');
create temp table pg_new_books (k int, number int, isbn text, released date);
insert into pg_new_books values
  (1, 1, '9798855438918', '2027-05-25'),
  (2, 1, '9798855437195', '2027-01-26'),
  (3, 1, '9798855426823', '2027-03-23'),
  (4, 1, '9781718339309', '2025-07-15'),
  (4, 2, '9781718339316', '2025-08-26'),
  (4, 3, '9781718339323', '2025-09-09'),
  (4, 4, '9781718339330', '2025-10-14'),
  (4, 5, '9781718339347', '2025-11-11'),
  (4, 6, '9781718339354', '2025-12-09'),
  (4, 7, '9781718339361', '2026-01-13'),
  (4, 8, '9781718339378', '2026-02-10'),
  (4, 9, '9781718339385', '2026-03-10'),
  (4, 10, '9781718339392', '2026-05-11'),
  (4, 11, '9781718339408', '2026-07-14'),
  (5, 1, '9798855431353', '2026-09-29'),
  (5, 2, '9798855448245', '2027-02-23'),
  (6, 1, '9798855426809', '2027-03-23'),
  (7, 1, '9798855441338', '2027-06-22'),
  (8, 1, '9798855402919', '2025-08-26'),
  (8, 2, '9798855402971', '2026-03-24'),
  (9, 1, '9798855430530', '2026-09-22'),
  (9, 2, '9798855430554', '2027-02-02'),
  (10, 1, '9798855440904', '2027-06-22'),
  (11, 1, '9798855432749', '2026-10-27'),
  (12, 1, '9781718332935', '2027-01-26'),
  (12, 2, '9781718332942', '2027-04-27');
-- Left out: a series that came in meanwhile, or whose book is already saved. An empty (test) database gets none.
delete from pg_new n where not exists (select 1 from public.series)
   or exists (select 1 from public.series s where s.anilist_id = n.anilist_id or lower(s.title_display) = lower(n.title_display))
   or exists (select 1 from pg_new_books b join public.volumes v on v.isbn = b.isbn where b.k = n.k);
insert into public.series (id, anilist_id, title_display, title_romaji, title_native, cover_url, cover_color, status, format, country, genres, title_english, publisher_en)
select id, anilist_id, title_display, title_romaji, title_native, cover_url, cover_color, status, format, country, genres, title_display, 'Yen Press' from pg_new;
insert into public.series_titles (series_id, title, normalized, lang)
select n.id, t.title, t.normalized, t.lang from pg_new_titles t join pg_new n using (k) on conflict (series_id, normalized) do nothing;
insert into public.volumes (series_id, edition, number, isbn, release_date, source)
select n.id, 'standard', b.number, b.isbn, b.released, 'imported' from pg_new_books b join pg_new n using (k);
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, checked_by, rules)
select n.id, b.isbn, 'standard', b.number, 'confirmed', 'person', 2 from pg_new_books b join pg_new n using (k) on conflict (series_id, isbn) do nothing;

-- 4. Only ever sold as ebooks: out, and kept from being added again (held stays through a recheck of the list).
create temp table pg_gone as select s.id, s.anilist_id, s.mangaupdates_id from pg_ebook_only e join public.series s on s.id = e.series_id;
update public.title_index t set english_print = false from pg_gone g where t.anilist_id = g.anilist_id;
update public.english_index e set print = false, print_proof = null, anilist_id = null, series_id = null, held = 'only sold as an ebook',
  matched_at = coalesce(e.matched_at, now()), added_at = coalesce(e.added_at, now()), add_note = 'removed: only sold as an ebook'
from pg_gone g where e.anilist_id = g.anilist_id or e.mu_id = g.mangaupdates_id or e.series_id = g.id;
delete from public.series s using pg_gone g where s.id = g.id;
drop table pg_books, pg_names, pg_ebook_only, pg_new, pg_new_titles, pg_new_books, pg_gone;
