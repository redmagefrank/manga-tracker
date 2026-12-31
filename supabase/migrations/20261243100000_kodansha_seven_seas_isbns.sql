-- Kodansha and Seven Seas volumes get their print book's ISBN and date, as the publisher's own page for that
-- volume gives them (Dec 31; the list is in the pull request). 50 were saved under another book's ISBN, mostly
-- the ebook's; 1162 had none. Rows are updated in place, so owned, read and wishlist marks stay. Books entered by
-- hand are left alone. The ISBN check looks at each one afterwards. Safe to run again.
drop table if exists pub_fix;
create temp table pub_fix (id uuid, wrong text, isbn text, released date);
insert into pub_fix values
  ('0a9956e3-eb2a-4200-bbd2-53902d20cf62', '9798905685408', '9798898636159', '2026-12-29'), -- A Couple Drifting in the Wind 1 (the ebook's)
  ('67c6fde2-8099-445f-b86c-04b7bc701189', '9798905687693', '9798902093374', '2027-02-09'), -- A Love Yet to Bloom 1 (the ebook's)
  ('69620caf-0674-4055-b421-9e2237e01035', '9798905685392', '9798895613481', '2027-01-26'), -- A Suitable Fetish 8 (the ebook's)
  ('702280e7-ba1c-4b4c-bf69-574fe2cf8df1', '9798898304089', '9781647296629', '2027-01-12'), -- Blaze of Flesh and Blood 1 (the ebook's)
  ('ccc96519-a6c3-4eb2-98d8-05b8cd217d8d', '9798905687495', '9798902090939', '2027-02-09'), -- Building a Monster Girl Harem with Forbidden Science 1 (the ebook's)
  ('df59fe57-fefe-48cf-a160-8ec71dbc1ab8', '9798898303952', '9798888778739', '2027-01-19'), -- Cells at Work! Cat 3 (the ebook's)
  ('748bbf3f-8ddc-40cb-b172-01b54c687f84', '9798905688263', '9798898630669', '2027-02-23'), -- Cheeky Devil Cop! 2 (the ebook's)
  ('14352894-9978-4e0e-bcbc-41599f34d65c', '9798905688393', '9798902095248', '2027-03-23'), -- Chii’s Winged Life 1 (the ebook's)
  ('ca8d3141-a566-429e-8229-a02b9098c4be', '9781648270802', '9781648279430', '2021-11-02'), -- Dance in the Vampire Bund: Age of Scarlet Order 4 (replaced before it was printed)
  ('a3f8a33c-ac0b-4e74-add7-0fa406fc9d3e', '9798905685262', '9798897655977', '2027-01-26'), -- DEAR. DOOR 5 (the ebook's)
  ('745458a1-d1d6-45fe-92e4-7fadee49a96d', '9798905686351', '9798898631765', '2027-01-12'), -- Dungeon Elf: What's a Dungeon without Treasure Chests? 3 (the ebook's)
  ('4256f9bb-fb62-4005-bfc3-ef09f2769d55', '9781612624358', '9781612624167', '2014-06-17'), -- Fairy Tail 39 (the ebook's)
  ('005bd4b0-0bcf-47d4-a16a-90727a6ebd0f', '9781612624358', '9781612624167', '2014-06-17'), -- Fairy Tail 39 (the ebook's)
  ('eb97ccd5-6666-4550-b4e9-7702c90e253d', '9798905685477', '9798898630720', '2027-01-05'), -- Gilded Seven 2 (the ebook's)
  ('a5fc77e5-94f7-49e6-b75c-3a2211feb4ed', '9798905688256', '9798898636869', '2027-03-09'), -- Good Morning, Good Night, and See You Tomorrow 2 (the ebook's)
  ('d9870fe6-9287-4bee-bc12-422b4e3c55cc', '9781648279195', '9781638585237', '2023-03-07'), -- Grandmaster of Demonic Cultivation: Mo Dao Zu Shi 1 (the novel's)
  ('7d8eab85-427d-4610-8f6a-6a7255b20203', '9798898304096', '9798900740928', '2027-01-26'), -- I Loved Him First! 1 (the ebook's)
  ('ebd05689-3b69-48e8-bf87-06c27b3af061', '9798905688034', '9798902093725', '2027-03-02'), -- I Will Fall in Love with Azami Yako (if it kills me) 1 (the ebook's)
  ('422840d5-9239-427b-831c-2fac1f72e0c9', '9798898303990', '9781647296438', '2027-01-19'), -- KAIJIN FUGEKI: Kindled Spirits 7 (the ebook's)
  ('80777980-c6fd-478b-a112-b5ba2bdada67', '9798905687730', '9798902091905', '2027-02-02'), -- Kidnapped by Elves, I Went from Potion Factory Alchemist to Accidental Hero 1 (the ebook's)
  ('be7faa60-750e-4861-92c0-1ae099197b9a', '9798905687853', '9798897655755', '2027-02-02'), -- Lilia’s Pregnancy Spells the World’s End 4 (the ebook's)
  ('20a2b215-b3e5-4a2e-b684-648bd7365a1a', '9798905685453', '9798898633035', '2027-01-12'), -- Living with My Old Cat 2 (the ebook's)
  ('8c43e588-7033-4062-8887-72e304e7e11d', '9781648272332', '9781648279034', '2021-11-23'), -- Magical Girl Site 16 (replaced before it was printed)
  ('52b95e62-59c5-4530-aee8-b6a2953f9690', '9798898304102', '9798888779361', '2027-01-19'), -- Myther 1 (the ebook's)
  ('6765ec8c-8364-4e0a-9eb0-a1b372440cde', '9798905689178', '9798898639952', '2027-03-23'), -- Nemu the Corpse Bearer 2 (the ebook's)
  ('d3dab667-b814-473a-a870-f843156294aa', '9798905687501', '9798902093589', '2027-02-16'), -- Nono's Phantom Shop 1 (the ebook's)
  ('3951c53c-ce16-4252-8afd-42b40c4bc38f', '9798894782706', '9798888775974', '2027-01-19'), -- Omega Megaera 7 (the ebook's)
  ('9fb52187-5207-4775-a43f-fe72c643f5e0', '9781648271045', '9781648279447', '2021-09-28'), -- Pandora In The Crimson Shell: Ghost Urn 14 (replaced before it was printed)
  ('d172ead5-ffdf-4f88-9d1f-0b3d4e493b90', '9798905686368', '9798898630881', '2027-01-05'), -- Printernia Nippon: My Squishy Bio-Printed Pet 2 (the ebook's)
  ('0093df42-d78f-451e-951e-62c16361f53d', '9798898303174', '9798888779255', '2027-01-19'), -- Rainy Day Serenade (omnibus) 1 (the ebook's)
  ('d4179aea-3998-4133-8361-e8b209c187a5', '9798905688027', '9798898630928', '2027-02-23'), -- Reluctant Space Commander: From Death Wish to Galactic Hero! 2 (the ebook's)
  ('8d1d6be9-a814-413b-afa6-52aa437d4ae5', '9781648272189', '9781648279348', '2021-08-03'), -- Servamp 15 (replaced before it was printed)
  ('0ff192d9-5c97-40f7-b7f6-8c102802a470', '9798905688270', '9798902093404', '2027-02-23'), -- The Clingy New Hire Keeps Asking Me Out 1 (the ebook's)
  ('008013e9-db94-44c0-8149-7d84a9ea1b3a', '9798905687129', '9798902093398', '2027-01-26'), -- The Dangers in My Heart: The Romantic Comedy Won’t Start 1 (the ebook's)
  ('1b8b60ad-e91f-4776-8f1b-5d044c6131aa', '9798905687518', '9798902093596', '2027-02-16'), -- The Erotical Wizard and His Twelve Brides 1 (the ebook's)
  ('00deeb00-8ec7-4d5e-8a75-6834d55cc259', '9781632364234', '9781632364227', '2017-02-21'), -- The Ghost in the Shell (deluxe) 2 (another volume's)
  ('690d9387-a7ca-43a9-a266-52de081ea490', '9798905687914', '9798902093428', '2027-03-02'), -- The Horizon Will Soon Shine 1 (the ebook's)
  ('cffe91ff-050b-4d53-8e8f-4ee63998fc5b', '9798905687921', '9798898630966', '2027-02-09'), -- The Lord-Magear’s Apprentice 3 (the ebook's)
  ('6ea2c8fa-563e-4543-8f89-04dea58b9d7e', '9798905686405', '9798898632519', '2027-01-12'), -- The Misdeeds of an Extremely Arrogant Villain Aristocrat 2 (the ebook's)
  ('1d7648b0-5805-4f2a-aabf-804f15969d67', '9798905687464', '9798898634094', '2027-02-09'), -- The Prince’s Body Pillow 2 (the ebook's)
  ('28285ce4-b9d2-4a44-8eba-16039e3b27e3', '9781646516063', '9781646516056', '2022-11-08'), -- The Seven Deadly Sins: Four Knights of the Apocalypse 5 (another volume's)
  ('fde1d9b6-f8c3-4d67-915e-16eb136f05ad', '9798888773086', '9798888775622', '2025-10-28'), -- The Seven Deadly Sins: Four Knights of the Apocalypse 19 (another volume's)
  ('c491a488-b8aa-45c7-a77d-c1f1d63f5f9e', '9798905688041', '9798897655625', '2027-03-02'), -- The Tale of a Little Alchemist Blessed by the Spirits 5 (the ebook's)
  ('ec2b1406-0f25-4d3d-ac8b-9be857b5f99b', '9798905686382', '9798898638825', '2027-01-12'), -- The Villainous Noble is Way Too Fond of MILF Heroines 1 (the ebook's)
  ('e9a77115-5320-45b8-be61-2c9f874e1804', '9798905687310', '9798898631000', '2027-01-19'), -- Tonight, I Have a Date with a Serial Killer 3 (the ebook's)
  ('6e1fec46-796e-47b4-bc1c-6a3a58efce9a', '9781648272370', '9781645059813', '2021-09-28'), -- We Swore to Meet in the Next Life and That’s When Things Got Weird! 3 (replaced before it was printed)
  ('1344ae05-9b2f-4eaf-9d48-014a1bf428f0', '9798905687891', '9798897655748', '2027-02-16'), -- When a Clueless First-Person Shooter Player Falls into Another World 4 (the ebook's)
  ('785618df-1432-493d-8b4a-b4ad26adb366', '9798898304065', '9781647295790', '2027-01-12'), -- Whoever You Are, I Love You 3 (the ebook's)
  ('63a7185f-79e5-4573-a74c-b51e9f254f46', '9798905687877', '9798897657469', '2027-02-16'), -- Workin' the Night Shift at Akumart 3 (the ebook's)
  ('40ebaa72-1f90-4036-b772-ae0818543a36', '9798905687112', '9798898636012', '2027-01-26'); -- Your Meteor, Hidden in Flowers 1 (the ebook's)
update public.volumes v
set isbn = f.isbn, source = case when v.source = 'inferred' then 'imported' else v.source end,
    release_date = coalesce(f.released, v.release_date), date_approximate = case when f.released is null then v.date_approximate else false end,
    -- The wrong book's cover goes too; the cover job finds the right one by its ISBN.
    cover_url = null, cover_path = null, cover_link = null, cover_copy = null, cover_copy_bytes = null, cover_checked_at = null
from pub_fix f
where v.id = f.id and v.isbn = f.wrong and v.source is distinct from 'manual'
  and not exists (select 1 from public.volumes o where o.isbn = f.isbn);
drop table pub_fix;

-- 3 saved under the ebook's, where Kodansha lists no print book (yet).
update public.volumes v
set isbn = null, source = 'inferred', release_date = null, cover_url = null, cover_path = null, cover_link = null,
    cover_copy = null, cover_copy_bytes = null, cover_checked_at = null
where v.source is distinct from 'manual' and (v.id, v.isbn) in (
  ('b37cd4d2-69c0-4e73-a68b-80f602b69a31'::uuid, '9798898302122'),
  ('a76997d7-7948-46f6-a4c5-1fd43459f68e'::uuid, '9798894782911'),
  ('8eeb47c3-cd60-4c45-b5d0-259c3504c440'::uuid, '9781636995045'));

drop table if exists pub_fill;
create temp table pub_fill (id uuid, isbn text, released date);
insert into pub_fill values
  ('b0ccc0dc-bd94-4637-9e68-d41c2e89ac89', '9798893731279', '2025-07-22'), -- 12 Dirty Deeds to Unite the Princess and Her Heroine 2
  ('4800dfa1-cb57-4dab-913f-afe9b936ada3', '9798893735901', '2025-12-30'), -- 12 Dirty Deeds to Unite the Princess and Her Heroine 3
  ('05ac1f67-5972-4f14-baf3-78699b64d15b', '9798891607521', '2025-03-11'), -- 25ji, Akasaka de 3
  ('bb84db24-2ed9-4d4e-b373-ff0ae73aca63', '9798888434963', '2025-04-15'), -- 365 Days to the Wedding 7
  ('71eacabf-0173-49fe-9b41-94f043a29df8', '9798893735918', '2026-01-06'), -- 365 Days to the Wedding 10
  ('28931ce0-ed4c-4760-a95a-aa0d98a9d7ca', '9798893735925', '2026-04-14'), -- 365 Days to the Wedding 11
  ('75bc1572-cf83-492d-9e76-61450ce934a8', '9781638586388', '2022-09-27'), -- 7th Time Loop: The Villainess Enjoys a Carefree Life Married to Her Worst Enemy! 1
  ('b99cbcca-b1d0-4ba9-a52b-9829965e9f21', '9798897653201', '2026-11-17'), -- 7th Time Loop: The Villainess Enjoys a Carefree Life Married to Her Worst Enemy! 8
  ('495ad9fd-9e7a-4a21-8d93-f91ae53c93aa', '9781647291525', '2024-04-23'), -- A Brief Moment of Ichika 1
  ('366de83f-fb3a-4a4e-b117-bb17aee78dec', '9781647291631', '2024-07-02'), -- A Brief Moment of Ichika 2
  ('3cc5d0d2-a712-4ab2-b4b1-43d9fa30bb2d', '9781647291716', '2024-10-08'), -- A Brief Moment of Ichika 3
  ('13f67c85-1d3a-42af-8f3a-446d2d01f5b4', '9798888432594', '2024-01-02'), -- A Cat From Our World and the Forgotten Witch 1
  ('0b7ad076-1be9-4c49-8f20-0760e46b3ae8', '9798888435809', '2024-05-14'), -- A Cat From Our World and the Forgotten Witch 2
  ('665aa73e-de29-4518-a821-7d61be448a11', '9798888439494', '2024-09-10'), -- A Cat From Our World and the Forgotten Witch 3
  ('a97c4973-689f-481b-97f7-895cd8200953', '9798891601734', '2025-01-21'), -- A Cat From Our World and the Forgotten Witch 4
  ('3723c796-86ac-43bc-a213-cdd8db392f84', '9798891609587', '2025-05-20'), -- A Cat From Our World and the Forgotten Witch 5
  ('c73d639e-fdc3-4725-b3e7-7f944b3ae4ef', '9781626922099', '2015-11-03'), -- A Centaur's Life 7
  ('06a1ae46-1080-41dd-a8a5-14682e1748a8', '9781626922839', '2016-07-05'), -- A Centaur's Life 9
  ('8ac93ec9-4d02-4ace-a9d1-41fc8ac67d64', '9781626924468', '2017-03-21'), -- A Centaur's Life 11
  ('e8b32db9-1df1-40a7-8dc4-80b72fcbd32e', '9781626925090', '2017-08-22'), -- A Centaur's Life 12
  ('194a1121-8934-49e2-937b-1cbe532ac957', '9781648273308', '2021-11-02'), -- A Centaur's Life 20
  ('83f2646e-1376-4225-ac35-6015b5130253', '9781648275753', '2022-08-16'), -- A Centaur's Life 21
  ('63d039c6-9c28-4c8d-87db-8ee5633c33db', '9781646517565', '2023-01-24'), -- A Condition Called Love 1
  ('96d4a9b4-5b9c-45f9-b93b-7a5da039bffd', '9781646517572', '2023-03-21'), -- A Condition Called Love 2
  ('675351cc-0ad6-4bdf-a7ab-b03b3f0bc3ec', '9781646517589', '2023-05-30'), -- A Condition Called Love 3
  ('a5624a7c-47be-4459-9398-de3463303b0e', '9781646517596', '2023-07-18'), -- A Condition Called Love 4
  ('e203c04a-7d42-4538-9956-8deebf365fdd', '9781646517602', '2023-11-21'), -- A Condition Called Love 5
  ('b3ed0cbd-d682-4b0f-bd82-0a8c84130f11', '9781646517619', '2024-01-23'), -- A Condition Called Love 6
  ('e12c7685-6bbd-47c3-aff7-bc0318684963', '9781646517626', '2024-03-26'), -- A Condition Called Love 7
  ('c54a7eb3-99e8-4bed-ad5a-889fd1c47739', '9781646518104', '2024-06-04'), -- A Condition Called Love 8
  ('65a0f3de-d510-43a1-ab65-3a7defe7fa54', '9781646518111', '2024-07-30'), -- A Condition Called Love 9
  ('243156e3-1e42-485c-9911-f8045b1a752d', '9781646518128', '2024-10-01'), -- A Condition Called Love 10
  ('72f85796-c9cc-4dfe-8cdf-7dda6defcb8f', '9781646518340', '2025-02-04'), -- A Condition Called Love 11
  ('936fafce-7000-41f7-9e70-e22cac404003', '9798888770214', '2025-03-25'), -- A Condition Called Love 12
  ('8de86036-24f6-4826-912b-87ffbf7fdfba', '9798888772560', '2025-05-27'), -- A Condition Called Love 13
  ('0648aa32-eb6b-4982-b7a9-e3db0ec87713', '9798888773697', '2025-09-30'), -- A Condition Called Love 15
  ('ea4c4b81-20e7-4610-9ded-795bab2b70d0', '9798888775578', '2025-12-23'), -- A Condition Called Love 16
  ('f30ebf80-9888-4707-8524-6af99763ce5c', '9798888777411', '2026-03-31'), -- A Condition Called Love 17
  ('a13ef90d-137e-4b3e-a2ec-c9df3beeb32d', '9798888779163', '2026-12-08'), -- A Condition Called Love 18
  ('21f96322-5632-4b10-be56-bd5121b04d62', '9781647294984', '2025-11-25'), -- A Curtain Call for You 1
  ('54811b94-c374-4377-b942-227eed4f6f61', '9798888771266', '2024-02-27'), -- A Kingdom of Quartz 1
  ('481b8919-cf33-4d04-a442-17e9f68cc9fa', '9798888772423', '2024-06-18'), -- A Kingdom of Quartz 2
  ('0a494a23-75be-4361-9223-2fd9a035ba33', '9798888776872', '2026-06-09'), -- A Kingdom of Quartz 5
  ('afa6380f-66f8-46b4-9fe6-d147362f81ec', '9781647296292', '2026-12-22'), -- A Love Too Captivating 1
  ('0a96ee42-127f-4905-b5ae-ff8aed5560bb', '9798895618356', '2026-02-24'), -- A Prince of a Friend 1
  ('27e52b57-0dd0-4a82-9f24-39af7457b7b1', '9798895618622', '2026-06-23'), -- A Prince of a Friend 2
  ('d48e3e68-2509-4b73-9aa7-55e4dc7d4ddc', '9798897652044', '2026-11-03'), -- A Prince of a Friend 3
  ('37b56ce0-8446-47f2-9c2c-e3210ec87d87', '9798902090922', '2027-01-05'), -- A Quirky Girl is Inviting Me to Bed 1
  ('5aaef4e8-4f25-47fe-9979-e39ceb4d50cc', '9781949980493', '2021-04-06'), -- A School Frozen in Time 1
  ('6a49de33-9684-4d8c-a618-c69f2a1be600', '9798891602809', '2024-10-22'), -- A Suitable Fetish 1
  ('f36ec085-6be6-422b-ae19-8307de66c46b', '9798891602816', '2025-01-14'), -- A Suitable Fetish 2
  ('bb7e16b6-e7e0-4ddb-9bab-fae5e0322239', '9798891605756', '2025-05-13'), -- A Suitable Fetish 3
  ('830f0a68-31fa-4d30-9089-28e6612cac01', '9798893735932', '2026-01-06'), -- A Suitable Fetish 5
  ('3b3d9d20-c0e6-46d0-84d2-5672a687f71c', '9798893735949', '2026-04-28'), -- A Suitable Fetish 6
  ('f4737a01-cdce-4bc5-b7e2-bc43feb1e73e', '9798895613474', '2026-08-18'), -- A Suitable Fetish 7
  ('0395292f-3313-41dc-8687-040d3631d2e9', '9798888432068', '2024-08-20'), -- A White Rose in Bloom 3
  ('99b736cf-9465-444b-a798-c0a54a9358a2', '9798893732566', '2025-06-03'), -- A White Rose in Bloom 4
  ('25602062-d85d-4096-a819-7c2e54c83fde', '9798888773147', '2025-08-05'), -- A-DO 8
  ('558c16b9-7c5b-4730-a4f2-ccbe07c33579', '9798888774175', '2026-02-03'), -- A-DO 9
  ('b46c0f2d-b36d-4466-b1f9-635a6214ea09', '9798888775660', '2026-09-08'), -- A-DO 10
  ('74b7e1ef-6f0a-4c91-aca2-bba0b6380276', '9781626925397', '2017-08-29'), -- Absolute Duo 1
  ('7621a6d5-7022-4414-b8ec-96fa3dd2cefa', '9781626926646', '2017-12-26'), -- Absolute Duo 2
  ('a2320206-a1a6-4e11-a235-e5258575cf0b', '9781626927162', '2018-04-03'), -- Absolute Duo 3
  ('00bbf825-437e-43a4-968f-4762162ae17b', '9781626929395', '2018-11-27'), -- Absolute Duo 4
  ('79659c70-bc27-42ec-8703-a9ee2bddbe18', '9798891602113', '2025-01-21'), -- After School Etude 2
  ('51a030a5-62dc-4e87-9ccb-93f73ce9e161', '9798891609846', '2025-06-17'), -- After School Etude 3
  ('26999601-6383-4403-be5d-01935f188215', '9798888777640', '2026-05-26'), -- Aijitsu to Hanayome 1
  ('538d0621-7eee-4fb2-9c52-58db1e3b1038', '9798900740355', '2026-09-29'), -- Aijitsu to Hanayome 2
  ('929742ce-0b33-46cd-9581-17b9461e2435', '9781626922006', '2015-10-27'), -- Akuma no Riddle: Riddle Story of Devil 1
  ('0995d9bc-4930-4f45-bdba-fc59db3f3cdb', '9781626922310', '2016-01-26'), -- Akuma no Riddle: Riddle Story of Devil 2
  ('7c5b9827-d252-40d3-ae79-175eba7238a5', '9781626922549', '2016-04-05'), -- Akuma no Riddle: Riddle Story of Devil 3
  ('b0e9efd6-ab1c-44c2-8225-dc52b3b9ac74', '9781626922822', '2016-07-19'), -- Akuma no Riddle: Riddle Story of Devil 4
  ('cce45879-f215-4710-8f87-bec2b49c5ff1', '9781626923386', '2017-08-15'), -- Akuma no Riddle: Riddle Story of Devil 5
  ('abda89a5-017b-49a4-a46c-fa4af1116ac9', '9798897658930', '2026-06-30'), -- Al the Adventurer: That Magic Shouldn't Work! 1
  ('d68bd405-7534-42cb-b21f-b1b7daa4a5b5', '9798897659838', '2026-11-03'), -- Al the Adventurer: That Magic Shouldn't Work! 2
  ('ff925019-9929-4d20-b680-87a23b19cb10', '9781626926486', '2017-07-04'), -- Alice & Zoroku 1
  ('2738f9dd-1f89-4117-b177-d0b78452364e', '9798898635442', '2026-12-15'), -- An Ordinary Guy's Crazy Modern Dungeon Survival! 1
  ('d7abe1d2-76cd-481a-a2ba-a123c471d222', '9781935934752', '2012-07-03'), -- Angel Para Bellum 1
  ('b3b9f47a-ba53-46f8-8a88-9356528604c1', '9798888776520', '2026-08-25'), -- Anyway, I'm Falling in Love with You. 11
  ('c7758e86-68ee-466d-8355-93495150e091', '9781947194304', '2018-10-09'), -- APOSIMZ 1
  ('0e6fd8d8-6059-48e9-94fd-47700356b623', '9798893733167', '2025-06-17'), -- Arifureta: From Commonplace to World’s Strongest 14
  ('2f00c137-2de7-4f0d-a33a-9d720874a8ae', '9798895616543', '2026-01-20'), -- Arifureta: From Commonplace to World’s Strongest 15
  ('2ef5eb2c-5d85-45d4-8216-cb823e348d13', '9798897658961', '2026-08-11'), -- Arifureta: From Commonplace to World’s Strongest 16
  ('5e5f5cbc-3319-4b97-ad41-96913bd721f0', '9781626920682', '2014-07-01'), -- Arpeggio of Blue Steel 1
  ('734410cb-3caa-4eed-bf31-8be0f0bedd73', '9781626920767', '2014-10-21'), -- Arpeggio of Blue Steel 2
  ('224d020d-605f-4bec-9a78-51bb9f37ee18', '9781626921573', '2015-07-21'), -- Arpeggio of Blue Steel 5
  ('0cea2c71-dc6d-4860-a324-f44102a68f70', '9781626922662', '2016-05-03'), -- Arpeggio of Blue Steel 7
  ('2483908b-c357-4fc3-9818-c8b1dcaa3076', '9781626923263', '2016-09-20'), -- Arpeggio of Blue Steel 8
  ('316c6401-5136-4548-b600-15c29ab3c8fc', '9781626923805', '2017-01-10'), -- Arpeggio of Blue Steel 9
  ('ac5fae6e-29f0-4492-bf97-09d131fb6b89', '9781626924598', '2017-05-02'), -- Arpeggio of Blue Steel 10
  ('9a2de65e-7dac-4b92-9351-fcabd46cbc56', '9781626925434', '2017-09-05'), -- Arpeggio of Blue Steel 11
  ('a78c412c-85f5-4a1d-aa7d-87b336189e9c', '9781626925878', '2017-12-19'), -- Arpeggio of Blue Steel 12
  ('ec3ed614-0b93-433d-b015-62fa361a9499', '9781626928794', '2018-08-21'), -- Arpeggio of Blue Steel 13
  ('ade78fbc-4bfe-4392-ba31-2e807602c028', '9781647293871', '2024-12-24'), -- Ashita no Joe: Fighting for Tomorrow 1
  ('0c9d453d-fba3-4d4b-8815-6e61d6340c57', '9781647293888', '2025-04-29'), -- Ashita no Joe: Fighting for Tomorrow 2
  ('40f2da24-d870-4f05-aaef-07c8aa12c9f4', '9781647293895', '2025-08-26'), -- Ashita no Joe: Fighting for Tomorrow 3
  ('bed737df-29aa-45d8-99d7-1f7b104db717', '9781626923195', '2016-07-05'), -- Battle Rabbits 1
  ('06051279-8345-41cb-aba2-9fdb927932a7', '9781626923409', '2016-10-18'), -- Battle Rabbits 2
  ('9d504943-62bc-4ddf-95d4-b93eae5f9f7f', '9781626923812', '2017-01-10'), -- Battle Rabbits 3
  ('52f02d36-2dd9-4e7e-90a6-58a5fc531934', '9781626924499', '2017-07-25'), -- Battle Rabbits 4
  ('8befea50-3b23-44ad-b682-7a3b6383a9b3', '9798888777718', '2026-03-31'), -- Because I, the True Saint, was Banished, that Country is Done For! 1
  ('a3cf07f6-a673-4d5b-897e-79f70441dcad', '9798888777725', '2026-05-26'), -- Because I, the True Saint, was Banished, that Country is Done For! 2
  ('07d82933-46ba-4f12-a6b3-2d75541f288a', '9798888777732', '2026-07-28'), -- Because I, the True Saint, was Banished, that Country is Done For! 3
  ('332baf5a-12f6-4856-b1d1-26019694004c', '9798888779071', '2026-08-25'), -- Because I, the True Saint, was Banished, that Country is Done For! 4
  ('b3a9fd2f-061a-450f-b543-9704718523f6', '9798888779460', '2026-11-24'), -- Because I, the True Saint, was Banished, that Country is Done For! 5
  ('5080ac21-c7a1-450c-a793-14e4f3099bb1', '9798900740140', '2026-12-29'), -- Because I, the True Saint, was Banished, that Country is Done For! 6
  ('da7e0171-d517-4015-a70b-218d7562d760', '9798900740157', '2027-01-26'), -- Because I, the True Saint, was Banished, that Country is Done For! 7
  ('25e5119d-f4f2-4662-afc3-5cf48b1c6417', '9798900740690', '2027-03-30'), -- Because I, the True Saint, was Banished, that Country is Done For! 8
  ('7e9e35e5-1dfb-4af1-9b6e-5a608e7a99e2', '9798888437995', '2024-07-02'), -- Berserk of Gluttony 10
  ('6ac199e2-30c7-4856-bb17-047718413535', '9798897653249', '2026-06-16'), -- Berserk of Gluttony 14
  ('e64714ff-d967-4605-b6a6-eae7ce62a918', '9781648271175', '2021-05-25'), -- Bite Maker: The King’s Omega 1
  ('66a3c4f5-4217-412c-92c0-0752b33b8d50', '9781685796211', '2023-10-31'), -- Bite Maker: The King’s Omega 9
  ('e685627a-c0d3-4a62-80de-ff50c69cdc9b', '9798888436622', '2024-07-09'), -- Bite Maker: The King’s Omega 11
  ('e951d2a2-637d-4f9e-942e-ab1e5170a65f', '9798891609266', '2025-04-22'), -- Black Night Parade 6
  ('7b26c9ff-72b5-4229-a197-ed33f3f9137a', '9798893736021', '2025-08-26'), -- Black Night Parade 7
  ('2bfe53c9-f46c-461a-94f4-fcd3e6b37cbb', '9798893736045', '2026-03-03'), -- Black Night Parade 9
  ('1233ab9f-9a1e-41fe-9441-efac373a8c80', '9798895613290', '2026-06-30'), -- Black Night Parade 10
  ('bc4a777b-c2c1-4fe3-957e-1974da6f576f', '9798898631697', '2026-11-03'), -- Black Night Parade 11
  ('75e65254-8e33-49d5-84e6-c451ce95708b', '9798888774014', '2025-08-12'), -- Blood Blade (Oma Sei) 5
  ('7abf960e-10b2-4aad-8aaf-48e391b5d70a', '9781935429227', '2011-08-23'), -- Bloody Monday 1
  ('173026b7-27d8-4758-b8e8-560227dcc0da', '9781935429241', '2011-12-20'), -- Bloody Monday 3
  ('aa8938c6-46a4-4adc-9923-63450795b1ba', '9781612620404', '2012-02-14'), -- Bloody Monday 4
  ('3917fcea-e82d-425d-892f-b902d7e5158c', '9781612620428', '2012-06-12'), -- Bloody Monday 6
  ('7e0866d2-ffce-4b41-a53f-8dc76113036b', '9781612620435', '2012-08-28'), -- Bloody Monday 7
  ('d58ff14e-4078-446f-920f-4051d712c3ab', '9781612620442', '2012-10-16'), -- Bloody Monday 8
  ('8df2b6a7-372a-489a-9926-d192b46b8cc8', '9781612620459', '2013-01-22'), -- Bloody Monday 9
  ('f4941a42-72f3-49a0-a5bd-0b16d3620019', '9781612620466', '2013-04-23'), -- Bloody Monday 10
  ('1efb556e-4d98-4067-aa0b-bec3a391b721', '9781612620473', '2013-07-23'), -- Bloody Monday 11
  ('f76b4011-b85c-4fb1-a649-2cbaf2eb2e2a', '9798888771556', '2025-12-16'), -- Blue Lock 25
  ('32c0d8a1-c549-4a25-aa80-db40bc1cf8ba', '9798888774847', '2026-05-19'), -- Blue Lock 30
  ('7d98fa3d-b1b0-4344-9394-5917845a73dd', '9798888775264', '2026-06-23'), -- Blue Lock 31
  ('3065569b-5b00-48c4-9afc-4ab2c47124f7', '9798888775806', '2026-07-21'), -- Blue Lock 32
  ('a9f3ddd7-a043-4737-83c4-4dd807b1eb08', '9798888777282', '2026-08-18'), -- Blue Lock 33
  ('e49301de-f224-42eb-b144-b08b9420c0c0', '9798888777299', '2026-09-22'), -- Blue Lock 34
  ('f9da50e9-b008-49d5-ac07-31f833b5d485', '9798888778678', '2026-10-20'), -- Blue Lock 35
  ('d479fc1c-673d-4948-b5f1-5db5c0d2bbec', '9798888779743', '2026-11-17'), -- Blue Lock 36
  ('d253af2d-f3c3-4c82-9024-3ab0f1e96190', '9798888771754', '2024-10-15'), -- BLUE LOCK -EPISODE NAGI- 1
  ('a658694a-4a4e-4346-82bb-c6abcb7415a3', '9798888771761', '2025-01-14'), -- BLUE LOCK -EPISODE NAGI- 2
  ('5c25ec52-e3d6-4bef-aea8-ac7ceb2f9885', '9798888772409', '2025-04-08'), -- BLUE LOCK -EPISODE NAGI- 3
  ('b1cd7da5-4c3f-4242-bf2f-c31f610dc8e2', '9798888778685', '2026-10-27'), -- BLUE LOCK -EPISODE NAGI- 8
  ('e272d0c9-b300-4768-af14-4b782b598bf1', '9798888778333', '2026-07-07'), -- Blue Summer Haze 1
  ('6d99350e-9074-4f97-8fe6-fd32398dfdeb', '9798888778340', '2026-09-08'), -- Blue Summer Haze 2
  ('dcec81fc-d80e-4dbe-b01f-fc983c5538c3', '9781626922105', '2015-11-10'), -- Bodacious Space Pirates: Abyss of Hyperspace 2
  ('7e252849-3243-4604-b328-fee36eb8b050', '9781648275876', '2021-08-31'), -- Bouken-ka ni Narou!: Skill Board de Dungeon Kouryaku 1
  ('6c1f18ce-badd-47a3-bbbc-9826bcaa9f76', '9781648276149', '2021-11-02'), -- Bouken-ka ni Narou!: Skill Board de Dungeon Kouryaku 2
  ('a7a7885a-beed-499a-9446-170675851f73', '9781648276316', '2021-12-07'), -- Bouken-ka ni Narou!: Skill Board de Dungeon Kouryaku 3
  ('7f959d27-0a96-4cfc-a768-2b3961a12a8b', '9781638581857', '2022-04-12'), -- Bouken-ka ni Narou!: Skill Board de Dungeon Kouryaku 4
  ('394b740d-2b65-4f21-82d1-b5af63ea886a', '9781638585985', '2023-02-21'), -- Bouken-ka ni Narou!: Skill Board de Dungeon Kouryaku 5
  ('0bc5c320-f300-473d-afec-8affe03ce606', '9781638588245', '2023-09-19'), -- Bouken-ka ni Narou!: Skill Board de Dungeon Kouryaku 6
  ('bd1576a0-b7b1-4c4c-a025-df8c9dcb8988', '9798888433379', '2024-03-19'), -- Bouken-ka ni Narou!: Skill Board de Dungeon Kouryaku 7
  ('290b13db-eb89-4a44-bff0-90eed08a7f76', '9798891600362', '2024-09-03'), -- Bouken-ka ni Narou!: Skill Board de Dungeon Kouryaku 8
  ('b92edf01-a847-4093-b273-7eaff1cc0523', '9798895618394', '2026-03-31'), -- Bouken-ka ni Narou!: Skill Board de Dungeon Kouryaku 11
  ('fd92d4b7-d17e-4a63-8c82-a2f3354b07cb', '9798897658992', '2026-12-22'), -- Bouken-ka ni Narou!: Skill Board de Dungeon Kouryaku 12
  ('1e11d51e-aac7-45d8-83c3-faaab987c444', '9781638585213', '2022-07-19'), -- Box of Light 1
  ('abb673ee-511b-4efd-b687-1285978644bd', '9798895616581', '2025-12-30'), -- Box of Light 4
  ('eaf31c72-49c8-4320-9043-ae3045779732', '9798893732733', '2025-03-25'), -- Breakfast with My Two-Tailed Cat 3
  ('13b51e84-25a7-4de2-bf73-9f40948f563f', '9781932234589', '2006-09-05'), -- Buddha 3
  ('3f6d8e96-c9c5-4409-a31b-9b6e55992a32', '9798891605480', '2025-02-04'), -- CANDY AND CIGARETTES 11
  ('b3b62475-8ee3-4abe-9a2c-b0aa5715b55b', '9781626925694', '2017-09-05'), -- Captain Harlock: Dimension Voyage 1
  ('478480c6-9a68-4700-a0e0-1e8ec97d719c', '9781626925991', '2017-12-05'), -- Captain Harlock: Dimension Voyage 2
  ('f0d698be-46cd-4630-b705-532bf48aae17', '9781626926943', '2018-02-20'), -- Captain Harlock: Dimension Voyage 3
  ('8e2b4d34-9364-4924-acae-26dd9cb87e20', '9781626927285', '2018-04-24'), -- Captain Harlock: Dimension Voyage 4
  ('8b25bc7b-c148-464e-9a8e-b36bcf52ecfb', '9781626928237', '2018-08-28'), -- Captain Harlock: Dimension Voyage 5
  ('e6e47236-ed36-4f3c-8e54-681afb44b91e', '9781626929425', '2018-11-20'), -- Captain Harlock: Dimension Voyage 6
  ('8a6fa2e3-657c-4fa9-bd4a-e27349248759', '9781626929784', '2019-01-08'), -- Captain Harlock: Dimension Voyage 7
  ('7d0b27b9-c5a8-4278-8e78-e1fee521e7d7', '9781642751154', '2019-08-13'), -- Captain Harlock: Dimension Voyage 9
  ('1216baed-7be6-4632-9504-60622e035b0d', '9781642757125', '2019-12-24'), -- Captain Harlock: Dimension Voyage 10
  ('7d1a81a9-ed59-43e5-bb8d-64f43ae8ed4a', '9798893733464', '2025-08-05'), -- Cat Companions Maruru and Hachi 4
  ('976e922e-c45d-488f-8020-2cd08c0d3de7', '9798893735857', '2025-12-16'), -- Cat Companions Maruru and Hachi 5
  ('89386e4b-84a1-4997-b2ee-5706cd31ba25', '9798888777770', '2026-05-12'), -- Cat-Life Balance 1
  ('2b38c399-0726-4d7d-bcc8-7800a1d82efe', '9798888777787', '2026-08-18'), -- Cat-Life Balance 2
  ('c45fa070-774d-4b6e-b8df-5529e74d694c', '9798893734584', '2025-06-17'), -- Cats With Jobs 1
  ('3ddcdbca-0e60-40f9-ad90-1b122b638bd3', '9798895616611', '2026-01-20'), -- Cats With Jobs 2
  ('4e7cced5-62bb-46d3-a6c7-8dc22287ff7b', '9798888778715', '2026-09-22'), -- Cells at Work! Cat 1
  ('bdea41c5-033c-400d-b461-41704dc2045e', '9798888778722', '2026-11-24'), -- Cells at Work! Cat 2
  ('c400e834-440c-4579-a14a-41be8bfe4d02', '9798900740164', '2026-03-03'), -- Cells at Work! Lady 1
  ('84517c30-a24e-4711-b8b4-7f9098fac192', '9798900740171', '2026-04-28'), -- Cells at Work! Lady 2
  ('7f5ac064-5613-4ce9-aaf7-7cf9d274ec1b', '9798900740188', '2026-06-30'), -- Cells at Work! Lady 3
  ('7d7fa45c-4a3a-448b-bcf0-7050c0bdbe0c', '9798900740195', '2026-07-21'), -- Cells at Work! Lady 4
  ('1e9bcf52-0e1f-48d3-8fc8-0d0aa3ac530f', '9798900740201', '2026-09-22'), -- Cells at Work! Lady 5
  ('9e29cdd1-a3b7-40db-9317-e95731b9034b', '9798891602205', '2024-10-29'), -- Checkmate (Tan) 1
  ('f477d2ce-1762-4d18-a167-bcfd95bb9646', '9798891602212', '2025-01-28'), -- Checkmate (Tan) 2
  ('fef24c1c-f390-4ba1-975e-de425ce2e341', '9798891609402', '2025-04-29'), -- Checkmate (Tan) 3
  ('d3095f5d-aeb8-42b4-a00d-9486578243ce', '9798897659845', '2026-09-01'), -- Cheeky Devil Cop! 1
  ('61876db0-ad0d-4ebc-b468-c87c0a61b54f', '9798893733471', '2025-09-02'), -- Choking on Love 3
  ('ca53cc99-24b3-4968-bc5e-a512fc186d69', '9798893739374', '2026-01-06'), -- Choking on Love 4
  ('e712d9a9-4766-452f-92a5-4d96ec25ee88', '9798888433430', '2024-04-02'), -- Cinderella Closet 5
  ('0555cb9a-d342-4bf3-971c-c32f6f7c4bd9', '9798891601765', '2024-10-08'), -- Cinderella Closet 7
  ('f1a794fb-d7f6-4521-bb58-1bcf4b216ecf', '9781947194984', '2019-10-22'), -- CITY 6
  ('90e3770f-0765-45f9-bfed-50e0e14013a2', '9781647296315', '2026-11-03'), -- CITY 14
  ('b1a04cc6-3d0e-4a77-9b36-2aacd954a0a7', '9781626921498', '2015-04-28'), -- Clay Lord: Master of Golems 1
  ('af696c61-28fe-4ae9-a630-f4a2dbc75abe', '9781626921658', '2015-08-18'), -- Clay Lord: Master of Golems 2
  ('c2694039-b305-45bd-b9ec-938bd937086e', '9781632366603', '2019-01-15'), -- Clockwork Planet 9
  ('e43b2f17-e16c-446d-93f6-ca0ce0576232', '9781642757217', '2019-10-29'), -- Creature Girls: A Hands-On Field Journal in Another World 2
  ('5e6e3817-0242-4c7d-929e-a1e8b3d498a8', '9798888436561', '2024-07-02'), -- Creature Girls: A Hands-On Field Journal in Another World 10
  ('b6758f5b-45ab-47f2-859f-fb365be65510', '9798891609334', '2025-04-22'), -- Creature Girls: A Hands-On Field Journal in Another World 12
  ('d5b1bd98-a015-4560-9022-80f69e31e434', '9798893736083', '2025-09-16'), -- Creature Girls: A Hands-On Field Journal in Another World 13
  ('c93b3f25-fad3-4803-9d36-fdd820cf0be2', '9798893736090', '2026-02-17'), -- Creature Girls: A Hands-On Field Journal in Another World 14
  ('99fe6c73-73d1-443b-a846-67b149cb0fde', '9798895612750', '2026-07-14'), -- Creature Girls: A Hands-On Field Journal in Another World 15
  ('e2912f1b-8ded-4f10-b0fd-8dce42e84894', '9798893731385', '2025-07-15'), -- Danzai no Bishou 3
  ('364484c0-5afb-437b-a04f-89699a07a6e5', '9798888436707', '2024-07-23'), -- Danzai Sareta Akuyaku Reijou wa, Gyakkou Shite Kanpeki na Akujo o Mezasu @COMIC 2
  ('12c8607c-ca44-41eb-a269-4d7535b88555', '9798893732849', '2025-04-29'), -- Danzai Sareta Akuyaku Reijou wa, Gyakkou Shite Kanpeki na Akujo o Mezasu @COMIC 4
  ('839ee360-875c-4b51-b0bb-6a93ed64d57b', '9798897651740', '2026-04-21'), -- Danzai Sareta Akuyaku Reijou wa, Gyakkou Shite Kanpeki na Akujo o Mezasu @COMIC 6
  ('55b38f21-16a1-430a-a2e8-14336010f342', '9798888773505', '2025-03-04'), -- DEAD ROCK 1
  ('77efa3a3-7a4c-494c-a0b4-4f764cc2e9af', '9798888773741', '2025-06-10'), -- DEAD ROCK 2
  ('9c7ec151-409a-470a-b86d-9fa4e331096f', '9798888774786', '2025-08-12'), -- DEAD ROCK 3
  ('dcc332df-8942-4bb0-a294-cb6398667e3d', '9798888775110', '2026-02-03'), -- DEAD ROCK 4
  ('c191abc0-fd70-499d-9988-6680f2e07fc3', '9798888778067', '2026-09-15'), -- DEAD ROCK 5
  ('8a58dc27-3637-44fb-badf-f8d81c79c6e6', '9798895613306', '2025-11-04'), -- DEAR. DOOR 1
  ('b3e7c638-10d3-4528-a2a4-42d3b3476bb1', '9798895613313', '2026-01-20'), -- DEAR. DOOR 2
  ('a7cf93c6-cb2e-481d-a724-dced90a4a658', '9798895613528', '2026-09-22'), -- DEAR. DOOR 4
  ('312fec83-db75-42dd-b6f8-8c93122e6d49', '9781632361912', '2015-09-22'), -- Devil Survivor 1
  ('6eed081a-cd04-4e1e-b639-4c7e44752148', '9781632361929', '2016-01-19'), -- Devil Survivor 2
  ('d77646cc-48a0-4021-93f3-48e5df75548c', '9781632362612', '2016-02-23'), -- Devil Survivor 3
  ('279f742a-2c3e-4c63-9bd6-2c609d685fae', '9781632362728', '2016-03-22'), -- Devil Survivor 4
  ('c6e9e057-5953-4cd0-85ca-a2fcbeb21c60', '9781632362735', '2016-05-17'), -- Devil Survivor 5
  ('c36ede37-6273-45fb-9b40-c9cd5ee8d162', '9781632362742', '2016-07-05'), -- Devil Survivor 6
  ('9a98da73-d9dd-4e48-b2a8-bde021686547', '9781632362889', '2016-09-13'), -- Devil Survivor 7
  ('26807ff9-70bb-4dec-8da9-e47156f9991f', '9781632362896', '2016-11-01'), -- Devil Survivor 8
  ('d396c6c4-849d-42c5-a015-994ccf9167c2', '9798891602274', '2025-01-21'), -- Diary of a Female Lead: Shujinkou Nikki 2
  ('bb4a16ea-fb1b-46c5-a094-8a322bfdbbff', '9798891605503', '2025-05-13'), -- Diary of a Female Lead: Shujinkou Nikki 3
  ('2a9dc22c-870f-4d1d-9f4e-3cf870a4b0df', '9798891605510', '2025-09-09'), -- Diary of a Female Lead: Shujinkou Nikki 4
  ('49c0265e-5255-4674-80e6-35e913242c6b', '9798893736120', '2026-01-13'), -- Diary of a Female Lead: Shujinkou Nikki 5
  ('af147297-4e2e-4a4b-b705-2f13668aaf58', '9798895616680', '2027-01-19'), -- Dinghai Fusheng Records 4
  ('1f184c9d-ffae-4b95-9746-0a829a48f308', '9798897655403', '2027-06-01'), -- Dinghai Fusheng Records 5
  ('ae02dce8-fcad-4e69-b46c-d71dee82e0d4', '9798900740065', '2026-03-17'), -- Don't Tempt Me, VP! 1
  ('2e135ea5-982c-4399-bb50-67993e593571', '9798900740072', '2026-05-12'), -- Don't Tempt Me, VP! 2
  ('33ca7a3c-c51d-4540-8303-3fc4ae2ff949', '9798900740492', '2026-05-19'), -- Don't Tempt Me, VP! 3
  ('e1354300-6780-4651-8053-a1b713e73d99', '9798900740508', '2026-06-23'), -- Don't Tempt Me, VP! 4
  ('244ad3b6-1b99-4b8a-9eb4-23a66f7caccd', '9798900740515', '2026-07-14'), -- Don't Tempt Me, VP! 5
  ('9bf6e44d-d2b3-40f1-9d2a-8aef993dee24', '9798888773512', '2025-01-21'), -- Dra-Q 1
  ('6acd2cb2-23b2-430f-a73b-801d990606f0', '9798888773536', '2025-05-20'), -- Dra-Q 3
  ('e5a66162-292c-4a0e-a88a-53abecd548e9', '9798888776902', '2026-07-14'), -- Drawing From Your Memory 2
  ('9edd1ee2-8d9e-4bbd-95c2-9e782a3d55b5', '9781626925250', '2017-05-02'), -- Dreamin' Sun 1
  ('011fce08-f791-4fca-b2b9-9e587109bf0c', '9781626925274', '2017-07-11'), -- Dreamin' Sun 2
  ('5f952474-1abc-4bd1-9b6c-bafc670387c5', '9781626925458', '2017-09-19'), -- Dreamin' Sun 3
  ('4bc403eb-c084-4c41-9e25-80d240c56878', '9781626925755', '2017-11-07'), -- Dreamin' Sun 4
  ('8a6d1520-eedf-47a9-b400-32edd12073f3', '9781626926714', '2018-01-02'), -- Dreamin' Sun 5
  ('c40fdc1e-6432-4af2-8125-6a28d64e066b', '9781626928268', '2018-07-31'), -- Dreamin' Sun 7
  ('27ab78a9-4af0-44e1-b595-0c4c80333580', '9781626929159', '2018-10-30'), -- Dreamin' Sun 8
  ('cc47d004-3283-41b3-926c-6e0b5379cf58', '9798888438121', '2024-10-29'), -- Drugstore in Another World: The Slow Life of a Cheat Pharmacist 9
  ('0095073b-8eaa-404e-9f98-a99bca7dd0e5', '9798891605190', '2025-04-22'), -- Drugstore in Another World: The Slow Life of a Cheat Pharmacist 10
  ('5fe3d364-ec24-4ded-affd-e7cca88af3d9', '9798893736168', '2025-09-02'), -- Drugstore in Another World: The Slow Life of a Cheat Pharmacist 11
  ('906813a5-4ab2-446c-9a84-dfbada5c098d', '9798895614433', '2026-03-31'), -- Drugstore in Another World: The Slow Life of a Cheat Pharmacist 12
  ('83bd2f88-efc8-4358-b15c-3401d6492340', '9798897655632', '2026-09-08'), -- Drugstore in Another World: The Slow Life of a Cheat Pharmacist 13
  ('98b7ecf5-699e-4efa-8533-33151a3aa150', '9781645054474', '2020-06-02'), -- Dungeon Builder: The Demon King’s Labyrinth is a Modern City! 2
  ('ddeab7d8-31bf-4469-bd78-f84c2ecfeec0', '9781645057741', '2020-11-24'), -- Dungeon Builder: The Demon King’s Labyrinth is a Modern City! 3
  ('bc61e402-adb2-4e9e-b407-acfaba9468fc', '9781685795641', '2023-12-05'), -- Dungeon Builder: The Demon King’s Labyrinth is a Modern City! 8
  ('daa5510d-7c5a-453b-b591-fe371ca3eaa4', '9798893733051', '2025-06-17'), -- Dungeon Builder: The Demon King’s Labyrinth is a Modern City! 11
  ('28dac085-8c67-4830-9c34-7b099534f266', '9781638588900', '2024-02-27'), -- DUNGEON DIVE: Aim for the Deepest Level 5
  ('0ad54fd9-4b12-410f-adba-fed7ca02a618', '9798897653317', '2026-03-31'), -- DUNGEON DIVE: Aim for the Deepest Level 8
  ('c6d12921-5c2e-4cea-abf3-7ab3e3f071b0', '9798897652204', '2026-04-07'), -- Dungeon Elf: What's a Dungeon without Treasure Chests? 1
  ('d50256b4-7659-4ea6-b35b-2332ead27ef3', '9798897659074', '2026-09-01'), -- Dungeon Elf: What's a Dungeon without Treasure Chests? 2
  ('375e531b-b7c2-4bf6-b8d3-3e74a0b5835c', '9798893731330', '2025-03-25'), -- Dungeon Friends Forever 4
  ('56f0dc95-5a87-4cc2-845f-1698b0368613', '9798895612354', '2026-03-17'), -- Dysfunctional Family Theory 2
  ('77795675-303b-40ef-88a5-bfed9f29f840', '9798893731347', '2025-07-01'), -- Easygoing Territory Defense by the Optimistic Lord: Production Magic Turns a Nameless Village into the Strongest Fortified City 5
  ('47487696-d3ac-4170-9e05-a883306bce45', '9798898631796', '2026-12-08'), -- Easygoing Territory Defense by the Optimistic Lord: Production Magic Turns a Nameless Village into the Strongest Fortified City 8
  ('3cc7521d-1cad-4085-b3e1-ec42afa2907a', '9798898630676', '2026-10-06'), -- Even the Student Council Has Its Holes! 1
  ('f4c77952-7d12-4185-bca6-399c6ec088ab', '9798898630683', '2026-12-08'), -- Even the Student Council Has Its Holes! 2
  ('5c59d1ae-0e88-4cfd-aeca-2fa28f118506', '9781645059578', '2021-02-09'), -- Even Though We’re Adults 1
  ('eaab1903-cb43-4338-b571-491649619902', '9798897653331', '2026-04-28'), -- Failure Frame: I Became the Strongest and Annihilated Everything With Low-Level Spells 12
  ('d0e331c6-5700-434c-8d2d-5ee4b1bac1f8', '9798898631819', '2026-10-27'), -- Failure Frame: I Became the Strongest and Annihilated Everything With Low-Level Spells 13
  ('b290aff9-79a6-44f0-941f-4760af1254d4', '9781626929357', '2018-10-16'), -- Fairy Tale Battle Royale 1
  ('83574926-9012-408f-b31b-16409bb56d24', '9781626929913', '2019-02-19'), -- Fairy Tale Battle Royale 2
  ('2f9b55ae-c5af-4e99-9511-122b0552f99d', '9798888778463', '2026-10-20'), -- Fan/Girl x Call/Boy 1
  ('f70d8ef6-43a5-4611-bea1-a2f85378793b', '9781632368843', '2019-09-10'), -- Fate/Grand Order -mortalis:stella- 1
  ('7c67672a-735d-4e8d-a444-34b1832fefb3', '9798888772034', '2025-08-12'), -- Fed Up With Being the Spoiled Queen's Genius Butler, I Ran Away and Built the World's Strongest Army 2
  ('6eafba99-61f4-4510-a678-2e9bd6db15a0', '9798897651634', '2026-03-24'), -- Fluffy Café in Another World 1
  ('85bc9488-4dab-402a-9d84-36e4d9d98d99', '9798897651658', '2026-09-15'), -- Fluffy Café in Another World 3
  ('ef58eef8-2297-4f57-9fac-8f75ecd37cde', '9798888432365', '2016-05-31'), -- Franken Fran (omnibus) 2
  ('ddf16f04-0214-4aa0-9f98-406fba34891a', '9798888432372', '2016-09-27'), -- Franken Fran (omnibus) 3
  ('5a6a28e9-ee7b-4a16-ada1-abe9abdc23c2', '9798888432389', '2017-01-17'), -- Franken Fran (omnibus) 4
  ('667b32dd-7f56-4f15-8dc5-61a4714836e3', '9798891609686', '2025-05-27'), -- Free Life Fantasy Online: Immortal Princess 10
  ('372b027a-3654-41dc-86d8-5762a00b43f9', '9798895613344', '2026-05-26'), -- Free Life Fantasy Online: Immortal Princess 13
  ('dedea572-9a55-4b75-b733-0f956c69f1ee', '9781647295707', '2026-03-31'), -- Fruit of the Underworld 1
  ('ec458a06-5cc4-47a7-844a-cdbb6c1fe757', '9781647295899', '2026-07-28'), -- Fruit of the Underworld 2
  ('b9c75778-33f6-4265-bbac-4591dee994b3', '9781626920439', '2015-04-14'), -- Gakuen Polizi 2
  ('dfe66454-cd58-40d3-80e9-4cb70a0e1ac8', '9798888777121', '2026-05-26'), -- GALAXIAS 2
  ('487463d8-f6e1-4106-8fdf-b96291b3110e', '9798888777138', '2026-08-25'), -- GALAXIAS 3
  ('30b6a8e6-6eed-49c7-8a74-11515f235ec5', '9798893736144', '2025-08-05'), -- Gaman shinaide, Hades-sama. ~Reikoku na Meiou no Jun'ai wa Michishirenai hodo Fukakude, Omoi~ 1
  ('98d4fa01-27c8-41b6-961c-97112eb61fc3', '9798895617571', '2026-04-14'), -- Gaman shinaide, Hades-sama. ~Reikoku na Meiou no Jun'ai wa Michishirenai hodo Fukakude, Omoi~ 3
  ('a738776c-5ba2-42b7-acec-b1610380572b', '9798898631505', '2026-08-18'), -- Gaman shinaide, Hades-sama. ~Reikoku na Meiou no Jun'ai wa Michishirenai hodo Fukakude, Omoi~ 4
  ('947f7fae-6149-48cc-b7d1-74bb3d5aa424', '9798888436288', '2024-04-16'), -- Gap Papa: Daddy at Work and at Home 4
  ('c9410c82-7baf-4167-92f3-1139c63daae8', '9798888773321', '2025-03-25'), -- Gazing at the Star Next Door 5
  ('879cde15-4a0c-4d65-b4e7-99d0b75008a2', '9798888774700', '2025-07-15'), -- Gazing at the Star Next Door 6
  ('3f6115e0-4f3c-46bd-9bf0-a6580944fcda', '9798888775769', '2025-11-18'), -- Gazing at the Star Next Door 7
  ('1040e743-7727-4dd7-a5bd-b967c9d177b3', '9798888778098', '2026-05-11'), -- Gazing at the Star Next Door 8
  ('06a46e18-2eed-4c38-92ed-a5b51ec0daf8', '9781626925861', '2017-11-14'), -- Generation Witch 2
  ('78cadab9-5932-4a6c-aa16-e61ecfa3afed', '9781626926936', '2018-09-25'), -- Generation Witch 3
  ('a64e73ff-3262-4d34-89c6-d27511f62972', '9798895618431', '2026-02-17'), -- Get Married So I Can Curse Your Firstborn and Finally Be Free! 1
  ('7a050b7f-36a3-4c36-af87-5825ea39e1db', '9798897659869', '2026-10-27'), -- Get Married So I Can Curse Your Firstborn and Finally Be Free! 3
  ('09206061-18e3-43f3-b0ee-32b783444d87', '9798895619926', '2026-02-03'), -- Ghost and Witch 1
  ('13453f64-01ec-403b-8c52-135892662d12', '9798895619933', '2026-06-02'), -- Ghost and Witch 2
  ('8afb0ba6-0bac-4166-8236-56ee908cc9fe', '9798897652075', '2026-10-20'), -- Ghost and Witch 3
  ('4ff34a50-a95c-4a41-a85b-d31ab066823d', '9781626924727', '2017-04-18'), -- Ghost Diary 1
  ('94dde1d3-b444-403a-b266-1045b36c96a7', '9781626925007', '2017-07-11'), -- Ghost Diary 2
  ('8fabba8a-ba58-4ac1-9328-606e777714d6', '9781626925595', '2017-10-17'), -- Ghost Diary 3
  ('2a46243f-a200-42dc-be62-eb4b42d06eb6', '9781935429852', '2011-05-24'), -- Ghost in the Shell: Stand Alone Complex 1
  ('f6525630-596b-4277-b266-c659dd69a2b5', '9781935429869', '2011-11-29'), -- Ghost in the Shell: Stand Alone Complex 2
  ('f21806ae-07e8-4fcb-b5db-2fda98fb14c5', '9781626928169', '2018-07-03'), -- Giant Spider & Me: A Post-Apocalyptic Tale 2
  ('ed63ed6a-ff28-4802-849b-06d0bdc2a63c', '9798898630713', '2026-09-15'), -- Gilded Seven 1
  ('0b672ec2-b8d9-46eb-9731-3d1c7411a998', '9781632367747', '2018-12-31'), -- Go-Toubun no Hanayome 1
  ('92c6b0c1-2709-40e8-ab98-57f0a6b58f0d', '9781632367754', '2019-03-05'), -- Go-Toubun no Hanayome 2
  ('dc7280bb-a8aa-4302-a723-4e7791336491', '9781632367761', '2019-05-21'), -- Go-Toubun no Hanayome 3
  ('a06d21de-a839-4e79-b6fa-fd4af81f0b09', '9781632368539', '2019-07-16'), -- Go-Toubun no Hanayome 4
  ('890d9a11-29e0-49cb-8ae1-b01b2e751b36', '9781632368546', '2019-09-24'), -- Go-Toubun no Hanayome 5
  ('de70aab1-2a44-483a-9950-e087170dae24', '9781632368553', '2019-11-05'), -- Go-Toubun no Hanayome 6
  ('241951e8-1d85-4c7c-94cb-dc25f4c264d2', '9781632368997', '2020-01-28'), -- Go-Toubun no Hanayome 7
  ('bdf25ee4-5eb2-49d4-a77b-b6e3a2416d6e', '9781632369192', '2020-03-10'), -- Go-Toubun no Hanayome 8
  ('63c32ce8-404a-4a82-b2de-478b391043e4', '9781632369963', '2020-09-01'), -- Go-Toubun no Hanayome 10
  ('d3a4db22-ff68-42fe-a1d9-6ee2a7338edf', '9781646510603', '2020-11-24'), -- Go-Toubun no Hanayome 11
  ('9cf8744b-bbaf-468b-8485-fbcf44e05fae', '9781646510610', '2021-01-12'), -- Go-Toubun no Hanayome 12
  ('7ebed1a7-489b-4925-816d-18298185c8e1', '9781646510627', '2021-03-30'), -- Go-Toubun no Hanayome 13
  ('3377fb8b-5f68-4a27-9e09-6ceda0bd2a64', '9781646511631', '2021-07-20'), -- Go-Toubun no Hanayome 14
  ('362124a6-d00a-4189-baa3-951036ed2980', '9798898636852', '2026-11-10'), -- Good Morning, Good Night, and See You Tomorrow 1
  ('9c3b4e6f-a0cf-4d11-ab60-ed7ff52d58d0', '9781632368911', '2019-12-10'), -- Granblue Fantasy 2
  ('f0e9e408-35ca-4104-a7c5-f974f7fa6e7c', '9798888776728', '2026-08-18'), -- Grand Blue Dreaming 24
  ('be60cb86-f4df-4d7f-b996-eca63e3cb930', '9798888779118', '2026-12-01'), -- Grand Blue Dreaming 25
  ('f90cebef-8c20-41f3-ac4c-fe8d87f16928', '9781685797645', '2023-12-05'), -- Grandmaster of Demonic Cultivation: Mo Dao Zu Shi 4
  ('c1da0bda-a206-4059-9b4e-b42ad759db6b', '9781685797652', '2024-02-06'), -- Grandmaster of Demonic Cultivation: Mo Dao Zu Shi 5
  ('891e516b-d9b0-4aa4-8f50-e5eb34902907', '9798891601321', '2025-03-04'), -- Grandmaster of Demonic Cultivation: Mo Dao Zu Shi 9
  ('3e58dac1-4fc7-44b1-a421-318e86445d8d', '9798891609785', '2025-08-26'), -- Grandmaster of Demonic Cultivation: Mo Dao Zu Shi 10
  ('8dfc3b8b-15f7-4b05-bf60-25352aadb553', '9798893736212', '2025-09-30'), -- Grandmaster of Demonic Cultivation: Mo Dao Zu Shi 11
  ('947bd82e-a181-4e67-a50c-91bd967d8b19', '9798893736229', '2025-12-30'), -- Grandmaster of Demonic Cultivation: Mo Dao Zu Shi 12
  ('f414347b-3e7d-4a6b-8ea2-1134a72d8cc5', '9798893736236', '2026-03-03'), -- Grandmaster of Demonic Cultivation: Mo Dao Zu Shi 13
  ('817d221e-c3dc-4c7e-8a27-3d0f3655fdc6', '9781932234893', '2012-03-27'), -- GTO: 14 Days in Shonan 2
  ('5a0de349-c61c-468d-87a5-d3373b8416ab', '9781932234985', '2012-09-25'), -- GTO: 14 Days in Shonan 5
  ('c21adb0f-fccc-4681-9d40-27f14465efb6', '9781935654629', '2013-03-26'), -- GTO: 14 Days in Shonan 8
  ('05f0cfb6-c591-44c9-87af-4d4f2a5bc9b6', '9781935654636', '2013-05-28'), -- GTO: 14 Days in Shonan 9
  ('08d2a9f0-6d09-439d-a5b8-e7a70c349f0f', '9781932234978', '2012-10-30'), -- GTO: The Early Years - Shonan Junai Gumi 15
  ('c8484283-8270-42e3-8f4e-bd237ce7f0e0', '9781937867171', '2013-02-05'), -- Haganai: I Don't Have Many Friends 2
  ('d2de2e6c-aeba-427c-aa43-c5f38482d9c4', '9781937867706', '2013-10-15'), -- Haganai: I Don't Have Many Friends 4
  ('87897ace-82e5-49c1-b1e6-2757841e1598', '9781937867867', '2014-01-21'), -- Haganai: I Don't Have Many Friends 5
  ('891a96c5-b8c6-4c40-928f-0421382e422c', '9781626920446', '2014-08-19'), -- Haganai: I Don't Have Many Friends 8
  ('a7760ddf-d781-4a4a-ab5f-2aa09333587b', '9781626920774', '2014-10-21'), -- Haganai: I Don't Have Many Friends 9
  ('eb2c7a06-acf8-4e2a-91af-41073bcc041b', '9798898634704', '2026-12-08'), -- Hanaori-san Still Wants to Fight in the Next Life (omnibus) 1
  ('1c8fcd6a-fd74-489d-acdc-d3121786c4fe', '9781632363633', '2016-09-27'), -- Happiness (OSHIMI Shuzo) 1
  ('b3758b82-80ee-4fe0-9921-cb8ef6607910', '9781632363640', '2016-11-29'), -- Happiness (OSHIMI Shuzo) 2
  ('d1469c19-d207-4ac3-9a0b-c3b25b035218', '9781632363923', '2017-02-14'), -- Happiness (OSHIMI Shuzo) 3
  ('272fd7e8-64a6-4815-b176-0f58ad88a08e', '9781632363930', '2017-04-25'), -- Happiness (OSHIMI Shuzo) 4
  ('a6d4ce51-01a5-424a-8c16-d51ce6f7ea21', '9781632364333', '2017-07-18'), -- Happiness (OSHIMI Shuzo) 5
  ('a1f77dc6-f2f1-4b0c-bb21-0d4015baa1cf', '9781632364838', '2017-12-19'), -- Happiness (OSHIMI Shuzo) 6
  ('66b34e8b-04ce-42db-a16e-680f0d88a974', '9781632365521', '2018-05-08'), -- Happiness (OSHIMI Shuzo) 7
  ('083e587e-df46-4620-85de-8ba0f60c8192', '9781632366696', '2018-11-06'), -- Happiness (OSHIMI Shuzo) 8
  ('76d6719c-551c-4b77-8e9f-4acc4b1d6979', '9781632367945', '2019-06-18'), -- Happiness (OSHIMI Shuzo) 9
  ('2adc4ca3-bfae-4e82-bb71-b5ea1a7611d4', '9781632368386', '2019-12-24'), -- Happiness (OSHIMI Shuzo) 10
  ('59af6f79-4fbc-48c0-b0b3-c226be5c9349', '9781626921962', '2015-08-04'), -- Haven't You Heard? I'm Sakamoto 1
  ('1e2bf81d-4382-4ca4-9ed8-66e224418ee3', '9781626922204', '2015-11-17'), -- Haven't You Heard? I'm Sakamoto 2
  ('f231fb98-bb98-437c-ba60-56dfda8744ee', '9781626922518', '2016-04-26'), -- Haven't You Heard? I'm Sakamoto 3
  ('758ab8af-688f-4982-bfef-68143d8cdcbe', '9781626922884', '2016-07-26'), -- Haven't You Heard? I'm Sakamoto 4
  ('119bf1e1-cba4-4087-adb3-05f32cf23d10', '9781648276026', '2021-10-05'), -- Headhunted to Another World: From Salaryman to Big Four! 1
  ('03660587-d700-4325-89fe-9ab1b397c87d', '9798891609273', '2025-04-22'), -- Headhunted to Another World: From Salaryman to Big Four! 8
  ('20311645-37f8-4a2e-babe-4e5623df2c33', '9798895615737', '2026-03-31'), -- Headhunted to Another World: From Salaryman to Big Four! 10
  ('582a4ec0-b90f-4b2e-9215-2c8a2f74e860', '9781945054327', '2017-10-17'), -- Helvetica Standard 1
  ('f751747f-9737-4ed1-978b-6a672ad5e20d', '9781945054334', '2017-12-05'), -- Helvetica Standard 2
  ('2d456393-92f2-4a94-bf10-b2eb35476cf4', '9798893734171', '2025-06-24'), -- Himegasaki Sakurako Is a Hot Mess 1
  ('738f5ac2-d214-4609-aace-60d51ae947fb', '9798893737271', '2025-09-30'), -- Himegasaki Sakurako Is a Hot Mess 2
  ('8f440d50-52ba-47a6-a397-d3f417ba93c5', '9798893737288', '2025-12-23'), -- Himegasaki Sakurako Is a Hot Mess 3
  ('897d3a31-018c-40b7-aa1d-753ff672fe33', '9798893737295', '2026-04-07'), -- Himegasaki Sakurako Is a Hot Mess 4
  ('6cdda176-c1ac-4902-8ea1-b2124c2a0fad', '9798895613573', '2026-08-04'), -- Himegasaki Sakurako Is a Hot Mess 5
  ('c81bc3f6-e105-4c98-941c-e3e024707489', '9798897652693', '2027-01-12'), -- Himegasaki Sakurako Is a Hot Mess 6
  ('eaf9b5f9-1108-47ad-ac6c-a33e311e90bd', '9798897651344', '2026-03-24'), -- His Little Amber 1
  ('2fd4cb52-9887-4987-b4c2-7248864fb3d4', '9798897651351', '2026-08-04'), -- His Little Amber 2
  ('13a3ff31-d1dd-4fa1-959c-b78bc585f5ab', '9798891609082', '2025-03-25'), -- His Majesty the Demon King’s Housekeeper 9
  ('4c6a6b9e-8c7b-4635-857d-46a07f1cedb2', '9798893730067', '2025-07-29'), -- His Majesty the Demon King’s Housekeeper 10
  ('4941529b-8d53-4b6a-af4d-b18e2291c26a', '9798895610893', '2025-12-23'), -- His Majesty the Demon King’s Housekeeper 11
  ('73b46404-4d91-474f-9a96-f80223ef5918', '9798897651368', '2026-03-31'), -- His Majesty the Demon King’s Housekeeper 12
  ('b22363ce-d68c-4a48-a634-56a6ca423e24', '9798895612767', '2025-08-26'), -- Hitomi-chan is Shy With Strangers 11
  ('528f4658-1fed-4160-bfa6-36ba41cc574b', '9798895616772', '2026-04-14'), -- Hitomi-chan is Shy With Strangers 12
  ('e1ab51e3-0629-400d-b995-5f0efa1efe95', '9798888777015', '2026-06-23'), -- Hitting Rewind With You 3
  ('61ebb1f6-4ac7-4771-a097-75fe28e00c1c', '9798888778104', '2026-08-18'), -- Hitting Rewind With You 4
  ('f6e8d559-1218-4497-8918-54af6a5c11dd', '9798888773604', '2026-01-27'), -- Honeko Akabane’s Bodyguards 7
  ('18c81962-0e19-4a7a-859c-6cd843a567e1', '9798888773796', '2026-03-31'), -- Honeko Akabane’s Bodyguards 8
  ('bda17bd7-59bb-4f96-9485-b73855e11ed4', '9798888774755', '2026-05-26'), -- Honeko Akabane’s Bodyguards 9
  ('b8df1e47-8a33-4750-a90f-6404e8ec5656', '9798893736335', '2025-08-26'), -- How Do I Turn My Best Friend Into My Girlfriend? 4
  ('b78ae44a-14af-43ee-aa3c-4350d1a48603', '9798895619940', '2026-02-24'), -- How Do I Turn My Best Friend Into My Girlfriend? 5
  ('3b023687-07e7-4f8d-ba13-4f9495b0bdf2', '9798888775585', '2026-02-10'), -- How I Met My Soulmate 6
  ('8708ff87-bbdf-4fb4-ac9b-8a31f7b9e8ca', '9798888777251', '2026-05-19'), -- How I Met My Soulmate 7
  ('25656276-32a7-4f4b-b14c-9a9e82093ce8', '9781645058540', '2020-12-01'), -- How Many Light-Years to Babylon? 1
  ('3c20b9a5-bc2c-4ce8-93ed-6214a2ba1c32', '9798888433553', '2024-04-16'), -- How NOT to Summon a Demon Lord 18
  ('32d67df1-9f5b-46d1-b7a5-c5ecacbf76b6', '9798891605282', '2025-04-08'), -- How NOT to Summon a Demon Lord 21
  ('b4a42be1-58b3-4c4f-a37d-a27e601a5b51', '9798893733525', '2025-08-05'), -- How NOT to Summon a Demon Lord 22
  ('2462cb9f-9094-452a-9d20-dbb40c862217', '9798893738124', '2026-04-07'), -- How NOT to Summon a Demon Lord 24
  ('006a191e-f832-4728-a501-0f644a37434d', '9798895617601', '2026-10-20'), -- How NOT to Summon a Demon Lord 25
  ('c1e795c0-f552-461e-b90b-d2494c3124ad', '9798900741604', '2026-09-01'), -- How to Grill Our Love 1
  ('b5cc37df-427d-4f2d-8075-d7d1d462756a', '9798900741611', '2026-10-20'), -- How to Grill Our Love 2
  ('833db691-570f-4209-85f5-572e296f88f2', '9798900741628', '2026-11-17'), -- How to Grill Our Love 3
  ('35b9b4f3-4351-474a-94c9-28afa1627cb3', '9798900741635', '2026-12-22'), -- How to Grill Our Love 4
  ('37509c0e-d950-4a7f-9c28-9cbcf4b298e9', '9798900741642', '2027-01-19'), -- How to Grill Our Love 5
  ('c5ea8415-53a8-4b11-ab02-b80c49d7b1b4', '9798900741819', '2027-02-16'), -- How to Grill Our Love 6
  ('a652314f-3e49-411c-ae7f-e8bee35489ff', '9798900741826', '2027-03-23'), -- How to Grill Our Love 7
  ('2ad1d6a4-4a0b-4823-bb99-8cfe2d5de250', '9798900740041', '2026-05-26'), -- How to Treat a Lady Knight Right 1
  ('c51da919-eb00-4185-a17f-eb6e40f5e39d', '9798900740058', '2026-06-30'), -- How to Treat a Lady Knight Right 2
  ('72ee6e38-27d4-4918-b508-5bc4ac5c9da5', '9798900740447', '2026-07-14'), -- How to Treat a Lady Knight Right 3
  ('037c2397-6f0d-45ec-b4c2-6dcff24744ab', '9798900740454', '2026-08-11'), -- How to Treat a Lady Knight Right 4
  ('c0436291-2079-4f79-83c2-382c58bdd372', '9798900740461', '2026-09-15'), -- How to Treat a Lady Knight Right 5
  ('db767011-76d4-4b4c-bd5e-c4c5622e2f3f', '9798900740478', '2026-10-13'), -- How to Treat a Lady Knight Right 6
  ('aedaa2e2-f2c3-4d2d-b324-a1f852ea5e02', '9798900740485', '2026-11-10'), -- How to Treat a Lady Knight Right 7
  ('957a07cd-8547-4dde-9dac-36b5d54c2493', '9781626929135', '2018-10-09'), -- How to Treat Magical Beasts: Mine and Master’s Medical Journal 2
  ('bd544224-c34f-403c-ad05-a9cfd5bb33ca', '9781642750058', '2019-04-23'), -- How to Treat Magical Beasts: Mine and Master’s Medical Journal 3
  ('838cb36d-56cf-466c-9f02-f9ffb4ac4a74', '9781645054481', '2021-03-30'), -- How to Treat Magical Beasts: Mine and Master’s Medical Journal 5
  ('5a78cbff-31c7-487c-ae19-7d93c01ff54b', '9798897653386', '2026-07-14'), -- Hunting in Another World With My Elf Wife 7
  ('a112253a-f030-4e60-8900-6d0237a9b216', '9798895616802', '2025-09-23'), -- I Abandoned My Engagement Because My Sister is a Tragic Heroine, but Somehow I Became Entangled with a Righteous Prince 4
  ('41926d6c-3e50-4398-8692-1fbee4a2fe43', '9798888771112', '2024-07-23'), -- I Can't Say No to the Lonely Girl 3
  ('ba3153a6-baf2-4766-814c-37583c9738db', '9798888431276', '2024-10-01'), -- I Get the Feeling That Nobukuni-san Likes Me 4
  ('369222fc-9c4b-4ae1-808d-1b3d7ccc26cd', '9798891609228', '2025-04-15'), -- I Get the Feeling That Nobukuni-san Likes Me 6
  ('6ca7e698-ba86-4901-86e7-9d7fd895cb76', '9798895611807', '2025-09-16'), -- I Get the Feeling That Nobukuni-san Likes Me 7
  ('0140bd5a-a9f5-47f9-82d7-5d8e5645214d', '9781648273629', '2025-03-04'), -- I Got Married to the Girl I Hate Most in Class 1
  ('73de28d5-99f4-4b70-9674-081faf392c07', '9798893731439', '2025-06-03'), -- I Got Married to the Girl I Hate Most in Class 2
  ('c5b30563-627c-4082-97f7-ff8600003f47', '9798893733549', '2025-09-02'), -- I Got Married to the Girl I Hate Most in Class 3
  ('37268b16-69c4-4a23-86ed-68c721aef773', '9798893736342', '2026-03-03'), -- I Got Married to the Girl I Hate Most in Class 5
  ('26932ec2-37fb-49ef-b7a4-143efe68701a', '9798895610916', '2026-06-02'), -- I Got Married to the Girl I Hate Most in Class 6
  ('eac6107b-5464-4ccc-b518-6132afdf6138', '9798897651177', '2026-09-01'), -- I Got Married to the Girl I Hate Most in Class 7
  ('b7f9a5b0-5ee7-4e73-a74b-cd244165645f', '9798888433577', '2024-04-09'), -- I Married My Female Friend 2
  ('e6b24c6f-5acd-4f3c-b5bf-2f5e0fb3f792', '9798893731446', '2025-05-27'), -- I Quit My Apprenticeship as a Royal Court Wizard to Become a Magic Item Craftswoman 3
  ('e2e3d4b4-564f-48fe-bcb8-96ed35494f6d', '9798895616833', '2025-09-23'), -- I Think I Turned My Childhood Friend Into a Girl 9
  ('744ea082-a9e6-4e08-a345-2089d84c586f', '9798897652105', '2026-03-24'), -- I Think I Turned My Childhood Friend Into a Girl 10
  ('0c8b0a5d-e12c-449e-8ead-7b421f9c9845', '9798891608818', '2025-05-06'), -- I Want to Escape from Princess Lessons 2
  ('30a41d94-4526-45f6-bfa5-cb242e84c254', '9798891609488', '2025-08-19'), -- I Want to Escape from Princess Lessons 3
  ('b44a8acd-ffc5-4e81-8478-9985ba49e42e', '9798893734195', '2026-03-10'), -- I Want to Escape from Princess Lessons 4
  ('edbdd178-58d8-44a6-be24-f1f88384bc10', '9798893736359', '2026-07-07'), -- I Want to Escape from Princess Lessons 5
  ('b2837661-92e9-437c-923f-36c0d68a31ed', '9798888773826', '2025-06-10'), -- I Want to Love You Till Your Dying Day 3
  ('ff496ee2-8a19-4b3f-bf9f-f7c6c69a838b', '9798888773833', '2025-08-12'), -- I Want to Love You Till Your Dying Day 4
  ('0e0fbb2c-c800-4a85-b086-146c090aa5a1', '9798888773840', '2025-10-14'), -- I Want to Love You Till Your Dying Day 5
  ('1b0d8c57-d139-4037-ba3e-49536d52c6aa', '9798888776605', '2026-02-10'), -- I Want to Love You Till Your Dying Day 7
  ('19df3465-26d0-4776-a722-3d57a93d147d', '9798897657520', '2026-07-14'), -- I'm Fine With Being The Second Girlfriend 1
  ('04172c15-a7e0-4175-b385-9a99a6b0a49f', '9798897657605', '2026-11-10'), -- I'm Fine With Being The Second Girlfriend 2
  ('e7b6d60a-e757-4c5d-8454-2843e498f6dc', '9798893734638', '2025-11-11'), -- I'm in Love with the Older Girl Next Door 3
  ('2446e5d2-9d35-406d-b59f-cb1ed65f302b', '9798893739770', '2025-09-02'), -- I'm Running for Crown Princess, but All I Want is a Steady Paycheck! 1
  ('50036504-7a49-47a9-97e4-13ccbfd9f555', '9798893739787', '2026-01-06'), -- I'm Running for Crown Princess, but All I Want is a Steady Paycheck! 2
  ('ec5f6766-b4f8-4e68-8167-ee8bf5c6ed88', '9798893739794', '2026-05-12'), -- I'm Running for Crown Princess, but All I Want is a Steady Paycheck! 3
  ('0126654b-c0e5-44a9-b85c-56ccdd2fb8c4', '9798897652136', '2026-06-16'), -- I'm the Heroic Knight of an Intergalactic Empire! 3
  ('da440e78-8429-4e52-a3b5-5212875fbcff', '9798893731507', '2025-04-29'), -- IDOL x IDOL STORY! 1
  ('0bd0c985-9d20-4746-86dc-94cec0ca25e7', '9798893736427', '2025-11-11'), -- Imaizumi Brings All the Gals to His House 4
  ('cfc3e613-cb6b-4c1b-ae27-1d1b0f0f5f91', '9798893736434', '2026-03-10'), -- Imaizumi Brings All the Gals to His House 5
  ('fb69bcd5-250b-4887-b484-4b7b8e9a7289', '9798895617663', '2026-07-07'), -- Imaizumi Brings All the Gals to His House 6
  ('103635a7-0870-45ab-9dd2-e7373342037e', '9798897652709', '2026-11-10'), -- Imaizumi Brings All the Gals to His House 7
  ('e877de9b-6c41-4172-850e-fd30d086606a', '9781942993599', '2016-07-26'), -- Immortal Hounds 1
  ('c5c5c6f9-480f-42cb-9e96-9fe9fa41ada4', '9781942993605', '2016-10-25'), -- Immortal Hounds 2
  ('dcef40eb-1a37-4ff4-b257-a67721f6b436', '9781942993612', '2017-01-24'), -- Immortal Hounds 3
  ('f23e28ea-ebdc-43c3-bd6b-3c0eddf35f3f', '9781942993872', '2017-04-18'), -- Immortal Hounds 4
  ('5f967c0c-11bf-47e0-b55d-9ce70d0c76a7', '9781945054273', '2017-07-11'), -- Immortal Hounds 5
  ('29211e97-c35b-4a66-86f7-f57967331a42', '9781945054570', '2018-01-30'), -- Immortal Hounds 6
  ('aff0fbc7-dac4-4c75-8280-913510980206', '9798893733143', '2025-07-15'), -- Imouto ni Kon'yakusha o Toraretara, Juuna Ouji ni Kyuukon Saremashita: Matatabi to shite Dekiai Saretemasu 4
  ('8daadf47-d128-4875-a791-0330caa9d091', '9781632363794', '2016-11-22'), -- In/Spectre 1
  ('29be4538-5de3-4288-9940-7e0e4b1c5127', '9781632363800', '2017-01-10'), -- In/Spectre 2
  ('1e135cbd-0875-4500-964b-1ca16e444739', '9781632363947', '2017-03-21'), -- In/Spectre 3
  ('7e7b7d0f-c6f7-4bc1-b9cd-3e5b66ba48db', '9781632363954', '2017-05-09'), -- In/Spectre 4
  ('27ae0bc5-a8ff-41ea-a327-256ded0f02dd', '9781632364340', '2017-07-18'), -- In/Spectre 5
  ('14261909-c08b-47af-8a22-c20544fe53ca', '9781632364852', '2017-09-26'), -- In/Spectre 6
  ('13ee876a-7c7e-4139-829c-245c7b8b0894', '9781632364869', '2018-04-10'), -- In/Spectre 7
  ('0ea5d592-5025-4113-97af-614593af1fe4', '9781632365538', '2018-08-14'), -- In/Spectre 8
  ('f048a09b-1bf5-4de3-b694-d27e69e32390', '9798888770542', '2024-08-27'), -- In/Spectre 20
  ('6cb1a76e-66f2-4bd6-93bd-3426246f2e4a', '9798893730128', '2025-07-15'), -- Into the Deepest, Most Unknowable Dungeon 11
  ('f0f57127-f95b-414a-8ee1-0668a6564a5f', '9798893736441', '2026-04-28'), -- Into the Deepest, Most Unknowable Dungeon 13
  ('9e332fb1-1d74-4cf0-b0ff-b48f871f9036', '9798895613627', '2026-08-18'), -- Into the Deepest, Most Unknowable Dungeon 14
  ('d8d4531d-2366-4644-8de3-e1cd8412e53d', '9780765322401', '2009-03-03'), -- Inukami! 2
  ('88ca5089-dbff-49e3-983f-c1a5df0bf528', '9780765323255', '2009-05-26'), -- Inukami! 3
  ('fc1820d1-df86-45ed-beb9-a9830f2ee03f', '9780765323910', '2009-09-29'), -- Inukami! 4
  ('843924f2-c881-46f1-bfb8-815a5e60060f', '9780765324115', '2010-01-05'), -- Inukami! 5
  ('7c238987-e212-4218-8683-2c2c809b047d', '9781648276552', '2021-12-21'), -- Isekai ni Kyuuseishu to shite Yobaremashita ga, Arasaa ni wa Muri nanode, Hissori Book Café Hajimemashita. 1
  ('81674bbe-74c0-497e-9b88-f0e184d2903c', '9781638580386', '2022-04-19'), -- Isekai ni Kyuuseishu to shite Yobaremashita ga, Arasaa ni wa Muri nanode, Hissori Book Café Hajimemashita. 2
  ('34ad1b57-64a1-422d-b88f-1bd07c703667', '9781638582441', '2022-07-05'), -- Isekai ni Kyuuseishu to shite Yobaremashita ga, Arasaa ni wa Muri nanode, Hissori Book Café Hajimemashita. 3
  ('3a580f95-5b73-4f24-8888-37c869515be5', '9781638587316', '2022-11-01'), -- Isekai ni Kyuuseishu to shite Yobaremashita ga, Arasaa ni wa Muri nanode, Hissori Book Café Hajimemashita. 4
  ('992d14ad-bca9-4303-9f91-e739f4b1d38a', '9781685795412', '2023-05-16'), -- Isekai ni Kyuuseishu to shite Yobaremashita ga, Arasaa ni wa Muri nanode, Hissori Book Café Hajimemashita. 5
  ('569636ef-d8d8-447e-9d4a-ef6c33731f8f', '9798891609624', '2025-05-20'), -- It Takes More than a Pretty Face to Fall in Love 2
  ('e2055267-67e0-4c46-810b-fecf8159ace0', '9798893734218', '2025-08-19'), -- It Takes More than a Pretty Face to Fall in Love 3
  ('078094e0-4d78-44f0-9009-f35d90e0f587', '9798893734232', '2026-03-24'), -- It Takes More than a Pretty Face to Fall in Love 5
  ('baa18d69-1d7e-4a44-9840-8660f2da44c1', '9798893736458', '2026-06-23'), -- It Takes More than a Pretty Face to Fall in Love 6
  ('29c39e25-3bff-4362-ae48-d43c068ef360', '9798895612132', '2026-07-28'), -- It's Just a Dream... Right?! 3
  ('3aec1f4e-78a1-4ae4-b627-6606e0b68cf7', '9798895613658', '2026-11-10'), -- It's Just a Dream... Right?! 4
  ('dd0bbdbe-d2a2-486d-ad05-66971536eaa8', '9798897655786', '2027-03-16'), -- It's Just a Dream... Right?! 5
  ('7727eddf-ceca-4d80-9bca-950fe3a6af23', '9798893736366', '2025-09-30'), -- I’ll Forget You Starting Today, Senpai! 2
  ('c0ca2f39-b799-413b-bd54-64c7c9e3f3e7', '9798895615393', '2025-09-30'), -- I’ll Never Be Your Crown Princess! – Betrothed 3
  ('0272e0f1-5d37-4f1a-bdf5-177cc507262f', '9781935934769', '2012-07-03'), -- Jack the Ripper: Hell Blade 1
  ('1d73fd07-c232-4cc3-992e-ebfea260a57d', '9781935934974', '2012-10-02'), -- Jack the Ripper: Hell Blade 2
  ('3e555c3c-c6bb-4bd2-8079-fec14b7bf012', '9781937867065', '2013-01-08'), -- Jack the Ripper: Hell Blade 3
  ('c3b16a58-732e-4915-bbc6-56ac16d83c12', '9781937867416', '2013-06-04'), -- Jack the Ripper: Hell Blade 4
  ('981ab0a3-85aa-4af4-ad79-0db8faf82159', '9781648276040', '2021-10-05'), -- Jikan Teishi Yuusha - Yomei 3-ka no Settei ja Sekai o Sukuu ni wa Mijika Sugiru 1
  ('b0484b6f-d24a-4f04-a86d-5f03ae98d089', '9781648276170', '2021-11-09'), -- Jikan Teishi Yuusha - Yomei 3-ka no Settei ja Sekai o Sukuu ni wa Mijika Sugiru 2
  ('a7f064b2-c811-4395-921c-ab0cf759c358', '9781648276408', '2022-01-04'), -- Jikan Teishi Yuusha - Yomei 3-ka no Settei ja Sekai o Sukuu ni wa Mijika Sugiru 3
  ('752dc6e9-e060-4d58-a0a4-877e69d75154', '9781638582274', '2022-04-26'), -- Jikan Teishi Yuusha - Yomei 3-ka no Settei ja Sekai o Sukuu ni wa Mijika Sugiru 4
  ('f5630403-aa16-4890-afa0-965f5dff8493', '9781638583462', '2022-07-12'), -- Jikan Teishi Yuusha - Yomei 3-ka no Settei ja Sekai o Sukuu ni wa Mijika Sugiru 5
  ('9b450a13-f45d-4bbc-93a3-39e74c2d5903', '9781638587330', '2023-02-21'), -- Jikan Teishi Yuusha - Yomei 3-ka no Settei ja Sekai o Sukuu ni wa Mijika Sugiru 6
  ('350b31f8-a246-4249-ba31-fadd6663d289', '9781638589693', '2023-06-20'), -- Jikan Teishi Yuusha - Yomei 3-ka no Settei ja Sekai o Sukuu ni wa Mijika Sugiru 7
  ('058fc42b-7794-4b68-b006-3c30aae22e93', '9781685795832', '2023-11-14'), -- Jikan Teishi Yuusha - Yomei 3-ka no Settei ja Sekai o Sukuu ni wa Mijika Sugiru 8
  ('c4d11d3f-fe02-4bd8-94ad-cb53fdaedfd4', '9798888432112', '2024-04-09'), -- Jikan Teishi Yuusha - Yomei 3-ka no Settei ja Sekai o Sukuu ni wa Mijika Sugiru 9
  ('3707ccab-5512-4c18-af9a-fbd7f4b2f4ad', '9798888438619', '2024-10-01'), -- Jikan Teishi Yuusha - Yomei 3-ka no Settei ja Sekai o Sukuu ni wa Mijika Sugiru 10
  ('ab921c2b-6b7f-418a-a321-6f665fdf1044', '9798888439807', '2024-12-24'), -- Jikan Teishi Yuusha - Yomei 3-ka no Settei ja Sekai o Sukuu ni wa Mijika Sugiru 11
  ('453d6afe-e643-417c-a2af-6c2580df33a0', '9798891609716', '2025-05-27'), -- Jikan Teishi Yuusha - Yomei 3-ka no Settei ja Sekai o Sukuu ni wa Mijika Sugiru 12
  ('3d780241-397a-4aa2-92ef-3298caf3b41a', '9798893733693', '2025-10-28'), -- Jikan Teishi Yuusha - Yomei 3-ka no Settei ja Sekai o Sukuu ni wa Mijika Sugiru 13
  ('60488c7d-7829-485f-913d-2b89d26f867c', '9798893737899', '2026-03-24'), -- Jikan Teishi Yuusha - Yomei 3-ka no Settei ja Sekai o Sukuu ni wa Mijika Sugiru 14
  ('909acac4-b137-47e6-9d91-e3fa06505bb7', '9798895614174', '2026-09-15'), -- Jikan Teishi Yuusha - Yomei 3-ka no Settei ja Sekai o Sukuu ni wa Mijika Sugiru 15
  ('8d1b48a4-3ba7-480c-b02f-6cb5fbb372dc', '9781647294724', '2025-11-04'), -- Juliet wo Ute 1
  ('8946e4b4-fb5f-49df-8a02-15419debe64c', '9781647294731', '2026-04-21'), -- Juliet wo Ute 2
  ('f28238c9-d665-4f09-9bfb-48961c3a5b84', '9781647295042', '2026-01-13'), -- KAIJIN FUGEKI: Kindled Spirits 1
  ('8cc055fb-fbcc-4699-91fa-2b1a05b2339c', '9781647295653', '2026-03-10'), -- KAIJIN FUGEKI: Kindled Spirits 2
  ('d4f52191-5271-4b48-83ad-6db3fdec8b81', '9781647295912', '2026-05-26'), -- KAIJIN FUGEKI: Kindled Spirits 3
  ('9ff8ac02-10ff-4e2d-a330-128cb237dedc', '9781647296414', '2026-09-15'), -- KAIJIN FUGEKI: Kindled Spirits 5
  ('3a36fe54-7547-42f3-b036-c996facf8c32', '9781647296421', '2026-11-17'), -- KAIJIN FUGEKI: Kindled Spirits 6
  ('1e217339-c0a0-4952-b9e1-5b972be24f3d', '9798893737028', '2025-08-05'), -- Kamisama Nanka Shinjinai Bokura no Eden 1
  ('8b28579d-bac8-4815-ab1c-c23c0eaf460a', '9798893737035', '2025-11-11'), -- Kamisama Nanka Shinjinai Bokura no Eden 2
  ('77fe052b-a234-461b-9beb-3dfba79b8ba7', '9798893737042', '2026-02-10'), -- Kamisama Nanka Shinjinai Bokura no Eden 3
  ('eef67910-e3b2-4493-b489-833fb74fda32', '9798893737059', '2026-06-09'), -- Kamisama Nanka Shinjinai Bokura no Eden 4
  ('7a2746e6-ae38-480f-a290-fb0a322d6884', '9798893734270', '2025-09-30'), -- Karate Survivor in Another World 8
  ('fcdc99a5-1c5a-41be-9773-81670575b712', '9798895615225', '2026-02-24'), -- Karate Survivor in Another World 9
  ('d56fdee4-5f92-4a3c-9504-7ae01f687b59', '9798897653430', '2026-10-06'), -- Kase-san and Yamada 5
  ('60b6094e-fd7a-4478-9378-044cb8c755d6', '9798893731545', '2025-04-29'), -- Kaya-chan Isn’t Scary 1
  ('f456b616-04d5-4929-9a6c-6274e9ba0afd', '9798893731552', '2025-07-15'), -- Kaya-chan Isn’t Scary 2
  ('41afbd86-3a04-4fb1-bf9d-1341278a1fbb', '9798893735383', '2026-01-06'), -- Kaya-chan Isn’t Scary 4
  ('7c1782ca-fb93-4613-b498-6a382af745b7', '9798893736465', '2026-05-12'), -- Kaya-chan Isn’t Scary 5
  ('af881ab2-7cbc-4cef-92c7-dd89e84e94f2', '9798895613672', '2026-10-06'), -- Kaya-chan Isn’t Scary 6
  ('32550d62-9e1e-4aec-8534-9d870c4609d9', '9798888771334', '2025-07-15'), -- Kei X Yaku: Bound by Law 7
  ('2a7d4cf7-908e-4c9e-bc57-98641ea046c8', '9798888772553', '2025-11-18'), -- Kei X Yaku: Bound by Law 9
  ('c633d977-3e93-4f5b-919c-1ba47d908a72', '9798888773383', '2026-01-20'), -- Kei X Yaku: Bound by Law 10
  ('4250ca06-5aeb-498c-98d6-856387848d11', '9798888774793', '2026-03-24'), -- Kei X Yaku: Bound by Law 11
  ('1cb310c6-94d8-47bb-9313-665e013df92e', '9798888776216', '2026-05-26'), -- Kei X Yaku: Bound by Law 12
  ('dbd4f1fb-7e8c-478a-9fca-b3017132468a', '9798888777312', '2026-07-21'), -- Kei X Yaku: Bound by Law 13
  ('cdd13879-c1df-4d4c-8d26-3ebc8e604919', '9781632364920', '2017-12-12'), -- Kigurumi Guardians 3
  ('fa737852-90ec-4296-8dba-8f70c8e418e6', '9798891601710', '2024-08-13'), -- Killer Shark in Another World 1
  ('97bf45ee-41ea-4d35-af1f-1c20ba5c29dd', '9798891605589', '2025-09-23'), -- Killer Shark in Another World 5
  ('b83055a7-3a17-407b-84b7-6cb83b29e2f8', '9798893736519', '2026-01-13'), -- Killer Shark in Another World 6
  ('14eafe9f-04be-4488-80f8-8c72a7d6a1c1', '9798893736526', '2026-07-07'), -- Killer Shark in Another World 7
  ('1685d5ca-1bc9-4180-8466-1f1cc7b8e777', '9798888779491', '2026-03-10'), -- Killing Line 1
  ('5fdc95f3-cff2-4818-9547-97908496dc86', '9798900740034', '2026-04-28'), -- Killing Line 2
  ('e401065a-1df4-4c81-b78b-ec0fab77969a', '9798900740324', '2026-05-26'), -- Killing Line 3
  ('e06fc2f5-32a3-40f1-b47f-5c3acc1ad6ca', '9798900740331', '2026-06-30'), -- Killing Line 4
  ('bb85babf-9e5c-4af6-9f9c-efe6fabc3511', '9798900740652', '2026-07-21'), -- Killing Line 5
  ('d63048d6-9b93-464d-9d13-696849cfc10c', '9798893731569', '2025-06-10'), -- King the Land 2
  ('285bb34e-d159-460d-8711-a41b9ac85823', '9798893736281', '2026-02-03'), -- Kiraide Isasete 6
  ('6d645b34-9288-45f8-96e5-efa4a59bcd8a', '9798897659111', '2026-08-11'), -- Kiraide Isasete 7
  ('4d211daf-a28f-4cc5-9f7d-6d421e4f457b', '9798888779088', '2026-12-08'), -- Kiss or Die Trying! 1
  ('c22d125a-7cdb-4d85-994c-928633a7bd6d', '9798895617670', '2026-02-24'), -- Kitayama and Minamiya 1
  ('463460c5-6b5d-4b0f-84f9-cfdf8bfccfb1', '9798895617687', '2026-05-26'), -- Kitayama and Minamiya 2
  ('3f26b795-734a-441d-a0c5-1735d8ddb9d9', '9798888774274', '2025-03-11'), -- Kowamote no Rinjin ga Ω datta Toki no Taishohou 1
  ('9738ddcf-3898-40c4-892b-2e2eda8c9766', '9798888436691', '2024-07-23'), -- Kuma Kuma Kuma Bear 9
  ('e666fdea-017c-4ff1-a80e-3025703e69d6', '9798891609280', '2025-04-01'), -- Kuma Kuma Kuma Bear 11
  ('e117b5c6-a7c4-426b-a332-99919ff7d011', '9798893736540', '2025-09-02'), -- Kuma Kuma Kuma Bear 12
  ('55f19502-1dd2-442b-83df-6403388dc1c5', '9798895616871', '2026-04-14'), -- Kuma Kuma Kuma Bear 13
  ('3082d3fe-f28e-4461-af27-392211214759', '9798898634957', '2026-12-01'), -- Lazy Girl Momogusa 1
  ('eb004aff-bfa5-4f10-a2a0-670333a3d820', '9798893736601', '2025-08-12'), -- Let's Buy the Land and Cultivate It in a Different World 8
  ('83d3401d-1f63-4ed3-920f-6fc116613cca', '9798895613184', '2026-01-27'), -- Let's Buy the Land and Cultivate It in a Different World 9
  ('99e59f17-fd67-4f40-a47e-349c58723e0e', '9798893736625', '2026-01-20'), -- Level 1 Demon Lord and One Room Hero 10
  ('a141a8a3-652e-423e-a9df-3a19b9adf82d', '9798893736632', '2026-05-19'), -- Level 1 Demon Lord and One Room Hero 11
  ('7fc426e0-64cc-4a60-8f91-4de01af53975', '9798895618455', '2026-02-10'), -- Lilia’s Pregnancy Spells the World’s End 1
  ('96d5a42e-7b75-4a91-bdde-d8a13e5fafa2', '9798895618462', '2026-06-09'), -- Lilia’s Pregnancy Spells the World’s End 2
  ('5e70611d-d088-4e85-a6dd-722d53012b42', '9798895618479', '2026-10-13'), -- Lilia’s Pregnancy Spells the World’s End 3
  ('77df9ecb-7b0d-4236-9b9c-f213a4320604', '9781935654605', '2013-01-22'), -- Limit 3
  ('a2b8caa5-8e86-4967-b99d-f8bef4805fd6', '9781935654650', '2013-05-21'), -- Limit 5
  ('723cf535-9a82-44a3-ae61-90451613bc7b', '9798898633028', '2026-10-13'), -- Living with My Old Cat 1
  ('cc8ebe64-8479-4a2f-8434-ea7c24f9fab1', '9781937867089', '2013-02-19'), -- Lizzie Newton: Victorian Mysteries 2
  ('f76f58ee-8c86-4e05-8a6a-3d954fa514d3', '9781647295752', '2026-03-03'), -- Lonely Deaths Lie Thick as Snow 1
  ('2158ba78-5e6e-4940-a562-bb8e376b50ba', '9781647296018', '2026-05-12'), -- Lonely Deaths Lie Thick as Snow 2
  ('169c8c41-7064-4890-906b-c64cf60abd51', '9781647296056', '2026-07-21'), -- Lonely Deaths Lie Thick as Snow 3
  ('16ff39c1-cb5c-4320-aede-322ad0933c77', '9781647296063', '2026-09-08'), -- Lonely Deaths Lie Thick as Snow 4
  ('107ea236-d297-49ca-bb33-eb050eff26c5', '9781647296070', '2026-11-03'), -- Lonely Deaths Lie Thick as Snow 5
  ('e9e51df6-ec6c-47b6-8c66-63ea9dff1c42', '9798893736663', '2025-08-12'), -- Long Period 1
  ('4f5a30f5-2253-4e94-931e-dce87fc73b0a', '9798893736670', '2025-12-16'), -- Long Period 2
  ('5f9e04a0-bd5b-477d-b968-8bb65b4cf4ce', '9798893739459', '2025-08-19'), -- Lost in the Cloud 1
  ('e9f01315-1b66-4d8b-bd07-47c90aefb22d', '9781638585657', '2022-09-27'), -- Love Is an Illusion! 1
  ('6e4ca407-2aa4-465a-8b85-e968e1ee89e0', '9798891606104', '2024-11-05'), -- Love Is an Illusion! ~The Queen~ 1
  ('f59c2961-c0e1-4504-b77c-304d9b44f404', '9798888776940', '2026-04-07'), -- Love Out on a Limb 1
  ('2cd8ab0b-fb46-4eec-8268-42eb71ba6351', '9798888776957', '2026-06-09'), -- Love Out on a Limb 2
  ('1b0fd989-3eb4-489a-ae1a-18df2ede72f4', '9798888776964', '2026-08-04'), -- Love Out on a Limb 3
  ('b1fc7188-01be-42c5-aa23-b76e9286059e', '9798888776971', '2026-10-27'), -- Love Out on a Limb 4
  ('ecd9224a-4c63-4067-90bc-8c5c85bce454', '9798888776988', '2026-12-08'), -- Love Out on a Limb 5
  ('cef34667-20dc-45c6-9268-da704d114aa6', '9798889336846', '2024-12-10'), -- Love, That's an Understatement 1
  ('f9304ff0-6205-48bf-8a06-19525d459dd9', '9798894780504', '2025-12-09'), -- Love, That's an Understatement 3
  ('9835e053-c412-482f-a150-3fb9af64fbdc', '9798894780511', '2026-03-03'), -- Love, That's an Understatement 4
  ('1703100d-9651-4801-ae2c-0d5439d4670a', '9798894780528', '2026-05-12'), -- Love, That's an Understatement 5
  ('4d1f4789-7ee9-4314-9313-51f7d245ea08', '9798888779415', '2026-08-18'), -- Love, That's an Understatement 6
  ('4fddf944-db05-4c22-8b0e-492cc3a7774c', '9798888779422', '2026-09-15'), -- Love, That's an Understatement 7
  ('ee870e58-f72a-4504-b521-454c2f8977c3', '9798900740904', '2026-10-13'), -- Love, That's an Understatement 8
  ('1d514773-f935-4ece-ba40-deae6ae24568', '9798891609631', '2025-05-20'), -- Loving Moon Dog 2
  ('4b0c0608-6d88-499d-8b86-a3c5a982a985', '9798891609648', '2025-08-19'), -- Loving Moon Dog 3
  ('466dd18f-25b7-43e7-b878-4cbb293fc267', '9798888778456', '2026-07-28'), -- Luca the Dragon Vet 1
  ('22e0deb9-901e-4177-8f14-32035453eff8', '9798888778548', '2026-11-03'), -- Luca the Dragon Vet 2
  ('8e4f61bf-8f65-4f23-afdd-1d32ea5d7935', '9781626924277', '2017-02-21'), -- Magia the Ninth 2
  ('9bfe55a7-5f14-402a-91c8-582cf84edfa5', '9798895616888', '2026-03-31'), -- Magic Artisan Dahlia Wilts No More 8
  ('765da4b3-4ab8-46cd-abd1-15c36ebab821', '9798888772973', '2025-07-15'), -- Magic Knight Rayearth 2 1
  ('f5ead5a9-e176-4a0b-ad3f-1ddca23e9688', '9798888772980', '2025-09-09'), -- Magic Knight Rayearth 2 2
  ('7b5b66ec-d5d8-4d9d-b830-6d074687d780', '9798888772997', '2025-11-25'), -- Magic Knight Rayearth 2 3
  ('b1b70a82-d6cd-4ac3-b00c-a9f58c5fd26a', '9798893739800', '2025-09-09'), -- Magic Maker -How to Create Magic in Another World- 1
  ('cc91ecd4-e046-4174-840d-42cfb02695cf', '9798893739817', '2026-01-13'), -- Magic Maker -How to Create Magic in Another World- 2
  ('12e67d98-f0c2-4dfc-af4d-87f18387106f', '9798893739824', '2026-05-12'), -- Magic Maker -How to Create Magic in Another World- 3
  ('fea185a4-524a-4c19-9c12-3fbf697cb75a', '9798891607576', '2025-05-13'), -- Magical Buffs: The Support Caster is Stronger Than He Realized! 3
  ('1ad3b436-63b2-44fd-8939-c95e200fded6', '9798893733563', '2025-09-23'), -- Magical Buffs: The Support Caster is Stronger Than He Realized! 4
  ('1df5d65d-326d-4a8c-b0af-6d39b12be39a', '9798893736748', '2026-01-06'), -- Magical Buffs: The Support Caster is Stronger Than He Realized! 5
  ('635ccc4a-7f24-4d0e-bf36-71863cc10834', '9798893736755', '2026-05-19'), -- Magical Buffs: The Support Caster is Stronger Than He Realized! 6
  ('bcd7b532-416f-4b18-82fe-379ec08c2582', '9798888777541', '2026-05-19'), -- Magical Karina 1
  ('78c027bd-df19-40bb-bb6d-e5fcc99b7258', '9798888433690', '2024-04-09'), -- Magika Swordsman and Summoner 17
  ('3bef50e2-3acd-489a-aa06-84fff0495a31', '9781645058397', '2020-09-29'), -- Mahou Tsukai no Yome Shihen.108 - Majutsushi no Ao 1
  ('6bcb2050-74be-4344-95d9-7a8c3f689fe1', '9781645059868', '2021-02-23'), -- Mahou Tsukai no Yome Shihen.108 - Majutsushi no Ao 2
  ('bd477a1a-a2ab-405d-8538-1d3ebbad9c05', '9781648272745', '2021-08-17'), -- Mahou Tsukai no Yome Shihen.108 - Majutsushi no Ao 3
  ('8329dd56-9832-468d-81b2-9eb069b73a2e', '9781638582373', '2022-05-10'), -- Mahou Tsukai no Yome Shihen.108 - Majutsushi no Ao 4
  ('2f715b1e-bd06-4345-a5fe-d9807a9a7d74', '9781638583813', '2022-10-18'), -- Mahou Tsukai no Yome Shihen.108 - Majutsushi no Ao 5
  ('993205fc-58f1-48eb-9dad-7350ea070156', '9781685794590', '2023-03-21'), -- Mahou Tsukai no Yome Shihen.108 - Majutsushi no Ao 6
  ('4195ba69-6e77-4452-ab8e-7019c4be479b', '9798888430347', '2023-10-31'), -- Mahou Tsukai no Yome Shihen.108 - Majutsushi no Ao 7
  ('3b95ff00-137b-4839-a402-fa8def90427c', '9798888433850', '2024-04-23'), -- Mahou Tsukai no Yome Shihen.108 - Majutsushi no Ao 8
  ('7301ddf9-ad6d-4b00-b9f5-9e3a01450ed7', '9798891602847', '2025-11-25'), -- Mahou Tsukai no Yome Shihen.108 - Majutsushi no Ao 9
  ('3957f968-0982-49e8-b187-e83c040b1cd0', '9798893732924', '2026-04-21'), -- Mahou Tsukai no Yome Shihen.108 - Majutsushi no Ao 10
  ('120be60d-e532-4cba-914b-8e409deba1cb', '9798895619810', '2026-02-03'), -- Mahou Tsukai no Yome: Fragment 1
  ('c960fa77-676e-4634-9df4-87535c8c93db', '9798895619827', '2026-10-27'), -- Mahou Tsukai no Yome: Fragment 2
  ('55d638d8-7808-49dd-880d-5a6a01c536aa', '9781647294670', '2025-08-19'), -- Mairimashita! Iruma-kun: If Episode of Ma-fia 1
  ('f1e18198-fd4c-4a87-9d79-1c0c0cd6ee8a', '9781647295158', '2026-02-17'), -- Mairimashita! Iruma-kun: If Episode of Ma-fia 3
  ('bc814c87-ed71-476a-8ddf-04dca47b2c9d', '9781647295608', '2026-05-19'), -- Mairimashita! Iruma-kun: If Episode of Ma-fia 4
  ('b559329a-2431-4f03-a7a5-7e642d0b0e2c', '9781647296032', '2026-08-25'), -- Mairimashita! Iruma-kun: If Episode of Ma-fia 5
  ('d28e6403-0070-47a7-8c28-1bcc1c87ee78', '9781626927506', '2018-02-13'), -- MaMaMa: Magical Director Mako-chan’s Magical Guidance 1
  ('999526a5-ecd0-4b60-8817-0b263ee23d58', '9798900743783', '2027-01-26'), -- Manchuria Opium Squad 1
  ('ecab9f7d-1e81-4b7b-b98c-938f5fc80e2f', '9798900743790', '2027-02-23'), -- Manchuria Opium Squad 2
  ('995be84d-ed5e-4917-912e-c4568bd8b435', '9798900743806', '2027-03-30'), -- Manchuria Opium Squad 3
  ('3980d620-4311-4104-b0d8-4cf54155545f', '9781935429548', '2011-10-18'), -- Mardock Scramble 2
  ('60e314a1-477d-47d7-b928-02782f6df0d2', '9781612620664', '2012-02-21'), -- Mardock Scramble 4
  ('0216f6f8-5599-4bec-a949-0a98c76e88ec', '9781612621197', '2012-06-19'), -- Mardock Scramble 5
  ('d608d068-6964-43d8-986e-f35c31b5e256', '9781612622385', '2012-10-30'), -- Mardock Scramble 6
  ('36c45c5a-a13c-47b3-9bb1-f67a44414e45', '9781632360816', '2015-04-28'), -- Maria the Virgin Witch 2
  ('6723b42c-9ce4-4fc7-84fb-6687b3c8fa9b', '9798897657537', '2026-07-14'), -- Marriage to the Wolf: An Interspecies Union 1
  ('b709d74a-1397-4b6e-afaa-b94a0b17704a', '9798900742151', '2027-01-19'), -- Matcha Made in Heaven 1
  ('a424a439-9621-4a4e-982a-c6b8335cd090', '9798900742168', '2027-02-16'), -- Matcha Made in Heaven 2
  ('b8d11036-52b3-4546-b061-2583ec40ebe8', '9798900742175', '2027-03-16'), -- Matcha Made in Heaven 3
  ('1f6af04b-83d6-4938-8ff9-95af3c27a83e', '9798898634742', '2026-11-10'), -- Me and the Prez, Drinking Under the Stars 1
  ('08a9605b-72b8-4eb1-a2db-0567154cdcb4', '9781935654438', '2012-08-28'), -- Message to Adolf 1
  ('6c456411-09cf-43a7-b9ca-fdc24f123224', '9781935654445', '2012-12-18'), -- Message to Adolf 2
  ('747e2810-bb9c-447a-8f73-d69a520a14fc', '9781648277825', '2022-03-01'), -- Might as Well Cheat: I Got Transported to Another World Where I Can Live My Wildest Dreams! 2
  ('e13ae321-824a-4ad9-8115-51595e938f42', '9781638581642', '2022-06-07'), -- Might as Well Cheat: I Got Transported to Another World Where I Can Live My Wildest Dreams! 3
  ('866af229-1711-4b81-82a3-8811a2dc5dd7', '9781638583110', '2022-11-08'), -- Might as Well Cheat: I Got Transported to Another World Where I Can Live My Wildest Dreams! 4
  ('17b21de3-1533-44d2-8690-b9984bbf6928', '9781638588016', '2023-04-04'), -- Might as Well Cheat: I Got Transported to Another World Where I Can Live My Wildest Dreams! 5
  ('6753e1b4-7efe-415f-b895-2e77eeff4ec8', '9781685794897', '2023-09-26'), -- Might as Well Cheat: I Got Transported to Another World Where I Can Live My Wildest Dreams! 6
  ('64bfafde-4ba6-40b2-8df2-e30a27b068e7', '9798888434147', '2024-03-05'), -- Might as Well Cheat: I Got Transported to Another World Where I Can Live My Wildest Dreams! 7
  ('6b0be612-78a9-4cdb-b392-057a2390f428', '9798891602502', '2024-08-06'), -- Might as Well Cheat: I Got Transported to Another World Where I Can Live My Wildest Dreams! 8
  ('864d552b-50ed-441a-a603-3303238d9c6a', '9798893731606', '2025-02-18'), -- Might as Well Cheat: I Got Transported to Another World Where I Can Live My Wildest Dreams! 9
  ('8da06212-71d6-4bb5-a06b-365ae52085c0', '9798895615744', '2025-08-26'), -- Might as Well Cheat: I Got Transported to Another World Where I Can Live My Wildest Dreams! 10
  ('bc1952ea-740e-4c9f-81c0-342a0c97ec2b', '9798897653829', '2026-07-14'), -- Might as Well Cheat: I Got Transported to Another World Where I Can Live My Wildest Dreams! 11
  ('5185ee04-35d9-4649-8fea-af8e2d12f02f', '9798893731590', '2025-04-15'), -- Mii-chan Wants to Be Kept 1
  ('296e6322-623e-4082-9824-e33cf28274cd', '9798893736809', '2025-08-05'), -- Mii-chan Wants to Be Kept 2
  ('943a2fa0-47b0-4d3e-9536-28682a29ed07', '9798895612156', '2025-12-09'), -- Mii-chan Wants to Be Kept 3
  ('bc7c6696-98c3-4c52-83a7-60f648a016b5', '9798893736816', '2026-02-10'), -- Minami-kun wa Sono Koe ni Jirasaretai 1
  ('58da7feb-2cd0-4107-8112-1c42fb1583a0', '9781646517107', '2023-08-01'), -- Miraculous: Tales of Ladybug & Cat Noir 1
  ('00e1173a-3507-4b67-9558-e7d8c6c4c456', '9798897657612', '2026-07-14'), -- Mistress Kanan is Devilishly Easy (omnibus) 1
  ('49a35e0f-ac8f-4107-bec5-ef630f2fc239', '9798897659210', '2026-12-01'), -- Mistress Kanan is Devilishly Easy (omnibus) 2
  ('1a0a978e-fcd9-4798-9578-e86913124f2d', '9781647293925', '2025-02-04'), -- Mobile Suit Gundam: Cucuruz Doan's Island 3
  ('7ee8935f-4b42-4c9b-9795-88619eb41583', '9781647293932', '2025-04-01'), -- Mobile Suit Gundam: Cucuruz Doan's Island 4
  ('a1137e4a-4084-4843-bc0e-53cedeb95bd8', '9781647294854', '2025-08-12'), -- Mobile Suit Gundam: The Origin (deluxe) 1
  ('80cb6f42-dba9-4743-a3ab-95800f8acb96', '9798888434666', '2024-07-02'), -- Modern Dungeon Capture Starting with Broken Skills 2
  ('84dca341-eabf-4ae0-b2a8-ce9f0a7e2dbb', '9798888433713', '2024-04-02'), -- MoMo -the blood taker- 8
  ('d3eb08dc-d810-40a3-a483-0262c1951b20', '9798888436608', '2024-07-09'), -- MoMo -the blood taker- 9
  ('31879416-70f9-473e-bc08-969fbfb180af', '9798893732740', '2025-11-04'), -- Monster Cats 3
  ('21f498ca-47cf-4900-b8bd-6995dd6ab523', '9781685795191', '2023-05-23'), -- Monster Guild: The Dark Lord’s (No-Good) Comeback! 5
  ('0dbb798f-3688-43df-b6f4-66946d69a6c5', '9798888433720', '2024-02-27'), -- Monster Guild: The Dark Lord’s (No-Good) Comeback! 6
  ('c2654d3f-d7e2-4b06-8571-0a228a4803fc', '9798891601925', '2024-08-27'), -- Monster Guild: The Dark Lord’s (No-Good) Comeback! 7
  ('a804d747-009e-4e38-a5a2-7e963388b5d6', '9798891602533', '2025-01-21'), -- Monster Marriage Shop 2
  ('1897f743-0d39-492c-a8d9-9591bda0cba3', '9798893733723', '2025-09-23'), -- Monster Marriage Shop 4
  ('3309cb9b-ce00-4019-8201-d726a2c5dc81', '9781626924642', '2017-01-03'), -- Monster Musume: I Heart Monster Girls 3
  ('a46688b5-d111-4d88-b7b5-c55332cb2ded', '9798888779477', '2026-12-01'), -- Mr. Vamp is a Vampire 1
  ('062fe1c5-6fc1-4a06-ad99-626698f3a5ca', '9798888771785', '2024-11-26'), -- Mukuchi na Koushaku Reijou to Reitetsu na Koutei - Zense Hirotta Kodomo ga Koutei ni Natte Imashita 2
  ('efe28752-22a9-4562-8bfe-82a032135030', '9781645059561', '2021-04-13'), -- Muscles are Better Than Magic! 1
  ('fecdbbc5-8f7f-49c0-9355-ee487ce178be', '9781638586722', '2022-11-22'), -- Musume Janakute, Watashi ga Suki Nano!? 1
  ('dddfe170-b8c0-43b1-b07a-53944b5fe4a6', '9781638589211', '2023-01-10'), -- Musume Janakute, Watashi ga Suki Nano!? 2
  ('82253870-e8f3-4b27-968d-2a34d1eaa4ba', '9781685795917', '2023-06-06'), -- Musume Janakute, Watashi ga Suki Nano!? 3
  ('c65c3b9b-a6ab-4292-8782-bbe15b8e8978', '9798888430606', '2024-08-20'), -- Musume Janakute, Watashi ga Suki Nano!? 4
  ('4fa52d20-af33-4f25-9c46-1c8573aadd0c', '9798888434062', '2025-01-07'), -- Musume Janakute, Watashi ga Suki Nano!? 5
  ('c1fe0ccf-99ca-49eb-af9c-7a2f83dc6e45', '9798891609877', '2025-06-17'), -- Musume Janakute, Watashi ga Suki Nano!? 6
  ('d9ecb96a-260c-4036-946a-130d9b549342', '9798893739718', '2025-12-09'), -- Musume Janakute, Watashi ga Suki Nano!? 7
  ('77095c0b-f00e-4f23-9dbe-006934ff18c0', '9798897651269', '2026-05-26'), -- Musume Janakute, Watashi ga Suki Nano!? 8
  ('ee8f69fc-1a48-450c-99d7-123e97f9cb38', '9798898632748', '2026-11-03'), -- Musume Janakute, Watashi ga Suki Nano!? 9
  ('d8503751-24bb-4f0c-89df-c2403daaf591', '9798888433744', '2024-04-16'), -- My Cat is Such a Weirdo 3
  ('7560533b-6dde-4306-bfa2-751adeff10ad', '9798888438572', '2025-04-15'), -- My Cat is Such a Weirdo 6
  ('15a95eb0-9d08-44d5-a6d8-c65a8d631c09', '9798893734300', '2025-08-12'), -- My Cat is Such a Weirdo 7
  ('a20b68be-3078-489f-be0a-6dd08e4e1b19', '9798893739480', '2025-12-16'), -- My Cat is Such a Weirdo 8
  ('de029e44-cbbe-4073-8766-5b2a0c0f9470', '9798895615782', '2026-01-27'), -- My Former Student Is a Hunk?! 1
  ('b17d085a-2994-448d-99a6-534089a59bde', '9798893736885', '2025-08-26'), -- My Girlfriend is 8 Meters Tall 1
  ('c49676a9-7504-4c82-89f0-b0d05baabd2e', '9798893736892', '2025-12-16'), -- My Girlfriend is 8 Meters Tall 2
  ('13a4453d-6db9-4a37-ba5a-25a12419c792', '9781626923362', '2016-11-01'), -- My Girlfriend is a T-Rex 1
  ('8f541370-f02e-4518-abd1-e811bc691443', '9781626923881', '2017-01-17'), -- My Girlfriend is a T-Rex 2
  ('e6514567-9e43-41d2-80a4-9216f6bac4a5', '9781647296193', '2026-12-22'), -- My Husband is a Doomsday Weapon. 1
  ('9e68de5c-0b0e-490f-890e-639d910f8d6f', '9798888778388', '2026-10-06'), -- My Journey to Her 1
  ('ca673e46-8423-4d1a-8b8b-45ef3c2f07d0', '9798888430293', '2023-10-24'), -- My Lovey-Dovey Wife is a Stone Cold Killer 5
  ('02c17840-7319-4b9b-9632-3ff182b9c244', '9781642753295', '2019-07-30'), -- My Next Life as a Villainess: All Routes Lead to Doom! 1
  ('e05340c3-58dd-4dd2-9991-6f351e5a6586', '9781642757309', '2019-11-19'), -- My Next Life as a Villainess: All Routes Lead to Doom! 2
  ('73908817-f421-44e4-85aa-c95de593ed94', '9781645052302', '2020-04-07'), -- My Next Life as a Villainess: All Routes Lead to Doom! 3
  ('aa0f0bf3-00e9-474e-b320-de965554df75', '9781638583073', '2022-08-09'), -- My Next Life as a Villainess: All Routes Lead to Doom! 7
  ('294b6cd7-2fa0-4300-b965-fbe8d86c903c', '9798888774526', '2025-07-08'), -- My Noisy Roommate: The Roof Over My Head Comes With Monsters and a Hottie 3
  ('7fad0d28-e85f-4b35-835f-df470184c5ad', '9798888775073', '2025-12-30'), -- My Noisy Roommate: The Roof Over My Head Comes With Monsters and a Hottie 4
  ('e1a2ec29-0e79-4bca-acd2-41038aef793e', '9798888778630', '2026-08-04'), -- My Noisy Roommate: The Roof Over My Head Comes With Monsters and a Hottie 5
  ('92ce0fc2-1137-4e6f-925d-e365dd2d31a4', '9781626923492', '2016-10-04'), -- My Pathetic Vampire Life 1
  ('b92a55d1-e7e4-4a91-a75d-1a70e10eea26', '9781626924321', '2017-02-07'), -- My Pathetic Vampire Life 2
  ('e5065d8f-f637-49ad-a15d-9f83bd3b0200', '9798893733150', '2025-06-17'), -- My Stepmother and Stepsisters Aren’t Wicked 6
  ('d067f25a-cdd4-4bc1-84ac-c8e1eea2e251', '9798895617007', '2025-12-30'), -- My Stepmother and Stepsisters Aren’t Wicked 7
  ('936a63d5-8b89-4375-b32a-e8c8bdf92fa2', '9798897653522', '2026-06-23'), -- My Stepmother and Stepsisters Aren’t Wicked 8
  ('a9b0014b-06e8-4d19-be4e-8b57a54b5e08', '9781642757170', '2019-10-15'), -- Mythical Beast Investigator 2
  ('89938497-827c-4c4f-bba3-806836ee259f', '9798891609860', '2025-06-17'), -- Nakamura-san, the Uninvited Gyaru 3
  ('eac3396c-309d-407a-8835-a773dc816464', '9798893738155', '2025-11-11'), -- Nakamura-san, the Uninvited Gyaru 4
  ('6a6d173c-5bd0-4db2-9866-27a9eebec3ac', '9798895617748', '2026-03-31'), -- Nakamura-san, the Uninvited Gyaru 5
  ('932a04ba-b3dc-44c2-a945-5351f1e9a16b', '9798897659296', '2026-08-25'), -- Nakamura-san, the Uninvited Gyaru 6
  ('ae23ecaa-cf32-4945-a068-b33708c79d8c', '9798888779484', '2026-11-17'), -- NakiNagi 1
  ('bdad5845-cac6-4bba-8e0e-11bebb104bd8', '9781612621098', '2011-08-17'), -- Negima! 8
  ('626a64eb-4249-4b30-9583-62b52fd71e40', '9781685797218', '2023-04-11'), -- Neko, Hajimemashita: Nyantomo Ki ni Naru Nyao 1
  ('20f806ad-d3cb-4f99-975e-7bfc6d26b72a', '9781685797225', '2023-07-11'), -- Neko, Hajimemashita: Nyantomo Ki ni Naru Nyao 2
  ('1b77f038-89d7-445c-a91d-3ca577de6fbe', '9781685797232', '2023-10-10'), -- Neko, Hajimemashita: Nyantomo Ki ni Naru Nyao 3
  ('08b6757f-1f37-4e69-82ed-eb08a0b078c1', '9781685799632', '2024-01-09'), -- Neko, Hajimemashita: Nyantomo Ki ni Naru Nyao 4
  ('9d56451a-259b-4192-8d94-a466b39aca52', '9798888431597', '2024-04-16'), -- Neko, Hajimemashita: Nyantomo Ki ni Naru Nyao 5
  ('742701ee-bc4a-4505-8739-e40997d2b1d8', '9798888431603', '2024-07-02'), -- Neko, Hajimemashita: Nyantomo Ki ni Naru Nyao 6
  ('ec5fb765-2370-494c-92f8-95668945f6ef', '9798891600348', '2024-10-15'), -- Neko, Hajimemashita: Nyantomo Ki ni Naru Nyao 7
  ('0d6fc49b-34be-45ba-b176-082be146ca13', '9798891601949', '2025-01-14'), -- Neko, Hajimemashita: Nyantomo Ki ni Naru Nyao 8
  ('ce2f0dd8-fbf1-4f60-adc5-bf69d4fba657', '9798891605466', '2025-04-22'), -- Neko, Hajimemashita: Nyantomo Ki ni Naru Nyao 9
  ('826c7349-5df9-4e23-b8ab-51354f96db16', '9798893730036', '2025-07-08'), -- Neko, Hajimemashita: Nyantomo Ki ni Naru Nyao 10
  ('7da01131-26f8-445c-8d2c-73b5f762ff3a', '9798893731224', '2025-10-21'), -- Neko, Hajimemashita: Nyantomo Ki ni Naru Nyao 11
  ('e4eddd3c-b646-4fe4-880e-b37650d689d2', '9798893731231', '2026-01-20'), -- Neko, Hajimemashita: Nyantomo Ki ni Naru Nyao 12
  ('68cabd3a-8a03-4022-b336-785359200752', '9781632363978', '2017-10-17'), -- Nekogahara: Stray Cat Samurai 3
  ('7812dc6d-7b1f-4faf-aba1-d6ff825a517c', '9798898634889', '2026-11-24'), -- Nemu the Corpse Bearer 1
  ('94da1868-6be8-4bb9-a883-60b39310d08f', '9781638582786', '2022-06-07'), -- Nightfall Travelers: Leave Only Footprints 1
  ('d9f16c43-f42a-4c6a-9b94-fdd1ce9a7d24', '9781935429685', '2011-11-15'), -- Ninja Girls! 8
  ('cb163b3a-1a86-49f2-bd3c-b4d0af76ced2', '9781941220948', '2015-12-15'), -- Ninja Slayer 2
  ('81ad1efc-3e66-4374-af79-532ffe9edb7b', '9781941220955', '2016-02-23'), -- Ninja Slayer 3
  ('0d248704-01f9-460e-b0b1-c86eca2194e3', '9781942993254', '2016-04-19'), -- Ninja Slayer 4
  ('5ce6ab59-545c-4b4d-a577-3c196d3802a0', '9781942993551', '2016-06-28'), -- Ninja Slayer 5
  ('fae25aec-cfdb-46b1-96c8-1dc1dce94db7', '9781942993865', '2016-10-11'), -- Ninja Slayer 6
  ('5f44e30f-d50c-4ffa-b4f5-7735fe391e94', '9781945054044', '2017-01-17'), -- Ninja Slayer 7
  ('5b4a77f8-472c-4edf-8a37-6b4d59311f26', '9781945054150', '2017-05-30'), -- Ninja Slayer 8
  ('73bf4e4b-44d8-4e2c-ab2c-150c8ad69dea', '9781626926394', '2017-08-08'), -- Nirvana (Jin) 1
  ('3fae4338-1d8f-4dc2-81be-c09782aeb704', '9781626926516', '2018-03-20'), -- Nirvana (Jin) 2
  ('c4ca26a3-e26d-42b0-a257-59f6ca5432c4', '9781626928107', '2018-11-27'), -- Nirvana (Jin) 3
  ('caa510d8-88b0-4f46-8a20-73bf70c84ce8', '9781642756913', '2019-09-03'), -- Nirvana (Jin) 4
  ('ddd45b97-ea46-439c-9f43-1f650049654a', '9798891602618', '2025-04-08'), -- No Love Zone 3
  ('3298d34e-6275-4553-803a-f9757a8da1b9', '9781647295592', '2026-03-03'), -- Ohitorisama ni wa Naremashita node.: Kon'yakusha Houchi-chuu! 1
  ('f204739c-3e93-420b-b367-70574233a16d', '9781647295967', '2026-05-12'), -- Ohitorisama ni wa Naremashita node.: Kon'yakusha Houchi-chuu! 2
  ('23496b9e-8992-42d1-a1de-2d50145ac1be', '9781647296346', '2026-08-11'), -- Ohitorisama ni wa Naremashita node.: Kon'yakusha Houchi-chuu! 3
  ('0a820159-2ef8-47fb-9eda-b55ddb5189ed', '9798888775912', '2025-11-25'), -- Omega Megaera 1
  ('17ba706a-7090-40d3-acf3-09938b832933', '9798888775929', '2026-01-27'), -- Omega Megaera 2
  ('1f4c69b5-9126-48a6-ae95-1fbc062bed45', '9798888775936', '2026-03-31'), -- Omega Megaera 3
  ('a4d561fc-b07d-404d-8894-1944bac786b9', '9798888775943', '2026-05-26'), -- Omega Megaera 4
  ('bee74281-3959-4fe0-b9f8-d784a7e8549b', '9798888775950', '2026-07-28'), -- Omega Megaera 5
  ('19a6b531-0c5e-45b6-a5e7-787c4e9cc26b', '9798888775967', '2026-09-29'), -- Omega Megaera 6
  ('3a63c90f-2ea9-4ea7-9142-59815f277dfe', '9798888771235', '2024-05-28'), -- Online Game Nakama to Sashi Off shitara Shokuba no Onijoushi ga Kita. 1
  ('87ce29ca-daf9-495f-8086-38a2cae79e73', '9798888771242', '2024-09-10'), -- Online Game Nakama to Sashi Off shitara Shokuba no Onijoushi ga Kita. 2
  ('2163c004-4a82-40ee-9709-04d127fb1e04', '9798888773680', '2025-03-11'), -- Online Game Nakama to Sashi Off shitara Shokuba no Onijoushi ga Kita. 3
  ('a228b2a9-03ad-406b-bdb4-dec793f4324e', '9798893733983', '2026-02-17'), -- Only I Know the World Is Ending And Getting Killed by Rampaging Beasts Only Makes Me Stronger 4
  ('37283522-7611-4f57-a23d-dcb96d87ac0f', '9781647292911', '2024-07-30'), -- ORIGIN 5
  ('58d92b84-6519-4f26-b021-64c03de146a5', '9781647292935', '2024-11-12'), -- ORIGIN 7
  ('33c4ebf4-6dd5-42d6-83c1-c157c5bbbaf0', '9781647292966', '2025-05-20'), -- ORIGIN 10
  ('f044b9d3-2e7e-40c2-a5e8-02da8a8dba40', '9798893739756', '2026-02-10'), -- Osananajimi ja Gaman Dekinai 2
  ('c24fe039-bb3a-4502-86e9-ad525abba481', '9798893739763', '2026-06-09'), -- Osananajimi ja Gaman Dekinai 3
  ('930bafec-9c87-4334-be10-313d2d7d9ad8', '9798891605626', '2025-03-11'), -- Otonari Complex 3
  ('db428ae7-07a5-4c24-a52a-8b1a24b7ed22', '9798891605633', '2025-06-10'), -- Otonari Complex 4
  ('785acabd-e835-4346-8e6c-31ce25cc66e4', '9798893732726', '2025-04-29'), -- Oukami α-san to Oukami Ω-kun 3
  ('1d1a3308-eff6-446a-a88f-5f2d405f7676', '9798893733365', '2025-07-22'), -- Oukami α-san to Oukami Ω-kun 4
  ('4e14a1f5-81a1-491a-9c9a-2cf793ad936b', '9798893737127', '2025-08-05'), -- Outbride: Beauty and the Beasts 8
  ('35873fe6-7c7a-499a-baa0-ced81a4b964a', '9781612620732', '2011-07-26'), -- Parasyte 1
  ('8a1c64af-db4d-4d51-aff1-cf375451977d', '9781612623412', '2013-01-31'), -- Parasyte 7
  ('1a635176-4654-48e4-a827-80b8811a329d', '9781934287927', '2010-09-14'), -- Peepo Choo 2
  ('a8992e58-6c32-4336-97f3-6447186ca0cb', '9781632363268', '2016-06-14'), -- Persona Q: Shadow of the Labyrinth - Side:P4 2
  ('34296c50-9f09-47d5-86a0-c91e669ecdc6', '9798888778128', '2026-10-27'), -- Phantom of the Idol 9
  ('245f2627-7a63-4e6c-8234-810230a19fea', '9798893737196', '2025-08-19'), -- Please Go Home, Miss Akutsu! 9
  ('7986d2f4-10ba-42de-9e10-2dfca89e1b60', '9798893739558', '2026-01-06'), -- Please Go Home, Miss Akutsu! 10
  ('5a7a3c1a-5063-40f7-9e72-01157712ad28', '9798897653836', '2026-10-20'), -- Please Go Home, Miss Akutsu! 11
  ('d0b50214-aeea-4ef4-b9ed-611aa4f69ca4', '9781626923621', '2016-11-22'), -- Please Tell Me! Galko-chan 1
  ('f85b8864-bb09-41ba-a7ad-5a9085f63360', '9781626924307', '2017-02-07'), -- Please Tell Me! Galko-chan 2
  ('2f968325-bc00-41de-ae45-523744283315', '9781626924918', '2017-06-06'), -- Please Tell Me! Galko-chan 3
  ('f27142a3-739f-4c5e-b4b9-b30bd7c8c563', '9781626925571', '2017-10-24'), -- Please Tell Me! Galko-chan 4
  ('263d4172-f17f-4ba1-a810-95f68bb546b7', '9781626925281', '2017-07-04'), -- Plum Crazy! Tales of a Tiger-Striped Cat 1
  ('097e4715-277e-4269-aed5-ab69624a778f', '9781626925489', '2017-09-19'), -- Plum Crazy! Tales of a Tiger-Striped Cat 2
  ('cfa9e74f-f2a6-42db-893c-57caba385cc1', '9781626925823', '2017-11-28'), -- Plum Crazy! Tales of a Tiger-Striped Cat 3
  ('b31e03c1-0b0b-4776-9eb7-00c5373c3064', '9781626926783', '2018-01-30'), -- Plum Crazy! Tales of a Tiger-Striped Cat 4
  ('6cdd2a29-1fef-4285-9235-a569e17f4676', '9798898630874', '2026-09-01'), -- Printernia Nippon: My Squishy Bio-Printed Pet 1
  ('f4a8bd7e-27ec-4d8b-9c7f-a2bd05754ed9', '9781939130594', '2014-11-18'), -- Prophecy 1
  ('963882a5-0f4b-4302-b70e-da51a9b68d22', '9781939130785', '2015-03-31'), -- Prophecy 3
  ('13228734-d50f-4cb8-9663-42af49e79566', '9798893739565', '2025-11-04'), -- Punch Drunk Love 4
  ('41ad81d4-9419-42df-b9ce-2489fc126ecd', '9798897654048', '2026-06-23'), -- Punch Drunk Love 5
  ('ffd0b22c-ea9d-40aa-929b-cfb988d9e8e2', '9798898633905', '2026-12-15'), -- Punch Drunk Love 6
  ('4a92c01a-f102-4750-850e-8240df37c845', '9798897659302', '2026-08-18'), -- Puniru is a Kawaii Slime (omnibus) 1
  ('95d40370-609a-4a46-ac7a-23d20bc67758', '9798898630904', '2026-08-11'), -- PUNKS TRIANGLE stitch 1
  ('ac4b60f9-b1a8-4416-a00c-02cda59ac468', '9798888775424', '2025-08-26'), -- Pupposites Attract 3
  ('7264a246-04c4-4c91-aea4-df4446109925', '9798897659340', '2026-08-25'), -- Raul and His Vampire Prince 1
  ('c69c68bf-faab-47df-9dab-f0848f99e05b', '9798897659357', '2026-12-01'), -- Raul and His Vampire Prince 2
  ('9abfa572-47d4-4761-a313-129d9b192434', '9798893739572', '2025-11-11'), -- Re-Living My Life with a Boyfriend Who Doesn't Remember Me 5
  ('5db69c07-b0bf-478d-94bb-c1c9813c75a9', '9798897651405', '2026-05-05'), -- Re-Living My Life with a Boyfriend Who Doesn't Remember Me 6
  ('4f4f07a7-a377-4be0-a87b-618740820710', '9781626924123', '2016-11-08'), -- Re:Monster 1
  ('ddc6c855-31b2-4491-ade2-b75c027a2e16', '9781626924246', '2017-02-14'), -- Re:Monster 2
  ('1fc726ac-2d4a-4512-8f37-6b7204f1de1c', '9781626924826', '2017-11-28'), -- Re:Monster 3
  ('02bcf524-277c-4074-914a-2374f36afb4f', '9781632362346', '2016-03-22'), -- Real Account 1
  ('2f7964b6-8572-4032-a414-504736015f6e', '9781632362353', '2016-05-24'), -- Real Account 2
  ('a803c08d-6042-4df6-8afc-5a3d1854bfdd', '9781632362360', '2016-07-26'), -- Real Account 3
  ('958bb84f-5660-4248-86cb-4297981631b4', '9781632362377', '2016-09-20'), -- Real Account 4
  ('140dc47d-0b6a-4ca0-bb67-a4a205a82400', '9781632363060', '2016-11-22'), -- Real Account 5
  ('ba9660b3-1830-49cc-902c-2a1c69d767a2', '9781632363473', '2017-03-28'), -- Real Account 6
  ('f67871fc-b3e7-49ee-a789-9eb8796d3e3e', '9781632364401', '2017-06-20'), -- Real Account 7
  ('caccb51c-6e65-4ef5-bd66-5312c9ba333e', '9781632365095', '2017-10-10'), -- Real Account 8
  ('ddbf8526-dfbe-48b9-8b32-890d05b1404c', '9798895611043', '2025-09-16'), -- Rebel Hero: I Will Use My Skills to Control the Scheming Princess’s Heart and Body 1
  ('a187b69b-67f6-49f5-8aab-4e448f4cbdc0', '9798895611050', '2026-01-13'), -- Rebel Hero: I Will Use My Skills to Control the Scheming Princess’s Heart and Body 2
  ('92ff3464-308e-4d59-ba8b-14586d7e501f', '9798897653843', '2026-05-26'), -- Rebel Hero: I Will Use My Skills to Control the Scheming Princess’s Heart and Body 3
  ('221d8c30-838f-470e-9154-27fb1696bcdb', '9798895617076', '2026-06-30'), -- Reborn as a Barrier Master 9
  ('685341af-fb6c-4f60-819f-3e93b6151d20', '9781648274343', '2021-08-24'), -- Reborn as a Space Mercenary: I Woke Up Piloting the Strongest Starship! 1
  ('9d2470c5-6405-408b-be6d-7726a3dfa09a', '9781648274602', '2021-12-14'), -- Reborn as a Space Mercenary: I Woke Up Piloting the Strongest Starship! 2
  ('c781a5e8-b99d-4733-ad43-c880001ce1f2', '9781638582939', '2022-06-21'), -- Reborn as a Space Mercenary: I Woke Up Piloting the Strongest Starship! 3
  ('0e403ca7-f7e7-4ca7-a001-1608a1c31251', '9781685795757', '2023-06-27'), -- Reborn as a Space Mercenary: I Woke Up Piloting the Strongest Starship! 5
  ('d9c1935d-b044-470d-8361-ea4b8e7dab03', '9798888431115', '2024-01-16'), -- Reborn as a Space Mercenary: I Woke Up Piloting the Strongest Starship! 6
  ('12091756-fdaf-4fa2-b526-794290f809d1', '9798888437858', '2024-06-18'), -- Reborn as a Space Mercenary: I Woke Up Piloting the Strongest Starship! 7
  ('983c2dd0-aa01-4f01-b042-8c59d6930b77', '9798891606524', '2025-03-25'), -- Reborn as a Space Mercenary: I Woke Up Piloting the Strongest Starship! 8
  ('4c863a82-0903-4167-b322-c384cad23e27', '9798893733327', '2025-07-22'), -- Reborn as a Space Mercenary: I Woke Up Piloting the Strongest Starship! 9
  ('333eeb96-9538-4d04-9c18-02809277bc57', '9798897653577', '2026-03-31'), -- Reborn as a Space Mercenary: I Woke Up Piloting the Strongest Starship! 10
  ('fe0bb7f8-1d11-4d6d-8553-c2f6212c1461', '9798898632281', '2026-12-15'), -- Reborn as a Space Mercenary: I Woke Up Piloting the Strongest Starship! 11
  ('e0f19770-119a-4bea-b352-e6a017a28986', '9798898632298', '2026-10-06'), -- Reborn as an Aristocratic Scoundrel, I Broke the Game and Mastered Magic Beyond Limits! 1
  ('e8c79d67-6e89-4c57-b95b-f3a0d182ccaf', '9798898633042', '2027-01-19'), -- Reborn as an Aristocratic Scoundrel, I Broke the Game and Mastered Magic Beyond Limits! 2
  ('63af7ac5-1761-419e-a943-59526fb77532', '9798893732900', '2025-05-27'), -- Reincarnated Into a Game as the Hero’s Friend: Running the Kingdom Behind the Scenes 4
  ('0adce47e-5652-44bb-ad24-2350a82c5045', '9798897657544', '2026-06-30'), -- Remnant: Juujin Omegaverse 1
  ('5e189aa8-6e4a-40a8-aa1c-03b2abdde604', '9798888432648', '2023-11-07'), -- Revenge: Mrs. Wrong 1
  ('ee32e72b-3ca0-428f-b723-7d9f5f2a0fe0', '9798888434277', '2024-04-16'), -- Revenge: Mrs. Wrong 2
  ('4650e0dd-6ceb-4846-ac64-0e04a5b5bb92', '9798893739848', '2026-02-10'), -- Ripples in the River 2
  ('a6af6d94-61d2-4683-be4f-72fd0c880bfa', '9798895617120', '2026-01-27'), -- ROLL OVER AND DIE: I Will Fight for an Ordinary Life with My Love and Cursed Sword! 7
  ('e2fe337f-a47c-4e36-8977-9cf23ff42184', '9781645059431', '2021-01-19'), -- Rozi in the Labyrinth 1
  ('0ac0ce21-7ae9-4131-a2ae-37a7aef63e28', '9798891606623', '2025-01-28'), -- Ryuu Kishi no Okiniiri 8
  ('ed2ea65a-899d-496b-9456-61e5a3a07daf', '9798895617212', '2025-09-09'), -- Ryuu Kishi no Okiniiri 9
  ('1c6c039d-475e-4e2f-9e73-287f29dc04e0', '9798897653652', '2026-10-13'), -- Ryuu Kishi no Okiniiri 10
  ('b563cfdb-d42a-4275-896c-e77ef4bedf0c', '9781685797034', '2023-05-23'), -- Ryuuou Heika no Gekirin-sama - Hon Suki Nezumi Hime desu ga, Naze ka Ryuuou no Saiai ni Narimashita 1
  ('4435ebd5-3ffc-48d2-b8ca-6778e1512061', '9798888433881', '2024-03-19'), -- Ryuuou Heika no Gekirin-sama - Hon Suki Nezumi Hime desu ga, Naze ka Ryuuou no Saiai ni Narimashita 3
  ('f41a71af-d915-4cea-b3a3-aee94f989bc2', '9781646512294', '2021-12-14'), -- Sachi's Monstrous Appetite 5
  ('9ec5a779-25fc-4189-9bf6-b4484e26560d', '9798893738193', '2025-08-19'), -- Sacrifice of My Manly Soul 1
  ('a31a335e-5a8f-40ad-8f78-286ccd60fc7c', '9798893738209', '2025-12-16'), -- Sacrifice of My Manly Soul 2
  ('f9464ecc-07c2-4561-9688-9e9ceea0b770', '9798893738216', '2026-04-14'), -- Sacrifice of My Manly Soul 3
  ('4f415340-88b9-410c-aa63-bbcb4fda04c1', '9798895614006', '2026-08-04'), -- Sacrifice of My Manly Soul 4
  ('f1315dfc-32f0-40ea-a46d-29bae9e5fa2c', '9781648277931', '2022-04-26'), -- Saikyou no Shienshoku [Wajutsushi] de aru Ore wa Sekai Saikyou Clan o Shitagaeru 1
  ('212f7243-1744-42a5-bd64-e3b112324e0f', '9781638583448', '2022-07-12'), -- Saikyou no Shienshoku [Wajutsushi] de aru Ore wa Sekai Saikyou Clan o Shitagaeru 2
  ('90511d84-6d68-470e-b2d3-e75f16036646', '9781638588153', '2022-11-08'), -- Saikyou no Shienshoku [Wajutsushi] de aru Ore wa Sekai Saikyou Clan o Shitagaeru 3
  ('1755f1ef-8ee7-452f-8354-23f6435bb547', '9781685794989', '2023-05-16'), -- Saikyou no Shienshoku [Wajutsushi] de aru Ore wa Sekai Saikyou Clan o Shitagaeru 4
  ('226502d4-b9fa-4546-8673-48a778e418d6', '9781685799243', '2023-09-19'), -- Saikyou no Shienshoku [Wajutsushi] de aru Ore wa Sekai Saikyou Clan o Shitagaeru 5
  ('a478550b-7fc8-4c37-8630-692442f1ee0b', '9798888431146', '2024-01-16'), -- Saikyou no Shienshoku [Wajutsushi] de aru Ore wa Sekai Saikyou Clan o Shitagaeru 6
  ('6e2b0fbb-ca8d-4aa4-9593-5ac570525b06', '9798888437445', '2024-08-06'), -- Saikyou no Shienshoku [Wajutsushi] de aru Ore wa Sekai Saikyou Clan o Shitagaeru 7
  ('cffb11ed-1bb6-4b23-bf63-1ed6869e2dc8', '9798891602007', '2025-01-14'), -- Saikyou no Shienshoku [Wajutsushi] de aru Ore wa Sekai Saikyou Clan o Shitagaeru 8
  ('082884a6-bdf8-4f55-8224-f5b746cf43c0', '9798893731798', '2025-07-15'), -- Saikyou no Shienshoku [Wajutsushi] de aru Ore wa Sekai Saikyou Clan o Shitagaeru 9
  ('1e947139-7fdb-4ac9-b342-4f1f6aad177d', '9798895613399', '2025-12-16'), -- Saikyou no Shienshoku [Wajutsushi] de aru Ore wa Sekai Saikyou Clan o Shitagaeru 10
  ('7a03f067-e2e4-4e22-9560-672f6f7eedf4', '9798897653713', '2026-06-23'), -- Saikyou no Shienshoku [Wajutsushi] de aru Ore wa Sekai Saikyou Clan o Shitagaeru 11
  ('f3f0e873-0739-431d-ac8e-d4343c69a92a', '9798888779521', '2026-09-08'), -- Say Hello to Mr. Wallaby! 1
  ('3e652044-4177-4550-8589-cd99150c713a', '9798888779538', '2026-11-10'), -- Say Hello to Mr. Wallaby! 2
  ('add4f63a-91cb-4f16-9400-8b74f25423a1', '9781645052968', '2020-02-11'), -- Scarlet (YUINO Chiri) 1
  ('45ecf36b-ce47-4f08-a6a0-1dfb93d1cb92', '9781645057437', '2020-11-24'), -- Scarlet (YUINO Chiri) 2
  ('83e790bb-6eb3-4469-b626-c999ca496b83', '9798900740553', '2026-12-08'), -- Secondhand Sisters 4
  ('d331c1f9-a990-4872-a740-cc05a0d19b7a', '9798905682452', '2027-09-07'), -- Secret Relationships 1
  ('2a03350f-5669-4b59-ac46-7c4eab7f161e', '9798888773901', '2026-10-20'), -- Senpai is an Otokonoko 8
  ('685ec804-6a2b-45e2-ad7e-cabd7e0a7f31', '9798893737325', '2025-09-02'), -- Senpai, Naka Misete 1
  ('05ba9713-be05-49d5-8468-68f8f2a20f4e', '9798893737332', '2026-01-06'), -- Senpai, Naka Misete 2
  ('bf08ce6b-6fad-4a43-a330-c75c9d1cc308', '9798893737349', '2026-06-16'), -- Senpai, Naka Misete 3
  ('33a57784-a371-4449-8224-feb2801f2303', '9798888438060', '2024-07-16'), -- Sheep Princess in Wolf’s Clothing 3
  ('8f0e7969-40cd-4061-94ed-6862758b1efc', '9798891606562', '2025-12-23'), -- Sheeply Horned Witch Romi 3
  ('14952009-8228-4379-b627-80549cc94257', '9798888773253', '2025-03-18'), -- Sheltering Eaves 3
  ('f1d7a2b7-144c-4031-8ff7-d0631a57634a', '9798888776308', '2026-09-15'), -- Sheltering Eaves 5
  ('a2ae8a35-c50d-48e5-8fa0-6ba5077be025', '9781612624440', '2013-09-17'), -- Sherlock Bones 1
  ('f15d1e19-64ca-4aed-b81f-e76a61f33ccc', '9781612624457', '2013-11-19'), -- Sherlock Bones 2
  ('62b97f49-1e50-457f-9c16-c930894605c4', '9781612624471', '2014-03-11'), -- Sherlock Bones 4
  ('fd691a64-f636-4022-add3-5e35971fb651', '9781612625454', '2014-05-13'), -- Sherlock Bones 5
  ('7a0da02a-3e57-416e-9531-bd06815859a2', '9781612625553', '2014-07-08'), -- Sherlock Bones 6
  ('980cd72c-0f57-4682-9769-28c82efd9cbd', '9781612625829', '2014-09-09'), -- Sherlock Bones 7
  ('94d818d8-f2ef-4b67-8791-428e6008456b', '9798891602748', '2024-08-06'), -- She’s the Strongest Bride, But I’m Stronger in Night Battles: A Harem Chronicle of Advancing Through Cunning Tactics 1
  ('0097a073-f07c-43ef-bb00-0e9547315897', '9798891602755', '2024-12-31'), -- She’s the Strongest Bride, But I’m Stronger in Night Battles: A Harem Chronicle of Advancing Through Cunning Tactics 2
  ('06e0aef1-1ed8-4fc6-a824-1d47849febfd', '9798893731682', '2025-05-20'), -- She’s the Strongest Bride, But I’m Stronger in Night Battles: A Harem Chronicle of Advancing Through Cunning Tactics 3
  ('e16eb9f5-417b-44ce-8baf-7f736084e7e7', '9798895614501', '2025-11-04'), -- She’s the Strongest Bride, But I’m Stronger in Night Battles: A Harem Chronicle of Advancing Through Cunning Tactics 4
  ('1f3a38fe-37f4-4333-a5c0-5653fc1de748', '9798897653867', '2026-06-09'), -- She’s the Strongest Bride, But I’m Stronger in Night Battles: A Harem Chronicle of Advancing Through Cunning Tactics 5
  ('e1b2f9b9-f792-49dc-aff8-d18abc9b82f1', '9781935429951', '2011-11-29'), -- Shugo Chara Chan! 1
  ('f427ce1a-2cd8-4c01-86fa-91b6c544c40c', '9781612621173', '2012-03-20'), -- Shugo Chara Chan! 3
  ('f1cb9839-96c9-45f4-8758-76d7f85467d0', '9781612622330', '2012-07-10'), -- Shugo Chara Chan! 4
  ('dc11a204-1031-4d34-a7e8-48cd92508fa4', '9798888778159', '2026-06-09'), -- Shugo Chara! Jewel Joker 2
  ('783ddc91-f14a-438d-927d-3115b3b813e4', '9781939130099', '2013-09-24'), -- Sickness Unto Death 1
  ('ca909f6c-d2ad-4f84-b037-0021d3c6cb11', '9781939130105', '2013-11-19'), -- Sickness Unto Death 2
  ('d5b9f483-c664-4a78-b01b-ce6e0d04111c', '9798888770184', '2025-03-11'), -- Sketchy 5
  ('2437ff32-3c19-4fb9-8e79-b4ca490578b2', '9798898634995', '2026-12-08'), -- Slime Saint 1
  ('12fce0ed-43af-47a1-b127-a149fa78d36d', '9798895617151', '2025-12-30'), -- Slow Life In Another World (I Wish!) 9
  ('e5eab0af-4d3a-4c13-8fa8-0ccb8342ec0a', '9798898632373', '2026-10-27'), -- Slow Life In Another World (I Wish!) 10
  ('0bd1a77b-a34a-46b7-b389-ea7b9cf93564', '9798888438022', '2024-07-09'), -- Soara and the House of Monsters 3
  ('d127b5b0-0134-4f90-bd93-758a64859fac', '9798891602786', '2024-12-17'), -- Someone's Girlfriend 2
  ('a05bf2bf-09e5-4a94-a0db-4b8fd5bd3b2e', '9798891609297', '2025-04-22'), -- Someone's Girlfriend 3
  ('798460d9-5655-4d29-8699-ff16774f4b3e', '9798893737356', '2025-09-09'), -- Someone's Girlfriend 4
  ('b58bc124-69f9-4649-ac38-617791f882c8', '9798895611869', '2026-01-20'), -- Someone's Girlfriend 5
  ('7c75aaf8-afd5-4503-9ee5-6133dc4661d7', '9798895619230', '2026-05-12'), -- Someone's Girlfriend 6
  ('7f2af021-19cf-4f4b-8eaf-4e31a6762437', '9798897659364', '2026-10-27'), -- Someone's Girlfriend 7
  ('47c73135-07d7-42c2-8481-4e29b9b95f9f', '9781626927599', '2018-03-13'), -- Sorry for My Familiar 1
  ('799971f8-5de4-4955-9f1f-c86173e94a35', '9781626928398', '2018-07-10'), -- Sorry for My Familiar 2
  ('127429a3-75da-437f-a0f6-7701b6e02d95', '9781626929470', '2018-11-06'), -- Sorry for My Familiar 3
  ('d3f02630-0c9a-4ea5-830a-08eca0306028', '9798888775301', '2026-07-07'), -- Spacewalking With You 3
  ('5b026c8b-7bf2-4ccb-a509-656b692f80e8', '9798888776865', '2026-11-10'), -- Spacewalking With You 4
  ('ffcb333d-79c9-4cb2-a395-7f81b84dca7b', '9781626924772', '2017-03-28'), -- Species Domain 1
  ('ca9ba489-4b75-4b62-9238-92d97af14587', '9781626924963', '2017-06-13'), -- Species Domain 2
  ('b0d29875-6b6a-45ff-b691-c3e0ac258b7a', '9781626925502', '2017-09-26'), -- Species Domain 3
  ('2056fb1e-34a5-42fe-9144-35be88a4051c', '9781626925960', '2017-12-26'), -- Species Domain 4
  ('7e77bebd-2be8-4dad-8133-56a9366153e5', '9781626927063', '2018-08-14'), -- Species Domain 5
  ('dc9db89e-ce4d-4538-84c2-bf61336d292e', '9798888436172', '2024-06-25'), -- Stay By My Side After the Rain 1
  ('0dc78904-e6e7-4c55-bbcd-236395b8832c', '9798888777503', '2026-05-05'), -- Stella Must Die 1
  ('71de10eb-ad67-45f5-aa77-6e5a23bad3e9', '9798888777510', '2026-08-04'), -- Stella Must Die 2
  ('f62d5e60-b1b7-451e-84c5-40a8ef25e737', '9781646515950', '2025-11-18'), -- Sue & Tai-chan 6
  ('12742ce9-befa-4073-bc27-d9d609ac07ea', '9781646519958', '2024-03-26'), -- Super Morning Star 3
  ('dc3e54ab-99f7-4a1c-85b3-3b43b8719bf6', '9798895615829', '2025-11-04'), -- Survival in Another World with My Mistress! 8
  ('1e90969a-5ce5-4076-a209-b96d5a44184a', '9798897653874', '2026-05-26'), -- Survival in Another World with My Mistress! 9
  ('a391f750-d12e-4075-bd74-43bf9e472bbb', '9781685793333', '2023-01-24'), -- Sword of the Demon Hunter: Kijin Gentosho 1
  ('381d8b6e-94fb-4ccb-a201-70c4c0c2dc08', '9798895617175', '2026-01-06'), -- Sword of the Demon Hunter: Kijin Gentosho 8
  ('c2f5eed4-37d5-4d3f-8c72-fe545379fe0c', '9781626926042', '2017-10-03'), -- Tales of Zestiria 2
  ('6144f482-2fc0-47d6-bfdd-58b460c17b8f', '9781626926059', '2017-11-28'), -- Tales of Zestiria 3
  ('163655d7-715d-4164-b639-0b5b1599ebf5', '9781626926950', '2018-02-20'), -- Tales of Zestiria 4
  ('6c2a1c61-1f60-48c6-901c-0b3988d4c7ed', '9798893730227', '2025-02-25'), -- Tamamori’s Fantasies Never Stop! 1
  ('6e43c421-6433-4f28-9423-9a32df33161d', '9798893731637', '2025-07-01'), -- Tamamori’s Fantasies Never Stop! 2
  ('1bcce59d-b1bd-46ea-bd00-49a07fb5ca74', '9798893737431', '2025-12-16'), -- Tamamori’s Fantasies Never Stop! 3
  ('68b077c2-81cf-431b-bcb5-c72996f452b4', '9798893737448', '2026-04-28'), -- Tamamori’s Fantasies Never Stop! 4
  ('245bea60-3236-4164-a192-b4602520ea80', '9798895614051', '2026-09-01'), -- Tamamori’s Fantasies Never Stop! 5
  ('5ea9b2e5-680b-40a4-83e0-a04b2dbd767c', '9798895615256', '2026-02-10'), -- Tease Me Harder: A Sweet and Kinky Romance 2
  ('9e9d1e62-5a2d-4923-ae13-b1444a676c49', '9798894780535', '2025-08-05'), -- Teppu 2
  ('9198dd18-5f02-43f4-9521-7ed97f133521', '9798894780542', '2025-12-09'), -- Teppu 3
  ('22a2f774-497b-4456-971a-10a712bb9d14', '9798888779378', '2026-05-12'), -- Teppu 5
  ('6152484f-db9e-4d74-aad2-f941880cbbe2', '9798888779408', '2026-08-11'), -- Teppu 8
  ('c28c9988-3593-404b-b97f-c8de694cda2a', '9781933164588', '2007-07-24'), -- Tetragrammaton Labyrinth 1
  ('a6b3cebd-4da4-4001-a07b-5c52391b4369', '9798888777497', '2026-05-26'), -- That's Not Love 1
  ('a7c73ded-7547-42e0-bae4-0b544d069799', '9798888777527', '2026-07-28'), -- That's Not Love 2
  ('3f062f90-faee-415f-83f4-af06d657649a', '9798888777534', '2026-09-29'), -- That's Not Love 3
  ('1e60556d-451e-43d9-b00f-b2da8720ab71', '9798888777558', '2026-11-24'), -- That's Not Love 4
  ('11c44f03-1403-44a5-937a-bf004221d606', '9798897657490', '2026-06-09'), -- The Babe at My Back Has Her Eye on Me. I'm Done For. 1
  ('9b8eaae0-c8f5-4939-94df-2baeb339a95a', '9798897657674', '2026-10-13'), -- The Babe at My Back Has Her Eye on Me. I'm Done For. 2
  ('75078513-4d6c-4a4e-8e70-7f0ae3b66be7', '9798891609433', '2025-05-06'), -- The Barbarian’s Bride 3
  ('8e1459ba-8d3b-435d-8507-ed0b75a478f1', '9798893733624', '2025-08-12'), -- The Barbarian’s Bride 4
  ('882e3221-3582-4e14-b6db-ada1129ac3b5', '9798893733631', '2025-12-23'), -- The Barbarian’s Bride 5
  ('0b146703-592c-4dec-8434-b80eaf132ae4', '9798893737493', '2026-03-24'), -- The Barbarian’s Bride 6
  ('e8e37f12-a223-4df7-8916-9cc390584947', '9798893733754', '2025-09-16'), -- The Cursed Sword Master’s Harem Life: By the Sword, For the Sword 4
  ('c99504ab-007d-4c29-a03e-8e02a602ec37', '9798893737561', '2026-01-20'), -- The Cursed Sword Master’s Harem Life: By the Sword, For the Sword 5
  ('6b542a75-3e34-4966-bfa8-5afbd07d95fd', '9798895619414', '2026-09-15'), -- The Cursed Sword Master’s Harem Life: By the Sword, For the Sword 7
  ('415cf93a-01c1-4f9f-8829-989b80fb1666', '9798888434451', '2024-02-27'), -- The Dangerous Convenience Store 2
  ('bc845a50-a007-4dbc-9e10-ca39069b1f6a', '9798888437988', '2024-06-25'), -- The Dangerous Convenience Store 3
  ('8929a616-c035-4771-b545-ddfe7eabd512', '9798891602885', '2024-10-29'), -- The Dangerous Convenience Store 4
  ('0d4265f6-36d2-4f8b-9203-7e8f226398a9', '9798893731705', '2025-04-29'), -- The Dangerous Convenience Store 5
  ('0fc0c48c-5c96-4064-8b97-0831361ad5e6', '9798893737585', '2025-09-30'), -- The Dangerous Convenience Store 6
  ('00bcb7d5-fcee-4a03-bc30-ce60871f0a87', '9798897659425', '2026-06-09'), -- The Dangerous Convenience Store 7
  ('eaecd786-7dca-4654-bc9f-a351ba40f975', '9798888774083', '2025-04-01'), -- The Dashing Zaddy and His Icy Protégé 1
  ('35818f19-dcdc-4226-807e-1ffdf356846f', '9798888774311', '2026-01-06'), -- The Dashing Zaddy and His Icy Protégé 4
  ('682075d0-3a31-4b29-abbe-42c44d0b89b2', '9798888776506', '2026-04-07'), -- The Dashing Zaddy and His Icy Protégé 5
  ('32c7e122-0488-4997-9b59-03cb318a540c', '9798893737134', '2025-08-12'), -- The Demon King is Way Too Overprotective! 1
  ('2c6b7046-e265-4ac9-99e8-15d08d9996bf', '9798893739503', '2025-12-16'), -- The Demon King is Way Too Overprotective! 2
  ('c9006547-df13-448a-ae49-ff85c4089bf7', '9798895619254', '2026-05-19'), -- The Demon King is Way Too Overprotective! 3
  ('b38da61d-f4db-41c2-931d-f6ee4dd5c57b', '9798888431306', '2024-04-09'), -- The Dungeon of Black Company 10
  ('41d4baae-7ecb-4315-9b3b-92da6e41451e', '9798893732856', '2025-06-03'), -- The Dungeon of Black Company 12
  ('5170aa1c-4820-42ae-b89f-ea0745d03f5b', '9798895617229', '2025-12-23'), -- The Dungeon of Black Company 13
  ('398ee57d-3232-441b-8771-6a040961f57b', '9798891605671', '2025-06-10'), -- The Eccentric Doctor of the Moon Flower Kingdom 10
  ('811537c8-e40e-48b7-9183-10cb5b6c2ddc', '9798893733648', '2025-09-09'), -- The Eccentric Doctor of the Moon Flower Kingdom 11
  ('aad3186e-049c-4aa9-980a-fa059f99f7ef', '9798893737592', '2025-12-16'), -- The Eccentric Doctor of the Moon Flower Kingdom 12
  ('299b40c4-5464-4761-9ede-d5ebfcf6aae9', '9798897653676', '2026-06-23'), -- The Eccentric Doctor of the Moon Flower Kingdom 13
  ('372218d2-5bab-412b-9288-731937378aa0', '9798898632441', '2026-11-03'), -- The Eccentric Doctor of the Moon Flower Kingdom 14
  ('909c83ec-03a5-4d0f-8f33-983c393477cc', '9798893733778', '2026-03-10'), -- The Elf Sisters Can’t Wait for the Night 4
  ('63eafa02-68e3-48b0-b132-8565238c960f', '9798893737608', '2026-07-21'), -- The Elf Sisters Can’t Wait for the Night 5
  ('cfecd236-1fc7-4701-a50d-4fba1a6759fb', '9798895615454', '2026-11-24'), -- The Elf Sisters Can’t Wait for the Night 6
  ('21b2c647-d574-4cb1-8090-482bbbfe572e', '9781638581796', '2022-03-29'), -- THE EXO-DRIVE REINCARNATION GAMES: All-Japan Isekai Battle Tournament! 2
  ('29e58a3d-b700-429a-b586-943897e9cdb1', '9781638586203', '2023-04-18'), -- THE EXO-DRIVE REINCARNATION GAMES: All-Japan Isekai Battle Tournament! 3
  ('7b0b176d-72c8-4619-a7db-7eb70cc61de7', '9798895611111', '2025-08-26'), -- The Fed-Up Office Lady Wants to Serve the Villainess 1
  ('f10c375c-b6b4-4f40-a358-841c4e518aff', '9798895611128', '2025-12-16'), -- The Fed-Up Office Lady Wants to Serve the Villainess 2
  ('51140683-e874-4e3a-86be-39de1bf62ae6', '9798895611135', '2026-04-28'), -- The Fed-Up Office Lady Wants to Serve the Villainess 3
  ('efc49f99-923c-4f6a-af35-b0e02e15a266', '9798895615294', '2026-08-18'), -- The Fed-Up Office Lady Wants to Serve the Villainess 4
  ('a0d55b10-f508-4a0d-a7bb-3a618f7178af', '9798898632458', '2027-01-19'), -- The Fed-Up Office Lady Wants to Serve the Villainess 5
  ('3def98e2-5fe4-444a-9446-9ea15bac4281', '9798888775684', '2025-12-16'), -- The Ghost in the Shell: The Human Algorithm 7
  ('346e5063-8b86-4870-937d-1fa5e6f49e59', '9798888774595', '2026-04-21'), -- The Great Cleric 13
  ('8cc0b54b-7053-47ba-be7e-2d1ab13f2934', '9798888775448', '2026-12-29'), -- The Great Cleric 14
  ('9763128f-6b2c-4207-95c6-2d42d532563b', '9798891609174', '2025-04-01'), -- The Great Snake’s Bride 5
  ('951d8548-9ad3-41ea-8ff0-d31ad7c23171', '9798893739152', '2025-10-07'), -- The Great Snake’s Bride 6
  ('a789baf5-17fe-4a70-9b07-3deeaf9025a5', '9798897653683', '2026-07-28'), -- The Great Snake’s Bride 7
  ('107ecb76-8650-41f4-8738-f9dfe8b85d9d', '9798895612200', '2026-02-17'), -- The Greatest Wolf of My Life 2
  ('cbb95033-20b8-43fb-ac62-59c040b9a217', '9781646515981', '2022-09-06'), -- The Hero Life of a (Self-Proclaimed) "Mediocre" Demon! 6
  ('e4638c19-cc36-4a79-b2d3-28c86998856b', '9781646515998', '2022-11-08'), -- The Hero Life of a (Self-Proclaimed) "Mediocre" Demon! 7
  ('29dcc1de-7352-495f-8d97-e7594ce511b3', '9781646519682', '2023-08-01'), -- The Heroic Legend of Arslan 18
  ('95a0650a-c717-4324-8650-e017efc4134e', '9781626925311', '2017-05-30'), -- The High School Life of a Fudanshi 1
  ('662cdc13-a7bf-45a5-81a5-d3ed1fafb575', '9781626925533', '2017-09-19'), -- The High School Life of a Fudanshi 2
  ('58d5deac-3e8a-448f-b1bf-b87f1d42c796', '9781626926790', '2018-01-09'), -- The High School Life of a Fudanshi 3
  ('fe09457a-5e56-4817-aa55-83b97bb21ede', '9781626927872', '2018-11-27'), -- The High School Life of a Fudanshi 4
  ('e07565d4-fd68-489b-93e6-96394c95dded', '9798888770702', '2025-01-21'), -- The Iceblade Sorcerer Shall Rule the World 12
  ('1b39c82e-ab17-42e5-8fc9-d356c2d80cb2', '9798891605435', '2025-04-22'), -- The Ideal Sponger Life 18
  ('265823ab-9568-4aba-a41c-ba205571f750', '9798893733655', '2025-08-19'), -- The Ideal Sponger Life 19
  ('e8cac009-a11c-41b8-aef0-9be75c2634ec', '9798893737615', '2025-12-23'), -- The Ideal Sponger Life 20
  ('6739d167-896f-460c-89da-bfc083e8c71d', '9798895611890', '2026-04-28'), -- The Ideal Sponger Life 21
  ('c32ae779-6eff-479f-b39c-ff996eb4169c', '9798895619261', '2026-09-01'), -- The Ideal Sponger Life 22
  ('eaeb7e46-ac7e-4bd8-8240-cfc644dc78fb', '9798897655496', '2026-12-08'), -- The Ideal Sponger Life 23
  ('95de14d6-d26b-4079-9d1c-1fb281dc5679', '9781638581345', '2022-03-01'), -- The Invincible Shovel 3
  ('83efb269-303d-4163-ac68-9ea2f67bcb0a', '9781638583738', '2022-07-26'), -- The Invincible Shovel 4
  ('a5819cde-3033-4b69-8f49-af95d9eca8c1', '9781638589020', '2023-04-18'), -- The Invincible Shovel 5
  ('40818300-1b0b-40c9-87fb-252b6c92463a', '9798888430583', '2023-11-28'), -- The Invincible Shovel 6
  ('0c90ca4e-9151-498e-8aec-6323426bfa00', '9798888437865', '2024-06-18'), -- The Invincible Shovel 7
  ('eb9d1f16-757f-45d9-89a9-ad7e6897a404', '9798893731736', '2025-03-04'), -- The Invisible Man and His Soon-to-Be Wife 5
  ('785e22c8-429c-4545-b353-53ea7c3f051b', '9798895614518', '2025-12-30'), -- The Invisible Man and His Soon-to-Be Wife 6
  ('9d272c3f-8eb5-4e33-81b0-4f15ca984c85', '9798897653690', '2026-06-16'), -- The Invisible Man and His Soon-to-Be Wife 7
  ('fb24dd91-0f0d-4cb2-8af0-80f11b78bd7c', '9781642756876', '2020-03-10'), -- THE KING OF FIGHTERS: A NEW BEGINNING 1
  ('bcf4ff59-84dd-4798-ae09-c3ae402c4c59', '9798891609303', '2025-04-22'), -- The Kingdoms of Ruin 10
  ('cfebe6f7-c9f0-41f0-94dd-dbfd24a25b8d', '9798893737622', '2025-09-30'), -- The Kingdoms of Ruin 11
  ('546b98e4-6645-498d-a60d-a735da7156f3', '9798895617861', '2026-03-03'), -- The Kingdoms of Ruin 12
  ('4fb0c3e4-e28c-43a1-8760-81f0f991d260', '9798891602908', '2024-08-27'), -- The Lady and Her Butler 1
  ('c085d175-d378-479b-9083-0d447567063e', '9798891608795', '2025-02-11'), -- The Lady and Her Butler 3
  ('60d862b1-2fdb-43c6-9c47-a7231ff6b66f', '9798893739640', '2026-02-17'), -- The Lady Knight and the Beast-Eared Child 5
  ('cc44e3de-e86d-4118-a967-bebb9c88da92', '9798897653706', '2026-07-07'), -- The Lady Knight and the Beast-Eared Child 6
  ('86fecfc5-4099-40a2-8343-00e0b9138771', '9798893733891', '2025-03-18'), -- The Last Elf 1
  ('33003702-d74a-44e0-9999-a315d6489f81', '9798895617236', '2026-08-25'), -- The Last Elf 3
  ('8d512f66-c493-430d-9b26-328bf88e4641', '9781933164571', '2007-07-24'), -- The Last Uniform 1
  ('c7f5a2e5-b0a8-441c-84f3-8afefd929311', '9798897659432', '2026-09-29'), -- The Lord-Magear’s Apprentice 1
  ('5218bd0c-8cb4-4ad5-8f6d-adf269123455', '9798895612231', '2026-03-31'), -- The Lying Bride and the Same-Sex Marriage Debate 2
  ('a8dfd5a6-066e-4c08-97ee-faa63f7e5a60', '9798891608887', '2025-02-18'), -- The New Recruit 2
  ('fa46d3c4-08f5-47df-af06-374f15a1104e', '9798895611142', '2025-09-02'), -- The Princess I Loved in My Past Life is Now a Middle-Aged Dad 1
  ('b4ef715e-6a0d-4da2-9391-0c652262bf0a', '9798895611159', '2026-01-13'), -- The Princess I Loved in My Past Life is Now a Middle-Aged Dad 2
  ('ceeb5c08-b0ca-4247-8bb3-09d9ec8ba493', '9798898634087', '2026-11-17'), -- The Prince’s Body Pillow 1
  ('53822f3d-846c-483a-800e-2b8e9ea16ddd', '9781937867652', '2013-08-06'), -- The Sacred Blacksmith 2
  ('b32168c0-fcfd-4499-bc20-400dc2855ce2', '9781626920866', '2014-11-04'), -- The Sacred Blacksmith 6
  ('2fd5de4a-8271-4bde-8b02-90665f86a451', '9781685795023', '2024-01-16'), -- The Saint's Magic Power is Omnipotent 8
  ('d2c9d260-8b40-47eb-9beb-a0696f39686b', '9798898632540', '2026-12-22'), -- The Saint's Magic Power is Omnipotent 11
  ('798a8afe-46e8-4ad0-9865-1160f304a889', '9781646513802', '2022-02-22'), -- The Seven Deadly Sins (omnibus) 2
  ('07b96f4d-6558-467a-8c03-7998bdadec26', '9781646513819', '2022-04-19'), -- The Seven Deadly Sins (omnibus) 3
  ('dfc21728-8121-4376-9068-92ce8cd4548b', '9781646513826', '2022-05-10'), -- The Seven Deadly Sins (omnibus) 4
  ('59de5fb9-4f95-4e47-9ec5-0beea5df063c', '9781646513833', '2022-06-21'), -- The Seven Deadly Sins (omnibus) 5
  ('31606266-b714-48b6-b85e-31a4800d3be5', '9781646516063', '2022-11-15'), -- The Seven Deadly Sins: Four Knights of the Apocalypse 6
  ('5d1c4296-c0f3-47b2-b8f8-8ba6ef188b91', '9798888773086', '2025-02-04'), -- The Seven Deadly Sins: Four Knights of the Apocalypse 15
  ('a9646011-b9a2-4b58-974f-7dd29fb7bdc7', '9798888774618', '2025-06-10'), -- The Seven Deadly Sins: Four Knights of the Apocalypse 17
  ('b863c7e7-43ce-4b28-9311-7dfebb5c9902', '9798888775370', '2025-08-26'), -- The Seven Deadly Sins: Four Knights of the Apocalypse 18
  ('b5b7ca0e-57c3-452e-827c-70bfe3e103d3', '9798888776315', '2025-12-30'), -- The Seven Deadly Sins: Four Knights of the Apocalypse 20
  ('f7b4f131-6ff2-4be2-92c1-1cdeafb80690', '9798888776803', '2026-03-31'), -- The Seven Deadly Sins: Four Knights of the Apocalypse 21
  ('cd24c1cd-648e-4ada-a6fb-4077c68bba76', '9798888778180', '2026-07-07'), -- The Seven Deadly Sins: Four Knights of the Apocalypse 22
  ('4f7ff677-b8e4-4bea-a729-ea0885c4de48', '9798888778999', '2026-10-06'), -- The Seven Deadly Sins: Four Knights of the Apocalypse 23
  ('c6f7e04b-336b-400e-8444-a9faeaf7f393', '9781626925526', '2017-11-28'), -- The Seven Princes of the Thousand Year Labyrinth 4
  ('4b4198b9-a3df-4634-ae72-62aa97724b6f', '9798888438077', '2024-07-16'), -- The Skull Dragon's Precious Daughter 4
  ('682ee846-6dc5-4471-83da-38899c98e966', '9798891606654', '2025-08-12'), -- The Skull Dragon's Precious Daughter 5
  ('3792fa28-a182-4ef3-ba86-3c0d4e361012', '9781645058625', '2020-12-22'), -- The Sorcerer King of Destruction and the Golem of the Barbarian Queen 1
  ('24a282fc-e1f9-438a-a04c-beb6184bee17', '9798888772935', '2024-10-22'), -- The Spellbook Library 1
  ('59cd7639-40c7-4a33-86d8-2bac28dc53f7', '9798888772942', '2024-12-31'), -- The Spellbook Library 2
  ('15764fde-1402-4d82-ba50-c20dbe0ac943', '9798888775455', '2025-09-30'), -- The Spellbook Library 3
  ('d52d01c7-651e-41f1-95f2-20fc5476eb41', '9798888776179', '2026-01-06'), -- The Spellbook Library 4
  ('28357718-9f51-4c5e-ad54-e62421083518', '9798891606661', '2026-06-30'), -- The Strange Adventure of a Broke Mercenary 5
  ('7faaf3f9-cccb-4340-a3e0-57c24e1da1c5', '9781626922983', '2016-08-09'), -- The Testament of Sister New Devil 3
  ('304fb95b-60e5-495c-b4d2-b61ac4450e82', '9798891609532', '2025-05-13'), -- The Too-Perfect Saint: Tossed Aside by My Fiancé and Sold To Another Kingdom 2
  ('dbff2db9-c202-4b51-aa0c-d40bd2ff286c', '9798893733662', '2025-08-19'), -- The Too-Perfect Saint: Tossed Aside by My Fiancé and Sold To Another Kingdom 3
  ('441d441b-3746-47f5-9170-eb3b814f797e', '9798893733679', '2025-11-11'), -- The Too-Perfect Saint: Tossed Aside by My Fiancé and Sold To Another Kingdom 4
  ('edddbc4e-641a-4e50-beb7-55081408e269', '9798893737769', '2026-02-17'), -- The Too-Perfect Saint: Tossed Aside by My Fiancé and Sold To Another Kingdom 5
  ('8ceb03db-5938-43ae-bfbe-179d3728c704', '9798897651245', '2026-05-19'), -- The Too-Perfect Saint: Tossed Aside by My Fiancé and Sold To Another Kingdom 6
  ('c2d33b3c-6597-49a7-a620-d382ad34d308', '9798897659470', '2026-08-18'), -- The Too-Perfect Saint: Tossed Aside by My Fiancé and Sold To Another Kingdom 7
  ('4bc44559-5a6d-4a8f-af22-41597e98eb8c', '9798888436523', '2024-06-18'), -- The Tree of Death: Yomotsuhegui 2
  ('25bd9e4e-19ea-48d9-b925-d2f9efd3e34f', '9798891606180', '2024-11-12'), -- The Tree of Death: Yomotsuhegui 3
  ('2d031351-78bc-4d4d-9b74-11fd37ca1d73', '9781638584209', '2022-08-09'), -- The Tunnel to Summer, the Exit of Goodbyes: Ultramarine 1
  ('98b90fa0-1e9c-4b9d-9bea-a37f79f30c9b', '9798888433966', '2024-10-01'), -- The Valiant Must Fall 3
  ('4b8c1338-89f3-484d-a69d-4a09a1d48db4', '9798891602014', '2025-02-25'), -- The Valiant Must Fall 4
  ('f800a2e7-85c0-4942-960d-0d67c27d6fe3', '9798893737820', '2025-09-23'), -- The Valiant Must Fall 5
  ('032e6a47-78dd-4e47-9054-2aa0ab7898cb', '9798893737837', '2026-02-17'), -- The Valiant Must Fall 6
  ('70c16068-137c-4733-95b1-b8ec1250a2da', '9781638587088', '2023-10-10'), -- The Villainess Who Has Been Killed 108 Times: She Remembers Everything! 1
  ('03dda823-f3ca-4662-8013-c13048cb1697', '9798888435885', '2024-07-16'), -- The Villainess Who Has Been Killed 108 Times: She Remembers Everything! 3
  ('542640a9-c4db-4595-bbc2-f49ef7755bd8', '9798888438596', '2024-12-10'), -- The Villainess Who Has Been Killed 108 Times: She Remembers Everything! 4
  ('8f7fb7ea-6a97-461c-acc2-2d7541da8bcb', '9781638583332', '2022-08-09'), -- The Weakest Contestant in All Space and Time 2
  ('58227151-df12-45ee-93e7-85336a9e3f6e', '9781642757095', '2019-10-01'), -- The Wize Wize Beasts of the Wizarding Wizdoms 1
  ('99bbf49e-6ff5-4a12-8111-198461137733', '9798900740317', '2027-01-12'), -- The World Is Dancing 6
  ('ff4635f9-7b9f-4029-8fc6-eb9baa893f96', '9798888436646', '2024-07-16'), -- The World's Fastest Level Up 3
  ('c1981969-3633-438d-8979-7c16a3b32cd2', '9798891602038', '2024-12-24'), -- The World's Fastest Level Up 4
  ('998f6daf-4b41-48c0-b800-e156ebce166f', '9798891609310', '2025-04-22'), -- The World's Fastest Level Up 5
  ('49c5a89a-85af-4dd6-8782-bf48a063fbf5', '9798893739688', '2025-09-02'), -- The World's Fastest Level Up 6
  ('506c8776-759a-4ba9-8190-7988eff003cd', '9798895618691', '2026-02-17'), -- The World's Fastest Level Up 7
  ('3899cf34-89ad-4c6b-aebe-83a0027bba6e', '9798897659944', '2026-09-01'), -- The World's Fastest Level Up 8
  ('f9e9d70b-a3c3-43ec-acf7-12bf665742ed', '9798895619988', '2026-03-03'), -- They Are Still Being Shaken This Morning 1
  ('5a69123e-92be-4322-bdf1-720273994964', '9781648278013', '2022-06-07'), -- This is Screwed Up, but I Was Reincarnated as a GIRL in Another World! 1
  ('f14dc9b5-3726-4e2b-809e-479c88ea7160', '9781638583554', '2022-07-19'), -- This is Screwed Up, but I Was Reincarnated as a GIRL in Another World! 2
  ('a3f56c9f-f4d3-4b6e-b09a-4c2daf1ce0a8', '9781638586913', '2022-10-11'), -- This is Screwed Up, but I Was Reincarnated as a GIRL in Another World! 3
  ('d4d02538-b3df-4196-85e3-9c96965c2cc3', '9781638587774', '2022-11-15'), -- This is Screwed Up, but I Was Reincarnated as a GIRL in Another World! 4
  ('5e4bc5d3-805f-48c0-b282-2b7f679e1af2', '9798891609815', '2025-06-10'), -- This is Screwed Up, but I Was Reincarnated as a GIRL in Another World! 16
  ('5c779966-6d43-4a77-8aa3-3925d87dbf67', '9798893737875', '2026-02-17'), -- This is Screwed Up, but I Was Reincarnated as a GIRL in Another World! 18
  ('b19f4d36-da14-4d90-a1fe-b822d585851f', '9798895614143', '2026-10-13'), -- This is Screwed Up, but I Was Reincarnated as a GIRL in Another World! 20
  ('584b6e99-e6b8-474a-bc20-34824d4dc1ea', '9798895617304', '2025-12-16'), -- Though I Am an Inept Villainess: Tale of the Butterfly-Rat Body Swap in the Maiden Court 8
  ('36084fd7-86db-4743-8825-0b44ae48371d', '9798897653744', '2026-08-04'), -- Though I Am an Inept Villainess: Tale of the Butterfly-Rat Body Swap in the Maiden Court 9
  ('632a2de6-74d6-4cac-aa6e-3c31192d3b48', '9798888438299', '2024-07-16'), -- Throw Away the Suit Together 1
  ('64438c5a-9b02-4e5f-82ef-c22ba5ad238c', '9781941220603', '2015-10-06'), -- Tokyo ESP 1
  ('01aed8d8-1912-4f81-b06f-e656fbbd6489', '9781942993018', '2016-04-05'), -- Tokyo ESP 4
  ('1886708c-f904-4fc4-80e6-7a2351145315', '9781942993032', '2016-08-23'), -- Tokyo ESP 6
  ('007eb403-a265-4ddc-965a-3bdcaa1794aa', '9781942993568', '2016-11-15'), -- Tokyo ESP 7
  ('237cac6f-e936-4470-a23b-15184f1cb1d7', '9798888777688', '2026-03-24'), -- Tokyo Tarareba Girls Returns 2 1
  ('45135e2d-ee0a-42cc-953a-b5bf66819ff6', '9798888777695', '2026-04-28'), -- Tokyo Tarareba Girls Returns 2 2
  ('ad52ca44-2b75-4e6c-b18e-c7b5563d47d0', '9798888777701', '2026-05-26'), -- Tokyo Tarareba Girls Returns 2 3
  ('709ec846-8ef1-4709-96ed-779717f7e592', '9798900740249', '2026-06-30'), -- Tokyo Tarareba Girls Returns 2 4
  ('c934cf2a-288a-4f4d-b35c-112f4faa806e', '9798900740256', '2026-07-28'), -- Tokyo Tarareba Girls Returns 2 5
  ('0d39d86c-3926-4a2c-8e24-1681c4b95ae5', '9798900740263', '2026-09-08'), -- Tokyo Tarareba Girls Returns 2 6
  ('9ca3083e-6d2d-4254-89c4-245e9d74d6a7', '9781626923041', '2016-02-23'), -- Tomodachi x Monster 1
  ('741db444-be3b-40b2-b781-19c40e0dca86', '9781626922969', '2016-05-17'), -- Tomodachi x Monster 2
  ('d5ad4e48-d86e-4cfe-a99a-0656a9bdf023', '9781626923317', '2016-09-20'), -- Tomodachi x Monster 3
  ('cde50748-9c22-4e48-8118-5aca476cadd0', '9798897651252', '2026-03-17'), -- Tonight, I Have a Date with a Serial Killer 1
  ('2deb8db0-736d-435f-bfb5-b5b9615e47c5', '9798897651757', '2026-08-18'), -- Tonight, I Have a Date with a Serial Killer 2
  ('596c7b2f-120d-48a9-9c81-d1e64fbf80d7', '9781632364517', '2017-04-11'), -- Toppu GP 1
  ('efeb4e3a-cf83-4cc7-a792-60cdcd425408', '9781632364524', '2017-10-24'), -- Toppu GP 2
  ('334ea6de-d098-4295-9d9c-77b2ab790076', '9781632365156', '2018-08-14'), -- Toppu GP 3
  ('4d009afe-4c85-435d-ab19-ce4dca4902fd', '9781935934172', '2012-04-10'), -- Toradora! 4
  ('d30bc61d-d084-49e2-b495-3a738c2de72d', '9781647295998', '2026-02-03'), -- Tower Dungeon 4
  ('a5db88fe-1e27-4661-a123-2a53e55fe9d3', '9781647296001', '2026-05-05'), -- Tower Dungeon 5
  ('e0ef899b-6d05-4879-b598-fb306392f424', '9781648274268', '2021-08-03'), -- Trapped in a Dating Sim: The World of Otome Games is Tough for Mobs 1
  ('f20252e9-0a1d-4f32-b8d7-a5c7d2072239', '9781638582847', '2022-06-07'), -- Trapped in a Dating Sim: The World of Otome Games is Tough for Mobs 5
  ('7e754346-8228-4e3a-8c5a-9638b18ac1ef', '9781685799212', '2023-09-05'), -- Trapped in a Dating Sim: The World of Otome Games is Tough for Mobs 8
  ('830330b2-c0a0-48da-b674-50e44932dae1', '9798891602045', '2025-01-21'), -- Trapped in a Dating Sim: The World of Otome Games is Tough for Mobs 11
  ('66a9cbda-0a8c-4a0b-999a-5df6e703e2da', '9798893731835', '2025-06-17'), -- Trapped in a Dating Sim: The World of Otome Games is Tough for Mobs 12
  ('a5676d58-f98c-4814-a4d6-192b8ab3ad64', '9798891606746', '2026-04-14'), -- True Love Fades Away When the Contract Ends 3
  ('ea16d34e-a801-4d5c-b252-08cf4186f183', '9798888774946', '2025-11-04'), -- Tune In to the Midnight Heart 4
  ('95a21f57-2290-4fac-a51e-d147f22063e4', '9798888775387', '2026-01-13'), -- Tune In to the Midnight Heart 5
  ('a1a45a0f-0a7b-40e0-96f2-613f645ef2e7', '9798888775653', '2026-03-24'), -- Tune In to the Midnight Heart 6
  ('17f51f5a-0277-44dc-8146-dab09b5b6fea', '9798888776254', '2026-05-05'), -- Tune In to the Midnight Heart 7
  ('e3b3fc20-c013-4208-9aa0-cf4419e8b8a5', '9798888776568', '2026-07-07'), -- Tune In to the Midnight Heart 8
  ('d96aeb0e-b44b-48ae-897b-aaea56bd3e40', '9798888777305', '2026-09-01'), -- Tune In to the Midnight Heart 9
  ('41dd4e89-9fcc-49a3-9021-b8e3ec6fc70d', '9798888771549', '2025-08-12'), -- Tying the Knot with an Amagami Sister 11
  ('c03c1aee-ee1c-483f-b1d4-8063c0ce6865', '9798888772805', '2025-10-14'), -- Tying the Knot with an Amagami Sister 12
  ('2e83e834-7e95-4397-a4b9-e726d0e82214', '9798888774632', '2026-02-17'), -- Tying the Knot with an Amagami Sister 14
  ('9874dc78-5c57-4134-8695-71d1864578c1', '9781648279126', '2022-03-29'), -- Unicorns Aren’t Horny! 2
  ('d962e6e7-0526-4592-8bf1-6279cf47c15e', '9781642750164', '2019-03-19'), -- Versailles of the Dead 2
  ('affee3b1-d22c-4f27-8357-93a2888dd515', '9798888772652', '2025-01-14'), -- Versus 2
  ('934495bf-2db4-49d8-9d76-8fdef943e8cf', '9798888774113', '2025-05-13'), -- Versus 3
  ('e39c8cb1-098b-415e-aafd-3a0285ec10c3', '9798888775554', '2025-10-07'), -- Versus 4
  ('2913e4d7-d8e6-4b95-be1b-a816281f8aee', '9798895612309', '2026-02-24'), -- Virgin Knight: I Became the Frontier Lord in a World Ruled by Women 2
  ('7aa4a14e-1037-4dd5-b231-e1c8e9986a57', '9798897653881', '2026-09-15'), -- Virgin Knight: I Became the Frontier Lord in a World Ruled by Women 3
  ('17268021-5242-40cd-b8fd-2752783100b7', '9798893732795', '2025-04-01'), -- vs.LOVE 1
  ('145c9076-45da-4375-9156-98852a22d1e9', '9798895611296', '2025-09-16'), -- vs.LOVE 2
  ('12a4fff0-a849-440a-bf61-3a2657ac0bbf', '9781632365866', '2018-03-27'), -- Waiting for Spring 5
  ('ca2faba7-7b3b-4ccc-9903-ff124b476ec6', '9798895611302', '2025-09-23'), -- Wakaba Won’t Give Up! 1
  ('bfca1183-0448-43ae-8b08-0445584a0a7e', '9781945054877', '2018-04-10'), -- Watashi no Shounen (TAKANO Hitomi) 1
  ('a2d5584e-3a15-46d6-ba9e-e4f601e52318', '9781945054884', '2018-07-17'), -- Watashi no Shounen (TAKANO Hitomi) 2
  ('6cb32676-e024-4cca-a1c9-6c7487abd746', '9781947194212', '2019-03-12'), -- Watashi no Shounen (TAKANO Hitomi) 3
  ('ff241c37-a38d-494f-8fd8-4f54ed67113d', '9781947194748', '2019-05-21'), -- Watashi no Shounen (TAKANO Hitomi) 4
  ('7827adf8-b517-43f8-a32d-b79973351317', '9781947194786', '2019-09-10'), -- Watashi no Shounen (TAKANO Hitomi) 5
  ('e3a81543-2b14-4ebd-9204-fc3a39e19dae', '9781949980462', '2020-07-14'), -- Watashi no Shounen (TAKANO Hitomi) 6
  ('4d107273-0d03-4c35-b485-217f865c95f0', '9781949980752', '2021-04-20'), -- Watashi no Shounen (TAKANO Hitomi) 7
  ('d705abf5-2243-46e8-afcc-00eb7716560c', '9781647290672', '2021-12-28'), -- Watashi no Shounen (TAKANO Hitomi) 8
  ('6a87503e-19aa-41f7-9f95-062c0842255b', '9781647290931', '2022-05-10'), -- Watashi no Shounen (TAKANO Hitomi) 9
  ('b2da6394-95c8-450e-a157-029fc2d5ba6f', '9798888438107', '2024-10-22'), -- Welcome to Succubus High! 6
  ('0126bf77-372f-4555-921c-73cac2bd5aaa', '9781632363763', '2016-09-27'), -- Welcome to the Ballroom 1
  ('2168747a-89f9-474c-8a46-cd89b17dd1a7', '9781632363770', '2016-11-29'), -- Welcome to the Ballroom 2
  ('438a3a1a-bf85-4661-91cd-a0188ee80197', '9781632364050', '2017-03-07'), -- Welcome to the Ballroom 3
  ('aaa3cd15-b1ab-4a7d-a419-f31d039388f7', '9781632364067', '2017-04-18'), -- Welcome to the Ballroom 4
  ('ede57f26-f89c-4e2f-b473-034f36e85434', '9781632364074', '2017-05-23'), -- Welcome to the Ballroom 5
  ('7e5dd913-2812-4d3d-b598-9c9b3367ac4e', '9781632364463', '2017-07-18'), -- Welcome to the Ballroom 6
  ('d14d1ab2-cce2-425b-851d-0363338a0f95', '9781632365200', '2017-09-19'), -- Welcome to the Ballroom 7
  ('08694b41-9976-4e56-a918-f9131a78172c', '9781632365217', '2017-11-28'), -- Welcome to the Ballroom 8
  ('38f4796e-aac8-46d8-8924-838b39d329d7', '9781632365804', '2018-01-30'), -- Welcome to the Ballroom 9
  ('fcee01ef-a6bc-4f9e-b078-b6b63902c048', '9781646519910', '2026-03-10'), -- Welcome to the Ballroom 12
  ('b0447972-3c47-46f0-8351-45e71b97dac2', '9798888778203', '2026-06-30'), -- What If I Said, "I Love You"? 1
  ('f70a3bd5-f10c-4010-a1b8-b52eef60e617', '9798888778357', '2026-09-22'), -- What If I Said, "I Love You"? 2
  ('0d1cdbfe-4eaf-44f6-b315-d066808757dc', '9798893737950', '2026-01-20'), -- What It Means to Be You 3
  ('f8851df8-f0e5-4048-aa88-4c977a815e65', '9798897652297', '2026-03-31'), -- When a Clueless First-Person Shooter Player Falls into Another World 1
  ('ad2e4c7f-8931-4cb9-b7f7-8f0e87d64be5', '9798897652303', '2026-07-07'), -- When a Clueless First-Person Shooter Player Falls into Another World 2
  ('5b726b25-f05f-4e66-9651-83e86f650306', '9798897652310', '2026-11-24'), -- When a Clueless First-Person Shooter Player Falls into Another World 3
  ('1103d24b-844c-44ee-a373-7ba586158806', '9781647295745', '2026-06-23'), -- Whoever You Are, I Love You 1
  ('76a2aefe-4a90-40aa-a036-a7900ae9fdc2', '9781647295783', '2026-09-29'), -- Whoever You Are, I Love You 2
  ('1a0167ed-1651-4c94-b3a2-488efd18585e', '9798888775516', '2026-02-10'), -- Wistoria: Wand and Sword 11
  ('9ec5d8c2-3ff1-412b-a8ba-88452ed7c50b', '9798888776469', '2026-03-31'), -- Wistoria: Wand and Sword 12
  ('ee09bbfc-4547-4c02-a21c-6432725ac924', '9798888778197', '2026-09-15'), -- Wistoria: Wand and Sword 13
  ('9e0794fe-5fd5-4de2-bc13-1044427d48ba', '9781646518463', '2024-07-30'), -- Witch Hat Atelier Kitchen 4
  ('c7b0c929-d8f6-4e0b-a991-b2e863bdab50', '9781647291013', '2022-08-16'), -- With a Dog AND a Cat, Every Day is Fun 7
  ('f7a28a1d-dac2-469c-a4d4-3210fd87c17a', '9798897654123', '2026-06-23'), -- Workin' the Night Shift at Akumart 1
  ('89844a54-757d-43fc-9629-6759e8d580df', '9798897654130', '2026-10-27'), -- Workin' the Night Shift at Akumart 2
  ('3d4f8805-1dbb-4de6-b6cd-57fe79d9953d', '9798893735697', '2025-11-11'), -- Yakuza Reincarnation 14
  ('02981f85-bee5-4cb4-b079-918eefa4a721', '9798893738261', '2026-04-28'), -- Yakuza Reincarnation 15
  ('424480c6-828c-46be-9f05-c06c56ed5692', '9798891603158', '2024-11-19'), -- Yes, No, or Maybe? 1
  ('d6ba10fb-087b-484f-9cef-3bce729b6f32', '9798895617373', '2026-02-24'), -- Yes, No, or Maybe? 3
  ('0d6cb910-bfcd-4009-8d4b-5b3359c56695', '9781947804029', '2018-01-02'), -- Yokai Girls 1
  ('d68d372b-67b0-4df6-b0ed-b24726b29689', '9781947804036', '2018-03-06'), -- Yokai Girls 2
  ('9e1ca82c-f512-450c-8635-ad483b152fc6', '9781947804050', '2018-06-05'), -- Yokai Girls 3
  ('6d2f2eaf-562b-4b7c-a639-6e17aa0fcf69', '9798893735703', '2025-08-19'), -- Yonoi Tsukihiko's Happy Hell 3
  ('2cf9c3f9-920f-4997-abeb-e97477f504d7', '9798893735710', '2025-12-23'), -- Yonoi Tsukihiko's Happy Hell 4
  ('89b967a7-b2b7-4d1c-a9b4-c1137a201c6d', '9798888775844', '2025-10-21'), -- You Can't Bluff the Sharp-Eyed Sister 1
  ('02590160-50d8-4fb7-823b-f601f46f40e7', '9798888779019', '2026-09-29'), -- You Can't Bluff the Sharp-Eyed Sister 5
  ('a9f5cff6-987b-4aba-8234-81fa29af5a98', '9798888778371', '2026-08-11'), -- You Might As Well Be the One 1
  ('0a13df58-d2de-4771-ba84-bfaf674c7dc1', '9798888778517', '2026-11-10'), -- You Might As Well Be the One 2
  ('c85d0f8c-aa52-414d-899c-05153f26e7a1', '9798895612323', '2025-09-30'), -- Young Ladies Don’t Play Fighting Games 8
  ('7cff2699-b446-4b63-93ba-73c65e4ba872', '9798897653799', '2026-04-28'), -- Young Ladies Don’t Play Fighting Games 9
  ('47eb3386-99bc-4705-9fc3-a7ae6ba978c0', '9798888772256', '2025-01-07'), -- Your Lie in April (omnibus) 2
  ('f1136718-0e1e-4b4b-8954-5dea14c16008', '9798888772263', '2025-02-25'), -- Your Lie in April (omnibus) 3
  ('3b8d446e-c08d-4e7a-bf95-689367edabd9', '9798888772164', '2024-11-05'), -- Yuki to Sumi (UNOHANA Miyuki) 1
  ('9a214add-0248-433c-8522-1e65738ed90e', '9798888772171', '2025-02-04'), -- Yuki to Sumi (UNOHANA Miyuki) 2
  ('bfc02499-79c6-43bb-8b42-d57bc10eaf18', '9798888773185', '2025-05-06'), -- Yuki to Sumi (UNOHANA Miyuki) 3
  ('93c01232-ce54-40a5-943b-ead84ed78eb1', '9798888773376', '2025-09-30'), -- Yuki to Sumi (UNOHANA Miyuki) 4
  ('98b9eff6-9b63-4a4e-aba9-6f9d88c8414b', '9798888774564', '2025-12-23'), -- Yuki to Sumi (UNOHANA Miyuki) 5
  ('3c37b284-e9fd-4d1d-9801-fa6ad3d4e4ef', '9798888775295', '2026-09-15'); -- Yuki to Sumi (UNOHANA Miyuki) 6
update public.volumes v
set isbn = f.isbn, source = 'imported', cover_url = null, cover_checked_at = null,
    release_date = coalesce(f.released, v.release_date), date_approximate = case when f.released is null then v.date_approximate else false end
from pub_fill f
where v.id = f.id and v.isbn is null and v.source is distinct from 'manual'
  and not exists (select 1 from public.volumes o where o.isbn = f.isbn)
  and not exists (select 1 from public.isbn_checks c where c.series_id = v.series_id and c.isbn = f.isbn and c.verdict = 'refused');
drop table pub_fill;
