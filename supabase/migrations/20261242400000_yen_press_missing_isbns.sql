-- 363 volumes without an ISBN get their paperback's, with its date, from Yen Press's own page for that
-- volume (Dec 30; the list is in the pull request). Matched by the series' exact name and the volume number;
-- novels of the same name were left out. The ISBN check looks at each one afterwards. Safe to run again.
drop table if exists yen_fill;
create temp table yen_fill (id uuid, isbn text, released date);
insert into yen_fill values
  ('25b89451-6c87-439c-b3fa-3e73cb4760f0', '9780759529946', '2011-10-31'), -- 13th BOY 1
  ('c516dde5-66f5-437c-882e-041fa552c898', '9780759529953', '2011-10-31'), -- 13th BOY 2
  ('4b67fe7f-4fa9-4890-89c5-25ab4ef096ae', '9780759529960', '2011-10-31'), -- 13th BOY 3
  ('3c2ade4b-492f-4235-bb2a-218778e65b40', '9780759529977', '2011-10-31'), -- 13th BOY 4
  ('9ba4a71a-0862-4a2c-ba8b-d7304d1a2fec', '9780759529984', '2011-10-31'), -- 13th BOY 5
  ('8253cb50-4db8-4a40-b5e1-89b8067c7e04', '9780759529991', '2011-10-31'), -- 13th BOY 6
  ('75239732-847a-49e1-a270-7cf48a0286b9', '9780759530003', '2011-10-31'), -- 13th BOY 7
  ('98423e07-1251-4879-aff4-b99cc8733b9e', '9780316187619', '2011-10-31'), -- 13th BOY 8
  ('f372dd87-f602-4b8e-a36e-503a9bb1205c', '9780316190732', '2011-12-20'), -- 13th BOY 9
  ('ecfba391-9988-4ab5-bf9c-487b6e99231b', '9780316190817', '2012-01-24'), -- 13th BOY 10
  ('b88ddf29-b4b7-4c12-a778-c14ac697f41e', '9780316190831', '2012-07-24'), -- 13th BOY 12
  ('636d4d13-3695-41c4-97b0-4d3a32cb950a', '9798400900334', '2023-05-23'), -- A Business Proposal 1
  ('a579afea-1987-46dc-b59a-75062ef82661', '9798400900402', '2023-08-22'), -- A Business Proposal 2
  ('bcd4d96d-a69a-47b8-b888-29e9fc3fa9a8', '9798400900426', '2023-11-21'), -- A Business Proposal 3
  ('82d0020a-c814-49e3-ac5e-a357aa14e381', '9798400900440', '2024-02-20'), -- A Business Proposal 4
  ('c5e3ad64-f363-4ef7-8f27-327f6a1c5363', '9798400901560', '2024-05-21'), -- A Business Proposal 5
  ('afc7a6be-1d9d-495d-bdf5-f671ecd1c446', '9798400901713', '2024-08-20'), -- A Business Proposal 6
  ('88bbe89f-dd61-4f39-a3c4-b63b4d6dcf28', '9798400901737', '2024-11-19'), -- A Business Proposal 7
  ('a89406e1-2718-4b80-a6d7-54f42a0f3f97', '9798400901751', '2025-02-18'), -- A Business Proposal 8
  ('5e99f345-3e1c-4174-a8c8-a675b83fba4f', '9798400901775', '2025-05-20'), -- A Business Proposal 9
  ('ac9c1902-5a14-43b8-9de2-e86385e2343a', '9798400901799', '2025-08-19'), -- A Business Proposal 10
  ('421b1776-82fa-42cd-8b23-3984cc1c00bf', '9781975361150', '2023-01-17'), -- A Polar Bear in Love 5
  ('f2f1f440-d2c3-49dd-85ca-9df8ead7ddb2', '9781975352615', '2023-09-19'), -- A Reincarnated Witch Spells Doom 2
  ('55bd8934-74b0-4ceb-89ce-4f92008f092b', '9781975352653', '2024-05-21'), -- A Reincarnated Witch Spells Doom 4
  ('9f22fc68-18e7-4a2a-9711-6641caf882c5', '9781975367473', '2024-08-27'), -- A Reincarnated Witch Spells Doom 5
  ('f9cf6294-834a-4100-a8f6-a9d2654db212', '9781975394424', '2025-03-25'), -- A Reincarnated Witch Spells Doom 6
  ('99101d7c-6435-488d-baf2-8765943a9d7a', '9798855415322', '2025-12-16'), -- A Reincarnated Witch Spells Doom 7
  ('117110fb-b7f1-4c2f-8121-a27d0885f11e', '9781975341169', '2022-08-09'), -- A Returner's Magic Should Be Special 1
  ('24aaf09f-6d40-4b61-8645-b2545654b099', '9781975360634', '2023-04-18'), -- A Returner's Magic Should Be Special 2
  ('0b17640b-eaa5-4096-8ebe-f5c7df8236a1', '9781975392048', '2024-03-19'), -- A Returner's Magic Should Be Special 3
  ('43cee73e-2f8c-43e7-9bda-51b3f569aae1', '9781975392062', '2024-07-23'), -- A Returner's Magic Should Be Special 4
  ('afe7d8e2-6e9d-4d22-a9d2-81a450a00dfb', '9798855419870', '2025-09-23'), -- A Returner's Magic Should Be Special 5
  ('98c8714f-9d9d-4962-8e1a-5d8f976c055c', '9781975309930', '2020-06-23'), -- A Witch's Printing Office 3
  ('62af4ed6-6f08-497d-88bb-c11a4f2795f6', '9780316415965', '2018-03-20'), -- ACCA: 13-Territory Inspection Department 2
  ('3a1e280a-2160-4ebb-b29b-761296af6c1e', '9780316446679', '2018-06-05'), -- ACCA: 13-Territory Inspection Department 3
  ('abd20e9e-e195-43ea-9594-734b6976ca94', '9781975382773', '2019-02-26'), -- ACCA: 13-Territory Inspection Department 6
  ('a374e10c-722d-4cbc-a381-f4686a95c792', '9781975364472', '2023-08-22'), -- After We Gazed at the Starry Sky 1
  ('26cf2cd8-add7-4950-bb11-a54c4b9d717c', '9798855432763', '2026-12-15'), -- After-School Duty 1
  ('ffea7371-29f5-4060-b125-b43d679ee1c3', '9798855410631', '2026-02-24'), -- Almark 2
  ('a589cfa9-b38d-4c08-86c5-85248a51e37a', '9781975380144', '2024-07-23'), -- Aria of the Beech Forest 1
  ('196368c9-6f1a-4972-951a-a721c32d2174', '9781975341534', '2022-07-19'), -- Banished from the Hero's Party, I Decided to Live a Quiet Life in the Countryside 2
  ('d144310e-bcc5-46bd-9076-cf042f99747a', '9798855426168', '2027-02-23'), -- Banished from the Hero's Party, I Decided to Live a Quiet Life in the Countryside 13
  ('1a8698c3-4034-4e9b-be5b-4c2f228bac1d', '9780316336581', '2015-02-24'), -- Barakamon 2
  ('e6e40e06-0684-4fac-ac04-e077ace38d44', '9780316340359', '2015-10-27'), -- Barakamon 7
  ('bc2322f8-3a8f-4d22-9cb4-070999479722', '9780316340373', '2015-12-15'), -- Barakamon 8
  ('bee8dc42-3707-470e-a8a3-f6a4f2659ea2', '9780316269995', '2016-02-23'), -- Barakamon 9
  ('9acbb09b-425e-4f96-9f52-f5dee1df652e', '9780316393485', '2016-04-26'), -- Barakamon 10
  ('a41358fe-a2b3-4989-bfde-e439605d5756', '9780316393522', '2016-06-28'), -- Barakamon 11
  ('0bce8aef-f1f4-4ce7-b0db-ece7b0362648', '9780316545440', '2016-10-25'), -- Barakamon 12
  ('3f733be8-7d1a-4fce-8b14-e97d6900dccb', '9781975301699', '2018-09-25'), -- Barakamon 16
  ('6e1bc4f4-cc3e-4e3d-b715-0aeaeee41450', '9798855416510', '2026-11-24'), -- Battlefront of the Great Powers 2
  ('adf85208-e4c8-4a17-a31f-63b1d1c03e40', '9781975397586', '2025-08-26'), -- Be My Worst Nightmare! 3
  ('c72d5350-a8d9-444d-8ab1-a6253efee2fb', '9798400902314', '2025-04-22'), -- Beware the Villainess! 3
  ('8b2071f3-b01e-41f4-b0e6-fb40754a408d', '9798400904684', '2026-01-20'), -- Beware the Villainess! 6
  ('95436a92-6777-4ff7-9c8f-9995ffb7326c', '9798400904721', '2026-08-18'), -- Beware the Villainess! 8
  ('ad446e96-20a5-43e4-b6de-c4c57821cc8c', '9798400905797', '2026-11-24'), -- Beware the Villainess! 9
  ('5518ec89-3f65-4d0d-99fc-e745af11a918', '9780316345132', '2015-12-15'), -- Black Bullet 2
  ('e1e2e155-b2ce-4792-939c-c19502ac404e', '9798855420616', '2026-06-23'), -- Blade & Bastard 4
  ('2bb46a7d-08b7-49ee-9472-9b2fa540b5f7', '9798855437041', '2026-09-22'), -- Blade & Bastard 5
  ('59223278-8356-491c-8dda-64b812c9e700', '9798855409383', '2025-07-22'), -- Bocchi the Rock! Comic Anthology 1
  ('9bfe144a-bb42-454f-8d5d-007e5117c265', '9798855409406', '2026-01-20'), -- Bocchi the Rock! Comic Anthology 2
  ('c5d60328-4586-408b-96ce-fa068353b478', '9798855428155', '2026-11-03'), -- Bocchi the Rock! Comic Anthology 4
  ('6567feb1-08a9-493a-9d29-13615575e10b', '9798855420395', '2026-02-24'), -- Brunhild the Dragonslayer 4
  ('ff1c89ce-7d9d-4a6c-918f-550b7e03286d', '9780316342070', '2015-06-23'), -- Chaika: The Coffin Princess 1
  ('c8b669da-3a7f-491d-99b8-d06b8925d00f', '9780316263788', '2015-09-22'), -- Chaika: The Coffin Princess 2
  ('4784f514-9620-4004-aa95-b5d705530fa2', '9780316263795', '2015-12-15'), -- Chaika: The Coffin Princess 3
  ('25b31361-e33c-4f02-8ebe-004f20ff462d', '9780316272346', '2016-09-27'), -- Chaika: The Coffin Princess 5
  ('6e5ae567-14cb-4523-95a9-260100c484fc', '9781975359881', '2023-07-18'), -- Cheeky Brat 7
  ('515abf54-3ad6-49e4-8f93-5562430249a6', '9781975362010', '2024-08-20'), -- Cheeky Brat 11
  ('39502751-a00e-4b96-a5ba-f16854760fdb', '9781975362072', '2025-07-22'), -- Cheeky Brat 14
  ('131e19e8-867d-41eb-acd5-51bec325f9b6', '9781975362119', '2026-02-24'), -- Cheeky Brat 16
  ('65c039ff-5ad4-4698-abdf-00cce73e3b9b', '9781975362133', '2026-10-27'), -- Cheeky Brat 17
  ('b460c748-8340-48ab-811c-86205dde8f64', '9781975369958', '2025-01-21'), -- Cheerful Amnesia 5
  ('04ae39ef-0b03-4486-90ea-d81090b93e97', '9781975381202', '2018-08-21'), -- Chio's School Road 1
  ('a846d0dc-f120-420c-a995-f667afc606d2', '9781975302986', '2018-11-13'), -- Chio's School Road 2
  ('14e2a4f2-f3a5-44c8-931c-90a73fbcfcb0', '9798855411249', '2025-08-26'), -- Common-Sense Monster 1
  ('a7b2517e-545a-40d1-92b4-32aa7c09f5c3', '9798855425185', '2026-10-27'), -- Dara-san of Reiwa 4
  ('fc19f0eb-e05e-4126-8746-e03032bd4795', '9781975341046', '2024-04-23'), -- Daughter of the Emperor 7
  ('30b93671-786e-4324-b670-5094ce720e88', '9781975341060', '2024-08-20'), -- Daughter of the Emperor 8
  ('29e86066-b60d-4c8c-bae5-e68936e5aaf2', '9798855420920', '2026-10-27'), -- Defying Expectations with Gravity Magic to Be Unparalleled 1
  ('726aa374-ba71-4fad-972f-cab0aa63190c', '9798855411140', '2026-06-23'), -- Divine Incursions 2
  ('efbfb4e9-175f-4176-b9ae-bae435aa15e2', '9781975310752', '2020-06-23'), -- Divine Raiment Magical Girl Howling Moon 2
  ('c0d0cb10-d78c-4b38-9d64-03739e647f9c', '9798855408942', '2026-01-20'), -- Double the Trouble, Twice as Nice 2
  ('1f1e5b29-d5b7-4dc9-ad48-a3d153294894', '9798855408966', '2026-06-23'), -- Double the Trouble, Twice as Nice 3
  ('05729fa8-1445-425a-be1a-dd5985670290', '9781975384180', '2022-07-05'), -- Durarara!! Re;Dollars Arc 4
  ('140404b7-bbcf-49a9-bce4-bb3de9224713', '9781975364892', '2023-05-23'), -- ELDEN RING: The Road to the Erdtree 1
  ('1a5fe26c-b6fa-45cc-93a8-240b67281907', '9798855410945', '2025-01-28'), -- ELDEN RING: The Road to the Erdtree 5
  ('d30b89fe-a59d-42e4-be19-094bd0f56d87', '9798855437898', '2026-07-28'), -- ELDEN RING: The Road to the Erdtree 9
  ('5cdcdecf-c564-4690-a450-c2cf2f390a68', '9798855408751', '2025-04-08'), -- Excellent Property, Rejects for Residents 3
  ('fcb394c6-2f3e-4867-9edd-d105af464b22', '9780316348775', '2015-11-10'), -- Final Fantasy Type-0 Side Story 2
  ('3f5c2bc1-0860-44b4-9d1d-ea48c3f7f363', '9780316511896', '2017-11-21'), -- Forbidden Scrollery 1
  ('b5a41f79-bd23-47a7-a585-c57e21fa8bfb', '9780316511902', '2018-03-27'), -- Forbidden Scrollery 2
  ('4b0238cd-4b57-4f67-8d4e-1de40bfc5796', '9780316511919', '2018-05-22'), -- Forbidden Scrollery 3
  ('9ed7f1ef-a572-4980-8a85-1c257000e251', '9780316511940', '2018-08-21'), -- Forbidden Scrollery 4
  ('da353d8d-c7b5-4dc1-8428-2e8d399c78f1', '9780316511957', '2018-11-13'), -- Forbidden Scrollery 5
  ('f54a9235-aa8b-4d72-94c8-099fb6080205', '9798855413250', '2026-02-24'), -- Futari Switch 2
  ('5105ddaf-2369-4e13-b60b-c49a9076b61e', '9798855413274', '2026-07-28'), -- Futari Switch 3
  ('c89af249-1924-4a2f-b330-d9f3b4247185', '9781975340667', '2022-06-07'), -- Goblin Slayer Side Story: Year One 7
  ('9226bb5e-44ee-4550-9e60-f4b380d98c96', '9798855402155', '2024-09-17'), -- Goblin Slayer Side Story: Year One 11
  ('684f4686-33a8-44b7-a4bd-a731a0e5c61d', '9781975319779', '2021-02-23'), -- Golden Japanesque: A Splendid Yokohama Romance 1
  ('7768155a-bb1f-4a15-84fd-6e929c3a6951', '9781975335557', '2022-01-18'), -- Golden Japanesque: A Splendid Yokohama Romance 4
  ('246e4eb5-6872-4e7c-a80c-6b6f32117f80', '9781975339647', '2022-04-26'), -- Golden Japanesque: A Splendid Yokohama Romance 5
  ('ba88d141-1e47-4194-bf06-4918479264ad', '9781975381189', '2022-11-22'), -- Hakumei & Mikochi: Tiny Little Life in the Woods 1
  ('f67dfc02-eaf5-4556-b376-c7c43147e980', '9781975302900', '2022-11-22'), -- Hakumei & Mikochi: Tiny Little Life in the Woods 2
  ('adc461a8-6ac9-45b3-819f-e3c8a0d651fa', '9781975302948', '2022-11-22'), -- Hakumei & Mikochi: Tiny Little Life in the Woods 4
  ('ef572579-5b50-4a2e-802e-45aed28e371f', '9781975302955', '2022-11-22'), -- Hakumei & Mikochi: Tiny Little Life in the Woods 5
  ('457033d7-636a-4063-846e-d55be510b82a', '9781975357382', '2022-11-22'), -- Hakumei & Mikochi: Tiny Little Life in the Woods 6
  ('20bed070-9e16-43a6-9301-fd20e4571621', '9798855424386', '2026-01-20'), -- Hakumei & Mikochi: Tiny Little Life in the Woods 13
  ('c2d3a5c5-7f2a-4384-8790-0f713ce129c2', '9798855401288', '2026-12-15'), -- Handyman Saitou in Another World 10
  ('e79a5392-d9b7-4569-a6ff-f6231554d232', '9781975353544', '2020-01-21'), -- Hatsu*Haru 6
  ('2220b7f4-b028-43d0-aa56-283f51d88de0', '9781975325145', '2021-11-09'), -- Hazure Skill: The Guild Member with a Worthless Skill Is Actually a Legendary Assassin 2
  ('f029fd0d-0aba-41b0-a596-1267f66b3cee', '9781975344429', '2022-07-12'), -- Hazure Skill: The Guild Member with a Worthless Skill Is Actually a Legendary Assassin 4
  ('0031c7a9-6eb5-41e1-b7ce-2150f74044bf', '9781975360917', '2023-02-28'), -- Hazure Skill: The Guild Member with a Worthless Skill Is Actually a Legendary Assassin 5
  ('5597d70d-7d21-49e4-9b02-39f42e80efbd', '9798855409567', '2025-08-26'), -- Helena and Mr. Big Bad Wolf 2
  ('000b44a6-054a-4b82-ba79-24ee17ef6496', '9798855420272', '2026-01-20'), -- Heterogenia Linguistico 6
  ('1d7e3850-0dfb-44f9-afd6-3de5f5554453', '9780316334846', '2015-02-24'), -- High School DxD 4
  ('097fca0c-3055-47a6-9a0d-9f2c29183c7c', '9780316102407', '2014-04-22'), -- Higurashi WHEN THEY CRY: Beyond Midnight Arc 1
  ('1ca5111c-40cd-4b4f-9675-ab585b578b5c', '9780759529878', '2014-04-22'), -- Higurashi WHEN THEY CRY: Curse Killing Arc 1
  ('b0553383-1c5b-4729-b172-214d4fa7e96c', '9780759529885', '2014-04-22'), -- Higurashi WHEN THEY CRY: Curse Killing Arc 2
  ('5fc44b64-b739-4cce-95a7-1354ea15d093', '9780316123792', '2014-04-22'), -- Higurashi WHEN THEY CRY: Eye Opening Arc 3
  ('1f50614e-c0ef-4cfd-ac32-0295caa3de75', '9780316225410', '2014-04-22'), -- Higurashi WHEN THEY CRY: Massacre Arc 1
  ('54548c44-94a3-48a7-b385-acaf00ea40be', '9780316229104', '2014-04-22'), -- Higurashi WHEN THEY CRY: Massacre Arc 2
  ('521f83c4-691f-4ec9-98f1-fcf11d5a6c9b', '9780316229449', '2014-04-22'), -- Higurashi WHEN THEY CRY: Massacre Arc 3
  ('26583116-0e8a-43fe-b479-a9d4aa383408', '9798855408812', '2025-07-22'), -- Higurashi When They Cry: MEGURI 5
  ('c74b46dc-1151-4f2f-be8e-0578d0cb719d', '9780316086110', '2014-04-22'), -- Higurashi WHEN THEY CRY: Time Killing Arc 1
  ('483ecf54-cf11-45e5-b9ee-d76240fa9fde', '9780316097666', '2014-04-22'), -- Higurashi WHEN THEY CRY: Time Killing Arc 2
  ('0c5ec030-2973-48aa-9005-865ed351c50f', '9798855412345', '2025-08-26'), -- Hollow Regalia 1
  ('899c0183-95aa-48d4-88ed-2b28f0bef127', '9798855412369', '2026-03-24'), -- Hollow Regalia 2
  ('877938f7-c0d8-4191-a6cc-1a8d8186e50b', '9798855423273', '2027-04-27'), -- Hollow Regalia 3
  ('8aca64d8-97f7-4b55-86ca-67109f8ec289', '9798855438550', '2026-11-24'), -- Honey Trap Shared House 7
  ('6c34e2de-e0a5-41d4-83d1-80626343382f', '9781975328085', '2018-11-13'), -- Hybrid x Heart Magias Academy Ataraxia 4
  ('704a6a0e-b826-47e7-8311-c6509d8b315b', '9781975350673', '2022-10-18'), -- I Kept Pressing the 100-Million-Year Button and Came Out on Top 1
  ('d67b2b38-4646-4b13-b0b5-b31a0e168fb0', '9781975350697', '2023-03-21'), -- I Kept Pressing the 100-Million-Year Button and Came Out on Top 2
  ('30e5afb5-2abf-418d-b60d-35b3ada47637', '9781975391201', '2024-08-20'), -- I Kept Pressing the 100-Million-Year Button and Came Out on Top 6
  ('9fec5be3-6b6c-4f6b-86dc-cddc4025d96d', '9798855427752', '2026-07-28'), -- I Kept Pressing the 100-Million-Year Button and Came Out on Top 8
  ('a3d316a0-302a-402f-834f-65d708221666', '9798400904226', '2026-05-19'), -- I Love Amy 2
  ('124d66bc-c3f6-402c-bffd-ff8f35a36d4c', '9798400904240', '2026-08-18'), -- I Love Amy 3
  ('bdd99567-b7fe-4dad-acfe-b358c7e9fdfa', '9798855412048', '2025-04-22'), -- I Picked Up This World's Strategy Guide 2
  ('3593f435-89da-45cf-a687-e9a8e092e0c5', '9798400904349', '2026-10-20'), -- I Tamed My Ex-husband’s Mad Dog 8
  ('97d78fd5-f152-4bdf-9611-974ca013b8f7', '9798855414967', '2025-04-22'), -- I Want a Gal Gamer to Praise Me 4
  ('16ffff27-6bab-4dde-857c-b79a7899c1bf', '9798855410211', '2025-02-18'), -- I'm a Behemoth, an S-Ranked Monster, but Mistaken for a Cat, I Live as an Elf Girl's Pet 11
  ('48c6a4e9-191d-4b64-96bf-5ab6554a4c95', '9798855423310', '2026-02-24'), -- I'm a Behemoth, an S-Ranked Monster, but Mistaken for a Cat, I Live as an Elf Girl's Pet 12
  ('0f5793f3-771f-4a26-870a-d4dc407f622c', '9798855415933', '2025-07-22'), -- I've Been Killing Slimes for 300 Years and Maxed Out My Level Spin-off: The Red Dragon Academy for Girls 2
  ('0a2dea97-3f98-4366-a918-c7ea5863a92e', '9781975334611', '2022-03-29'), -- If the RPG World Had Social Media 2
  ('cb6aa7c4-dbb8-4cb3-a528-57a388b5ccf9', '9781975324469', '2021-08-31'), -- If Witch, Then Which? 3
  ('ea1c45b0-7642-49e7-8144-602bb79997ef', '9798855424249', '2026-02-24'), -- In the Land of Leadale 7
  ('f782c3ec-3e65-4bc4-a856-2ab110c38f38', '9781718360389', '2025-08-26'), -- Isekai Tensei: Recruited to Another World 1
  ('894b1a2f-10aa-4c54-a422-e05071b7bfed', '9781718360396', '2025-10-14'), -- Isekai Tensei: Recruited to Another World 2
  ('ed785651-f65f-4486-a5dd-d5e3de0fe539', '9781718360419', '2026-02-10'), -- Isekai Tensei: Recruited to Another World 4
  ('3a0c6c2d-9abb-4c87-9b2e-aefbb833c1da', '9798400901485', '2025-04-22'), -- Itaewon Class 5
  ('56ed5c71-2d9d-4d95-b087-1d095cbfa5d5', '9781975340803', '2022-05-31'), -- I’m the Catlords’ Manservant 3
  ('b86f8e57-6309-41cb-8137-687a90b11f5c', '9780316346191', '2015-07-21'), -- Kagerou Daze 2
  ('67a13887-b7f2-44df-b700-516af6ea0074', '9780316346207', '2015-10-27'), -- Kagerou Daze 3
  ('362a7475-959f-4b23-a023-ae965cfab13b', '9798400902901', '2025-08-19'), -- Kill the Villainess 3
  ('c779c6db-9af3-449b-bb19-dde8d9f51dc9', '9798400904844', '2026-02-17'), -- Kill the Villainess 5
  ('ab72ae0a-0400-447e-bdea-731ebb79a989', '9798855409123', '2026-01-20'), -- Kindergarten Wars 3
  ('40809b76-da77-4bc4-aed7-dd95891353d5', '9781975312947', '2020-12-15'), -- King of Eden 2
  ('8f1f238d-d563-4a07-9945-d6516a7adf87', '9798400904929', '2026-02-17'), -- Lady Devil 4
  ('d3b38c67-f2fe-4484-bdc0-d763a91d01a6', '9798855413878', '2026-02-10'), -- Level Up with the Gods 2
  ('905ee439-ba17-48c1-836a-4ee637cf819e', '9781975335212', '2021-08-31'), -- Little Miss P 3
  ('544e3541-d0d3-425c-92e8-700689bced12', '9781975336578', '2022-04-05'), -- Little Miss P 4
  ('d2786cc5-e321-4533-bce7-22244d6a501d', '9780316309004', '2016-01-26'), -- Log Horizon: The West Wind Brigade 1
  ('9007be03-2d8b-424a-9f69-3c3576487d43', '9780316309042', '2016-04-26'), -- Log Horizon: The West Wind Brigade 2
  ('f2b2598e-bf74-492c-bda7-7a9bbbde0c12', '9780316309103', '2016-10-25'), -- Log Horizon: The West Wind Brigade 4
  ('f5c06df2-e9a3-4053-98f2-37f31b562aaf', '9780316553155', '2017-05-23'), -- Log Horizon: The West Wind Brigade 5
  ('44a2d930-127f-4df1-8c7c-073fbd3ffbdb', '9780316558655', '2017-08-22'), -- Log Horizon: The West Wind Brigade 6
  ('8fc00d74-0f19-4d62-86f6-e245f4438074', '9780316474504', '2017-11-21'), -- Log Horizon: The West Wind Brigade 7
  ('b437d17e-6b66-46bf-9b9d-3e1c0f41a30c', '9780316474696', '2018-02-27'), -- Log Horizon: The West Wind Brigade 8
  ('6d1aa771-4670-40d2-bd85-2cf37edb2951', '9781975353322', '2018-07-24'), -- Log Horizon: The West Wind Brigade 9
  ('a355d0e1-cd03-4b8a-9320-79ff75335583', '9781975328115', '2018-11-13'), -- Log Horizon: The West Wind Brigade 10
  ('fdccca65-400e-4786-94f6-b12989605e47', '9780316298759', '2015-03-24'), -- Love at Fourteen 2
  ('2d9fa072-f7bc-4c48-a55a-234291ed440e', '9780316390545', '2016-02-23'), -- Love at Fourteen 5
  ('51f66fb2-c6c3-41cc-bafa-d5ee61af437c', '9780316469289', '2017-03-21'), -- Love at Fourteen 6
  ('cacee557-66c6-485c-bcb0-60a43b75006c', '9781975300081', '2018-04-10'), -- Love at Fourteen 7
  ('71cdb427-6754-4b2f-a988-ae5f2ff724da', '9781975328122', '2018-11-13'), -- Love at Fourteen 8
  ('a00dafe0-0245-450d-b1c5-6768f0cc34ae', '9798855419931', '2026-02-24'), -- Mad Miniscape 1
  ('e9d2f05f-c11f-4753-b5e5-8f1d50f45ba0', '9798855409581', '2025-01-21'), -- Magical☆Explorer 2
  ('624ec351-c8de-40b1-8f03-7e6588c02752', '9798855424072', '2026-01-20'), -- Maiden of the Needle 5
  ('32c5d815-9f69-4f38-8838-6619874372c0', '9781718359109', '2022-09-06'), -- Marginal Operation 11
  ('40191901-04a4-4ecb-82fe-d767c454ad71', '9781718359116', '2022-12-13'), -- Marginal Operation 12
  ('f2721e31-36c7-4836-833c-12aba2fcc12b', '9781718359123', '2023-03-14'), -- Marginal Operation 13
  ('63e68b35-48b0-4d20-875f-4a45cd063692', '9798400903939', '2026-03-17'), -- Marriage of Convenience 3
  ('29581062-a403-45b2-bf72-e28b6bbc6326', '9798400902468', '2025-03-18'), -- Men of the Harem 2
  ('34102106-7abe-47fc-a793-6af8b68d2175', '9798855418156', '2026-09-22'), -- Merit and the Egyptian God 2
  ('873c13c4-ca8e-4b59-a958-41dad24bf544', '9798855437102', '2026-08-25'), -- Mobile Suit Gundam: The Witch from Mercury—Vanadis Heart 1
  ('2e043476-59c3-44eb-8161-11a3aea4aa87', '9780316517720', '2018-04-10'), -- Monster Tamer Girls 1
  ('9c20e158-c60d-436f-8131-65f940d8cbea', '9780316517751', '2018-06-26'), -- Monster Tamer Girls 2
  ('07fc29af-20d9-4a84-940a-ff351e84ff42', '9788952746047', '2011-11-17'), -- Moon Boy 1
  ('c5fee240-d21d-41f1-9881-2ec09bed98d2', '9788952746085', '2011-11-17'), -- Moon Boy 2
  ('cbfe744f-2a06-43d3-9a4b-48f2c1fdc942', '9788952746092', '2011-11-17'), -- Moon Boy 3
  ('85b759a3-9d3e-46ff-9526-a6357d3f0e70', '9780759529601', '2011-11-17'), -- Moon Boy 4
  ('57c82baf-afcc-42ca-8a2e-86befd9e0db1', '9780759529595', '2011-11-17'), -- Moon Boy 6
  ('68ff7812-6d29-4c40-9696-206a3605ac98', '9781718320703', '2026-02-24'), -- My Quiet Blacksmith Life in Another World 1
  ('498303d8-9420-4c4e-b0b1-ebb3634d5844', '9781718320710', '2026-04-13'), -- My Quiet Blacksmith Life in Another World 2
  ('531ef694-c3f6-436b-8c9d-6ecb9dd42906', '9781718320727', '2026-06-09'), -- My Quiet Blacksmith Life in Another World 3
  ('f0bba0e4-187c-425a-a2d0-e856eaea82d8', '9781718320741', '2026-12-08'), -- My Quiet Blacksmith Life in Another World 5
  ('9d56e5b1-2833-439c-a6e4-8197e785f2a9', '9798400902772', '2025-03-18'), -- My Secretly Hot Husband 2
  ('3fe62d06-7d9f-474b-86c1-ef1f9b1160cd', '9798855417999', '2026-09-22'), -- My Super-Cute Black Mage! 2
  ('73952988-860d-4c91-b8d2-ddda7e6cc98f', '9798855426878', '2026-03-24'), -- No Game No Life: Chapter 2 Eastern Union Arc 3
  ('3286ee42-558d-4e94-84ff-cf71560c5d52', '9781975397722', '2026-02-24'), -- Nomi x Shiba 3
  ('66d0dc76-bc30-404c-b2ae-8ba6525427e3', '9781975397746', '2026-09-29'), -- Nomi x Shiba 4
  ('058affb2-318a-4a9d-9245-d3f61caf2982', '9798400905919', '2026-10-20'), -- Not-Sew-Wicked Stepmom 10
  ('b8fbee68-6d13-46da-a09e-04804b902db5', '9780316351966', '2015-12-15'), -- Of the Red, the Light, and the Ayakashi 1
  ('dfc20da4-c0a6-4bb1-9395-78edc138a628', '9780316310079', '2016-03-22'), -- Of the Red, the Light, and the Ayakashi 2
  ('3bf557c7-302f-4b6a-b3c8-47b9afa4e600', '9780316310147', '2016-06-28'), -- Of the Red, the Light, and the Ayakashi 3
  ('f82e4a21-6604-4f00-8e3d-ca1e64db3029', '9780316310178', '2016-09-27'), -- Of the Red, the Light, and the Ayakashi 4
  ('33eb7e39-48a0-44ae-b094-1b52cf890acf', '9780316310215', '2016-12-20'), -- Of the Red, the Light, and the Ayakashi 5
  ('dc1c5727-d94b-4566-81b0-4f27d83636a6', '9780316471718', '2017-06-20'), -- Of the Red, the Light, and the Ayakashi 7
  ('759bda7e-02f7-41b4-8ed9-f8961115ed34', '9780316474481', '2017-12-19'), -- Of the Red, the Light, and the Ayakashi 9
  ('4c26fa33-4a4e-4f56-9dc2-9f1402d23820', '9798400904486', '2026-01-20'), -- Overgeared 9
  ('a61256d6-2167-46c0-84af-e1cf17b2d7b1', '9781975397449', '2025-02-04'), -- Pink & Habanero 2
  ('6dd092fd-db11-49f8-99e8-d540d6c507df', '9781975397524', '2026-11-24'), -- Pink & Habanero 6
  ('2b819f01-df91-4957-96d3-eacbbec25a70', '9781975342135', '2022-08-23'), -- Please Put Them On, Takamine-san 4
  ('d8467e86-7166-4da9-9e83-7e3941a245f5', '9798855426649', '2026-02-24'), -- Please Put Them On, Takamine-san 10
  ('60232964-47b0-4d62-9380-281ad599ff92', '9781718344570', '2027-03-09'), -- Private Tutor to the Duke's Daughter 1
  ('8157bc67-0eba-4305-b45b-0def8ab9a4a7', '9781718344587', '2027-06-08'), -- Private Tutor to the Duke's Daughter 2
  ('a2dacb13-9c05-4773-9b91-dee2c437b626', '9798400903502', '2026-03-31'), -- Radio Storm 4
  ('c27c88d0-9d77-4cf2-85fe-dba57d579c89', '9780759530492', '2012-02-10'), -- Raiders 1
  ('70285687-f09a-493b-bf93-666b1ade9dc7', '9780759530515', '2012-02-24'), -- Raiders 3
  ('e27c9530-1370-46be-bc62-0f8d013f356a', '9780316119528', '2012-03-02'), -- Raiders 4
  ('3f147791-7023-4d93-bf08-3aa4d26e50f8', '9780316119542', '2012-03-09'), -- Raiders 5
  ('f2ce5996-3e60-4c0c-83da-8ce7e0454de6', '9780316183550', '2012-03-23'), -- Raiders 7
  ('859339b3-7a7c-41d2-bc42-bf30d2c64dfd', '9798855415346', '2025-07-22'), -- Rejected by the Hero's Party, a Princess Decided to Live a Quiet Life in the Countryside 3
  ('1dd77993-5c53-44d7-8290-a127dc064bdf', '9781975309060', '2020-10-27'), -- Restaurant to Another World 2
  ('2f8e6d72-91fa-459c-b9fe-13e08ee203f1', '9798400904530', '2026-01-20'), -- Revenge of the Baskerville Bloodhound 1
  ('be82884d-1d3a-4c6c-bd5a-325ac5a894b5', '9781975362492', '2023-07-18'), -- Saint? No! I'm Just a Passing Beast Tamer! 1
  ('46448e20-29c8-433c-85be-59a2061bd28c', '9798855428902', '2026-01-20'), -- Scenes from Awajima 1
  ('8e4a5165-967f-445c-a7e3-106ca15bcf80', '9781975353384', '2018-07-24'), -- School of Horns 1
  ('63127cc1-b291-4bf1-9784-6ae8317810aa', '9780316463720', '2016-10-25'), -- Scum's Wish 1
  ('e0da0b66-8684-4dc5-8b13-81d8ac256547', '9780316463775', '2017-01-24'), -- Scum's Wish 2
  ('c24f9bad-76d1-4662-a1a9-5b10095ffb5c', '9798400901249', '2025-04-22'), -- See You in My 19th Life 6
  ('081d1493-8195-4f19-986a-adef81c57362', '9798400901256', '2025-07-22'), -- See You in My 19th Life 7
  ('f925fce7-bc8f-4886-b614-58cea4bbb9bf', '9798400904745', '2026-02-17'), -- See You in My 19th Life 9
  ('cb181312-4820-4216-bcde-a7e341820898', '9798400904752', '2026-08-18'), -- See You in My 19th Life 11
  ('96bd0bc2-f07e-4eae-8163-c093ef5ab998', '9781975336691', '2022-03-15'), -- Sex Ed 120% 3
  ('a6d318ab-7d23-4253-9a6d-2c4dbddaa6e1', '9780759528970', '2014-02-18'), -- Shoulder-a-Coffin Kuro 1
  ('b9a82e80-c525-4e65-a33e-5d1a0cb6b474', '9798855416053', '2025-08-26'), -- Slasher Maidens 12
  ('62870479-023f-4752-ad4f-9a8995c215fd', '9798855424676', '2026-02-24'), -- Slasher Maidens 13
  ('c1d615c0-aac0-4845-b558-52ce5dce408d', '9780316414098', '2017-12-19'), -- Smokin' Parade 3
  ('466fe5cd-bb9a-42af-8981-213580872110', '9780316262453', '2015-07-21'), -- So, I Can't Play H 2
  ('c9335a7d-9a8b-4a2b-8415-946b9c7026a4', '9798400904776', '2026-07-21'), -- Solo Leveling: Ragnarok 1
  ('6f8edad8-4b33-4ddb-90cf-458c38da2ad6', '9798400904790', '2026-10-20'), -- Solo Leveling: Ragnarok 2
  ('f83bf36a-f98b-4a86-a461-e38c3054edc1', '9780316416214', '2018-04-10'), -- Spirits & Cat Ears 5
  ('06efe7d9-9d7c-42c0-9986-ecf1181d76eb', '9798855423372', '2026-02-24'), -- Spring Storm and Monster 5
  ('132ecf67-b6dd-45fa-9cae-c5ebd9278064', '9798855423419', '2026-08-25'), -- Stray Cat & Wolf 5
  ('5c80e11d-b1b7-4d21-ab1b-24e6895cbd16', '9780316396035', '2016-09-27'), -- Strike the Blood 4
  ('ec337936-e49b-4a1c-a659-a2ce58a91260', '9798855435382', '2026-07-28'), -- Studio Apartment, Good Lighting, Angel Included 8
  ('c2422674-9939-4046-afaa-e31446b862e4', '9798855405804', '2025-03-25'), -- Super Ball Girls 1
  ('968e99a8-a859-4b16-98a7-4784bcec813f', '9798855415834', '2026-04-07'), -- Super Ball Girls 3
  ('c470de1d-3d4d-45de-8336-34bc492ffeaf', '9780316178013', '2014-05-20'), -- Tale of the Waning Moon 2
  ('bf7077b5-13aa-4972-952b-91890ecdfb49', '9780316407397', '2014-06-24'), -- Tale of the Waning Moon 4
  ('c25f30d7-403f-4ed0-bf0c-4789988ae929', '9798855423211', '2026-07-28'), -- The 13th Footprint 3
  ('afb3e31d-d08f-47a8-b5c8-d344b3117f88', '9798855424959', '2027-04-27'), -- The 13th Footprint 4
  ('2bb47492-e0a6-4f30-9419-7b5edc68ffb3', '9780316315289', '2016-07-26'), -- The Asterisk War 1
  ('72c75591-8c18-478f-a1e1-aafd43e80149', '9798400900174', '2023-07-18'), -- The Boxer 3
  ('14b30e35-3f9b-4c6b-a032-29d824318149', '9798400900181', '2023-10-24'), -- The Boxer 4
  ('43f4ba19-8e31-4918-ae79-097f4f1ce032', '9798400900198', '2024-01-23'), -- The Boxer 5
  ('46613e9e-224f-4d31-aaa4-749f36feec80', '9798400900204', '2024-04-23'), -- The Boxer 6
  ('af0fd285-673a-4481-99ae-282cd02f664c', '9798400900211', '2024-07-23'), -- The Boxer 7
  ('889612fa-d49c-4cb4-8c14-a8a8d8e6d216', '9798400900228', '2024-10-22'), -- The Boxer 8
  ('ca679a84-5e7e-4acf-8654-65b159483515', '9798400900235', '2025-01-21'), -- The Boxer 9
  ('9f478ad3-332b-4ad7-a018-e35eeab3593c', '9798400900242', '2025-04-22'), -- The Boxer 10
  ('a8f9526b-8688-4423-bf6f-8537b431e454', '9798400900259', '2025-07-22'), -- The Boxer 11
  ('090eb437-a2e2-4665-904e-a3850756976b', '9798400904363', '2026-01-20'), -- The Boxer 12
  ('bc84afc7-a9bc-4aee-ab2a-54a63796f1e2', '9780316358200', '2019-02-26'), -- The Boy and the Beast 1
  ('e0b806cd-a3d1-4d29-b5d0-d1b3f24f6a5a', '9780316545181', '2019-02-26'), -- The Boy and the Beast 2
  ('08f8c5cc-e2af-4a17-8e00-535bcb1817f0', '9781718337428', '2026-03-10'), -- The Brilliant Healer's New Life in the Shadows 3
  ('62a5c55b-e83d-4b1a-932d-118d3ce18c68', '9781718337435', '2026-06-09'), -- The Brilliant Healer's New Life in the Shadows 4
  ('a1fa1ad5-8b02-4b3d-8df0-f5b27c202192', '9798855414806', '2025-05-27'), -- The BS Situation of Tougetsu Umidori 1
  ('2e5de894-37af-48a0-b67b-cb2019776c1b', '9781975350819', '2022-11-22'), -- The Demon Sword Master of Excalibur Academy 1
  ('13a764f3-092c-4947-b84e-080c5ed28683', '9781975350833', '2023-04-18'), -- The Demon Sword Master of Excalibur Academy 2
  ('33679e9d-7c9e-4281-b88d-133461459390', '9781975350857', '2023-08-22'), -- The Demon Sword Master of Excalibur Academy 3
  ('2cad4cdd-570d-48b9-b28f-f67c753f779f', '9781975350871', '2023-11-21'), -- The Demon Sword Master of Excalibur Academy 4
  ('b9ecac7c-f8ca-43a7-b64b-a5cf0f57f654', '9781975366360', '2024-04-16'), -- The Demon Sword Master of Excalibur Academy 5
  ('6c51c44d-101f-48f6-9d85-94658cba6cf8', '9781975390266', '2024-07-30'), -- The Demon Sword Master of Excalibur Academy 6
  ('cff77995-e70d-42e0-89b0-76fcc8e043f7', '9798855406689', '2024-10-15'), -- The Demon Sword Master of Excalibur Academy 7
  ('ec0a95b0-1c80-4a0e-a881-b600184c597c', '9798855406702', '2025-01-21'), -- The Demon Sword Master of Excalibur Academy 8
  ('48d51cd3-1b15-455f-ad68-5eeba3c178ab', '9798855420333', '2025-12-16'), -- The Demon Sword Master of Excalibur Academy 9
  ('27d51412-5bd9-480d-a0e9-9e3c94bd5f5b', '9780316385114', '2016-04-26'), -- The Devil Is A Part-timer! High School! 1
  ('d21cda31-55fa-48a6-84e1-bd3819ada9db', '9780316385145', '2016-04-26'), -- The Devil Is A Part-timer! High School! 3
  ('eeb7240c-3c12-4ab5-8670-b5dbb3b33eaf', '9780316272391', '2016-06-28'), -- The Devil Is A Part-timer! High School! 4
  ('b480c8b2-3e86-42d0-a1ae-8932d7f65cd1', '9780316317986', '2016-10-25'), -- The Devil Is A Part-timer! High School! 5
  ('4f5fc9e5-2bab-41f6-af65-230c90f5ede1', '9781975336035', '2021-11-09'), -- The Elder Sister-Like One 5
  ('1296ba4c-d0b7-42c1-a0c9-03a9808eeba7', '9781975393182', '2026-02-24'), -- The Ephemeral Scenes of Setsuna’s Journey 2
  ('a3f9e2dc-c8fb-4a4f-8e53-69009b4fe319', '9798855421040', '2026-06-23'), -- The Fake Alchemist 2
  ('76de591a-41c0-44c6-9002-312015168376', '9798855416091', '2026-01-20'), -- The Girl I Saved on the Train Turned Out to Be My Childhood Friend 10
  ('d3c2389b-15d0-41bf-a176-edf10fe3845f', '9798855416114', '2026-07-28'), -- The Girl I Saved on the Train Turned Out to Be My Childhood Friend 11
  ('69480053-591f-49b5-8a2a-d374f7c884ed', '9798855406764', '2024-12-10'), -- The Hachioji Specialty: Tengu's Love 2
  ('80f4d78e-6e5e-48d8-8450-7795ac7bcde2', '9798855425123', '2026-06-23'), -- The Hitman Stans 3
  ('c4fe31e0-3ad3-4ef5-9d50-ff1e0b172521', '9780316351416', '2015-11-17'), -- The Honor Student at Magic High School 1
  ('af7ef680-7760-4647-90d2-7293d1e56047', '9780316390347', '2016-03-22'), -- The Honor Student at Magic High School 2
  ('e6cd1b71-14c9-4bf7-8196-0e1ad2dd5c3c', '9780316390354', '2016-06-28'), -- The Honor Student at Magic High School 3
  ('d6460f48-2d0d-4a34-a63f-3eefaca38383', '9780316466042', '2017-03-21'), -- The Honor Student at Magic High School 6
  ('15f83ac1-0d50-431b-befd-1f2a61e92992', '9780316471848', '2017-06-20'), -- The Honor Student at Magic High School 7
  ('a1613299-8c1b-44ea-a9af-2ce42aa88387', '9798400900297', '2023-06-20'), -- The Horizon 1
  ('ea6c1292-421f-4392-a5c3-23c0df94d332', '9798400900303', '2023-09-19'), -- The Horizon 2
  ('3733e970-8d1e-4a58-b675-11772e0975e4', '9798400900310', '2023-12-12'), -- The Horizon 3
  ('c0293d9d-532a-449c-83f0-05935e43eb4d', '9780316439763', '2017-11-28'), -- The Isolator 2
  ('18e2b67d-feab-4bd2-9ab6-c016c54b91fb', '9781975324766', '2021-07-13'), -- The Maid I Hired Recently is Mysterious 1
  ('90c8a38d-ce87-41dd-a741-b5a996e2eec2', '9781975344641', '2022-06-28'), -- The Maid I Hired Recently is Mysterious 3
  ('133f57ee-22ee-4a15-801b-6e5cc659b15b', '9798400904608', '2026-02-17'), -- The Merman Trapped in My Lake 1
  ('4fd647cb-6aea-483e-b30d-3e271c7963dc', '9781975348786', '2023-09-26'), -- The Princess of Convenient Plot Devices 3
  ('235e5b85-01e3-4c6f-9867-6da638b46013', '9781975377892', '2024-07-23'), -- The Princess of Convenient Plot Devices 5
  ('ce6aefc9-6df2-47b2-b79b-9a09cc28b48b', '9798855414141', '2026-01-20'), -- The Ragnarok System of the Desperate Reincarnated Demon Lord and the Seven Aggressive Maidens 2
  ('1b555b98-c070-4381-823b-105e41b8b6fc', '9798855425918', '2026-06-23'), -- The Ragnarok System of the Desperate Reincarnated Demon Lord and the Seven Aggressive Maidens 3
  ('1f93fc74-6e28-46b4-a310-efc766570102', '9798855423013', '2026-10-27'), -- The Record of Fantastical Nomenclature 1
  ('abd5a83c-0adc-4c01-9bca-5a360a9dfb5c', '9798400900051', '2022-11-22'), -- The Remarried Empress 1
  ('31c96b09-b1a0-4623-89c2-9f3c0cf97948', '9798400900068', '2023-03-21'), -- The Remarried Empress 2
  ('4e66b56c-5a71-4f8e-9897-9d4a2fad7d3a', '9798400900341', '2023-06-20'), -- The Remarried Empress 3
  ('d950f223-8b1f-418f-85b0-fcf445553a0b', '9798400900365', '2023-09-19'), -- The Remarried Empress 4
  ('6f09ac54-328b-4638-921c-e8674987f475', '9798400900372', '2023-12-12'), -- The Remarried Empress 5
  ('4ed58150-9bc5-422a-a08e-7deb7d255d66', '9798400900389', '2024-03-26'), -- The Remarried Empress 6
  ('678e70dd-36f3-4c66-abe5-c6b55aedba0a', '9798400901638', '2024-06-18'), -- The Remarried Empress 7
  ('7c0c02c3-fecc-4c3c-9e4a-62996dc481b3', '9798400901812', '2024-09-17'), -- The Remarried Empress 8
  ('797c14c0-39b4-4792-9442-396b255b7c16', '9798400902741', '2025-01-21'), -- The Remarried Empress 9
  ('6cac947d-53c9-4348-9789-d9555d79933a', '9798855403992', '2026-02-10'), -- The Small-Animallike Lady Is Adored by the Ice Prince 4
  ('0e3775d4-69a8-445b-84fc-3320e80edb67', '9798855418491', '2026-09-22'), -- The Terrifying Students at Ghoul School! 2
  ('cd330809-a26a-430b-b35d-6b0c290e5fdd', '9798855401332', '2025-02-18'), -- The Three-Body Problem 2
  ('845ac59a-c945-40f1-93ec-242fb2bd9536', '9798400902949', '2025-05-20'), -- The Villainess is a Marionette 1
  ('f05d6178-6ae1-454b-ad55-a5d523325b07', '9798400902963', '2025-08-19'), -- The Villainess is a Marionette 2
  ('3cf5f355-2033-41a8-89df-5d3f6625d659', '9798400902987', '2025-11-18'), -- The Villainess is a Marionette 3
  ('7ea41f5c-4fb8-4b54-8f3e-3ad2a33ad27a', '9798400903403', '2025-08-26'), -- The Villainess Turns the Hourglass 8
  ('ef34d9cc-cf88-48fe-934a-e4d69b96d378', '9798855401462', '2026-02-24'), -- The War of Greedy Witches 4
  ('d0ae25e3-c0de-4991-abd8-2b9775de63d5', '9798855401486', '2026-08-25'), -- The War of Greedy Witches 5
  ('ea20e814-ddc3-41cc-b713-8b551c8bc8ba', '9798855401509', '2026-12-15'), -- The War of Greedy Witches 6
  ('890b4dcf-a7e9-4aa9-9d44-49e6fb5a5244', '9798400904516', '2026-01-20'), -- The World After the Fall 12
  ('57bde9c0-f581-454e-bd88-4d5ee6f64ee3', '9781975335106', '2022-03-22'), -- The World's Finest Assassin Gets Reincarnated in Another World as an Aristocrat 2
  ('9a612be5-2aef-42b2-845f-b1f4e966d81d', '9781975305819', '2020-01-28'), -- The World's Strongest Rearguard: Labyrinth Country's Novice Seeker 1
  ('40582c1c-f7f5-4ec0-b622-c6f5a72aa618', '9798855401844', '2024-12-10'), -- The World's Strongest Rearguard: Labyrinth Country's Novice Seeker 7
  ('9d855acd-a070-47ad-9714-efcfdc4aaf05', '9780759530591', '2012-02-17'), -- Time and Again 2
  ('11fb1453-787d-4216-961d-4206b50889a7', '9780759530614', '2012-03-02'), -- Time and Again 4
  ('fe953f22-3243-4cf1-8f51-c37fbd0d5ae9', '9780759530621', '2012-03-09'), -- Time and Again 5
  ('da60f65f-358b-461c-a6ce-b5592a083844', '9798855417258', '2025-04-29'), -- To Sir, Without Love: I'm Divorcing You 1
  ('261a3cbe-a2bd-4938-91fb-d515d19d41d0', '9780316322331', '2014-01-21'), -- Triage X 5
  ('cbd14c54-7d66-49f3-8d1a-81a523bc7346', '9781975338169', '2022-03-15'), -- Triage X 22
  ('df939775-977b-46d1-896e-e2ee03c57533', '9798855425024', '2026-01-20'), -- Triage X 29
  ('31e78a37-d61b-4946-bdf5-2a429d3993b5', '9798855438512', '2026-12-15'), -- Triage X 30
  ('692ab2a1-137d-49b4-ae51-b34512f27676', '9781975389420', '2024-12-10'), -- Trinity Seven Revision 3
  ('97c816b5-6ad3-4f2d-a41b-c0054a1fef2a', '9780316380485', '2015-01-20'), -- Ubel Blatt 1
  ('97d4e7b9-e281-4e6e-8d86-88857d80b39d', '9780316340397', '2015-05-19'), -- Ubel Blatt 2
  ('4d8af876-8ae6-4c77-b853-da815ff21efe', '9780316340410', '2016-01-26'), -- Ubel Blatt 4
  ('dcf6d6b6-5a3e-446d-b7b9-5eead044b0bd', '9780316340434', '2016-05-24'), -- Ubel Blatt 5
  ('72d52300-6260-49a5-930b-f0a6f73e44d5', '9780316340441', '2016-09-27'), -- Ubel Blatt 6
  ('f3cf8105-fcf7-4397-932b-22c716c70b2a', '9780316229500', '2014-04-22'), -- Umineko When They Cry Episode 1: Legend of the Golden Witch 2
  ('ff05368d-ded9-4893-8cb9-73277fe92e01', '9780316369039', '2014-04-22'), -- Umineko When They Cry Episode 3: Banquet of the Golden Witch 1
  ('6027597c-124e-4366-9190-d7d112be40fd', '9780316370448', '2015-01-20'), -- Umineko When They Cry Episode 4: Alliance of the Golden Witch 3
  ('01a504e5-fd7c-4a82-8a1e-e4bfe0c7171f', '9780316302241', '2015-05-19'), -- Umineko When They Cry Episode 5: End of the Golden Witch 1
  ('5fd51b6d-fa2d-4b9a-a356-80a23196a2bd', '9780316345859', '2015-09-22'), -- Umineko When They Cry Episode 5: End of the Golden Witch 2
  ('6507a491-47ba-4645-833b-37ae642cfd99', '9780316345866', '2016-01-26'), -- Umineko When They Cry Episode 5: End of the Golden Witch 3
  ('6a8c64ab-ec48-4610-94a5-f83bfc444499', '9780316345873', '2016-05-24'), -- Umineko When They Cry Episode 6: Dawn of the Golden Witch 1
  ('e311612e-69ff-4c49-b9ab-b0fcf1f5ab2a', '9780316345897', '2016-09-27'), -- Umineko When They Cry Episode 6: Dawn of the Golden Witch 2
  ('65779991-ba20-4b00-aeea-a70030149bc7', '9780316411899', '2017-12-19'), -- Umineko When They Cry Episode 7: Requiem of the Golden Witch 1
  ('21a34398-21b7-4d28-9a83-a9f0e3d2d8cb', '9780316447034', '2018-07-24'), -- Umineko When They Cry Episode 7: Requiem of the Golden Witch 3
  ('6c5c166b-7fc6-448c-af8b-f0833e61e61c', '9798400901188', '2025-08-19'), -- Unholy Blood 7
  ('feed652f-7896-4610-ab19-7cf9f304f9ef', '9781975374280', '2025-02-18'), -- Witch Life in a Micro Room 4
  ('7fd2062a-6fc1-40bc-8242-4ac5b02d2ca4', '9781975374303', '2025-08-26'), -- Witch Life in a Micro Room 5
  ('1e813e54-95ca-44c0-a85f-19d9998da71f', '9781975320409', '2021-04-27'), -- Your Turn to Die: Majority Vote Death Game 1
  ('e9a2b71a-d5a9-4609-8e47-a056bd1cf6d3', '9780759528383', '2008-10-28'), -- ZOMBIE-LOAN 4
  ('1547b85a-90ba-46f5-b5f3-a5b024186a6e', '9780759528390', '2009-02-17'), -- ZOMBIE-LOAN 5
  ('dd158e9a-80b3-41d6-a16b-518e75cdf642', '9780759528406', '2009-06-09'), -- ZOMBIE-LOAN 6
  ('3ce5a5ff-5770-4038-b03c-a5fc6b7a558d', '9780759530959', '2009-10-27'), -- ZOMBIE-LOAN 7
  ('bd0af625-5162-4c7a-9b80-cb2a3d3831a6', '9780759530980', '2010-06-15'), -- ZOMBIE-LOAN 9
  ('299b24b4-ae2f-49f6-9906-8c841155ebd0', '9780316178006', '2011-09-20'); -- ZOMBIE-LOAN 12
update public.volumes v
set isbn = f.isbn, source = 'imported', cover_url = null,
    -- A 1 January only means the year is known.
    release_date = case when v.release_date is null or to_char(v.release_date, 'MM-DD') = '01-01' then f.released else v.release_date end
from yen_fill f
where v.id = f.id and v.isbn is null and v.source is distinct from 'manual'
  and not exists (select 1 from public.volumes o where o.isbn = f.isbn)
  and not exists (select 1 from public.isbn_checks c where c.series_id = v.series_id and c.isbn = f.isbn and c.verdict = 'refused');
drop table yen_fill;
