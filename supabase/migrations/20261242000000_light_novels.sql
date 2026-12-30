-- Light novels saved as volumes of the manga made from them (The Asterisk War 2 and 5-17), two maths
-- novels and a shop's six-book set of BLAME!, found on Dec 30, 2026 with Google Books' own pages; Frank
-- approved the list. Each row is matched by its id and that ISBN, so one corrected since is left alone,
-- and the migration is safe to run again. The verdicts are a person's: no lookup saves these again.

create temp table wrong_book (id uuid, isbn text);
insert into wrong_book (id, isbn)
  values
    ('825c77ff-4054-4db9-856c-df49723053eb'::uuid, '9781975389529'), -- Alya Sometimes Hides Her Feelings in Russian 6
    ('2a5c5ddd-3fd9-479c-aa0d-7c5100735189', '9781626927681'), -- Arifureta: From Commonplace to World’s Strongest 1
    ('e303bed1-2898-4cb6-9d17-0b9df255a78a', '9781626927803'), -- Arifureta: From Commonplace to World’s Strongest 2
    ('3d65b644-668c-4357-89ae-6da68246be5f', '9781626929494'), -- Arifureta: From Commonplace to World’s Strongest 4
    ('9915699d-add0-421d-9e0f-080ea12d5f51', '9781642750171'), -- Arifureta: From Commonplace to World’s Strongest 5
    ('9dc5a59b-ebc1-4cb7-a919-eada02233ef6', '9781642751116'), -- Arifureta: From Commonplace to World’s Strongest 6
    ('1832cd17-ac55-444d-969e-56e28d0d8775', '9781642757361'), -- Arifureta: From Commonplace to World’s Strongest 7
    ('b7b0dfd9-df64-42cd-826f-e4a32d857009', '9781645054351'), -- Arifureta: From Commonplace to World’s Strongest 8
    ('56d24b7f-27e7-49b8-875a-f28383a3c84f', '9781645054856'), -- Arifureta: From Commonplace to World’s Strongest 9
    ('e2759f0c-bd91-4e44-821e-0be8aefba6a6', '9781645057475'), -- Arifureta: From Commonplace to World’s Strongest 10
    ('55f2442f-3d4d-40e8-bc17-11cac2851b48', '9781648273186'), -- Arifureta: From Commonplace to World’s Strongest 13
    ('015a81f7-3f37-45d1-99c0-ecc27f746654', '9781975352974'), -- Associate Professor Akira Takatsuki's Conjecture 1
    ('be963dff-c418-4d8e-b764-be5c600c5a58', '9781421507620'), -- Be With You 1
    ('505dae19-4a98-49df-9e7c-6e28d266ce85', '9780316344982'), -- Black Bullet 4
    ('672f287a-5cf1-4bde-8507-26cf75a2c46a', '9780316344999'), -- Black Bullet 5
    ('ca049313-86f7-4b58-8b88-627ed13aebff', '9780316344944'), -- Black Bullet 6
    ('0d7513c1-166e-4273-81c4-29746c601230', '9780316442008'), -- Black Bullet 7
    ('f1456f3c-2622-4f9e-a80c-9e0362744986', '9798897225583'), -- BLAME! (named:Complete Master Edition) 1
    ('41fe60f4-e5ce-4f22-94e0-7ad8ab7bf140', '9781975370336'), -- Bride of the Barrier Master 2
    ('c721eab6-3bca-4e16-9e18-53af0e884760', '9781975389116'), -- Bride of the Barrier Master 3
    ('b2dca525-dc17-4fff-8f6d-bf8a6dcab039', '9798855417852'), -- Bride of the Barrier Master 4
    ('4cc853da-1c2f-4eb3-8ed5-f7aa941b107a', '9781975331511'), -- Combatants Will Be Dispatched! 1
    ('3f5d03cb-6946-4a8e-85f7-cdcbc5f0d7a2', '9780316556125'), -- Death March to the Parallel World Rhapsody 6
    ('7728ef4c-4474-435e-a9e5-b5d2bd2131f2', '9781975301552'), -- Death March to the Parallel World Rhapsody 7
    ('7799139f-a4df-42bc-a57c-9fe4a1a4171e', '9781975343958'), -- Death March to the Parallel World Rhapsody 18
    ('f5faad6c-4be4-4807-b5d2-6e340d0345c0', '9781975343972'), -- Death March to the Parallel World Rhapsody 19
    ('5a90ee20-2b20-430e-9d73-8ffb2c6b42ca', '9781975343996'), -- Death March to the Parallel World Rhapsody 20
    ('b09a24ff-3e85-414b-82f0-94573e3f65be', '9781642750034'), -- Didn’t I Say to Make My Abilities Average in the Next Life?! 5
    ('7d09c9b8-8424-473d-882e-fa4c5c3897a8', '9781642750867'), -- Didn’t I Say to Make My Abilities Average in the Next Life?! 6
    ('55c5d881-edb0-4152-bfc3-cd96fa2dfabe', '9781648276484'), -- Drugstore in Another World: The Slow Life of a Cheat Pharmacist 4
    ('6b85ad13-2aac-4a06-a589-48593e0f00d3', '9781638588184'), -- Drugstore in Another World: The Slow Life of a Cheat Pharmacist 7
    ('6d8f869c-ba2e-4f73-b988-720c261ab806', '9780316304795'), -- Durarara!! 5
    ('32cbc532-b4c4-4160-9897-41fa56fd48cd', '9798888435830'), -- Easygoing Territory Defense by the Optimistic Lord: Production Magic Turns a Nameless Village into the Strongest Fortified City 2
    ('a3ecf8a2-347e-46ca-b183-9656e6b2513c', '9798891605770'), -- Easygoing Territory Defense by the Optimistic Lord: Production Magic Turns a Nameless Village into the Strongest Fortified City 4
    ('6dd33b48-09c8-4543-83d1-400f7e1b3cda', '9781648273209'), -- Failure Frame: I Became the Strongest and Annihilated Everything With Low-Level Spells 4
    ('3d233af3-b91c-45cd-83cd-73b9d2d71d49', '9781638583264'), -- Failure Frame: I Became the Strongest and Annihilated Everything With Low-Level Spells 5
    ('cb779b85-9bcf-4545-98eb-7930a6797618', '9781638586999'), -- Failure Frame: I Became the Strongest and Annihilated Everything With Low-Level Spells 6
    ('550d4362-a7ef-4142-8b04-3d4d3ef34b80', '9798888431979'), -- Failure Frame: I Became the Strongest and Annihilated Everything With Low-Level Spells 9
    ('ed6f5046-e101-4504-bf4a-f71c2b2838ec', '9798888435915'), -- Failure Frame: I Became the Strongest and Annihilated Everything With Low-Level Spells 10
    ('aaa2fb61-5b8e-4e28-bac4-995c188aff74', '9798891602281'), -- Failure Frame: I Became the Strongest and Annihilated Everything With Low-Level Spells 11
    ('e95874ba-e23f-4814-9c20-538d04ed7833', '9781638585831'), -- Free Life Fantasy Online: Immortal Princess 1
    ('96b19528-33e7-473a-8601-9883e9561fb1', '9781638587422'), -- Free Life Fantasy Online: Immortal Princess 2
    ('b10103df-f6a9-4a54-b05e-0ca36299c7e9', '9781638589259'), -- Free Life Fantasy Online: Immortal Princess 3
    ('107bf236-6221-4e1b-bdaa-7dafff6e4ae0', '9781685796334'), -- Free Life Fantasy Online: Immortal Princess 4
    ('fb1b771a-3deb-492b-831b-b3dce1396d99', '9781685796501'), -- Free Life Fantasy Online: Immortal Princess 5
    ('32a3bef8-3476-462e-8d71-51ed18f9f4ec', '9781685799519'), -- Free Life Fantasy Online: Immortal Princess 6
    ('1c1d41d7-e70b-4b32-a1e7-bc6f1e30cc34', '9798888433287'), -- Free Life Fantasy Online: Immortal Princess 7
    ('ea4ffbfb-e83e-4082-bfca-d48130d89548', '9798888439814'), -- Free Life Fantasy Online: Immortal Princess 8
    ('ab03f2cb-34d6-4be1-b56e-8adea3482d25', '9798891608610'), -- Free Life Fantasy Online: Immortal Princess 9
    ('72c19c0c-a41d-4a18-8267-1d9657e8f965', '9781975318796'), -- Hazure Skill: The Guild Member with a Worthless Skill Is Actually a Legendary Assassin 2
    ('7b108ef4-44bc-4442-9aee-8631385dddff', '9781975347994'), -- Hazure Skill: The Guild Member with a Worthless Skill Is Actually a Legendary Assassin 4
    ('d676c5e2-e417-4e80-a404-f788e3e59bcd', '9781975348311'), -- Hazure Skill: The Guild Member with a Worthless Skill Is Actually a Legendary Assassin 5
    ('f92c9351-0e7b-4452-aa54-7201007316a7', '9781975352790'), -- Hollow Regalia 1
    ('b6fce2bf-994a-4626-bcba-64896e92ab87', '9781975393946'), -- Hollow Regalia 5
    ('3ff0d9d2-f6d3-4cb8-ab7d-4daf95564347', '9781975378226'), -- Horror Collector 1
    ('44592d8d-f432-42fa-83af-1ff84bc66a9e', '9781975322342'), -- I Kept Pressing the 100-Million-Year Button and Came Out on Top 1
    ('cbb726ee-09b2-4d17-82f5-a0cc5ea2bc71', '9781975322366'), -- I Kept Pressing the 100-Million-Year Button and Came Out on Top 2
    ('fd7ae1b7-4efb-451d-ba0b-c1be5ac0cb01', '9780316340151'), -- Is it Wrong to Try to Pick Up Girls in a Dungeon? 3
    ('496658b7-3546-4b70-8d9c-ac8fd9d398b4', '9780316394178'), -- Is it Wrong to Try to Pick Up Girls in a Dungeon? 7
    ('07bbc542-c952-4889-83a7-4d8218a09c6d', '9780316394185'), -- Is it Wrong to Try to Pick Up Girls in a Dungeon? 8
    ('0b6c2734-8584-47df-b78b-317a241b5dcc', '9780316562645'), -- Is it Wrong to Try to Pick Up Girls in a Dungeon? 9
    ('c2773913-db1c-438f-bda1-93fa177fe48b', '9780316442459'), -- Is it Wrong to Try to Pick Up Girls in a Dungeon? 10
    ('eef66afb-a7dd-4697-908e-d9de459f614f', '9781975373917'), -- Is it Wrong to Try to Pick Up Girls in a Dungeon? 18
    ('e3f35cff-261a-4ce3-83ca-74c8f1b3f783', '9781718360310'), -- Isekai Tensei: Recruited to Another World (omnibus) 2
    ('37cce3a7-6d96-42c3-bd97-b08f72ab312f', '9780316448277'), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 1
    ('c4cda6fb-8ceb-4d5f-a098-df3fd8ac5b21', '9780316448291'), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 2
    ('d2d5a66c-078a-4695-8165-8bfdaeda6645', '9781975329310'), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 3
    ('a2823723-d8f9-46c2-bb0a-67957a3196ef', '9781975312923'), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 7
    ('4863d0e7-a80e-4b17-ad6e-b926e8e727b2', '9781975340537'), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 12
    ('b9b408d4-e7a4-4e59-95ce-f22a833205bc', '9781975340575'), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 14
    ('c78e1df7-771e-4e54-97fa-26830334d6cf', '9781975361938'), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 15
    ('1255568e-e8f3-4b4b-aee1-18be3bc0a55c', '9781975388737'), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 16
    ('ba6dbba4-1116-4dc6-bd60-816ee2d952a6', '9781975388751'), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 17
    ('7bb61de0-510a-4caf-a687-8f682b327930', '9781421513959'), -- Kamikaze Girls 1
    ('7db6abef-0381-41af-a201-deb49a7e7f80', '9781975387037'), -- Konosuba: An Explosion on This Wonderful World! 2
    ('42d8249a-760b-4899-9a16-fd09dc12f364', '9781975387051'), -- Konosuba: An Explosion on This Wonderful World! 3
    ('0b50d0fc-c21c-464c-b9f8-6abcd5eaeb10', '9781645055280'), -- Kuma Kuma Kuma Bear 2
    ('972c9d4c-f5f9-4dec-b6b1-5cc22577a119', '9781975370671'), -- Liar, Liar 5
    ('134bb74d-03f8-421b-8d34-a46ad2751a4c', '9781975370695'), -- Liar, Liar 6
    ('359dbe0a-595a-4621-9461-9bc552b7494d', '9781975370718'), -- Liar, Liar 7
    ('542e1806-e6c2-4156-96fb-05b7c50b310f', '9798895617717'), -- Magical Buffs: The Support Caster is Stronger Than He Realized! 2
    ('5cfa07b4-3bcc-4fde-9bc8-34af6c511c31', '9780316558570'), -- Magical Girl Raising Project 1
    ('337a2a4b-dd34-4e9b-8975-8c99e07aee53', '9780316559911'), -- Magical Girl Raising Project 2
    ('f84c4242-c6c6-489a-aba2-a4e02b8000ca', '9780316559966'), -- Magical Girl Raising Project 3
    ('6de186b9-b2bb-4f49-a0c3-d5f2bba473f0', '9780316559997'), -- Magical Girl Raising Project 4
    ('1d8dedea-4a5d-4917-ba7b-bf59389d2543', '9780316560085'), -- Magical Girl Raising Project 5
    ('b0fd3ebb-936e-456e-ad99-1a5d1ea0ceda', '9781975386603'), -- Magical Girl Raising Project 8
    ('ce06fa59-25c6-4213-8d8b-900efc8e122f', '9781975386658'), -- Magical Girl Raising Project 10
    ('cf39e948-0a91-4ec9-835d-a8c232215fc9', '9781975386672'), -- Magical Girl Raising Project 11
    ('5c8ae38b-88a3-4106-8b54-db0cea6653b3', '9781975373436'), -- Magical Girl Raising Project 16
    ('c8868f9c-8ffe-4720-8468-c95fd84c9a85', '9781975378899'), -- Magical Girl Raising Project 17
    ('312bc3e9-936b-4d83-992a-44dc6b39b36c', '9798895618943'), -- Mushoku Tensei: Jobless Reincarnation (deluxe) 1
    ('8a305099-dd68-4fc9-b19e-fea6c248582c', '9781718366718'), -- My Next Life as a Villainess: All Routes Lead to Doom! 12
    ('9c16b934-5039-4a5b-8a83-f5b2757118fe', '9781569702680'), -- Only the Ring Finger Knows 5
    ('d8af5b53-9069-4537-a36b-50fcf5873636', '9781645055372'), -- PENGUINDRUM 1
    ('6593877c-d5b5-4919-91e1-786eabb6e8c9', '9781645055402'), -- PENGUINDRUM 2
    ('cb2e4b27-87cd-4a18-b448-2fe738e49250', '9781645055419'), -- PENGUINDRUM 3
    ('375f3e73-25c7-4776-9099-2340fb535aa7', '9781975392611'), -- Playing Death Games to Put Food on the Table 1
    ('2c10fa99-5ac7-44c5-bb5c-6eca2d34c9ec', '9798855400878'), -- Playing Death Games to Put Food on the Table 2
    ('880eae9a-0fe9-472b-a236-d3a136f86f08', '9798855400892'), -- Playing Death Games to Put Food on the Table 3
    ('37ef6930-7f96-40bb-b3ad-97704887e370', '9798855400915'), -- Playing Death Games to Put Food on the Table 4
    ('c8c6f712-8ccc-44c0-a513-02349c001aab', '9781949980882'), -- Pretty Boy Detective Club 3
    ('d0ac59b6-33ba-4617-a759-ddfa869555b9', '9781638581963'), -- Reborn as a Space Mercenary: I Woke Up Piloting the Strongest Starship! 4
    ('7ae7aa79-2bbe-4bf9-952d-ac1fcc5194d0', '9798891602700'), -- Reincarnated Into a Game as the Hero’s Friend: Running the Kingdom Behind the Scenes 3
    ('fa8c4213-8685-4fa1-8685-ac4c8cd71dbb', '9781645058601'), -- ROLL OVER AND DIE: I Will Fight for an Ordinary Life with My Love and Cursed Sword! 1
    ('c9217c42-9188-4106-80c9-8b03e1ba334d', '9781648270888'), -- ROLL OVER AND DIE: I Will Fight for an Ordinary Life with My Love and Cursed Sword! 3
    ('00aeb9b6-3834-4dd4-b075-4a368e803db4', '9781648272639'), -- ROLL OVER AND DIE: I Will Fight for an Ordinary Life with My Love and Cursed Sword! 4
    ('697d719a-9338-4ff2-9f7a-16da7f42f31b', '9781648275685'), -- ROLL OVER AND DIE: I Will Fight for an Ordinary Life with My Love and Cursed Sword! 5
    ('139d6c75-dc99-4686-94e2-1981feaedd55', '9781975378400'), -- Sasaki & Peeps 6
    ('3d761466-6042-46f7-a2a1-fc6c98a4e842', '9798855408416'), -- Sasaki & Peeps 8
    ('25084cb9-eb26-4003-a5a3-92e90c4bfed7', '9781975351694'), -- Secrets of the Silent Witch 3
    ('200a7b36-3011-466b-bfa0-7680026d1b27', '9781975370077'), -- Secrets of the Silent Witch 4
    ('19f69d6d-7c4d-4e7a-b671-c8f8ec35bd5b', '9781975392666'), -- Secrets of the Silent Witch 6
    ('ade6b6c4-5490-40d7-a3a1-76f0a9008bc5', '9798855407037'), -- Secrets of the Silent Witch 7
    ('832693c9-11fa-4e3e-babf-a6658e1671d4', '9798855421989'), -- Secrets of the Silent Witch 8
    ('bb91faf0-2d97-4d03-a3e3-8bcb9eee7d90', '9781933164984'), -- Strawberry Panic 2
    ('3e09d860-1ce0-462f-ac1a-eb15a36674f3', '9781934876299'), -- Strawberry Panic 3
    ('84c31b33-24b9-49af-bddb-c22a210a8041', '9780316345569'), -- Strike the Blood 5
    ('9c48256a-62f0-40ae-b8f2-1498e6721e55', '9780316562652'), -- Strike the Blood 7
    ('939339ab-03c7-497f-b624-86397510e881', '9780316442084'), -- Strike the Blood 8
    ('f2d9af8e-9dbe-42eb-8023-aefc02a8c931', '9780316442107'), -- Strike the Blood 9
    ('8b0ba2d2-52e1-4f91-8afa-55ad5396977b', '9781975332594'), -- Strike the Blood 14
    ('2a849e5c-ee47-4ac2-9c59-5a218ed18702', '9781975332617'), -- Strike the Blood 15
    ('ee32afc9-57c2-45aa-800c-e4d4964f313a', '9781975332648'), -- Strike the Blood 17
    ('bec7367d-399d-4eb3-940e-c12cebc9e6dc', '9781975332686'), -- Strike the Blood 19
    ('a7ce81e6-96d3-4f97-a7e9-66e9dbe6a058', '9780983951346'), -- Suugaku Girl 1
    ('5d87c483-e630-4168-bcb4-13a5b477beb9', '9780983951353'), -- Suugaku Girl 2
    ('3d9404e2-d9ab-4775-8bc7-b89c4531f98f', '9781939326478'), -- Suugaku Girl 5
    ('3e9dcd5f-587b-4039-ad57-be397726802b', '9781939326515'), -- Suugaku Girl 6
    ('8a524588-67eb-4fd3-9aea-9254486c34c1', '9781685796600'), -- Sword of the Demon Hunter: Kijin Gentosho 3
    ('8f324d39-01c2-4e6d-9d22-55f3c0ef3ae7', '9798888430637'), -- Sword of the Demon Hunter: Kijin Gentosho 4
    ('a65ead15-dc9c-4f5e-aa36-336d6a21a0b3', '9798891600720'), -- Sword of the Demon Hunter: Kijin Gentosho 6
    ('68d9e241-59a2-4e3f-bdc5-8b979b2689e7', '9798891602823'), -- Sword of the Demon Hunter: Kijin Gentosho 7
    ('b7a0827b-78cf-4893-b761-eb955ef0e0a1', '9798891609655'), -- Sword of the Demon Hunter: Kijin Gentosho 9
    ('772b7b65-a434-42f0-9e49-adee109a36e3', '9781975331627'), -- The Alchemist Who Survived Now Dreams of a Quiet City Life 2
    ('dc7f50d0-787e-4e38-9613-94a4695f0bf2', '9780316398596'), -- The Asterisk War 2
    ('d9af4ae3-19d8-4fa8-9258-3cb16259869f', '9780316398657'), -- The Asterisk War 5
    ('2980bd4d-a5cf-488d-be6c-fe441dd26703', '9780316398688'), -- The Asterisk War 6
    ('8bf0bf88-19d8-4d72-afac-39b96aa76fcb', '9780316398695'), -- The Asterisk War 7
    ('c4e839d6-984f-46bf-a3b2-cbb45e7f9c16', '9780316398718'), -- The Asterisk War 8
    ('93181eb4-2b7b-4e5a-a99b-d7297bf5b356', '9781975304287'), -- The Asterisk War 9
    ('419fc843-da3d-4a24-a11e-1108e6939495', '9781975304294'), -- The Asterisk War 10
    ('596d011b-d873-40e1-8673-bd95ce16d911', '9781975303518'), -- The Asterisk War 11
    ('d92af7ed-bd31-4517-b290-359fdba82c4f', '9781975304324'), -- The Asterisk War 12
    ('bff4dce7-9f2e-4d8d-80cd-9d3e12f9c23c', '9781975304348'), -- The Asterisk War 13
    ('4cad21dd-d2b0-491b-b62d-d275bc96820e', '9781975316396'), -- The Asterisk War 15
    ('30624115-0b38-4d94-ae38-74199015f64f', '9781975369095'), -- The Asterisk War 17
    ('aa2c2036-09d6-411a-a888-941285030018', '9781642732931'), -- The Death Mage 3
    ('8d5370e3-ed7f-4763-9f0c-2d54cfc2f6c2', '9781975391966'), -- The Hero Laughs While Walking the Path of Vengeance a Second Time 8
    ('706f2254-7cee-498f-9354-84e59740ce87', '9781645054429'), -- The Invincible Shovel 1
    ('47cc5de5-98ad-4ff4-a306-c058ae0d0e87', '9781645057260'), -- The Invincible Shovel 2
    ('d8443214-6bce-4806-9c2b-cae93b1efe1a', '9780316260596'), -- The Isolator 1
    ('3be2c52c-57d8-4b1f-8b66-3b37fb3c60b9', '9780316552721'), -- The Isolator 3
    ('5b2678e0-77e7-4d5e-9425-b453c7408d50', '9781975374990'), -- The Kept Man of the Princess Knight 1
    ('345e6689-f7c7-4296-853f-405988ed080a', '9798855401264'), -- The Kept Man of the Princess Knight 3
    ('beb168ac-b3c0-4f59-b3f5-d4b7207d3b5d', '9798855407570'), -- The Kept Man of the Princess Knight 4
    ('9359b2df-9b58-4bf6-9a6f-742fb1ea38ea', '9798855407594'), -- The Kept Man of the Princess Knight 5
    ('57341b70-a6db-42d0-b3f7-890591c6728a', '9798897659456'), -- The Most Heretical Last Boss Queen: From Villainess to Savior 11
    ('503185b4-3d4e-4e7f-92f8-b97cd8356a67', '9781975352837'), -- The Princess of Convenient Plot Devices 1
    ('b100cc3c-09b9-4be4-a4df-45c47eefee33', '9781975373498'), -- The Princess of Convenient Plot Devices 4
    ('e50a8d36-599d-40d7-8e6f-dd91ca1c2135', '9781645058618'), -- The Sorcerer King of Destruction and the Golem of the Barbarian Queen 1
    ('09e61b2e-0a00-4951-bc62-760fd080216c', '9781975331542'), -- The World's Strongest Rearguard: Labyrinth Country's Novice Seeker 1
    ('c48a068d-9f69-4941-8eab-5ccb19a31aa1', '9781638586371'), -- Though I Am an Inept Villainess: Tale of the Butterfly-Rat Body Swap in the Maiden Court 1
    ('b4bc5ac9-1e22-4419-8e29-1dafc249f068', '9781638589761'), -- Though I Am an Inept Villainess: Tale of the Butterfly-Rat Body Swap in the Maiden Court 3
    ('79edee5b-2257-4329-b855-21dc97f60d62', '9781685796525'), -- Though I Am an Inept Villainess: Tale of the Butterfly-Rat Body Swap in the Maiden Court 4
    ('80245d35-825f-488a-a89a-707cbbbd4807', '9798888430859'), -- Though I Am an Inept Villainess: Tale of the Butterfly-Rat Body Swap in the Maiden Court 5
    ('a0c0ebea-ca21-4a6c-8ef8-26e2715e9635', '9798888431177'), -- Though I Am an Inept Villainess: Tale of the Butterfly-Rat Body Swap in the Maiden Court 6
    ('6930c6e9-d53a-4de1-9963-79be911f8537', '9781975304713'), -- Torture Princess: Fremd Torturchen 2
    ('e9ace439-ee32-4f8b-a039-0299acc706c8', '9781975304744'), -- Torture Princess: Fremd Torturchen 3
    ('73d7d75d-e69d-427f-85df-39db475af97b', '9781975304768'), -- Torture Princess: Fremd Torturchen 4
    ('b82cae9a-3d8c-4a2c-8705-3f4a56fd6258', '9781975304782'), -- Torture Princess: Fremd Torturchen 5
    ('30a88c72-70a0-459c-88d6-cd5531307110', '9781975304799'), -- Torture Princess: Fremd Torturchen 6
    ('2eb5234f-c462-437c-acee-1c6bac642463', '9781975321888'), -- Torture Princess: Fremd Torturchen 9
    ('c706c267-af9e-4f50-b8de-27a47dde9875', '9798891606722'), -- Trapped in a Dating Sim: The World of Otome Games is Tough for Mobs 13
    ('29b8cbb0-86a2-4a4e-829a-f6c33220d210', '9798855408713'), -- Who Killed the Hero? 1
    ('580c034f-263e-451b-8f5e-7fcb7d81f948', '9798855421927'), -- Who Killed the Hero? 2
    ('f0d6589e-f240-4ec0-a183-cf41e82d4f9e', '9781975352264'), -- Wolf & Parchment 7
    ('1f77a72d-f219-4302-a212-da628c27fb2a', '9781975369583'), -- Wolf & Parchment 8
    ('a419341f-ee15-4bf7-b366-cda7b6644d11', '9781975394042'), -- Wolf & Parchment 9
    ('cec09ca0-3528-492c-bc63-52673d183255', '9798855418743'), -- Wolf & Parchment 11
    ('c4dafb1c-0ca8-4545-a8c8-47aa081dcbf0', '9781975386726'), -- Woof Woof Story: I Told You to Turn Me Into a Pampered Pooch, Not Fenrir! 4
    ('eb6646b1-1cd3-4eee-b173-57e7657a8da6', '9781975306458'), -- Woof Woof Story: I Told You to Turn Me Into a Pampered Pooch, Not Fenrir! 5
    ('e313cf30-ef34-4b01-8288-35343e6a2370', '9781975320362') -- Woof Woof Story: I Told You to Turn Me Into a Pampered Pooch, Not Fenrir! 6
;

-- 1. Noted first, while the volumes still say what they were.
with book as (select * from wrong_book)
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, why, checked_by, rules)
select distinct on (v.series_id, v.isbn) v.series_id, v.isbn, v.edition, v.number, 'refused', null, 'person', 2
from book b join public.volumes v on v.id = b.id and v.isbn = b.isbn
on conflict (series_id, isbn) do update
set verdict = excluded.verdict, why = excluded.why, checked_by = 'person', checked_at = now();

-- Their series are looked up again, soonest first (the catalog run takes the oldest lookup).
update public.series s
set volumes_synced_at = '2000-01-01', health_retry_after = null
where exists (
  select 1 from public.volumes v join wrong_book b on v.id = b.id and v.isbn = b.isbn where v.series_id = s.id
);

-- The volume goes with its ISBN, as many were numbers the series never had; the lookup adds back
-- the real ones. One a reader has marked, or entered by hand, stays without the ISBN and cover.
delete from public.volumes v using wrong_book b
where v.id = b.id and v.isbn = b.isbn and v.source is distinct from 'manual'
  and not exists (select 1 from public.user_volumes u where u.volume_id = v.id);
update public.volumes v
set isbn = null,
    source = case when v.source = 'manual' then 'manual' else 'inferred' end,
    release_date = null,
    cover_url = null, cover_path = null, cover_link = null, cover_copy = null, cover_copy_bytes = null,
    cover_checked_at = null
from wrong_book b
where v.id = b.id and v.isbn = b.isbn;
drop table wrong_book;

-- 2. Cardcaptor Sakura 7-12 came out here as Master of the Clow 1-6. They are one series, not a
-- spin-off (Frank, Dec 29, 2026): no lookup holds them back for the name or the number on the cover.
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, why, checked_by, rules)
select v.series_id, v.isbn, v.edition, v.number, 'confirmed', null, 'person', 2
from public.volumes v
where v.series_id = '6076ffb4-ebfe-4cbf-a864-8deb5686a867' and v.edition = 'standard' and v.number between 7 and 12
  and v.isbn in ('9781892213754', '9781892213761', '9781892213778', '9781892213785', '9781892213792', '9781892213808')
on conflict (series_id, isbn) do update
set verdict = 'confirmed', why = null, checked_by = 'person', edition = excluded.edition, number = excluded.number, checked_at = now();
