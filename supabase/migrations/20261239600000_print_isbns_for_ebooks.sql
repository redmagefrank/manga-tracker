-- 227 books saved under an ebook's ISBN get their print edition's (Frank, Dec 26). Each print ISBN
-- has a cover at Penguin Random House or Amazon, and was matched by title, number and cover;
-- the list is in the pull request. 5 of them (by_hand) had a reissue's or a library binding's ISBN
-- rather than an ebook's, so those are kept as set by hand or the lookup would bring it back.
-- The rows are updated in place, so owned, read and wishlist marks stay. Safe to run again.
with fix (id, wrong, isbn, by_hand) as (
  values
    ('3b66c2a2-dca3-4fc6-a021-50f78e78589c'::uuid, '9798888438800', '9781685795597', false), -- 7th Time Loop: The Villainess Enjoys a Carefree Life Married to Her Worst Enemy! 3
    ('b0630e22-74a2-4018-b7fb-1afb9bc60b65'::uuid, '9781975363260', '9781975363246', false), -- [Oshi no Ko] 5
    ('9620e9a6-289a-4526-ad3b-11c37377ad6f'::uuid, '9781975352608', '9781975352592', false), -- A Reincarnated Witch Spells Doom 1
    ('910b18d9-6ea9-4fa9-96f9-bb0a2e56ad12'::uuid, '9781975352646', '9781975352639', false), -- A Reincarnated Witch Spells Doom 3
    ('fe1ddf44-79eb-49e9-a2fb-d7cd71f24fb5'::uuid, '9781974714452', '9781974710430', false), -- A Tropical Fish Yearns for Snow 1
    ('25cefc79-a335-4ab0-8db2-889a6820f2ef'::uuid, '9781974722044', '9781974715442', false), -- A Tropical Fish Yearns for Snow 4
    ('5b88e91c-a092-4d28-a074-964c51dad6ce'::uuid, '9781974723867', '9781974715497', false), -- A Tropical Fish Yearns for Snow 5
    ('12b05e08-da90-41c5-98cc-af217ecb3988'::uuid, '9781975319069', '9781975319052', false), -- After-School Bitchcraft 2
    ('c883166b-b5bd-4a62-9bfd-156338b7483e'::uuid, '9781975334963', '9781975334956', false), -- After-School Bitchcraft 3
    ('21c76090-1a38-4676-81f3-e7175cddf56b'::uuid, '9781975324360', '9781975324353', false), -- After-school Hanako-kun 1
    ('6cb77b65-8170-4848-84c7-327e982e37e5'::uuid, '9798855404982', '9798855404975', false), -- Agents of the Four Seasons: Dance of Spring 2
    ('e26f64ee-b663-4222-acfa-bcb1e582eb37'::uuid, '9781974767779', '9781974763214', false), -- Akira Failing in Love 3
    ('d0dcb6f3-d801-4952-945d-cc6bd60bd138'::uuid, '9781974770229', '9781974716623', false), -- Akira Failing in Love 4
    ('5a0f37b3-03ad-4c0f-abd8-29fa58b7d3fb'::uuid, '9780316241465', '9780759529779', false), -- B. Ichi 1
    ('15bac468-de2e-4746-9bd9-126bbec0128d'::uuid, '9780316241489', '9780759529786', false), -- B. Ichi 2
    ('acc53d18-0bb5-465e-9be9-01eb201453a2'::uuid, '9780316241519', '9780759529793', false), -- B. Ichi 3
    ('63ebf790-a54e-40a0-a186-3354f8d0f0f0'::uuid, '9780316241533', '9780759529809', false), -- B. Ichi 4
    ('299ca4d9-bdff-43ae-9a36-fc1cb8469e1d'::uuid, '9780316240611', '9780759530867', false), -- Bamboo Blade 4
    ('243c27e2-e4b7-419c-8168-f508ef376b06'::uuid, '9780316240697', '9780316073103', false), -- Bamboo Blade 8
    ('e4af8b97-6967-4f11-9584-afdab6638193'::uuid, '9780316240727', '9780316184106', false), -- Bamboo Blade 9
    ('8a48ad5c-2c9c-47c8-aa75-2654ef67976e'::uuid, '9780316240949', '9780316189378', false), -- Bamboo Blade 11
    ('9e2154e3-bda9-47ac-af62-1bfd3da47929'::uuid, '9780316240987', '9780316189576', false), -- Bamboo Blade 13
    ('4af1779d-928f-49b6-bb60-9decb9c50c0b'::uuid, '9780316559577', '9780316263894', true), -- Big Hero 6 1
    ('ea41355d-adc5-4b1a-8c3a-825c4b7145eb'::uuid, '9798889330417', '9781646518265', false), -- Blue Lock 20
    ('14b9096d-08d8-4e47-baf3-5b850160534c'::uuid, '9798889331384', '9781646519446', false), -- Blue Lock 21
    ('1ef985dd-33e2-487d-a92b-f7a40b4e58df'::uuid, '9798889332626', '9781646519873', false), -- Blue Lock 22
    ('490f218a-0109-4621-95e2-122957979c77'::uuid, '9798889333173', '9798888770283', false), -- Blue Lock 23
    ('154ba64d-ce3f-4d12-bda9-ba343940b9d8'::uuid, '9798889334033', '9798888770573', false), -- Blue Lock 24
    ('020b2058-ecf8-4c4f-94c5-2e55159407f8'::uuid, '9798889336150', '9798888772393', false), -- Blue Lock 26
    ('3826d1b2-a357-4658-a9ad-569863742000'::uuid, '9798894780047', '9798888772829', false), -- Blue Lock 27
    ('02a357de-b458-447c-adec-d1337ba5f68f'::uuid, '9798894781549', '9798888774144', false), -- Blue Lock 28
    ('e4dd9989-c099-4509-b13f-b8e174ffd2cb'::uuid, '9798894783079', '9798888774151', false), -- Blue Lock 29
    ('b3358be1-56e4-494a-a844-5a0192f52a1b'::uuid, '9781975389451', '9781975389444', false), -- Bungo Stray Dogs: Dazai, Chuuya, Age Fifteen 1
    ('376b4ea6-cbc1-4ccc-8353-c86fb8c5d141'::uuid, '9781975340285', '9781975340278', false), -- Bungo Stray Dogs: Wan! 1
    ('316c2969-858c-4c47-afc7-3af9186972da'::uuid, '9781975321710', '9781975321703', false), -- Can't Stop Cursing You 2
    ('9b3e9ebb-de8f-4b0b-b301-9ca72aef9225'::uuid, '9781975338619', '9781975338602', false), -- Can't Stop Cursing You 3
    ('b46e5edd-e2b9-46f0-92eb-e7a749e90497'::uuid, '9781975338732', '9781975338725', false), -- Carole & Tuesday 3
    ('ae626e1b-cadd-4b58-8c05-d606d873b6ff'::uuid, '9781975340162', '9781975340155', false), -- Catch These Hands! 2
    ('394bfe86-dd50-4df6-9074-df3c1bec67f2'::uuid, '9781636992273', '9781646512416', false), -- Cells at Work: Baby! 3
    ('59ddf744-4026-42b3-8285-b51e7b1c4473'::uuid, '9781975334369', '9781975334352', false), -- Cheeky Brat 1
    ('dc9f5bdf-4f2d-4811-b124-01064c1d0472'::uuid, '9781975334406', '9781975334390', false), -- Cheeky Brat 3
    ('f657a107-03ff-4985-b822-ee0b216004c2'::uuid, '9781975334420', '9781975334413', false), -- Cheeky Brat 4
    ('44bc46b2-96be-4f88-ae48-b5d23bde7b04'::uuid, '9781636994505', '9781647290580', false), -- Ciguatera (omnibus) 1
    ('ead85adc-96c9-4370-9c30-0c7705a9bac8'::uuid, '9781636995892', '9781647290801', false), -- Ciguatera (omnibus) 2
    ('7c897c78-97e9-468b-a3d8-17379ab6a9f0'::uuid, '9781684911028', '9781647290818', false), -- Ciguatera (omnibus) 3
    ('5baa746f-68c8-4467-9b4c-318c80973cc3'::uuid, '9781975333751', '9780759530379', false), -- Cirque Du Freak 7
    ('645799ec-e3af-46a2-92bc-3d77e9e8d13c'::uuid, '9781975333805', '9780316182836', false), -- Cirque Du Freak 12
    ('f3e97ed8-edb8-4bdb-9cd8-27f0754436f1'::uuid, '9781975333904', '9781975333898', false), -- Cocoon Entwined 3
    ('cc082745-7257-4821-b330-7f9e1eb68f43'::uuid, '9781975339746', '9781975339739', false), -- Cocoon Entwined 4
    ('148cc45c-3974-484b-8203-c64cb57a762d'::uuid, '9781975336288', '9781975336271', false), -- Combatants Will Be Dispatched! 5
    ('a1823984-f2f0-4075-bd40-4828903b92e9'::uuid, '9781975336622', '9781975336615', false), -- Cross-Dressing Villainess Cecilia Sylvie 2
    ('b43c33ce-7ff4-44ed-b5fc-fd4d20999435'::uuid, '9781975319649', '9781975319632', false), -- Days on Fes 2
    ('ed1e661c-77ba-4ed1-a8a5-57651f8a10f2'::uuid, '9781975319663', '9781975319656', false), -- Days on Fes 3
    ('aae3b062-1de8-43e0-b701-24358ea3b665'::uuid, '9781975339784', '9781975339777', false), -- Days on Fes 4
    ('c7b14b19-5bd2-48c6-abac-68eaa0696ed3'::uuid, '9781975340025', '9781975340018', false), -- Days on Fes 5
    ('741df47c-432b-4aa3-958c-08b50733a358'::uuid, '9780316276740', '9780316272193', false), -- Dimension W 1
    ('69c63d39-d701-4e27-a3ae-b0eadb97738b'::uuid, '9781648276934', '9781648273469', false), -- Dungeon Builder: The Demon King’s Labyrinth is a Modern City! 5
    ('588a740f-37bf-43be-93fc-e126223b936b'::uuid, '9781638584674', '9781648276033', false), -- DUNGEON DIVE: Aim for the Deepest Level 1
    ('f7a328ab-e1da-41e8-bc9b-1980b0ae8fcb'::uuid, '9781638584681', '9781648276293', false), -- DUNGEON DIVE: Aim for the Deepest Level 2
    ('ed134159-ce55-4555-a005-3641170a02fe'::uuid, '9781685791292', '9781638581406', false), -- DUNGEON DIVE: Aim for the Deepest Level 3
    ('00e62631-beef-4697-b04b-d60b9e2d612d'::uuid, '9781975396558', '9781975396541', false), -- ELDEN RING: The Road to the Erdtree 3
    ('b6066c93-7e3c-490c-9c61-eba7b8aefcf1'::uuid, '9798855405514', '9798855405507', false), -- ELDEN RING: The Road to the Erdtree 4
    ('314f0773-f361-4638-8fe1-0b323a034444'::uuid, '9781545812334', '9781545812327', false), -- Fairies (omnibus) 2
    ('fed107ac-8ae7-4660-9bcc-8b86dcbc3423'::uuid, '9781975318642', '9781975318635', false), -- Fiancée of the Wizard 4
    ('d6624108-6ff0-41d5-befa-1118cf610264'::uuid, '9781975335762', '9781975335755', false), -- Final Fantasy Lost Stranger 6
    ('cc24f664-ff2e-4be8-b237-631e59f76913'::uuid, '9781975341213', '9781975341206', false), -- From the Red Fog 1
    ('55a7e8e1-9372-46a4-bb46-1009d000cb75'::uuid, '9781975343699', '9781975343682', false), -- From the Red Fog 2
    ('bba0ab26-e19f-47bc-9af3-2bc1a6a5d14a'::uuid, '9781975358297', '9780316360180', false), -- Fruits Basket (collector) 2
    ('cc42c2ef-871d-4190-a04d-8323d94197d0'::uuid, '9781975358433', '9780316501620', false), -- Fruits Basket (collector) 9
    ('0a19cc1e-62cf-4fa7-b271-b0cb42ddab10'::uuid, '9781975348670', '9781975348663', false), -- Gahi-chan! 1
    ('3e071f23-9069-4556-9efe-1b14e7ff2224'::uuid, '9781975365172', '9781975302931', false), -- Hakumei & Mikochi: Tiny Little Life in the Woods 3
    ('2eb00ea3-a59a-42c2-ba6d-8109d3b0de3c'::uuid, '9781975365219', '9781975332310', false), -- Hakumei & Mikochi: Tiny Little Life in the Woods 7
    ('3952e348-334a-4684-8c8d-870466b86b04'::uuid, '9781421574721', '9781421559377', false), -- Happy Marriage?! 4
    ('6e1e1174-4c7d-4228-9e12-96b96db45018'::uuid, '9781421577364', '9781421559391', false), -- Happy Marriage?! 6
    ('61a4d190-8ea1-4cd6-85c3-b666b010b5d2'::uuid, '9781421579405', '9781421559407', false), -- Happy Marriage?! 7
    ('fc7dbfd5-e391-411f-aceb-6f74fc1c4fc7'::uuid, '9781421580647', '9781421559414', false), -- Happy Marriage?! 8
    ('679ed7c8-cb88-4304-82e3-ec1bc29cde3a'::uuid, '9781421581460', '9781421559421', false), -- Happy Marriage?! 9
    ('f210d4a0-f057-48e8-9a6a-a458de7d4b2b'::uuid, '9781421582238', '9781421559438', false), -- Happy Marriage?! 10
    ('5e4a019d-d6b3-449e-9115-d2596dd00969'::uuid, '9781975313128', '9781975327439', false), -- Hatsu*Haru 1
    ('c5668f61-af1b-4e3d-82aa-c6b9433c31a5'::uuid, '9781975313135', '9781975353506', false), -- Hatsu*Haru 2
    ('597b565c-1a0c-4975-965f-fa5de3dfb7aa'::uuid, '9781975313159', '9781975353520', false), -- Hatsu*Haru 4
    ('87f179a1-ed9b-403e-b080-c8ffa95f06a8'::uuid, '9781975313166', '9781975353537', false), -- Hatsu*Haru 5
    ('9cfd3485-1855-4468-9c98-add28a8ab38d'::uuid, '9781975370381', '9781975370374', false), -- Hell Is Dark with No Flowers 1
    ('32ab9dad-8a0b-4eac-9d70-60a541335e30'::uuid, '9781975324261', '9781975324254', false), -- Heterogenia Linguistico 3
    ('6f760159-c64c-416d-b2a7-1c9ba961f6b8'::uuid, '9780316237796', '9780316336499', false), -- Higurashi WHEN THEY CRY: Dice Killing Arc 1
    ('d3b13352-abb8-4cb8-919b-453f0a38aec0'::uuid, '9781975371029', '9781975371012', false), -- Higurashi When They Cry: MEGURI 2
    ('ee3da414-29e0-49a9-aa0b-a116dc432d59'::uuid, '9798894783567', '9798888770498', false), -- Hitorijime My Hero 15
    ('86c8030a-a891-486e-8a3b-29665d01737b'::uuid, '9781718341142', '9781718341111', false), -- How a Realist Hero Rebuilt the Kingdom (omnibus) 6
    ('12fcba85-68ab-42ca-88ff-8595116d8be3'::uuid, '9781642731613', '9781642731415', false), -- I Belong to the Baddest Girl at School 2
    ('5246c2b3-f920-4922-a8ca-423be5dd34e8'::uuid, '9781642731880', '9781642731743', false), -- I Belong to the Baddest Girl at School 3
    ('3d3c5ac5-8ccc-45b7-b9c4-100f307795aa'::uuid, '9781975324131', '9781975324124', false), -- I Was a Bottom-Tier Bureaucrat for 1,500 Years, and the Demon King Made Me a Minister 2
    ('28fd9240-5702-41e8-85c6-c26695edcdb7'::uuid, '9781975338060', '9781975338053', false), -- I Was a Bottom-Tier Bureaucrat for 1,500 Years, and the Demon King Made Me a Minister 3
    ('23a8a604-a27d-4aa1-9773-d20317dd5f33'::uuid, '9781642735093', '9781642734423', false), -- I Was Sold Dirt Cheap, But My Power Level Is Off the Charts 3
    ('ca7e5388-36a6-47e0-83ad-f0573dbd61be'::uuid, '9781642735314', '9781642734430', false), -- I Was Sold Dirt Cheap, But My Power Level Is Off the Charts 4
    ('0335b093-d69b-4ea8-bf28-3f6376580fce'::uuid, '9781975321321', '9781975321314', false), -- I'm a Behemoth, an S-Ranked Monster, but Mistaken for a Cat, I Live as an Elf Girl's Pet 3
    ('72eabcf3-dfaa-40d8-b906-6944c980934c'::uuid, '9781975321192', '9781975321208', false), -- I'm the Villainess, So I'm Taming the Final Boss 1
    ('854fcdf9-06a8-408e-bdef-f123432fbe5a'::uuid, '9781975321222', '9781975321215', false), -- I'm the Villainess, So I'm Taming the Final Boss 2
    ('ab897a49-7e4b-49b8-9bab-933eb59fd5f5'::uuid, '9781975321246', '9781975321239', false), -- I'm the Villainess, So I'm Taming the Final Boss 3
    ('1d60d1c9-a335-400c-ad92-c1637c1abd70'::uuid, '9780316410236', '9780759530713', false), -- Ichiroh! 2
    ('d92df6da-7a47-4d84-a189-f33d9e92bf70'::uuid, '9780316410243', '9780316128056', false), -- Ichiroh! 3
    ('2adb3710-92a4-4b97-963d-616825491da0'::uuid, '9780316410250', '9780316128063', false), -- Ichiroh! 4
    ('d8198f12-cd1e-47fa-8adb-ef20c607edca'::uuid, '9780316410267', '9780316187602', false), -- Ichiroh! 5
    ('c3b9bd53-c1f6-488b-99bb-56eec8afde6e'::uuid, '9781642733266', '9781642732993', false), -- It Takes Two Tomorrow, Too 1
    ('1034c5ad-fc15-44ec-9ff2-12db272def73'::uuid, '9781642733587', '9781642733006', false), -- It Takes Two Tomorrow, Too 2
    ('aea9f7c6-b98c-455c-a0bb-93e17451f40c'::uuid, '9781642734126', '9781642733341', false), -- It Takes Two Tomorrow, Too 4
    ('cc529066-cd94-4f0a-97f6-8bec1c3547d1'::uuid, '9781974770380', '9781974765294', false), -- JoJo's Bizarre Adventure: Part 7–Steel Ball Run 9
    ('e2570c09-ebac-4058-acea-eb33cce33db0'::uuid, '9780316409803', '9780316187626', false), -- K-On! 3
    ('ee323f77-a441-485f-b4a9-53b32a9c1a3f'::uuid, '9780316409827', '9780316188357', false), -- K-On! 4
    ('84b63bb7-7ea3-41a1-b59c-dac8b335bb46'::uuid, '9780316409742', '9780316254236', false), -- K-ON! College 1
    ('bf37b692-7651-439b-90de-f3f7e7343c38'::uuid, '9781974750689', '9781974756179', false), -- Kill Blue 2
    ('2d76678b-55af-453b-ad6c-235fe3b5bc5f'::uuid, '9780316464321', '9780316401180', true), -- Kingdom Hearts 358/2 Days 1
    ('b4739495-8314-42a1-858d-0384372b4237'::uuid, '9781974767243', '9781974764020', false), -- Let's Do It Already! 9
    ('ed8d9625-9a65-48e3-8e3a-60b4eb911e40'::uuid, '9781975340049', '9781975340032', false), -- Let's Go Karaoke! 1
    ('41f2f088-3174-4208-8c35-3987fa1dd341'::uuid, '9781975340834', '9781975340827', false), -- Lost Lad London 1
    ('090bb3fd-292d-448a-b1fb-42736d8596d7'::uuid, '9781975320454', '9781975320447', false), -- Love and Heart 2
    ('17478492-a979-4272-a5dd-144e302ce3b9'::uuid, '9781975320492', '9781975320485', false), -- Love and Heart 4
    ('286c8a63-9507-447b-9d2c-557702490583'::uuid, '9781975349004', '9781975348991', false), -- Love and Heart 5
    ('b11a57a2-5762-459c-b63c-8da96665f9a4'::uuid, '9781975325480', '9781975325473', false), -- Love of Kill 5
    ('0be9ca1d-b2da-4c32-a0e9-6f90ae0402b0'::uuid, '9781975325541', '9781975325534', false), -- Love of Kill 8
    ('87ce8725-dadd-45d3-857d-f8c15275e73a'::uuid, '9781975336004', '9781975335991', false), -- Magia Record: Puella Magi Madoka Magica Side Story 3
    ('ccb315ba-2c2b-4dfd-9215-6aabacb353d8'::uuid, '9781975340087', '9781975340070', false), -- Magia Record: Puella Magi Madoka Magica Side Story 4
    ('cd2ad9b5-f523-416a-832c-5e655456b281'::uuid, '9781975336400', '9781975336394', false), -- Mama Akuma 2
    ('92afdf59-8967-4fbb-adbc-220e4a567472'::uuid, '9781636994321', '9798900740560', false), -- MF Ghost 1
    ('97b86739-77b1-4dd1-a842-06ccb3b4047b'::uuid, '9781975347925', '9781975347918', false), -- Minami Nanami Wants to Shine 2
    ('0cf66ebe-2b2c-43ff-bc70-82394e4cb105'::uuid, '9781975320553', '9781975320546', false), -- Mint Chocolate 2
    ('e6f4ab0f-43cf-4eb7-8305-b9a11b89de5a'::uuid, '9781975320591', '9781975320584', false), -- Mint Chocolate 4
    ('a4454b2b-2379-4a45-bd7d-9c6865d4240f'::uuid, '9780316221849', '9780759531734', false), -- My Girlfriend's a Geek 1
    ('21402a26-a270-4bb4-a7a7-defc53b5e43a'::uuid, '9780316221863', '9780759531741', false), -- My Girlfriend's a Geek 2
    ('0547f2ac-ee9f-4d65-98ef-82b1813ebad6'::uuid, '9780316221887', '9780316178211', false), -- My Girlfriend's a Geek 3
    ('c1ea668c-2df8-4f49-ab84-21b4602405a6'::uuid, '9780316221931', '9780316178228', false), -- My Girlfriend's a Geek 4
    ('69c54dd2-f44e-47f0-8768-de8c718671d6'::uuid, '9780316221955', '9780316178259', false), -- My Girlfriend's a Geek 5
    ('ee16c745-50ca-47f5-801b-6f8bf0a040d4'::uuid, '9781975338114', '9781975338107', false), -- My Youth Romantic Comedy Is Wrong, As I Expected @ comic 16
    ('70f7384d-2b61-4336-8ada-81f5c3c703b6'::uuid, '9781642734829', '9781642734515', false), -- Nukozuke! 3
    ('9ad006e5-b270-494c-80b1-d428323349b4'::uuid, '9780316410151', '9780759530348', false), -- Oninagi 1
    ('60ebca40-c315-49c1-a5d2-d3e44338a4f6'::uuid, '9780316410175', '9780316081191', false), -- Oninagi 3
    ('00e45b80-dae3-421c-8991-f70fab113d53'::uuid, '9781975337087', '9781975337070', false), -- Overlord: The Undead King Oh! 7
    ('71a944a7-b6a0-4112-8c06-9fc536e9e6c9'::uuid, '9781975344849', '9781975344832', false), -- Overlord: The Undead King Oh! 8
    ('27f04a3d-862c-4a6d-9b81-2ebe40e61ecd'::uuid, '9798855428223', '9798855428216', false), -- Overlord: The Undead King Oh! 14
    ('b4950f78-1403-4c62-8279-f05e52cb655b'::uuid, '9798895616307', '9798891608689', false), -- Pet Shop of Horrors (collector) 1
    ('0ea82400-53b4-4196-8749-36c893d7f2b3'::uuid, '9781975375409', '9781975375393', false), -- Play it Cool, Guys 5
    ('e3ac493f-5d24-4399-9c56-5d0524176a79'::uuid, '9781536447620', '9781974700752', true), -- Pokémon: Sun & Moon 1
    ('1a4fee2a-a3b0-4e16-9433-988f3ffd1dbc'::uuid, '9781536446906', '9781974701308', true), -- Pokémon: Sun & Moon 2
    ('d4e2f3b0-58fa-4211-b112-e9ab27c0dd82'::uuid, '9780316389013', '9780316370530', false), -- Puella Magi Madoka Magica: The Different Story 3
    ('8ba5d5c6-68da-41b5-8eed-821f30d5cf78'::uuid, '9781974701124', '9781421595085', false), -- Queen's Quality 2
    ('2ffbb27f-c250-4718-82e3-fc589e79a687'::uuid, '9781974702329', '9781421595900', false), -- Queen's Quality 3
    ('e1a74c8d-9f61-431f-a10d-cb9b75ba40ec'::uuid, '9781974704125', '9781421598598', false), -- Queen's Quality 4
    ('ad955514-d403-40a5-b3d5-30667038ccd8'::uuid, '9781974706112', '9781974701346', false), -- Queen's Quality 5
    ('6f5423fc-ef2f-4136-934c-d44c634096e8'::uuid, '9798855434576', '9798855434569', false), -- Re:ZERO -Starting Life in Another World- Chapter 4: The Sanctuary and the Witch of Greed 11
    ('0754b6e5-4f00-4f97-aae9-043293b3fbc0'::uuid, '9781637152874', '9781974717477', false), -- Remina 1
    ('b3e4c2c8-a2a8-4af4-a662-838f92259361'::uuid, '9781975311995', '9780316556262', false), -- Rokka: Braves of the Six Flowers 3
    ('16bd4118-127d-40bb-8ff9-6c6c918fcd71'::uuid, '9781975345693', '9781975339005', false), -- Run on Your New Legs 1
    ('cfb06b4e-22d9-4e8e-99ff-c20e1c95859c'::uuid, '9781975345709', '9781975339012', false), -- Run on Your New Legs 2
    ('3da539f9-f341-42c7-a703-dc8825239cee'::uuid, '9781975323301', '9781975323295', false), -- Sasaki and Miyano 2
    ('f8fc3684-abdd-44d4-ab10-408992987b2a'::uuid, '9781975323851', '9781975323844', false), -- Sasaki and Miyano 4
    ('f8bc4420-6667-4f14-b69c-0533ffcf3951'::uuid, '9780316227476', '9780759531826', false), -- Sasameke 1
    ('533b32d5-e306-4185-94e5-5669a15bfd95'::uuid, '9780316227490', '9780759531833', false), -- Sasameke 2
    ('e1a35eec-607b-4446-a1d4-da1dbcc062c8'::uuid, '9781975342999', '9781975342982', false), -- See You Tomorrow at the Food Court 1
    ('d9c1a0c6-af53-423b-94c4-91ed3e795974'::uuid, '9781975336165', '9781975336158', false), -- Sex Ed 120% 2
    ('7575d25c-4cbd-46c7-84a4-2eef5ddedcd2'::uuid, '9798894785318', '9798888770665', false), -- Shikimori's Not Just a Cutie 20
    ('cb83bb9b-d8cb-43ab-a135-23d24d178358'::uuid, '9780316409995', '9780759529014', false), -- Shoulder-a-Coffin Kuro 2
    ('5d0c5c18-115a-4532-89e2-65b6c24dce86'::uuid, '9780316410007', '9780316228749', false), -- Shoulder-a-Coffin Kuro 3
    ('d9cb7f2d-6569-4d9f-a5fe-de7ef0c3b5d2'::uuid, '9781975336363', '9781975336356', false), -- Slasher Maidens 4
    ('636cddc7-f812-4a3e-93c1-737400793223'::uuid, '9781975347260', '9781975347253', false), -- Slasher Maidens 5
    ('3265373f-d713-4d98-91dc-63acfe6a9e23'::uuid, '9781975343903', '9781975343897', false), -- Smokin' Parade 10
    ('0e340282-62ef-4eaa-96c6-36dc3e16842a'::uuid, '9781975336721', '9781975336714', false), -- So I'm a Spider, So What? The Daily Lives of the Kumoko Sisters 1
    ('4fadc1d7-5ceb-43cc-ae82-d8edd3061e9d'::uuid, '9780316237147', '9780316221061', false), -- Soul Eater Not! 2
    ('06be89e8-5840-42a4-98c5-ba813f9af26d'::uuid, '9781536441925', '9781421597683', true), -- Splatoon 2
    ('b24b776e-c65c-430c-b3c8-3a63459d6fdd'::uuid, '9781975320935', '9781975320928', false), -- Strawberry Fields Once Again 3
    ('84010044-c331-4def-9935-8d660b658baa'::uuid, '9781975345112', '9781975345105', false), -- Studio Apartment, Good Lighting, Angel Included 1
    ('590d1c65-16a4-45b2-9772-dad1e4a28ba8'::uuid, '9781636993904', '9781646512195', false), -- Sweat and Soap 9
    ('9a05da23-c159-4c6d-b484-b2af9979861a'::uuid, '9781636993911', '9781646512966', false), -- Sweat and Soap 10
    ('86d528d1-04d0-4fab-bf0f-bebee8d937d4'::uuid, '9781975341787', '9781975341770', false), -- Sword Art Online: Project Alicization 4
    ('b7f5930c-9e2d-46f3-abb8-31522e297fd5'::uuid, '9781642734201', '9781642733938', false), -- Tales of the Tendo Family 3
    ('cb71042c-980e-4d1f-bbab-c5ad71a9ae5e'::uuid, '9781975333591', '9781975324964', false), -- Teasing Master Takagi-san 14
    ('3574acc1-357b-4c94-95c3-d846b03b6096'::uuid, '9781975373580', '9781975373573', false), -- Teasing Master Takagi-san 18
    ('e299332d-945f-4acf-9d7d-b18208034cee'::uuid, '9781975389765', '9781975388492', false), -- Teasing Master Takagi-san 19
    ('65ac2100-2a9f-4c40-8ddd-606dca94f8c7'::uuid, '9798855410723', '9798855410716', false), -- Teasing Master Takagi-san 20
    ('56510408-d720-4449-bdb9-3382c5a8448d'::uuid, '9781642732672', '9781642732948', false), -- The Death Mage 2
    ('45167006-4755-4523-8a11-634ab93bbb4e'::uuid, '9798855433425', '9798855433418', false), -- The Demon Sword Master of Excalibur Academy 10
    ('ffaf2cc3-9e2e-4ea9-b2e8-507a3153de35'::uuid, '9781975375508', '9781975375492', false), -- The Executioner and Her Way of Life 4
    ('be3ab795-09ff-492b-ba79-6d6485bb939c'::uuid, '9781975338916', '9781975338909', false), -- The Fiancée Chosen by the Ring 1
    ('1e8b60a1-e964-42d5-8047-52d40e6ee669'::uuid, '9781975338930', '9781975338923', false), -- The Fiancée Chosen by the Ring 2
    ('e0e2337f-95fc-4d28-9bed-41d207624b08'::uuid, '9781975347284', '9781975347277', false), -- The Girl I Saved on the Train Turned Out to Be My Childhood Friend 1
    ('4a935ead-77de-48d4-a777-d67f61e988a5'::uuid, '9781421591865', '9781421586465', false), -- The Heiress and the Chauffeur 2
    ('9ba828b3-4b61-483d-810a-1a188f347cbe'::uuid, '9781975343866', '9781975343859', false), -- The Hero Laughs While Walking the Path of Vengeance a Second Time 2
    ('2a12f116-756f-4ba7-9bd7-6bf8f422e1a5'::uuid, '9780316466158', '9780316317603', false), -- The Honor Student at Magic High School 4
    ('8129b19d-aa40-4223-92f6-4450109f3962'::uuid, '9781975366957', '9781975366940', false), -- The Reason Why Raeliana Ended Up at the Duke's Mansion 6
    ('86fa0185-31a5-4864-ab14-b0e095db55d4'::uuid, '9781718348004', '9781718358300', false), -- The Unwanted Undead Adventurer 11
    ('11d38b16-8778-4332-98a5-67578b2ec19e'::uuid, '9781975320638', '9781975320621', false), -- The Vampire and His Pleasant Companions 2
    ('e3185bbb-ca6a-48da-a04d-537f47b3e79f'::uuid, '9781975320652', '9781975320645', false), -- The Vampire and His Pleasant Companions 3
    ('ac348d94-c1ac-4e45-9b60-cb6ec1aeb07b'::uuid, '9781975320676', '9781975320669', false), -- The Vampire and His Pleasant Companions 4
    ('3bdf6b13-84ba-416d-a1e7-f36dbf46f4cf'::uuid, '9781975360399', '9781975360382', false), -- The Witches’ Marriage 1
    ('75a4e5bf-d4b0-4c89-8a63-3d7dae8362be'::uuid, '9781975370244', '9781975370237', false), -- The Witches’ Marriage 2
    ('2842f5c0-d9df-493f-80c2-65002bfe39da'::uuid, '9781975391416', '9781975391409', false), -- The Witches’ Marriage 3
    ('eac9fee2-99d4-4a62-bd92-c8e2c7518ef8'::uuid, '9781975334888', '9781975334871', false), -- The Wolf Never Sleeps 1
    ('705dea5c-6374-4abf-a2ba-c6d6c18f42ad'::uuid, '9781975334901', '9781975334895', false), -- The Wolf Never Sleeps 2
    ('d308273a-4a32-4712-b15b-bd7322e0607a'::uuid, '9781975334925', '9781975334918', false), -- The Wolf Never Sleeps 3
    ('17a3a33c-4f4a-4207-838c-7472c4454445'::uuid, '9781975350789', '9781975350772', false), -- The World's Finest Assassin Gets Reincarnated in Another World as an Aristocrat 4
    ('cb05193b-bba9-4973-87eb-7709d560687f'::uuid, '9781975369286', '9781975369279', false), -- The World's Finest Assassin Gets Reincarnated in Another World as an Aristocrat 5
    ('cf644e2a-a6f9-4a98-b5d9-d07aeea3f2cd'::uuid, '9781975398835', '9781975398828', false), -- The World's Finest Assassin Gets Reincarnated in Another World as an Aristocrat 6
    ('8cc5f225-8c2a-45c0-afc4-19c4bb7296fe'::uuid, '9781975368562', '9781975368555', false), -- The World's Strongest Rearguard: Labyrinth Country's Novice Seeker 6
    ('8ce92b00-4440-4570-bf1d-cb5b0ac25d32'::uuid, '9781975354725', '9781975311377', false), -- Toilet-Bound Hanako-kun 5
    ('c81358f8-30b0-42f7-8bd6-2d379616e345'::uuid, '9781975327941', '9781975311391', false), -- Toilet-Bound Hanako-kun 7
    ('08cf4dca-ede7-497b-b49f-e626f170e044'::uuid, '9781975356309', '9781975311407', false), -- Toilet-Bound Hanako-kun 8
    ('f103e39e-e1a3-442d-a31c-7f65d1c704c3'::uuid, '9781975316822', '9781975316815', false), -- Toilet-Bound Hanako-kun 11
    ('32e7e5b0-0f24-4d25-92ea-e6b3d81b1013'::uuid, '9781975316884', '9781975316877', false), -- Toilet-Bound Hanako-kun 12
    ('2aeeb062-1f26-4684-ae9f-463098ac9027'::uuid, '9781975319083', '9781975319090', false), -- Toilet-Bound Hanako-kun 13
    ('44ad4c9a-7aca-4b12-b2f1-2ecff41eb75d'::uuid, '9781975338510', '9781975338503', false), -- Toilet-Bound Hanako-kun 14
    ('6c0ebcad-0048-44b9-bd63-b8210679561d'::uuid, '9781975338534', '9781975338527', false), -- Toilet-Bound Hanako-kun 15
    ('dfe4d0a4-c726-4f44-8f17-b68dab285741'::uuid, '9781975347345', '9781975347338', false), -- Toilet-Bound Hanako-kun 16
    ('f740b9ce-652c-4399-922b-4e88647f859d'::uuid, '9781975399917', '9781975399900', false), -- Tougen Anki: Legend of the Cursed Blood 1
    ('c90abfcc-7541-4855-b66d-443609758602'::uuid, '9781975399931', '9781975399924', false), -- Tougen Anki: Legend of the Cursed Blood 2
    ('6a5b56fd-a1a2-464d-b5a1-c1c657a47abf'::uuid, '9781975399955', '9781975399948', false), -- Tougen Anki: Legend of the Cursed Blood 3
    ('dbce7ddd-ced9-4091-896e-96202e3942fd'::uuid, '9780316346474', '9780316263719', false), -- Trinity Seven: The Seven Magicians 6
    ('b9fde651-7688-45fb-ba36-ef716c7f8447'::uuid, '9781975341480', '9781975341473', false), -- Trinity Seven: The Seven Magicians 25
    ('f77dc01f-3757-4447-86ef-57fdb62eaa13'::uuid, '9781975349790', '9781975349783', false), -- Trinity Seven: The Seven Magicians 26
    ('04e551d6-6ffe-4533-8354-61e17786c8b7'::uuid, '9781975375621', '9781975375614', false), -- Unnamed Memory 4
    ('b4a84eb0-45a0-48a2-b52c-0fb47f26d324'::uuid, '9781642733204', '9781642732962', false), -- Usotoki Rhetoric 4
    ('50bc2409-3147-4da5-a402-9ee952bf6380'::uuid, '9781642734065', '9781642733440', false), -- Usotoki Rhetoric 7
    ('5aa0dfc7-0859-4fd2-a29b-66ebbc3ba4da'::uuid, '9781642734348', '9781642733969', false), -- Usotoki Rhetoric 9
    ('a4636a67-3db0-4879-bc31-13004801b037'::uuid, '9798894787657', '9798888776476', false), -- WIND BREAKER 21
    ('d2e4b917-8b50-4ef3-b126-55415a5e5f38'::uuid, '9798894788951', '9798888777206', false), -- WIND BREAKER 22
    ('06233998-ef22-4c41-a625-00e371d885ff'::uuid, '9781975336141', '9781975336134', false), -- Wolf & Parchment 2
    ('be69ae3e-1579-4e82-8954-b0034fb396d0'::uuid, '9781975325251', '9781975325244', false), -- Woof Woof Story: I Told You to Turn Me Into a Pampered Pooch, Not Fenrir! 3
    ('06281d10-4290-42b2-8314-2f96a4107891'::uuid, '9781974767809', '9781974764563', false), -- YAIBA: Samurai Legend 5
    ('4f1224a5-0b85-4971-8499-d25ecdaa9734'::uuid, '9781975310653', '9781975310660', false), -- Yowamushi Pedal (omnibus) 18
    ('2fe5bcc0-2830-409b-88f2-e3977718d738'::uuid, '9781975339227', '9781975339210', false) -- Yowamushi Pedal (omnibus) 24
)
update public.volumes v
set isbn = f.isbn,
    source = case when f.by_hand then 'manual' when v.source = 'inferred' then 'imported' else v.source end,
    -- The ebook's cover goes too; the cover job finds the print book's by its ISBN.
    cover_url = null, cover_path = null, cover_link = null, cover_copy = null, cover_copy_bytes = null,
    cover_checked_at = null
from fix f
where v.id = f.id and v.isbn = f.wrong
  and not exists (select 1 from public.volumes o where o.isbn = f.isbn);

-- The search list's volume 1 ISBNs that are ebooks' go, and are looked for again.
update public.title_index
set english_isbn = null, cover_checked_at = null
where public.is_ebook_isbn(english_isbn);
