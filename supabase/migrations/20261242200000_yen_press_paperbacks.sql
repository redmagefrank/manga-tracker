-- 180 Yen Press volumes saved under another edition's ISBN get their paperback's, as Yen Press's own page
-- for that volume gives it (Dec 30; the list is in the pull request). 152 had the ebook's, 28 one that Yen Press
-- doesn't list. The rows are updated in place, so owned, read and wishlist marks stay. Safe to run again.
drop table if exists yen_fix;
create temp table yen_fix (id uuid, wrong text, isbn text);
insert into yen_fix values
  ('ada666e0-c759-4c84-a8c2-791fcbb365e9', '9781975309978', '9781975399344'), -- A Witch's Printing Office 2
  ('bf28659f-9acb-49d8-8858-9fe360b98e57', '9798855425727', '9798855425710'), -- About a Place in the Kinki Region 1
  ('2bba3eeb-ec21-402a-ad90-1bd3db67350d', '9781975317416', '9781975317409'), -- ACCA: 13-Territory Inspection Department P.S. 2
  ('34a3401e-08e9-44fe-831a-9827bd3b57ff', '9798855430691', '9798855430684'), -- After Midnight Skin 1
  ('1a49b6e6-b8c2-4780-8366-71454f2654bd', '9781975308421', '9781975399221'), -- After-School Bitchcraft 1
  ('80c71497-6a0e-4fab-8afe-9313423daba2', '9781975329624', '9781975383923'), -- Alice in Murderland 10
  ('ba54cec9-a8cf-4496-b999-5f2a0e08d4b6', '9781975354015', '9781975326241'), -- Angels of Death 4
  ('db48b289-6eec-4778-9764-8928b1700030', '9780316354967', '9780316272421'), -- Aoharu x Kikanjuu 1
  ('95765a61-d649-4530-984a-10d406cea06a', '9780316358217', '9780316434249'), -- Aoharu x Kikanjuu 2
  ('de1e329f-ed5b-464d-9cbe-28a2413128b4', '9780316502696', '9780316435710'), -- Aoharu x Kikanjuu 8
  ('2a9256dd-febc-4449-bdc2-8b868c509347', '9781975302917', '9781975300319'), -- Aoharu x Kikanjuu 11
  ('a6085434-9943-4bf7-af4d-74220b90822d', '9781975333034', '9781975332846'), -- Aoharu x Kikanjuu 16
  ('3fa876fe-e797-49aa-bb1c-c05268f14b2c', '9781975308841', '9781975308834'), -- Aoharu x Kikanjuu 18
  ('335474a6-20a9-4497-8611-b9ee36818b38', '9780316252812', '9780316250955'), -- Are You Alice? 1
  ('1f626602-8d04-44e8-8045-aae6ae59cd59', '9780316252843', '9780316252782'), -- Are You Alice? 2
  ('0bfe94b1-e97d-4d26-936d-5c3b19c8e9ff', '9780316252850', '9780316252799'), -- Are You Alice? 3
  ('606b799a-e86c-4935-a6fe-cc8ac20344b8', '9780316252881', '9780316252805'), -- Are You Alice? 4
  ('9bc5a1bc-664c-4a49-b6d8-24997f2c0a4d', '9780316286190', '9780316286183'), -- Are You Alice? 5
  ('78ef632c-b3f8-4461-ba42-61529e71cd66', '9780316286220', '9780316286213'), -- Are You Alice? 6
  ('0a3713c2-b915-4415-8908-c08c5442cae5', '9780316286244', '9780316286237'), -- Are You Alice? 7
  ('8dbe3af1-c5f2-4037-922b-5a56fbb3c91d', '9780316340014', '9780316339896'), -- Are You Alice? 8
  ('93c6e8bf-f92e-46e6-948b-7f34afa4204c', '9781975383930', '9781975354657'), -- As Miss Beelzebub Likes 5
  ('e2518c90-b18e-4c31-9399-511981792e01', '9780316439855', '9780316553131'), -- Barakamon 13
  ('411ce991-cd1d-47df-bccc-cb2ead5580ab', '9780316511230', '9780316511216'), -- Barakamon 14
  ('e1d4af92-91f5-4079-b9f3-bb06bc89daed', '9780316416290', '9780316416030'), -- Barakamon 15
  ('f56d287f-45f3-4958-a5a7-9de7920da8a0', '9781975310837', '9781975310844'), -- Bestia (SANDA Makoto) 2
  ('f0d64769-7319-449e-9188-ebcedf6c3909', '9780316370479', '9780316370462'), -- Bloody Brat 1
  ('d9bd30a4-7375-4c5e-be41-d60a39da8c3a', '9780316296595', '9780316294881'), -- Bloody Brat 2
  ('088f727c-5d70-41c2-89af-549f7048c05b', '9798855425741', '9798855425734'), -- Caring for a Corpse 1
  ('4dc497e9-3b53-4e8e-8f5d-0634ecc893c6', '9781975313036', '9781975313029'), -- Carole & Tuesday 1
  ('559184ee-3050-4efa-9872-8dd716773dd7', '9798855430950', '9798855430943'), -- Chewed Flesh, Ground Bones 1
  ('1a5d3300-315b-451d-86c0-ca0902fa10ef', '9781975303037', '9781975303013'), -- Chio's School Road 3
  ('383b3cf9-226e-466d-9f7b-d9d463f612aa', '9781975327774', '9781975327767'), -- Chio's School Road 7
  ('17d8cc48-6559-44a2-b2d3-cf746e9d808e', '9781975309398', '9781975356699'), -- Chio's School Road 8
  ('a04c139d-613b-4da8-9dc3-4fa1c27ecb4f', '9781975309411', '9781975357450'), -- Chio's School Road 9
  ('2878ac92-0619-41e4-bbf3-35af4263cd6c', '9781975308186', '9781975399399'), -- Cocoon Entwined 2
  ('865b7cee-e6ff-4d17-a447-3424afec7d03', '9798855433814', '9798855433807'), -- Contract Sisters 2
  ('44e5ddec-9151-4fee-a5d0-e4649d58f144', '9780316510967', '9780316397902'), -- Corpse Party: Blood Covered 5
  ('1a64ffc0-50ef-406c-99ef-b09cbf065ab6', '9780316470377', '9780316469234'), -- Death March to the Parallel World Rhapsody 2
  ('88fb63da-2b81-4681-9c3f-99574bf3d038', '9780316511834', '9780316439626'), -- Death March to the Parallel World Rhapsody 3
  ('3d4006ea-f033-4a05-b159-f4e10441f9b8', '9798855453393', '9798855453386'), -- Defying Expectations with Gravity Magic to Be Unparalleled 2
  ('c0e2a1c7-43d5-42de-b0af-87988f1f67db', '9780316473088', '9780316473057'), -- Delicious in Dungeon 2
  ('4096637a-f366-43a2-ab79-8e08d4d8ee12', '9780316474634', '9780316439770'), -- Demonizer Zilch 3
  ('e3f01df4-ac17-4f79-ad45-7101be7cc0f8', '9780316397766', '9780316397759'), -- Dimension W 4
  ('d9b89686-1a92-4ae0-b258-8df9da5b3b4e', '9780316397827', '9780316397810'), -- Dimension W 7
  ('fa41cd9b-e15d-4403-a2a5-9c20fe797237', '9781975308780', '9781975399412'), -- Dimension W 16
  ('4ff86e37-cfe3-4ab2-b6ff-6e54622ef509', '9780316308823', '9780316305419'), -- Dragons Rioting 1
  ('4398dd3c-6f4e-45e4-ad6f-e595af8b56c9', '9780316308847', '9780316308793'), -- Dragons Rioting 3
  ('a81a5660-88be-4e07-93f8-600c5baab147', '9780316308854', '9780316308809'), -- Dragons Rioting 4
  ('fca92c3a-5477-4212-aeca-f0cea28dd81b', '9780316470926', '9780316469241'), -- Dragons Rioting 6
  ('dbffaa12-aca6-425f-98c1-890bc23b1e71', '9798855453126', '9798855453133'), -- Elden Ring: Become Lord 2
  ('a92055a2-3874-438e-a477-3ce1c0bafaac', '9781975311148', '9781975399429'), -- For the Kid I Saw in My Dreams 4
  ('01bdf7e1-a55e-4d9f-a84f-0c5384246e57', '9781975315368', '9781975315344'), -- For the Kid I Saw in My Dreams 5
  ('6e229f70-bf1d-4cee-808a-3346b379d25f', '9780316466028', '9780316545365'), -- GA: Geijutsuka Art Design Class 7
  ('c65edcfb-3aea-4d0f-b197-4aa7e15fc9b3', '9781975356842', '9781975356828'), -- Graineliers 3
  ('b7a2c34c-b5cd-4c6d-a52e-6be9112e3868', '9780316515757', '9780316558563'), -- Grimgar of Fantasy and Ash 1
  ('f69105a9-fda9-446c-b45c-8ad403be62b4', '9781975313432', '9781975353551'), -- Hatsu*Haru 7
  ('43e6d6a9-7820-4b2a-9e61-b7a566b539ce', '9781975313449', '9781975353568'), -- Hatsu*Haru 8
  ('bae7feb9-897e-4d5b-a0ae-b116b50f932d', '9781975313227', '9781975353582'), -- Hatsu*Haru 10
  ('e77321a4-3cc6-4265-bc03-e10a541de649', '9781975314637', '9781975399443'), -- Hatsu*Haru 11
  ('ba9845ed-8757-4e07-9e9a-fd8ca9606da5', '9781975318086', '9781975318079'), -- Heterogenia Linguistico 1
  ('80d8d9f7-3405-45d3-ba6a-ed405c37bc59', '9781975301422', '9781975301408'), -- High School Prodigies Have It Easy Even in Another World! 3
  ('caad66f8-fd0c-4f82-a7aa-dbe22399f9b4', '9781975333188', '9781975332891'), -- High School Prodigies Have It Easy Even in Another World! 6
  ('2f188582-c9e0-4a76-ac4b-74764465a716', '9780316237765', '9780316123884'), -- Higurashi WHEN THEY CRY: Atonement Arc 4
  ('041057cb-d779-4d2b-8cff-f970f065bfad', '9780316237802', '9780316229456'), -- Higurashi WHEN THEY CRY: Festival Accompanying Arc 1
  ('fce38013-72c9-4ea5-8a95-65a58c803a52', '9780316237833', '9780316229487'), -- Higurashi WHEN THEY CRY: Festival Accompanying Arc 3
  ('3c9dddf8-c1b1-4381-b235-f0e2be7346f9', '9780316356626', '9780316270106'), -- Horimiya 3
  ('f5c8fa09-adad-4082-aafc-82ef010b3961', '9780316356640', '9780316270113'), -- Horimiya 4
  ('e7aac417-027b-4761-8eb8-018212c162e4', '9780316356671', '9780316270120'), -- Horimiya 5
  ('ae5a6e22-f8d6-4214-88fc-32110400947c', '9780316356732', '9780316270137'), -- Horimiya 6
  ('86dc244f-141a-4149-b8b9-6ada2daaec33', '9781975314231', '9781975314248'), -- I Love You So Much, I Hate You 1
  ('b77fd475-d6c4-4244-ae0d-12e4cf810d1c', '9781975309343', '9781975399238'), -- I'm a Behemoth, an S-Ranked Monster, but Mistaken for a Cat, I Live as an Elf Girl's Pet 1
  ('d9c82f44-147f-44bb-9eb5-0c8df83c1b7b', '9781975304119', '9781975311520'), -- Im: Great Priest Imhotep 11
  ('d55e89f7-d332-484f-893f-eed865951ba4', '9780316267281', '9780316345910'), -- Is it Wrong to Try to Pick Up Girls in a Dungeon? 2
  ('843e2c7a-a3f2-4899-a371-33a945452fec', '9780316393447', '9780316270007'), -- Is it Wrong to Try to Pick Up Girls in a Dungeon? 4
  ('d1ef1c85-2196-45ef-8dbb-225d82b1044e', '9780316240413', '9780316252669'), -- Judge 1
  ('a4b9fca2-1483-481f-90a7-d2b4ef7c4196', '9780316240420', '9780316240321'), -- Judge 2
  ('b57bb8b8-7f14-4e69-92e7-2886da8b65d7', '9780316240444', '9780316240338'), -- Judge 3
  ('1382e09f-6f55-413b-846e-d432f8b8e806', '9780316240468', '9780316240345'), -- Judge 4
  ('3bbb6561-4383-450b-980f-1d614efa7fca', '9780316240482', '9780316240352'), -- Judge 5
  ('df4a976f-e384-4484-b160-b239df4ad127', '9780316240512', '9780316240369'), -- Judge 6
  ('bb18dea4-3ccd-4d3c-89fd-9a381d2ff48d', '9780316346214', '9780316259491'), -- Kagerou Daze 1
  ('04e113bb-21d5-4b43-8f0a-83d3c47f0fd3', '9780316270168', '9780316269971'), -- Kagerou Daze 4
  ('f46daec9-b7b3-4ee2-81b7-f609cdd6ac76', '9780316270205', '9780316270199'), -- Kagerou Daze 5
  ('7041ec66-23a7-4aa4-a542-bf56b408e7df', '9780316270236', '9780316270229'), -- Kagerou Daze 6
  ('5e032c29-7d20-4a7a-b88e-8abbf7ef0e07', '9780316433730', '9780316545358'), -- Kagerou Daze 7
  ('30b28578-d8e5-4303-ad9a-003b7f1ac020', '9780316521253', '9780316521246'), -- Kagerou Daze 9
  ('c58fc3f6-81a2-49c7-8386-fe684985d6ee', '9781975354275', '9781975327514'), -- Kagerou Daze 10
  ('3e255cda-3923-45f6-9b6c-06a1673c13a0', '9781975329105', '9781975329082'), -- Kagerou Daze 11
  ('56f8acec-68c2-4d70-b35f-67d76d94c8d4', '9781975357337', '9781975304157'), -- Kagerou Daze 12
  ('882171be-f8ca-4fca-b0c5-c7bd54509a33', '9781975386955', '9781975359553'), -- Kagerou Daze 13
  ('71a7ed32-0981-4072-93c9-bdce13a02600', '9781975306250', '9781975306243'), -- King of Eden 1
  ('9c8262c9-1206-481a-ac63-7e7e619d172a', '9781975308438', '9781975399467'), -- Kiniro Mosaic 10
  ('11c47c7c-ce27-40aa-b342-e6eb8e197bd9', '9781975357368', '9781975357351'), -- Kiss & White Lily for My Dearest Girl 9
  ('f6cae16e-bf73-481a-918e-46c79e1f3cf6', '9780316308014', '9780316545457'), -- Kyou no Cerberus 1
  ('cc35d260-c611-4eff-b5b2-ecc8cb778ae0', '9780316308045', '9780316504591'), -- Kyou no Cerberus 2
  ('c25782ea-4505-488f-a336-c47013972a0a', '9780316391702', '9780316435727'), -- Kyou no Cerberus 3
  ('563988f7-2e00-4b79-9a0a-0a473ad04f21', '9780316391726', '9780316435734'), -- Kyou no Cerberus 4
  ('54f26a91-e87a-45c7-8412-f7ac7bde0441', '9780316356862', '9780316435741'), -- Kyou no Cerberus 5
  ('09015246-125a-48b6-9c06-7c015a024c48', '9780316416078', '9780316435758'), -- Kyou no Cerberus 6
  ('f1dc4260-d6b9-4072-b4fb-6c54bbf40c29', '9780316416115', '9780316416092'), -- Kyou no Cerberus 7
  ('b952df40-8e58-4ada-9e82-ad9a8b8ad84a', '9781975300241', '9781975300234'), -- Kyou no Cerberus 8
  ('678495f2-b019-4998-a4aa-c4aa590fb5fc', '9781975300272', '9781975300265'), -- Kyou no Cerberus 9
  ('4fd405fa-622a-4868-be14-3561df8d1cee', '9781975381127', '9781975381097'), -- Kyou no Cerberus 10
  ('313c2757-41c6-4012-a574-1d2bacd34993', '9781975383756', '9781975383749'), -- Kyou no Cerberus 11
  ('b387a22d-b72b-4246-b1fe-692e608896bc', '9781975330392', '9781975330385'), -- Kyou no Cerberus 12
  ('c5f5cdc4-5352-45a2-9ae3-e226e9e6f27a', '9781975308452', '9781975306304'), -- Laid-Back Camp 8
  ('7f9a113f-9fc1-44da-a9e8-c90c4359efdb', '9798855435740', '9798855435733'), -- Lord Hades’s Vernal Honeymoon 1
  ('ce2e101a-7edb-4ac2-998e-f4a8c9301251', '9780316298773', '9780316336659'), -- Love at Fourteen 1
  ('ef95cbd6-e7d2-4d93-992a-831ce3672189', '9780316298797', '9780316298766'), -- Love at Fourteen 3
  ('3f0cc90e-ee25-419f-90b7-c1982c6825be', '9780316390583', '9780316348768'), -- Love at Fourteen 4
  ('d6b4d381-1721-47e8-adf8-34170c898767', '9781975315429', '9781975315405'), -- Magia Record: Puella Magi Madoka Magica Side Story 2
  ('89497760-4aea-48b6-be16-e9c55610494c', '9781975329679', '9780316480970'), -- Mermaid Boys 2
  ('1d62641d-50f3-436e-af4c-ca5935c03d42', '9780316258562', '9780316336598'), -- Milkyway Hitchhiking 1
  ('44e79a91-bfb0-4bf7-a03f-b245be50cc7c', '9798855430585', '9798855430578'), -- Monstrosities and Me 1
  ('6bc22bf4-34cf-43c0-872f-5a5c36845563', '9781975318598', '9781975318604'), -- My Broken Mariko 1
  ('8c231ac1-0a18-4c8e-b8c7-4e1301ba6d2e', '9798855439793', '9798855439786'), -- My Childhood Friend Meows Under the Skirt 1
  ('25764421-b33a-4ba7-938f-849fbb0e134a', '9781975353407', '9780316517676'), -- No Game No Life, Please! 3
  ('104c3d9e-edd9-4506-af28-ee1c30c1a785', '9781975317904', '9781975317898'), -- No Matter How I Look at It, It's You Guys' Fault I'm Not Popular! 17
  ('b849681e-cbe0-4f5d-a804-693c9965fc0c', '9781975383381', '9781975383374'), -- Nyankees 1
  ('58585a2c-933f-4bac-945b-5b7c22f7c080', '9780316310253', '9780316310246'), -- Of the Red, the Light, and the Ayakashi 6
  ('02828f7a-8a3e-4c9c-84c9-24b64e5052af', '9780316474474', '9780316472357'), -- Of the Red, the Light, and the Ayakashi 8
  ('e40a6f89-8338-4abc-99ac-1bb75c9d3809', '9781975300579', '9781975300104'), -- Of the Red, the Light, and the Ayakashi 10
  ('57c6dc91-9439-4add-a65f-2f3f835232d4', '9781975308384', '9781975308377'), -- Our Last Crusade or the Rise of a New World 2
  ('9385d06c-9d92-4043-a1ff-e2dec925a830', '9781975358877', '9781975358860'), -- Overlord: The Undead King Oh! 2
  ('8d231ff0-c484-4285-b6f7-94bcea129db7', '9781975358907', '9781975358891'), -- Overlord: The Undead King Oh! 3
  ('c5989241-8c50-40d7-baa8-726e3c89a273', '9798855440157', '9798855440140'), -- Psyche, Dancing in the Storm 1
  ('3dfcbce2-e122-4fd0-aaa3-48306c6f79a7', '9781975312046', '9780316556279'), -- Rokka: Braves of the Six Flowers 4
  ('0c11ad4e-41f6-4665-9703-63026b74feed', '9780316520034', '9780316441032'), -- Rose Guns Days: Season 3 1
  ('9cb83c47-8eae-43a6-94ea-445b91cadcdc', '9781975320324', '9781975320331'), -- Sasaki and Miyano 1
  ('b26229b6-3ee2-407c-8fcc-90ebbf857580', '9780316559676', '9780316559645'), -- School-Live! 8
  ('f9933b39-e1b5-4cb5-80be-af1bc114a182', '9780316510721', '9780316463782'), -- Scum's Wish 3
  ('1e47c44d-2a0f-41de-85be-e3b8623e5c2d', '9780316510745', '9780316463805'), -- Scum's Wish 5
  ('da4dd384-3345-4c08-80cc-470e3dc42d55', '9780316416344', '9780316416061'), -- Scum's Wish 6
  ('be5dd535-39a8-4da3-b688-af53efc4040c', '9781975300180', '9781975300173'), -- Scum's Wish 7
  ('9b9e8ce3-c192-48f7-9762-0f91d6039850', '9781975356774', '9781975303549'), -- Shoulder-a-Coffin Kuro 7
  ('91a57b64-1ee4-411f-b91c-b939997f4ecd', '9781975309435', '9781975387327'), -- Shoulder-a-Coffin Kuro Side Story: Nostalgic Travelogue 1
  ('bc97cae5-b379-4619-985f-89e126ad5e54', '9781975331412', '9781975331405'), -- Skull-face Bookseller Honda-san 2
  ('f9ad03cc-5ed6-40d9-ae20-dcda1089db34', '9781975308513', '9781975308506'), -- Skull-face Bookseller Honda-san 4
  ('c73021bc-df97-4491-8a8a-4b7014bb4974', '9781975318123', '9781975318116'), -- Slasher Maidens 1
  ('416da7a7-d029-4fad-aadb-05449d056cc2', '9780316511810', '9780316439657'), -- Smokin' Parade 2
  ('6e19cfa8-e571-402e-a4f5-82481efc709b', '9780316297455', '9780316376662'), -- Soul Eater Not! 3
  ('cab448a0-3102-43b0-97f4-0fdf084f6b2b', '9780316470544', '9780316553384'), -- Spirits & Cat Ears 1
  ('0778c831-6b28-42f6-921d-ae03719c4dd0', '9780316470575', '9780316470551'), -- Spirits & Cat Ears 2
  ('745c120a-dc06-4b05-abbc-ed47a92e0f32', '9780316470599', '9780316470582'), -- Spirits & Cat Ears 3
  ('3e172cb5-7e06-40a1-8153-1b14d0458539', '9780316470612', '9780316470605'), -- Spirits & Cat Ears 4
  ('4a62d98e-17a5-4bf4-82ab-0760f13c0317', '9781975300678', '9781975300654'), -- Spirits & Cat Ears 6
  ('c61e664d-3f69-4c99-9822-e4e870ce994d', '9781975302184', '9781975381059'), -- Spirits & Cat Ears 7
  ('68245436-8b06-40d8-b666-0a9652254137', '9781975359041', '9781975385040'), -- Spirits & Cat Ears 8
  ('58abafb4-ccc2-4036-9466-4573f3a63865', '9781975315146', '9781975315122'), -- Spirits & Cat Ears 9
  ('2882d3de-53d7-4242-a096-280a6e4ebbdc', '9781975319212', '9781975319229'), -- Strawberry Fields Once Again 1
  ('45ad055e-8076-41c5-acee-9af0287c6cf1', '9780316410113', '9780759530720'), -- Suzunari! 2
  ('777eef58-b375-4eea-a9fb-b173667ce3d8', '9781975317546', '9781975317539'), -- Sword Art Online Progressive Barcarolle of Froth 1
  ('21b7e6ad-abc5-4150-b39d-ca08bafbaaef', '9781975301262', '9781975300142'), -- The Betrayal Knows My Name 8
  ('60231645-b4c9-4257-981d-6fd7cca060f8', '9781975358013', '9781975304195'), -- The Elder Sister-Like One 3
  ('8282b6be-88d0-4a54-be26-de46a861648d', '9798855438888', '9798855438871'), -- The Garden Where Prisms Bloom 1
  ('4301f6c2-f13f-4ba2-bc2e-90d0a2b73e1f', '9781975333386', '9781975332860'), -- The Hero is Overpowered but Overly Cautious 1
  ('c285b569-44a3-42ba-afc0-af66de408638', '9780316466165', '9780316399142'), -- The Honor Student at Magic High School 5
  ('8ca65280-4801-4121-bf4c-aca0952c4ad8', '9781975306519', '9781975359577'), -- The Honor Student at Magic High School 10
  ('e056e711-6a18-4f96-8585-73ed6d8462eb', '9780316218665', '9780316089548'), -- The Melancholy of Haruhi Suzumiya 8
  ('621ad3b6-458e-4144-abe3-383045b34492', '9780316218726', '9780316209496'), -- The Melancholy of Haruhi Suzumiya 13
  ('d646b363-d651-4f91-aae8-69cbeec8f3a2', '9780316379762', '9780316336154'), -- The Melancholy of Suzumiya Haruhi-chan: The Untold Adventures of the SOS Brigade 8
  ('06a6af66-0ab1-4f80-8ae7-e05ac1b8559d', '9798855448191', '9798855448184'), -- The Record of Fantastical Nomenclature 2
  ('d8aeba0a-9fa5-419b-8030-e727996e2411', '9781975317478', '9781975317485'), -- The White Cat's Revenge as Plotted from the Dragon King's Lap 1
  ('de40591b-cfc0-4d7f-99a0-655a0cc3069c', '9781975383725', '9781975383718'), -- The Witch's House: The Diary of Ellen 1
  ('7819b177-a9ca-4903-898a-53519c9cb6a2', '9780316232227', '9780316229197'), -- Thermae Romae 1
  ('46d5d46f-5cd0-4347-abf0-858905d70dad', '9780316376204', '9780316369114'), -- Thermae Romae 3
  ('022a20cd-da7e-4ed4-926f-c7b3a8cd7e51', '9781975306199', '9781975306175'), -- Though You May Burn to Ash 6
  ('0028fe93-7d54-417f-b38c-1d90e67e080f', '9780316508612', '9780316463768'), -- Tohyo Game: One Black Ballot to You 3
  ('4bf8e709-8abc-4ffd-a4f9-9acfbe273c7b', '9780316470889', '9780316470810'), -- Trinity Seven: The Seven Magicians 13
  ('c548daea-2c7a-4c6f-957c-dc502a8f87eb', '9781975310400', '9781975310417'), -- Trinity Seven: The Seven Magicians 20
  ('edf67c57-f83f-4798-8b7c-5604c7772856', '9781975310431', '9781975312701'), -- Trinity Seven: The Seven Magicians 21
  ('ae6758db-a243-4894-9f08-66228fc369d7', '9780316242028', '9780316229517'), -- Umineko When They Cry Episode 2: Turn of the Golden Witch 1
  ('df4a12c1-66c9-4604-bbd5-f1442467210b', '9780316242042', '9780316229524'), -- Umineko When They Cry Episode 2: Turn of the Golden Witch 2
  ('5e929452-9533-4050-ab9a-7784e4eee64c', '9780316336208', '9780316370417'), -- Umineko When They Cry Episode 3: Banquet of the Golden Witch 2
  ('7841dc5a-d80a-45b4-b137-1d72e00ae9b8', '9780316297523', '9780316370424'), -- Umineko When They Cry Episode 4: Alliance of the Golden Witch 1
  ('14c3a98d-498a-4bc0-a25e-edb963ceafbb', '9780316297547', '9780316370431'), -- Umineko When They Cry Episode 4: Alliance of the Golden Witch 2
  ('cbcea6c9-53eb-46d0-9969-cdf89ac887e7', '9780316266765', '9780316345903'), -- Umineko When They Cry Episode 6: Dawn of the Golden Witch 3
  ('8c6afb83-bb34-40b3-9cfa-9d5d5a4c5f34', '9780316446990', '9780316446983'), -- Umineko When They Cry Episode 7: Requiem of the Golden Witch 2
  ('4b5d88fc-6754-46b0-939f-afa2716cdc75', '9798855429343', '9798855429336'); -- Yattara 1
insert into public.ebook_isbns (isbn) select wrong from yen_fix on conflict do nothing;
update public.volumes v
set isbn = f.isbn, source = case when v.source = 'inferred' then 'imported' else v.source end,
    -- The ebook's cover goes too; the cover job finds the print book's by its ISBN.
    cover_url = null, cover_path = null, cover_link = null, cover_copy = null, cover_copy_bytes = null,
    cover_checked_at = null
from yen_fix f
where v.id = f.id and v.isbn = f.wrong and v.source is distinct from 'manual'
  and not exists (select 1 from public.volumes o where o.isbn = f.isbn);
drop table yen_fix;
