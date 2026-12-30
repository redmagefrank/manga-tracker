-- The ISBNs found to be another book's in the check of every saved one (Dec 30, 2026; Frank approved
-- the list). Each row is matched by its id and that ISBN, so one corrected since is left alone, and
-- the migration is safe to run again. The verdicts are a person's: no lookup saves these again.

create temp table wrong_book (id uuid, isbn text);
insert into wrong_book (id, isbn)
  values
    ('e2120e31-0567-49b9-9ef3-bc021c736f15'::uuid, '9798657740134'), -- 20th Century Boys (perfect) 1
    ('5e2436da-49f4-4e92-92f4-e3a2d892a465', '9781731132833'), -- A Century of Temptation 1
    ('d58ffd7e-85f7-42f4-824f-c16b2b55b1ef', '9781662473647'), -- A Home Far Away 1
    ('1d5e51a2-90d1-4398-95ca-5d536dbee671', '9780517553152'), -- Abara 1
    ('7a3df752-0c0a-47f1-9886-e726aa2eb841', '9780241619766'), -- About Love 1
    ('8d3a10ab-8d75-4b84-9338-14a3ecfc8815', '9781494235086'), -- After the Storm 1
    ('cea9e8a5-897f-4e98-b915-2655d3de5eba', '9781478325697'), -- After the Storm 2
    ('56950bc5-6447-4632-b022-bc2266706044', '9780394491066'), -- Aka Tights Otoko 1
    ('0b371b64-f664-4ac6-ae8c-966417813953', '9781626921993'), -- Alice in the Country of Hearts: Junk Box 1
    ('32b12524-30af-4db4-9cc2-ac74884c5cec', '9781652807438'), -- All or Nothing 1
    ('50118538-1c20-45da-8750-a0fb7cd80c4e', '9781405946810'), -- Assassin's Creed Valhalla: Blood Brothers 1
    ('c46e4ee9-d697-4440-bea9-75589ebdb80c', '9781569716762'), -- ASTRO BOY: Tetsuwan Atom 1
    ('41d7d216-3faa-4bd2-a6c7-43a60089d547', '9781569716779'), -- ASTRO BOY: Tetsuwan Atom 2
    ('350002d8-00e0-4992-848f-84e32e7dab03', '9781569716786'), -- ASTRO BOY: Tetsuwan Atom 3
    ('5340cd64-9023-477f-aa26-cb0fcd014f5a', '9781569716793'), -- ASTRO BOY: Tetsuwan Atom 4
    ('9dc47c96-66d5-4473-823e-c052fe01f3da', '9781569716809'), -- ASTRO BOY: Tetsuwan Atom 5
    ('cac042b0-2229-4541-bde4-716a3ad7b1fc', '9781569716816'), -- ASTRO BOY: Tetsuwan Atom 6
    ('023fb8e8-fd53-4c06-8827-bcd108cc7c45', '9781569717905'), -- ASTRO BOY: Tetsuwan Atom 7
    ('eb4bfe77-1636-4bd3-a3f1-8430ce3e7b52', '9781569717912'), -- ASTRO BOY: Tetsuwan Atom 8
    ('f9059067-e0aa-4c42-b477-cd74a4dea9de', '9781569717929'), -- ASTRO BOY: Tetsuwan Atom 9
    ('b53b661e-2d4a-472e-b6cf-0a6308f78e2c', '9781569717936'), -- ASTRO BOY: Tetsuwan Atom 10
    ('60cb3f77-0dbb-4573-adcc-bc3ce119398b', '9781569718124'), -- ASTRO BOY: Tetsuwan Atom 11
    ('9f2cdfb2-2eb1-4b2f-9c08-628e956d5901', '9781569718131'), -- ASTRO BOY: Tetsuwan Atom 12
    ('0ed6d173-e27f-4471-ad49-3b5fc85f14a0', '9781569718940'), -- ASTRO BOY: Tetsuwan Atom 13
    ('ce7bc632-4a3d-40d6-b799-b87ccea8f64c', '9781569718957'), -- ASTRO BOY: Tetsuwan Atom 14
    ('6f5eed25-d96d-4080-a4c4-483ef3d5f106', '9781569718964'), -- ASTRO BOY: Tetsuwan Atom 15
    ('c2b211fc-1131-4fd8-8e19-75d298e1de41', '9781569718971'), -- ASTRO BOY: Tetsuwan Atom 16
    ('1298e350-efc4-44d6-a43e-318c65529b96', '9781569718988'), -- ASTRO BOY: Tetsuwan Atom 17
    ('af0a8ebf-43dc-47a9-bd50-09b3b01d7e2d', '9781569718995'), -- ASTRO BOY: Tetsuwan Atom 18
    ('683cbe64-3d06-4aeb-b214-6b2361acbc7c', '9781569719008'), -- ASTRO BOY: Tetsuwan Atom 19
    ('d20884b2-9344-4a73-b980-405dbc55475c', '9781569719015'), -- ASTRO BOY: Tetsuwan Atom 20
    ('428d45e2-d42d-48f4-9ee0-8314d1b2cb38', '9781569719022'), -- ASTRO BOY: Tetsuwan Atom 21
    ('42cbb2f8-1170-45f0-aae2-01bd25fd20b0', '9781569719039'), -- ASTRO BOY: Tetsuwan Atom 22
    ('51d2dc00-d768-481b-b03f-95a5ec9d1f3b', '9781593071356'), -- ASTRO BOY: Tetsuwan Atom 23
    ('d80c349b-5969-4d4e-8a8e-b8dbf1340461', '9781624650512'), -- At the Mountains of Madness 2
    ('d0744da9-4d07-4a2d-b8eb-ae8e8407b1e2', '9781953136282'), -- At the Mountains of Madness 5
    ('911fd7ab-84a6-4cd9-a12f-d5e454d42bc8', '9780722134658'), -- Avant-Garde Yumeko 1
    ('48b10a52-3092-48f2-b10e-2c955305b450', '9781420889710'), -- Ayako 1
    ('34d77b18-e965-4097-8f7a-9ee65b0a5475', '9781870041225'), -- Barbara 1
    ('139ec38f-ac34-49fa-bb02-5820c81d9f1b', '9781591160021'), -- Bastard 1
    ('33ff2ed2-3a74-48d4-ab09-945c4230ef71', '9781569317693'), -- Bastard 2
    ('792f604d-9c9d-4705-b61d-6ee659eb3f6d', '9781569318614'), -- Bastard 3
    ('eafa3cec-6605-458d-9b52-c2ebd417fdac', '9781569318263'), -- Bastard 4
    ('43b0923b-e5c9-4c46-bd73-38b226bd561d', '9781591160922'), -- Bastard 5
    ('0157df48-12dc-4117-a86b-388b831ed5ab', '9781591161349'), -- Bastard 6
    ('269bc50f-65e9-4c29-8657-641b5525b551', '9781591167426'), -- Bastard 7
    ('3d5fc2c5-53e1-4af1-a81c-30f1d3533346', '9781591168379'), -- Bastard 8
    ('63d84d47-4c98-4845-82c5-7d04a74f0254', '9781421500508'), -- Bastard 9
    ('7a340174-853b-4216-a6f3-3321cc83603b', '9781421502199'), -- Bastard 10
    ('b6576459-88c2-40a1-9dc8-040657cf6d46', '9781421503790'), -- Bastard 11
    ('dfe091c7-f5f9-42a7-b7d3-180149d6989f', '9781421504346'), -- Bastard 12
    ('c2a092a3-e2d2-431c-9a21-d14bc82083f4', '9781421504353'), -- Bastard 13
    ('d94e9e91-d6c4-40c5-a733-dc5724b06988', '9781421504360'), -- Bastard 14
    ('25f0e8de-9e80-4371-a4e9-3163b01b1884', '9781421508788'), -- Bastard 15
    ('0a117b4b-2cb5-485a-ab64-2db25a3ddecc', '9781421508795'), -- Bastard 16
    ('2bef2edc-1fb2-4118-9bcc-36284fa759fb', '9781421508801'), -- Bastard 17
    ('1e534982-22a2-4e26-a4ed-bb886c67ab1f', '9781421516004'), -- Bastard 18
    ('b7b55881-ecec-462e-84b1-05e52b6d2190', '9781421521954'), -- Bastard 19
    ('efeb4015-309b-4b80-ad69-ed9943f07cfe', '9781421528830'), -- Bastard 20
    ('a6d6ec88-5186-4c9d-8054-18d4d28bcfd9', '9781401235413'), -- Bat-Manga! 1
    ('a3739d9f-90dc-40f4-bbb1-65681cca323b', '9781771872089'), -- Beautiful Place 1
    ('1bb7b7c9-4cf7-4b6a-9622-068c5b8c261d', '9781860466984'), -- Below the Ceiling 1
    ('18695048-9be5-49f8-bc31-ddfd9c400543', '9781377555232'), -- Bibliomania 1
    ('625ff2af-7d2c-4728-afc2-4a49531cdc3f', '9780316304993'), -- Black Bullet 1
    ('4efd0159-843c-4ed7-8e2f-0ee70e4f93bb', '9781421506050'), -- Black Cat 1
    ('eddfb3a7-6721-47e4-b0a2-4d2e6c8e561a', '9781302919214'), -- Black Cat 2
    ('d332e75d-5e2e-4a54-8772-42e41e777370', '9781421506074'), -- Black Cat 3
    ('24ae42b0-a028-48d2-b0fc-232ac6f6a799', '9781421506081'), -- Black Cat 4
    ('90f0ffd5-330e-4f66-b92b-823ff91f0d51', '9781421506098'), -- Black Cat 5
    ('efc211a7-e079-4f62-84d0-cf0e01f6aab2', '9781302931384'), -- Black Cat 6
    ('5ca496a1-156c-4be5-a4ab-5bf6c0e67cad', '9781421510361'), -- Black Cat 7
    ('00cdf86b-bdb7-4550-8c04-55c7ac96eb26', '9781421510378'), -- Black Cat 8
    ('e9703345-aaa7-4b16-b605-8ccb69f57acd', '9781421510385'), -- Black Cat 9
    ('cf14c64b-3e14-43a9-8eb0-006ad93feb16', '9781421510392'), -- Black Cat 10
    ('aa11ab5b-0f6d-42db-8516-79c61e490de9', '9781421510408'), -- Black Cat 11
    ('a88c65b4-76ef-49ea-8a7c-9d81220f86b0', '9781421514703'), -- Black Cat 12
    ('be3586cf-0ac2-4cdc-8018-543075d12deb', '9781503136359'), -- Black Cat 13
    ('f975f851-09f0-42cd-b973-526c1b99517a', '9781421516059'), -- Black Cat 14
    ('ac69dd53-2b61-45cc-a997-9d6a38ae900d', '9781421516066'), -- Black Cat 15
    ('e65bb005-1f2e-4873-bc3a-8ae5797ee9b4', '9781421516073'), -- Black Cat 16
    ('01c8c104-2c02-4a70-9b48-559f8f4d9e8f', '9781601626516'), -- Black Diamond (FUJISAWA Tohru) 3
    ('16968b83-cc44-4ec7-8268-c20fe3199635', '9780722118153'), -- Black Magic 1
    ('8cb61eac-f107-40b8-995f-2a47b13cadca', '9780615160283'), -- Black Paradox 1
    ('643fb978-932d-408a-aeb6-4530286f57a4', '9781482373332'), -- Bloody+Mary 2
    ('9b1658c6-a15d-45f6-acde-a27166699b5c', '9780691090504'), -- Blue 1
    ('efaa2c8f-4028-428a-8adb-7f7fd024b6b6', '9780795319976'), -- Blue Sky Wars 1
    ('70fa4a42-483e-4ffd-b65a-fa28212f7097', '9780951677001'), -- Bomba! 1
    ('098072c1-9e43-4689-ad5f-e9c3ddd4c9cb', '9781975360528'), -- Bride of the Barrier Master 1
    ('4b9b8ce0-279a-44bf-bf63-319b94d9fcd4', '9781980499503'), -- Broken Blade 1
    ('6c8c6026-a826-4f7c-8425-4e4e97ae6a37', '9780805047943'), -- Bug Boy 1
    ('d8f74c73-eafa-438c-84c6-6926af783e30', '9781718353947'), -- By the Grace of the Gods 15
    ('e2a85736-505a-4956-be7a-c708490f048d', '9781718353954'), -- By the Grace of the Gods 16
    ('39ff7b3b-90a6-4718-9f88-a8b171e55dab', '9780264672885'), -- Calling You 1
    ('8b381db3-6cc7-46fd-adf8-0ae1ea937f29', '9781634423373'), -- Canis: Dear Mr. Rain 1
    ('d5be3fee-7668-4c6a-a8de-ad2c51fc9928', '9781634423366'), -- Canis: Dear Mr. Rain 2
    ('396cb4dc-57d3-4745-9dd1-e14d427d3003', '9781945509919'), -- Changeling 1
    ('cac2ccc6-982b-4f24-8179-ea3d42780fe5', '9798886200133'), -- Changeling 2
    ('a09d177f-1118-4355-b64a-19095352fb51', '9780803735521'), -- Chime 1
    ('affa45c3-fbdc-48df-a52f-042db8f07034', '9780060226268'), -- Color 1
    ('3f43981d-ca51-47e2-9b93-1ed466300841', '9781723065217'), -- Comic 5
    ('eecce467-f355-4346-a3b6-5e6cd1d3318f', '9780316272186'), -- Corpse Party: Book of Shadows 1
    ('c04a2247-3393-4428-b9a9-4ea9b764e0de', '9780316276115'), -- Corpse Party: Book of Shadows 2
    ('ec43d403-7c5a-450b-91e4-b077ef87896e', '9780975943915'), -- Crazy Star 1
    ('9483931b-d13c-4659-ae7b-eeb5ae53983f', '9781721019472'), -- Crime and Punishment 1
    ('1d9e6de8-a66a-4358-8dc0-2a49569a7098', '9781721019489'), -- Crime and Punishment 2
    ('d6397320-03b0-46fa-ab0f-1ad11b381980', '9780449210192'), -- CROWS 1
    ('ae566f2e-6489-4b12-afdb-48a963bb2fe4', '9780684171586'), -- Danza 1
    ('33000edf-c09c-4577-89a5-89eef00c5e3b', '9781505823301'), -- Dash! 2
    ('e9a24ae7-4c2a-4c5a-8703-764d066c6f0e', '9781865049717'), -- Deltora Quest 1
    ('819b8279-3f85-4899-99d0-4c3c2deb1aa8', '9780449004869'), -- Desire 1
    ('e1490ba1-4b86-4fe1-a5a2-583307cf6d97', '9780340212691'), -- Dogs: Prelude 1
    ('0420f83a-8461-4713-8aa8-ec67b728a9ef', '9780870670329'), -- Doing Time 1
    ('bb82cb98-720e-4be6-bb1a-15797205e6c0', '9780689108709'), -- Dominion 1
    ('449d65ea-773d-40cf-811b-62b854d4e75c', '9781548831639'), -- Double Trouble 2
    ('a65ae117-65fd-4cf4-9e6a-e3f98530603d', '9781591169086'), -- Doubt 1
    ('1df982c3-7bc3-4b31-8fc7-60bb647b7849', '9781591169093'), -- Doubt 2
    ('adb5cd41-9231-43b1-a191-75a1eac71614', '9781591169109'), -- Doubt 3
    ('8e7e7a3b-3611-4309-b590-045679201bb3', '9781591169840'), -- Doubt 4
    ('9f568f49-27ed-4adc-bbf0-5c314e3bda6c', '9781421500553'), -- Doubt 5
    ('fdafcf79-a1e4-457f-88e6-c3ddacc01edb', '9781421501727'), -- Doubt 6
    ('4759adc5-9ef3-4c11-836d-490ffe70f139', '9781687180193'), -- Dragon Girl 1
    ('1af1b247-159f-49ed-a55f-14535afac61b', '9798712654192'), -- Dragon Girl 2
    ('c6bd6a91-a529-45dd-af1e-50f83f4b1de4', '9780316304818'), -- Durarara!! 6
    ('c8bbf3ab-7add-41ce-b43b-a08882186c87', '9780316204903'), -- Durarara!! Saika Arc 1
    ('ed715760-7bd9-4b60-9984-5beb324ad551', '9780316209311'), -- Durarara!! Saika Arc 2
    ('b908d912-3254-4b4d-86c3-8aef0e28289c', '9780316209328'), -- Durarara!! Saika Arc 3
    ('f93b13d2-05a8-4364-96ef-0b374bb5fcb7', '9780316209335'), -- Durarara!! Saika Arc 4
    ('3f86e507-aadd-48d7-b4ae-03f63352bb4d', '9781416539322'), -- Edu-Manga: Albert Einstein 1
    ('5febe591-4c6d-491d-bb33-15539fed5bab', '9780810958753'), -- Edu-Manga: Mother Teresa 1
    ('f49ad0ce-5adf-499a-bf9d-90fb0be91101', '9780553484434'), -- Electric Hands 1
    ('f30d193f-3105-4ea8-9f92-8dbe1bb24a63', '9781506709819'), -- Emanon Wanderer 1
    ('5e498f84-a368-4cbf-b0cd-7c9afb5d1974', '9798855401202'), -- Even a Replica Can Fall in Love 2
    ('2c65244d-5498-49cb-920c-9ed2a4466c22', '9798855401226'), -- Even a Replica Can Fall in Love 3
    ('f8a1c80b-070a-4053-84fd-c15b48846128', '9780061345357'), -- Everlasting Love 1
    ('14291c73-c60a-4f0c-a72f-c08f5dfdea94', '9781648272653'), -- Failure Frame: I Became the Strongest and Annihilated Everything With Low-Level Spells 3
    ('314f0773-f361-4638-8fe1-0b323a034444', '9781545812327'), -- Fairies (omnibus) 2
    ('37c70a14-a6f3-45ce-b9cb-7df2317cd764', '9781545816080'), -- Fairies (omnibus) 3
    ('a26d0680-41d9-4291-91f7-17341eb07f85', '9781545818312'), -- Fairies (omnibus) 4
    ('dc26e16d-d201-4c03-b1cb-32339b59f099', '9781545820902'), -- Fairies (omnibus) 5
    ('28ba71d5-e415-4d7d-b45c-2c80d5260fa9', '9781442088115'), -- Fairies 1
    ('4d5efeaf-b45d-4ce3-b1ae-d91ecb3b7f67', '9781448758166'), -- Fairies 5
    ('aae8002d-c82d-4dfa-b0d1-238d3a7e14d7', '9781401907600'), -- Fairies 101
    ('2e077c8b-17e9-4579-a7f9-e195abd16d59', '9780793519620'), -- FAKE (special) 55
    ('63fd6b5c-1d95-4310-b2d0-e046a3ce47c0', '9780590416412'), -- Fire! 1
    ('89f3c7d6-7190-459f-ab32-bae7731364b3', '9780399255151'), -- Flutter 1
    ('e88f8401-a575-4859-877d-fe158d208f65', '9780810997622'), -- Football Nation 1
    ('46fb5eef-0c8d-4147-b730-b2bc2b49b56a', '9781699536667'), -- Forget Me Not 2
    ('e5059744-9106-4033-8fde-610660258e76', '9781699536667'), -- Forget-me-not 2
    ('335839d2-b4fb-4e3d-bc96-8029d43da67e', '9781419748134'), -- Fresh! 1
    ('ff45afa5-cb3f-4b82-9716-eb47e696f6ce', '9781506707747'), -- GANTZ:G (omnibus) 1
    ('b53e7284-8ff0-4a4a-8673-35c1c8fe10c0', '9781506715452'), -- GANTZ:G (omnibus) 8
    ('1a14d7bc-393e-40fa-ac79-6e0218bc0bf3', '9781593079499'), -- GANTZ:G 1
    ('d11b15bc-ec6d-4677-bd5c-c5b6f02ba55b', '9781595821881'), -- GANTZ:G 2
    ('8ffad859-67fe-423e-9925-caf601b9d612', '9781595822321'), -- GANTZ:G 3
    ('5d07ca4e-19a1-4d19-b0c2-9287a648eedb', '9781595822505'), -- GANTZ:G 4
    ('48879608-2874-41c9-a9c4-4402268adfbc', '9781595823014'), -- GANTZ:G 5
    ('f4357f58-9270-4485-bd96-ca0bed78a28d', '9781595823205'), -- GANTZ:G 6
    ('5d5e9645-d0fb-41f6-8dde-a2ad2cab6232', '9781595823731'), -- GANTZ:G 7
    ('e1a91bd7-8d0a-4e69-ba95-67b8f85e8970', '9781595823830'), -- GANTZ:G 8
    ('f5dbb993-9809-4783-9cae-40222f10f210', '9781595824523'), -- GANTZ:G 9
    ('1fd52894-4014-47f7-ba2f-0efb832ceb36', '9781595824592'), -- GANTZ:G 10
    ('ab9a33fb-a15b-4639-b9fe-59d66adf4980', '9781595825186'), -- GANTZ:G 11
    ('03ff2dd5-42df-48d2-bc1d-71640473c1ca', '9781595825261'), -- GANTZ:G 12
    ('4225af8f-1bca-4beb-a30c-497c3b741357', '9781595825872'), -- GANTZ:G 13
    ('036f55c3-2852-4168-bbf6-e02ca67a8a45', '9781595825988'), -- GANTZ:G 14
    ('cdebfcb8-a5b0-4c6e-a6b2-0d3337baedd0', '9781595826626'), -- GANTZ:G 15
    ('47963324-24de-4e7b-b2f2-7b27576d01cd', '9781595826633'), -- GANTZ:G 16
    ('5931f6f4-2bc4-4b88-ab95-ba4e6cca1081', '9781595826640'), -- GANTZ:G 17
    ('10d1f942-33c1-4ad0-97cb-53808b9b1aa5', '9781595827760'), -- GANTZ:G 18
    ('d4b51ec7-8f7d-420a-9e53-21527492970a', '9781595828132'), -- GANTZ:G 19
    ('8fd4ef4a-149a-4a6d-ae96-2cc686bc0d85', '9781595828460'), -- GANTZ:G 20
    ('7a9814e4-2cf6-4820-b2f5-72a97fad2936', '9781595828477'), -- GANTZ:G 21
    ('4a69d186-4086-4bda-bb44-918ffb307cc5', '9781595828484'), -- GANTZ:G 22
    ('7df45bb1-c936-4438-a1d5-b8b671b214a4', '9781595828491'), -- GANTZ:G 23
    ('c07865ea-0417-4c7c-b38a-c99ca00f6d1a', '9781595829078'), -- GANTZ:G 24
    ('1a9dde11-15ff-4495-9f51-3e43f69cef03', '9781595829085'), -- GANTZ:G 25
    ('7caecc86-28a7-4ccd-8584-c20bd88e409b', '9781616550486'), -- GANTZ:G 26
    ('57b09c0d-d9fe-4365-9dc8-d5eebf659970', '9781616550493'), -- GANTZ:G 27
    ('cdb657ca-871e-408b-b053-301a1005f6ff', '9781616550509'), -- GANTZ:G 28
    ('3616ded5-900d-4218-af63-3efe8c96f68b', '9781616551506'), -- GANTZ:G 29
    ('4db58ab4-98de-47dc-b6f8-b4a45f6fd54a', '9781616551513'), -- GANTZ:G 30
    ('840c5a89-bbac-474f-9afc-ea41c6944586', '9781616551520'), -- GANTZ:G 31
    ('d8d28554-ffde-4492-aa4c-a4ce3d9e0cef', '9781616554286'), -- GANTZ:G 32
    ('227bca8f-c86d-4ad7-ba26-e74fdb5486ad', '9781616554293'), -- GANTZ:G 33
    ('63beb03e-c037-4495-a7ae-18283bee8a7d', '9781616555733'), -- GANTZ:G 34
    ('355ee00f-ab97-40e4-9c52-80e7210fd53e', '9781616555863'), -- GANTZ:G 35
    ('004fb9b6-c18a-404a-8b3c-c2966b2ddb29', '9781616555870'), -- GANTZ:G 36
    ('30ab226c-e589-4c68-8139-4bca69345df9', '9781616555887'), -- GANTZ:G 37
    ('ce6ec50b-e127-4f3a-a983-c2cc1ec2353d', '9780811816847'), -- Garden Dreams 1
    ('5e020343-332d-4e82-8fdb-e8b0f808a414', '9781323236864'), -- Gente (named:Custom Edition) 1
    ('fe6dd724-ee83-4869-8d83-1b73b1121068', '9781323236864'), -- Gente 1
    ('1200eaa5-b3b7-47b6-9993-6cb564fb4aeb', '9781323236888'), -- Gente (named:Custom Edition) 2
    ('4ce9a3c3-7c7b-48c9-8d55-1156e5325f3b', '9780385080309'), -- Georgie 1
    ('144eab9d-82a8-40d7-bd1f-0938f6b8ec42', '9781519586919'), -- Gon 24
    ('0540d0d9-5774-4d08-9f72-208adb871afc', '9781539807278'), -- Gon 25
    ('0672ba3c-bf04-4df0-8902-2e046802d483', '9781979678339'), -- Gon 26
    ('5c25dd68-2b30-42ad-8ada-aae0d800b775', '9781790340187'), -- Gon 27
    ('e30ec508-9ca2-4c2e-9c0c-03073e66a185', '9781598167610'), -- Good Luck 1
    ('6867711c-25f4-43fe-9bc4-2161f8e86801', '9781598167627'), -- Good Luck 2
    ('0000012b-5346-41c4-89c0-aa1627074d55', '9781598167634'), -- Good Luck 3
    ('5acd24ed-c65b-4503-a679-1564da437a05', '9781598167641'), -- Good Luck 4
    ('219150b6-25df-4ab3-9156-73e1388578b3', '9781598167658'), -- Good Luck 5
    ('1c2d2570-7770-4196-8e35-020cb78db1ca', '9798990992757'), -- GREY 2
    ('18b6103c-23a9-4764-9241-89720d10271f', '9781626926608'), -- Grimgar of Fantasy and Ash 2
    ('98d27b83-934c-4559-a8be-6d07b93d0337', '9781626926622'), -- Grimgar of Fantasy and Ash 3
    ('a3142c19-d57d-4c43-974f-9fca259f7966', '9781626926837'), -- Grimgar of Fantasy and Ash 5
    ('6044742d-2d8c-4f78-827e-3fc3fbc006e6', '9781626927995'), -- Grimgar of Fantasy and Ash 6
    ('f0880806-1db1-432d-90eb-6cf2ad4a3dd4', '9781626928404'), -- Grimgar of Fantasy and Ash 7
    ('0bd35e98-9550-427f-aedd-a075a639afc8', '9781626929111'), -- Grimgar of Fantasy and Ash 8
    ('2e43e028-9300-4312-885e-3685fcdf5cd1', '9781642750874'), -- Grimgar of Fantasy and Ash 10
    ('4aa3f367-4c91-4a8b-87bf-f743d08aea08', '9781642757040'), -- Grimgar of Fantasy and Ash 11
    ('a8a907bd-ceec-4db3-bebf-b129e15563f7', '9781645052128'), -- Grimgar of Fantasy and Ash 12
    ('5978a73a-f3b2-4c82-8969-4228810519d3', '9781645053002'), -- Grimgar of Fantasy and Ash 13
    ('0f5b89cf-0e31-445a-b223-69e4dc9ec7a2', '9781645057697'), -- Grimgar of Fantasy and Ash 14
    ('c0f2f4d2-f5ab-4d55-b919-dca6a98cee01', '9781635297195'), -- H.P. Lovecraft's The Call of Cthulhu 1
    ('258fddd8-7105-40cc-82fb-ef125245fdb5', '9781981863228'), -- H.P. Lovecraft's The Haunter of the Dark 1
    ('2503b89a-1ef7-4853-b089-12b2729fe2e7', '9780844812618'), -- Hajime no Ippo: Fighting Spirit! 1
    ('c8e02ef7-ecc5-4421-a490-1b92b6c031ce', '9780437858788'), -- Hansel and Gretel 1
    ('ba5ac8b3-166d-408c-bda7-7ed66e07a956', '9781944751562'), -- Hanshin: Half-God 12
    ('74418bd0-f860-4c63-8cf5-aa6a533bf36d', '9780008607708'), -- Happy at Home 1
    ('7c86419d-90be-42eb-ba69-25e203fbffec', '9780030679506'), -- Helter Skelter: Fashion Unfriendly 1
    ('f07586b0-6729-489d-b873-7830c82ca176', '9780760382349'), -- Henshin 1
    ('e2eb793e-248e-4ed6-9bdd-0c75c62ac112', '9781785856839'), -- Heroes 1
    ('ecd13507-60f9-478e-9eef-af1b49ef8eca', '9781448990450'), -- HIDEOUT 1
    ('bd55f6c0-e511-49c0-b6c3-bff99d0ac99c', '9781975350086'), -- High School Prodigies Have It Easy Even in Another World! 7
    ('a861667f-ada1-4b7a-9577-1fe6c0c36c0d', '9780316334822'), -- High-School DxD - Asia & Koneko Himitsu no Keiyaku!? 1
    ('7bb71115-d026-4ad0-a62a-d36de68f3325', '9780440405399'), -- Himeyuka & Rozione’s Story 1
    ('e7668c1c-90b4-48d0-890b-ecffc7d50645', '9780735101753'), -- Hiro Mashima's Playground 1
    ('e3af46b2-5f3a-42b1-a2b0-cc80f00f6f33', '9781796214086'), -- I Don’t Know How to Love 1
    ('a290e52a-883b-4cb2-9d13-d9efaf17b18f', '9781524773380'), -- I Have a Secret 1
    ('37c7ee7d-f086-449a-aa91-b323488d1faf', '9781421582566'), -- Idol Dreams 1
    ('3065addb-bbd7-445e-b9cf-f7b0e0ac1a75', '9781421582573'), -- Idol Dreams 2
    ('9db176e0-2e03-46c2-9c71-aec2960ab2e0', '9781421588568'), -- Idol Dreams 3
    ('32aed2db-5c4c-4285-bb9c-74f356c8f8eb', '9781421595894'), -- Idol Dreams 4
    ('ce9e6815-35d3-480e-8093-5464964cc04e', '9781974700707'), -- Idol Dreams 5
    ('8ddf6b33-264b-4e94-8089-b2c66a8260b7', '9781974706648'), -- Idol Dreams 6
    ('0651f838-7338-4a34-90a7-5aed367060da', '9781974715435'), -- Idol Dreams 7
    ('d096a12a-e808-4f34-a5f8-85c40cc5bf93', '9781718353039'), -- If It's for My Daughter, I'd Even Defeat a Demon Lord 4
    ('01125e92-5bab-4f40-a98e-a0133bb20547', '9781718353046'), -- If It's for My Daughter, I'd Even Defeat a Demon Lord 5
    ('0df73066-0aaa-4a47-8cb6-7c5a893c6ddb', '9781718353053'), -- If It's for My Daughter, I'd Even Defeat a Demon Lord 6
    ('53b1d2bf-f1e9-4f39-9465-5c42d86d1d3d', '9781718353060'), -- If It's for My Daughter, I'd Even Defeat a Demon Lord 7
    ('fd46a111-9010-467f-8bd9-964d6c88d721', '9781718353077'), -- If It's for My Daughter, I'd Even Defeat a Demon Lord 8
    ('2c8ef1e3-0d45-451e-b1b3-2a21ff4a059c', '9781975354787'), -- Is it Wrong to Try to Pick Up Girls in a Dungeon? 12
    ('99151549-5c96-4485-af3d-1af075580cc1', '9781975328191'), -- Is it Wrong to Try to Pick Up Girls in a Dungeon? 13
    ('790e4c25-79a1-418d-9d6b-74e9d85791ab', '9781975385019'), -- Is it Wrong to Try to Pick Up Girls in a Dungeon? 14
    ('8539f44d-6895-4b62-8820-4f4f2ef554a9', '9781975316112'), -- Is it Wrong to Try to Pick Up Girls in a Dungeon? 15
    ('43c7f4d1-80c2-42b5-98a6-ae0588f8c293', '9781975333515'), -- Is it Wrong to Try to Pick Up Girls in a Dungeon? 16
    ('a7eb4051-dceb-4d5b-93ef-50a1635bdf66', '9780201870091'), -- Island 95
    ('80da87a7-df10-4e8c-a3e8-d9a0c045f6a8', '9781505654516'), -- Itaitashii Love 1
    ('64aa97a6-dff9-4d2f-a0f8-84acdeaa5541', '9781975382636'), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 4
    ('b4ee96d6-d7ea-4b4f-8d63-7424d7b1f35b', '9781975318352'), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 10
    ('450fbe8b-08e3-4069-add4-c40633197698', '9781975340551'), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 13
    ('8abc2ddf-9798-435c-9720-40d61ced6583', '9781006005244'), -- Jazz 5
    ('7365d094-d6cc-41d8-a668-5b9765a83d87', '9798881399320'), -- Jazz 6
    ('02221981-b6ce-427c-9e2f-9332e92f2d6b', '9781441171573'), -- Kafka 1
    ('932fe788-8350-405a-baeb-e0cf6d6e7cf0', '9781572972360'), -- Kamen Rider 1
    ('7c0d47be-b147-4502-b5c1-3d734e4e09c5', '9781572972377'), -- Kamen Rider 2
    ('bd02779b-c4b9-4b9c-a677-ffa5acc175a1', '9780312566692'), -- Karakuri 1
    ('9c12f496-880f-4667-82f5-c58266c5c341', '9781403342447'), -- Kinderbook 1
    ('d56c4367-442c-45c1-a2e6-e1cc2e9da0e9', '9798598914984'), -- Knights 2
    ('7306bf3d-6f1b-4aa6-8d7f-a347c14be8fb', '9781645057949'), -- Kuma Kuma Kuma Bear 4
    ('e5a5ff3a-384b-4dcd-ae7d-3f9c4e29719d', '9781525264658'), -- La Quinta Camera 1
    ('9c5c0732-12c7-4070-8a72-edc46e1b4441', '9781521915226'), -- Leviathan 3
    ('b52aeef4-2761-4248-9070-4fca98658f07', '9781967841011'), -- Light of My Life 1
    ('596265fa-9439-49eb-a824-34da9f18ec1d', '9781716756139'), -- Like Two Peas in a Pod 1
    ('ea9a501b-4555-4d9a-9fbb-bedebb7e7bbd', '9781490339979'), -- Lil' Leo 1
    ('2f9306c8-2284-4cab-8eaf-8df22c8c48c2', '9781985280236'), -- Links 1
    ('7ea4f2dc-8120-494b-87a3-a15711995386', '9781705234914'), -- Lion Hearts 1
    ('ae76ff51-14f7-4c16-bb73-38cc433b813c', '9781589637504'), -- Living Corpse 1
    ('4eac6212-b69f-4d69-8338-6e7346d7058e', '9780855722272'), -- Living for Tomorrow 1
    ('4299c4b9-f407-4043-a5a5-18f24ca2afca', '9780786128549'), -- Lost Boys 1
    ('9352f20a-5363-4cef-abf3-ac48162526e8', '9780062019073'), -- Love Potion 1
    ('11e5af88-94f8-4119-a5f3-4b6528627f63', '9781407066387'), -- LOVE, ETC. 1
    ('3e6397f0-173c-482a-8bf5-9b50327fb800', '9780316560108'), -- Magical Girl Raising Project 6
    ('e0ab02cf-7d0c-4b27-b4cc-09f4d1fba9ce', '9781099593031'), -- Match Made In Heaven 1
    ('e39c7bfc-9140-4612-b359-812b73df5ff5', '9781986352529'), -- Match Made In Heaven 2
    ('046227df-2e08-4dcf-b572-cc97e95845ac', '9781523446117'), -- Midday Moon 1
    ('694ca14e-083b-4fc0-bbfe-7f1ee3caa79a', '9781936976324'), -- Mijeong 1
    ('c9834f27-75e0-4466-8de6-67f81afdac0d', '9781550051049'), -- Mizu ga Kooru ni Naru Toki 1
    ('cc94fa40-a369-453e-af1b-8a5a4a598032', '9781945054358'), -- Mobile Suit Gundam Wing 2
    ('e442a910-7846-4af0-8eb1-c96068401d90', '9781945054365'), -- Mobile Suit Gundam Wing 3
    ('4f55fc89-2786-4b5e-88c7-edffceab3b61', '9781945054372'), -- Mobile Suit Gundam Wing 4
    ('661fb0f3-0531-4de1-a8f3-d6bb3c37d042', '9781945054389'), -- Mobile Suit Gundam Wing 5
    ('d5b9e7e2-6005-422f-9d9a-a945ffb05b0b', '9781947194076'), -- Mobile Suit Gundam Wing 7
    ('f384a58f-13f4-418c-bc1c-30a24916eaa0', '9781947194168'), -- Mobile Suit Gundam Wing 8
    ('8bc61496-95ef-491e-8dd9-68232a2a6d19', '9781947194229'), -- Mobile Suit Gundam Wing 9
    ('c8a625ab-c03a-49d5-9524-d90a4ad3375d', '9781947194274'), -- Mobile Suit Gundam Wing 10
    ('ce8263e0-81f2-48c9-8aa4-39e831fcee70', '9781947194496'), -- Mobile Suit Gundam Wing 11
    ('44f09574-93a5-4890-835e-63459758fea4', '9781947194502'), -- Mobile Suit Gundam Wing 12
    ('fcf95ad5-c726-48d3-b864-9b7346671651', '9781947194656'), -- Mobile Suit Gundam Wing 13
    ('72fb5f91-32d8-4e68-bd7b-bafd594b1ef1', '9781947194793'), -- Mobile Suit Gundam Wing 14
    ('8c1d32fa-bcc2-4b52-ae36-407180243ea9', '9781425046903'), -- Mohicans Zoku no Saigo (named:EasyRead Edition) 1
    ('2533b779-2d28-4123-950f-cfab84511d00', '9781425047184'), -- Mohicans Zoku no Saigo 2
    ('0dab7db8-92ac-4258-9872-7dec5604810b', '9781425047184'), -- Mohicans Zoku no Saigo (named:EasyRead Edition) 2
    ('b1b65b7e-af21-4a71-8c47-26b55c1975c6', '9781425048945'), -- Mohicans Zoku no Saigo 1
    ('ed1195de-86bc-4e5a-b079-0b906a46052a', '9780399184512'), -- Moms 1
    ('8749d511-503e-474c-8903-42114a48d91e', '9780141314310'), -- Monsters, Inc. 1
    ('cf2cbb20-e567-4da7-8954-c73fc6872d7d', '9781838741259'), -- Mr. Cactus 1
    ('909bacaa-672b-414a-ac3d-5baa1e67457a', '9781685795719'), -- Mushoku Tensei: Jobless Reincarnation 25
    ('59a458d0-e051-42f4-8ec0-154ea1ac07f6', '9798888434352'), -- Mushoku Tensei: Jobless Reincarnation 26
    ('ce956cfc-4c9c-4a93-841f-71eb86ce4ba7', '9781718366633'), -- My Next Life as a Villainess: All Routes Lead to Doom! 4
    ('39be84c5-e58d-46a9-a732-703cff0c14eb', '9781718366640'), -- My Next Life as a Villainess: All Routes Lead to Doom! 5
    ('e7b2de21-003b-4570-adc3-d7c99e499163', '9781718366671'), -- My Next Life as a Villainess: All Routes Lead to Doom! 8
    ('172af1a9-e6a9-4670-bc78-4c6550b471ea', '9781718366688'), -- My Next Life as a Villainess: All Routes Lead to Doom! 9
    ('4108097e-d60f-46e5-9811-7d6fbdc006fe', '9781718366695'), -- My Next Life as a Villainess: All Routes Lead to Doom! 10
    ('0ca7b61d-7f9c-4d40-8001-f30a12257873', '9781718366701'), -- My Next Life as a Villainess: All Routes Lead to Doom! 11
    ('b83a0a54-696b-4c38-82a2-16d01fe850d1', '9780998620824'), -- Mysterious Love 2
    ('e56b64eb-0a7e-4c3f-ba44-248f7111def8', '9780099506546'), -- Negima!? Neo: Magister Negi Magi 3
    ('207e13e5-b6a0-4fdd-97ea-6f6bbc8fb642', '9780099505006'), -- Negima!? Neo: Magister Negi Magi 4
    ('6386445e-4dfb-4d1c-a667-4137dd73273c', '9780345477859'), -- Negima!? Neo: Magister Negi Magi 5
    ('ff9e539d-5d4d-4e04-b58c-66ff4cdeb90c', '9780345465405'), -- Negima!? Neo: Magister Negi Magi 8
    ('7c214df4-4c2a-4d10-8fb0-4dc7e8b0d596', '9780345482730'), -- Negima!? Neo: Magister Negi Magi 9
    ('5de774c4-18ed-4cac-9fc2-a3aa4d8b6965', '9781612621111'), -- Negima!? Neo: Magister Negi Magi 10
    ('bfe96a23-8414-4aa4-a8b7-3c337e494b20', '9781612621128'), -- Negima!? Neo: Magister Negi Magi 11
    ('c32b3a65-6a0d-4173-ad52-8d8ba628ca69', '9780345494634'), -- Negima!? Neo: Magister Negi Magi 12
    ('b844a279-5ff2-4882-913d-5932bb6a7eb1', '9780345495051'), -- Negima!? Neo: Magister Negi Magi 13
    ('a0342093-3ea2-456d-b3eb-f14440948bc3', '9780099506676'), -- Negima!? Neo: Magister Negi Magi 14
    ('18585b79-7243-47bd-bebd-76dc1faf5779', '9780345496157'), -- Negima!? Neo: Magister Negi Magi 15
    ('4c3ecc04-9aca-432c-bd01-3a0104baa0c6', '9780345499240'), -- Negima!? Neo: Magister Negi Magi 16
    ('78c5c8c8-454f-4995-a8d9-e8131460b5e5', '9780345501394'), -- Negima!? Neo: Magister Negi Magi 17
    ('566fa7c5-0497-4a8c-a4fc-da5a8827b5db', '9780345502025'), -- Negima!? Neo: Magister Negi Magi 18
    ('9fe1f346-a110-493c-8186-494fc95bb6aa', '9781612623009'), -- Negima!? Neo: Magister Negi Magi 19
    ('953a3523-fd24-48ee-9193-a5781061cedc', '9780345505279'), -- Negima!? Neo: Magister Negi Magi 20
    ('424d3676-9969-4819-9aac-47c19ab569cc', '9780345505286'), -- Negima!? Neo: Magister Negi Magi 21
    ('4a91c739-f0db-4c35-bbd9-05e372ec647f', '9780345510303'), -- Negima!? Neo: Magister Negi Magi 22
    ('95fd2431-ec81-42cd-857f-1342e727830a', '9780345514264'), -- Negima!? Neo: Magister Negi Magi 23
    ('3d90c9f2-837f-4f57-b9a0-d793033f31b8', '9780345514271'), -- Negima!? Neo: Magister Negi Magi 24
    ('014ffc38-267d-428a-b5f3-47d26721173f', '9780345518828'), -- Negima!? Neo: Magister Negi Magi 25
    ('cccd1c46-58d6-4c54-96af-92eb7d0d8ebf', '9781612623061'), -- Negima!? Neo: Magister Negi Magi 26
    ('cd654d49-15ea-44b8-bd2e-a1f0c40d05ca', '9780345521590'), -- Negima!? Neo: Magister Negi Magi 27
    ('5d35e6b7-8fdd-45c2-a450-836ccc1ecf12', '9780345521606'), -- Negima!? Neo: Magister Negi Magi 28
    ('2f863867-ee17-4697-818f-4f873c758b56', '9781935429562'), -- Negima!? Neo: Magister Negi Magi 29
    ('45db053c-94a1-4869-afbe-795a554411f7', '9781935429579'), -- Negima!? Neo: Magister Negi Magi 30
    ('5cf63eb7-468b-459f-b20d-e4756bf550d6', '9781935429586'), -- Negima!? Neo: Magister Negi Magi 31
    ('a6b55cde-5a28-4a95-9ad0-8fc3197eca16', '9781935429593'), -- Negima!? Neo: Magister Negi Magi 32
    ('c8c31f23-403c-43de-b299-3420f32a9467', '9781612621159'), -- Negima!? Neo: Magister Negi Magi 33
    ('0d5826f6-5ff0-41fa-a7b5-40583cb54c82', '9781612621166'), -- Negima!? Neo: Magister Negi Magi 34
    ('aaddddf1-c856-4bd7-8cf1-95cb0b94e87e', '9781612621203'), -- Negima!? Neo: Magister Negi Magi 35
    ('bc032c78-2530-499d-be95-fe5f11ef9ab2', '9781612622392'), -- Negima!? Neo: Magister Negi Magi 36
    ('ac5d6e55-709d-4f12-8531-578780cdce3d', '9781612622712'), -- Negima!? Neo: Magister Negi Magi 37
    ('a51e7406-1e58-4c4d-aacc-55a6106b6857', '9781612622439'), -- Negima!? Neo: Magister Negi Magi 38
    ('b993636a-972a-4cc1-9168-88f6abab4bda', '9781499155181'), -- Netsujou 1
    ('8ff59f3b-5877-4947-bc4a-19680eddea13', '9781413484779'), -- Netsujou 3
    ('d6eb3f3c-0907-49ef-a444-9f39667cbfc2', '9781566995894'), -- New Beginnings 1
    ('2b7b3e8d-1e84-46e5-b6ad-f6fb098d4a49', '9798362830335'), -- New Game! 89
    ('be264e66-f821-4e74-85b6-a599e2134f3e', '9798364253132'), -- New Game! 103
    ('fab95753-03c2-462a-8374-8df230d381b6', '9798364257512'), -- New Game! 104
    ('4dae62e9-7be6-4d96-9d70-06000ce81ecf', '9781569716663'), -- Nibelung no Yubiwa 1
    ('d4fd551e-fcd0-4e08-bbbc-cb2cbc01019d', '9781569717349'), -- Nibelung no Yubiwa 2
    ('e982c21b-5e76-4758-b56c-4797d81ce0b4', '9780316385190'), -- No Game, No Life 3
    ('da1db530-f131-4eea-897b-c17f69673f1d', '9780316385213'), -- No Game, No Life 4
    ('23067ad3-d24c-46f1-87e3-aed2f6943b08', '9781607061786'), -- Olympos 1
    ('d9301751-49d1-4edc-899a-a0db85fff628', '9780091441616'), -- Opus 1
    ('e8b46e55-83d0-476c-8717-937c2554bc87', '9781006820151'), -- Opus 2
    ('4d71500e-e4b0-43ed-9487-4cd363ce8582', '9781708583132'), -- Opus 3
    ('48930c83-0813-4edd-97b8-fa3b84b37dc0', '9780725600501'), -- Opus 4
    ('d3e7f578-09ba-4f35-8c1c-ce70d9e39f1c', '9781770530188'), -- Opus 5
    ('8622a13a-fa22-44e9-8bf1-d959daf09bc6', '9780930698126'), -- Opus 12
    ('85ff6ce5-d4ba-43d7-84cd-acead883a477', '9781020506833'), -- Orion 1
    ('832308f8-9615-4a53-b3b3-2527e939cc15', '9780345479136'), -- Othello 1
    ('f326b66c-f4eb-47ff-8daf-9389e8af6c71', '9780345479488'), -- Othello 2
    ('549e6f13-6bef-4d42-9778-46c5f533d148', '9780345479983'), -- Othello 3
    ('1f759464-f92b-40be-941d-5a7ff57eb7df', '9780099506683'), -- Othello 4
    ('fedb6fa0-8862-45b6-846f-f742a96ee7b0', '9780099506454'), -- Othello 5
    ('a039efc3-f4c3-4e4c-b63d-f459f0fc8b4f', '9780718197896'), -- Outdoors 1
    ('7aa51b61-2b79-4af9-a938-cdb682f0e48d', '9780837130170'), -- Panorama of Hell 1
    ('06571944-23d4-4eae-961f-7669d8a6bcdd', '9781456517731'), -- Peacock King (named:Trilogy Zero Edition) 1
    ('486419d4-0661-4f28-a5f7-32f1a9532ca4', '9781421558943'), -- Pokémon Adventures: Black & White 10
    ('8bbe9d47-c168-43b2-9c8c-08a8dca279c7', '9781480602939'), -- Pokémon Adventures: Black & White 11
    ('0a70c638-60e0-4433-ae0f-cd62f5e9f07d', '9781421558967'), -- Pokémon Adventures: Black & White 12
    ('c601ad40-3ef6-4b06-bd90-b8c5763d30bc', '9781484416303'), -- Pokémon Adventures: Black & White 13
    ('78c6cae0-fff9-4191-8d9f-b44bdea83467', '9781421567662'), -- Pokémon Adventures: Black & White 14
    ('dcee0067-1820-4afd-adb7-4b3f226d7129', '9781421567679'), -- Pokémon Adventures: Black & White 15
    ('82406d6a-418c-42f3-ad85-59073a4ee6cd', '9781421567686'), -- Pokémon Adventures: Black & White 16
    ('1b066b9e-5ac3-47dd-82bb-f6ddc5ff7da8', '9781484434789'), -- Pokémon Adventures: Black & White 17
    ('e353c0a3-e598-451a-a4fd-2399fb3611e8', '9781421576022'), -- Pokémon Adventures: Black & White 18
    ('ffd9806e-32ee-4ced-9dbb-76338d53a4ca', '9781484443248'), -- Pokémon Adventures: Black & White 19
    ('fa8394d0-2825-4c4d-ba56-d20de5320827', '9780761553823'), -- Pokémon Mystery Dungeon: Ginji's Rescue Team 1
    ('fe9ba11b-62a4-4ffc-98cc-38a12f4f8c10', '9780545009935'), -- Pokémon Ranger and the Temple of the Sea 1
    ('89cb01c3-b9a5-49d8-af9b-c0034ec0b62f', '9781534613553'), -- Priceless Honey 1
    ('c2502b4a-a8e3-42f9-a592-ff3cef7ad0f3', '9781536939521'), -- Priceless Honey 2
    ('2be0580e-02c7-4b8d-aa24-33e22a90db16', '9781539424314'), -- Priceless Honey 3
    ('ac5d1d25-70ca-4e5a-8769-51e30756e1a9', '9781541103849'), -- Priceless Honey 4
    ('ac7f926c-a79a-416b-b4c9-077404fb9610', '9781543066937'), -- Priceless Honey 5
    ('f818f578-c3cb-4d6f-a747-d34a09ae2fd9', '9798486919299'), -- Prophecy 2
    ('7d07e336-1992-4849-85dc-89c3e813f6c1', '9781506722252'), -- Psycho-Pass: Inspector Shinya Kogami 3
    ('86a1e3a6-7ab8-44ee-8646-19e521310581', '9798696458533'), -- Puppy Love 1
    ('83d6a554-8ace-40f2-9631-e00276a08ad5', '9781890350093'), -- Reality 1
    ('2c3633d6-24de-422a-ae71-8cbba7ea0f6b', '9781076988966'), -- Red Angel 42
    ('05d84eef-bab4-4161-b7b7-b82cabdeb3b9', '9780333322581'), -- Red Flowers 1
    ('a949ad46-f5e1-44e7-a73f-117ac5a89ab7', '9780553040654'), -- Red Snow 1
    ('d65e70a3-30ac-45f2-9fec-5995765ba045', '9781637155110'), -- Remina 2
    ('8c9fe078-55e3-4362-8164-e7d1204917b1', '9781637156353'), -- Remina 3
    ('6480d3b6-8d07-43af-8a40-ed0b5c95f52f', '9781435755314'), -- Reptilia 1
    ('cedc06bd-ca1a-425a-867c-65b2b6a13575', '9781435755581'), -- Reptilia 2
    ('e0e6b7d9-ff94-4558-8e5c-3d147cfe5367', '9781616550035'), -- Reset 1
    ('50530db2-70ff-4a0e-bd9f-baef23ea6ac3', '9798985592580'), -- Restart 51
    ('36b644ab-9e15-429f-a71e-a421e50b140c', '9780451043771'), -- River's Edge 1
    ('4c0b99d2-9c3c-4a45-a51b-6f0e5a1b9482', '9780865928459'), -- Saber Tiger 1
    ('2d5fc272-0e35-466d-9f13-5a0a9618e52c', '9780374253677'), -- Sakuran 1
    ('426e5e90-8219-4667-bc04-5cb17f8629d5', '9780545758024'), -- Same Difference 1
    ('fa1ddac0-f6a1-4bd6-9937-3e773bdfafb2', '9781016531146'), -- Sanctuary 1
    ('f2fbf276-da46-4ab2-8878-d4ffab5beaea', '9781592961580'), -- Say Please 1
    ('a6819496-0fea-4104-94f2-1f0400909751', '9780333466636'), -- Second Hand Love 1
    ('8c8a0f7f-bba5-4cd6-8dd9-45a90b21cede', '9781975393687'), -- Secrets of the Silent Witch 5
    ('46507938-d259-45aa-96cf-7cc4b24a72e1', '9780253219053'), -- Seduce Me After The Show 1
    ('a74b3f9d-f341-4da2-8e21-a357217b5f72', '9781075518577'), -- Sekiro Side Story: Hanbei the Undying 1
    ('410eacbf-ddbb-4fc2-ac01-c4e1791bb3d1', '9798885279062'), -- Sensor 1
    ('9e36512e-7010-49a9-8870-8c57c43f6fab', '9781648274237'), -- She Professed Herself Pupil of the Wise Man 1
    ('0f034ded-c771-458b-913f-a766738987e9', '9781638581376'), -- She Professed Herself Pupil of the Wise Man 5
    ('1c3588ed-eb97-4924-a7ca-8db396981fe1', '9781681772714'), -- Sherlock 2
    ('1be98cb3-caa8-4f72-bc68-88c0e0a64dcf', '9781568520360'), -- Shigeru Mizuki’s Hitler 1
    ('5eb39e44-8969-46b8-b5c7-0f771343284c', '9780070420205'), -- Short Cuts 3
    ('ae3a320e-25ac-4d48-a0b5-fb74dae9c9ce', '9781849671163'), -- Sky Hawk 1
    ('dc150dde-92ac-42a3-b2ae-1a08944614ba', '9780061725272'), -- Sleepless Nights 1
    ('a88e4b4e-3ff5-4e9e-a9db-be4d39a3098d', '9781523428182'), -- Sora kara Furumono 1
    ('7dc40e49-fa81-4600-baa1-f0ab539c8330', '9781760784997'), -- Soulmate 1
    ('4bbce3d5-63e2-4b9d-bc6d-9a35ef15406b', '9781843911173'), -- Spell 1
    ('6a356ebb-7cb0-4ee5-b251-2f947eae78e4', '9780060571368'), -- Spider-Man: The Manga 2
    ('04f29062-e441-4953-a922-8e42683251c1', '9780060837198'), -- Spider-Man: The Manga 3
    ('5dbcb604-7f34-4d91-baf0-6996d000008f', '9780582427372'), -- Spiral 1
    ('a386ed25-50f5-4a4a-845f-0750a8c759a8', '9781841153070'), -- SS 1
    ('eb564545-1df2-4868-8add-953e959efd93', '9781612422954'), -- Star Wars: The Empire Strikes Back 18
    ('ecfcba6f-1398-4bf2-802f-2c81de5e5d4d', '9781529157598'), -- Star Wars: Visions: The Manga Anthology 1
    ('73d17cbf-84d3-4330-acfd-b57054a8b31b', '9780671493172'), -- Stay Gold -Love Lesson A to Z- 1
    ('128ef5af-8806-4d31-84f6-3606145f2bbb', '9780972621311'), -- Stolen Heart 1
    ('8213f5c6-eab1-444f-b57f-cd8af13ce413', '9781455876129'), -- Stranger: A Western BL 1
    ('ba29409f-bbff-4c49-bdeb-49973b1272d0', '9780744002164'), -- Street Fighter ALPHA 3
    ('95d3db57-2268-4c1c-8072-ed478243699d', '9780316442121'), -- Strike the Blood 10
    ('338266fe-8d7b-43dd-a905-c46bfca71b7b', '9780316442145'), -- Strike the Blood 11
    ('e10a8713-62e8-4b6a-87db-69769681b85c', '9781975384838'), -- Strike the Blood 13
    ('fb08685d-a103-45e7-9d18-41b396456607', '9781975332662'), -- Strike the Blood 18
    ('924bebfd-37a9-4ed4-958a-6ac8df1b21c7', '9781035410132'), -- Suburban Hell 1
    ('2969090d-fd86-4055-b051-dc9764ae3c7a', '9781281988614'), -- Suna no Tsurugi 1
    ('060274cc-95f4-47f8-987e-19b4e3943ac9', '9780916211745'), -- Super Dimensional Fortress Macross II 1
    ('5f4306e5-bd43-472e-b0e1-183f21b1bd34', '9781800944121'), -- Te wo Nobashitara, Tsubasa 1
    ('8f19fcdc-158f-487b-86e2-4095c616f281', '9781613774137'), -- Terror of Godzilla 1
    ('a3fbc609-bd2b-49f6-8046-938ac5c8391b', '9781613775844'), -- Terror of Godzilla 2
    ('840b4fc9-2b2c-4811-b53b-224f37509470', '9780788834028'), -- The Age of the Flying Boat 1
    ('38c2c206-3f2b-4396-a52e-0331fd66811f', '9781975385514'), -- The Alchemist Who Survived Now Dreams of a Quiet City Life 1
    ('91a32569-8801-407c-933d-bb2d0bed1cbb', '9781441117168'), -- The Art of Loving 1
    ('d1819ff6-f6cd-4293-998b-661ad23e5903', '9781656281517'), -- THE BREAKER 1
    ('43ddc109-b5db-4004-82cd-a03bac5cc799', '9781521041147'), -- The Collection 1
    ('fcf5d3ed-7b58-4525-8104-8b3e11f0ad7e', '9780810930308'), -- The Color of Love 1
    ('54ef9464-99b8-4425-917b-978e4096dcf4', '9781439222805'), -- The Conditions of Paradise 1
    ('830b6a29-1f50-46cc-9dab-e8c5a4260a88', '9781545600320'), -- The Conditions of Paradise: Azure Dreams 1
    ('eea969a6-5d68-4549-8f36-7b856648f7e5', '9781089744405'), -- The Conditions of Paradise: Our First Time 1
    ('13b6188a-ba18-4383-b136-f00563e5224c', '9781361583913'), -- The Count Of Monte Cristo 1
    ('f92f801f-289a-4c0e-9ea1-6d9ce42ccf3e', '9781361580684'), -- The Count Of Monte Cristo 4
    ('f6c12848-90f6-422f-a78e-aa3682eb3e85', '9781361581728'), -- The Count Of Monte Cristo 5
    ('e8085983-20fb-4e6e-92f1-6866619ed6bb', '9780805042474'), -- The Crater 1
    ('5ebc00e6-0338-497e-b251-efa1d1ecc79d', '9781975368975'), -- The Detective is Already Dead 6
    ('fe09dc88-f68c-43c2-86e1-3ee5e9104462', '9798885600378'), -- The Do-Over Damsel Conquers the Dragon Emperor 1
    ('a1cf984f-6653-46f8-984a-2d3504968364', '9798885600392'), -- The Do-Over Damsel Conquers the Dragon Emperor 2
    ('7167b48c-fc10-4601-82a6-de779e81c795', '9781975363918'), -- The Ephemeral Scenes of Setsuna’s Journey 3
    ('00934fa4-0e5e-451d-a303-ddd42a7b6452', '9798855410518'), -- The Ephemeral Scenes of Setsuna’s Journey 5
    ('7ae92658-02dc-460d-9ba1-b877e60300ca', '9781720175766'), -- The Final Strike 5
    ('9fec05aa-2206-4468-867b-89e15a52adee', '9781421501567'), -- The Ghost in the Shell 2
    ('ed021e41-d6dd-4c67-a190-e66823df5820', '9781595820723'), -- The Ghost in the Shell 1.5: Human-Error Processor 1
    ('5d23c4f2-405d-416d-8ad3-c6609ef738f9', '9781595820723'), -- The Ghost in the Shell 2: Man-Machine Interface 1
    ('e80e1f07-55cc-434e-9391-0c1e08277118', '9781846881343'), -- The Girl Who Leapt Through Time 1
    ('83f860d8-15bb-4033-8006-e9bc744f6705', '9781448103232'), -- The Innocent 1
    ('55ca3fb2-e808-4198-b699-a3ccb37be550', '9781975326272'), -- The Isolator 4
    ('9f5173e6-8163-4cde-81e2-69e58fc35ef8', '9781559582049'), -- The Legend of Zelda: A Link to the Past 1
    ('0e5a8f25-8916-4941-924d-392dfaeb6793', '9781299776524'), -- The Monkey King 1
    ('08924820-ae04-48bb-a85e-956f8cf6cf1b', '9781299757462'), -- The Monkey King 2
    ('5562d6ff-5b8e-4647-9930-df84820216ff', '9781299772229'), -- The Monkey King 3
    ('2755e14b-d4ed-4a3c-8734-7b0bf2a824bb', '9781299772120'), -- The Monkey King 6
    ('a1d44388-4053-4ab9-b0b4-fff86fb475c5', '9781299778214'), -- The Monkey King 7
    ('382af406-b30f-434b-9725-a876f64ba7c4', '9781299771383'), -- The Monkey King 9
    ('dd840c55-84b3-4655-b2b5-a1cdf99036fc', '9781299771796'), -- The Monkey King 10
    ('a1bcf3c6-1318-484e-bb57-e60636a6139b', '9781299776753'), -- The Monkey King 11
    ('c53405a1-8928-44f2-9291-71674177b599', '9781299771284'), -- The Monkey King 12
    ('c406012a-31c3-417d-bda0-d7b6c6f47451', '9781299778320'), -- The Monkey King 14
    ('edba698b-23e6-4ee2-9070-4685322d9375', '9781299758438'), -- The Monkey King 15
    ('aca5dbd7-80b1-42f2-8baf-85026cdd149c', '9781299775213'), -- The Monkey King 16
    ('3fbec2f6-0b1b-49a4-ab15-0e505beccd42', '9781299778337'), -- The Monkey King 17
    ('41afd8e4-33c9-4925-bc29-76a6b1c8918d', '9781299778405'), -- The Monkey King 20
    ('a3248ec9-ed38-4ca0-b27a-2085e26512a9', '9781577485384'), -- The One I Love 1
    ('91a15b6b-ede8-49c3-8383-364fc1ce33b5', '9781602853300'), -- The Outsider 1
    ('351cd6c3-d64d-4b6d-ae81-92714ab67f3a', '9781631854231'), -- The Pits of Hell 1
    ('d7fa829d-4c85-4ead-9990-85dcaf61552b', '9781975352875'), -- The Princess of Convenient Plot Devices 2
    ('98e475ac-e626-4941-8d9c-b7d05c146fee', '9781948838238'), -- The Ride-On King 1
    ('820e6604-96e8-49b1-85df-97a04dde1742', '9781569716663'), -- The Ring of The Nibelung 1
    ('0f1a75ba-a601-42a6-be6f-42f25b2a0659', '9781569717349'), -- The Ring of The Nibelung 2
    ('7d5988eb-a725-424b-9be2-2fbaeadae178', '9781724462497'), -- The Scent of Spring 1
    ('72c17401-8d59-43e4-b76d-c3d4ebbbc746', '9781682152393'), -- The Shadowman 1
    ('f8408fbf-78ac-43cb-b293-b3eed5510371', '9781456761738'), -- The Storm Fairy 1
    ('f820b034-d46a-4f8d-93c0-3032b048a42c', '9780393087475'), -- The Swamp 1
    ('57348822-dac0-4da6-ab3f-3153dd6b7b8f', '9781718357532'), -- The Unwanted Undead Adventurer 14
    ('dd1c3028-2151-44db-8344-6c9cc8ff6b98', '9780944806074'), -- The Walking Man 1
    ('5e9d1bf9-e752-4a4d-be63-d0452cfdbd14', '9781718320444'), -- The White Cat's Revenge as Plotted from the Dragon King's Lap 6
    ('79cb6328-9adf-4301-b9ee-8bef27da47dc', '9781519038562'), -- The Wize Wize Beasts of the Wizarding Wizdoms 1
    ('d82b62d7-5601-4a74-b149-299d79f8c0c3', '9798986076010'), -- The World's End 1
    ('9f3929f4-f4e1-4286-8c0f-428fcb118edc', '9781975367220'), -- The World's Finest Assassin Gets Reincarnated in Another World as an Aristocrat 7
    ('275ad6d1-8ae3-4c01-9e8a-32d01b134d56', '9798902090694'), -- There's No Freaking Way I'll be Your Lover! Unless... 9
    ('7c81223f-d15e-439f-810d-94f744e8be44', '9781602472471'), -- Thirsty for Love 1
    ('5c51f504-ff25-4641-b178-8fc7ef1b8fe9', '9781975314217'), -- Three Days of Happiness 1
    ('fc534c3d-7046-45d7-a897-a60011b1f02a', '9781595966476'), -- Three Wishes 1
    ('00f6500f-cde9-4bd6-b892-8c688a80dea2', '9798985667035'), -- Tied to You 2
    ('622fcceb-dbbe-4a72-9235-4560c5f95240', '9780739127674'), -- Tono Monogatari 1
    ('3e733203-d20d-4bb4-b6a8-e44d133f037c', '9781975304706'), -- Torture Princess: Fremd Torturchen 1
    ('59185c56-4e4e-4cd5-aa26-e0b595833b8d', '9781975321840'), -- Torture Princess: Fremd Torturchen 7
    ('f7da3d13-40dd-49ab-9523-e3ef1e78c4a8', '9780749742973'), -- Toy Story (KOSHITA Tetsuhiro) 1
    ('0ce234a1-4536-4e77-ad66-fb2a23584c8d', '9780141307473'), -- Toy Story (KOSHITA Tetsuhiro) 2
    ('9e33a2fc-bf42-4951-a50f-56efe5abc04b', '9781408288672'), -- Toy Story (KOSHITA Tetsuhiro) 3
    ('4fe0f86f-a005-4e15-8a8c-894524ec818d', '9780736439985'), -- Toy Story (KOSHITA Tetsuhiro) 4
    ('6d687d6b-f394-401c-bb9f-ef5cfa71a14c', '9781933664057'), -- Treasure 1
    ('30e14e4c-fcf1-46db-a1fa-064bb21b2465', '9780958270953'), -- Two of Hearts 1
    ('ebf0c01a-9a24-4f0e-a0e0-44158cf2abc6', '9781405909228'), -- Umeku Haisuikan 1
    ('3446d820-e493-4468-9a63-502fc7470849', '9781959727644'), -- Until the Full Moon 2
    ('c61157e6-95b0-4dd3-9256-8477e3b8ae8b', '9781595821096'), -- Vampire Hunter D 9
    ('7d5c2861-8cee-4ab3-9659-9563f4234d9f', '9781595825728'), -- Vampire Hunter D 17
    ('f77f6788-022f-4aa9-9f95-6cf28ef3ae98', '9781616554378'), -- Vampire Hunter D 21
    ('4a088bad-a860-440e-b0d7-19049bcad9aa', '9781630081447'), -- Vampire Hunter D 22
    ('8ef0d13e-3f7d-4321-8375-2ef7bd11211f', '9781616557065'), -- Vampire Hunter D 23
    ('0e808d6f-2ca3-4ebb-8658-067381127c80', '9781616557898'), -- Vampire Hunter D 24
    ('e8048633-53e6-490f-a302-0e5594a18b8e', '9781506701639'), -- Vampire Hunter D 25
    ('8ca1f8f3-3636-4b0a-aff6-3e333b11f04f', '9781506701998'), -- Vampire Hunter D 26
    ('e054d73e-099a-4a7d-9cf0-1ff42ed09ce9', '9781506709277'), -- Vampire Hunter D 27
    ('b1b6e5df-baa2-406c-8ba5-ff215a8096c8', '9781506714295'), -- Vampire Hunter D 28
    ('e1b28969-3a30-4597-8c91-9cc12e2cb975', '9781506716299'), -- Vampire Hunter D 29
    ('a09dd570-a39f-4f15-8dc4-d9942cf0385d', '9781506720791'), -- Vampire Hunter D 30
    ('2bc8a3eb-9f24-4063-a516-f47ce2d6d1b8', '9781320909815'), -- Version 1
    ('c7e846b0-ea75-456f-999a-a9959b331460', '9781841499215'), -- Version 43
    ('0930c678-d6cf-48d5-8da6-b25fcd7a5025', '9780853840756'), -- Voices in the Dark 1
    ('d4cbe287-6470-4fc6-821b-904b57d9d523', '9780545086257'), -- WALL-E 1
    ('52608787-0630-4530-bf5f-6faff0366604', '9798536186015'), -- Watashi no E Nikki 1
    ('cc20391f-da4f-4018-a45c-0a9354062415', '9780714415666'), -- What a Wonderful World! 3
    ('3bbbc7b4-01cb-4a62-8429-cd21abd1ff7b', '9781869890506'), -- Wild Com. 1
    ('f937fc5b-8fa5-4da9-a66f-1255249a478d', '9780143025856'), -- Wild Honey 1
    ('a33c8966-66cb-4d40-8ac5-013e93fea988', '9798855418781'), -- Witches Can’t Be Collared 2
    ('fbf42901-a53a-42df-ab2f-24228ef454bb', '9781975340438'), -- Wolf & Parchment 6
    ('b0c1c3bd-7b11-4a16-959e-5f206f5a741a', '9781646102174'), -- Wolf Pack 1
    ('5a3c8937-e5ab-4857-a142-574dd6ab35dd', '9781900073202'), -- WORLD'S END 1
    ('8f1325cf-5b84-45db-9656-bfad7a5757f7', '9780762448616'), -- Yuuki o Dashite 1
    ('0727b4ef-bbc9-4199-ae62-3b957f7a3d79', '9781621154969'), -- Vampire Hunter D 10
    ('ad9017d8-b247-41d2-a273-333fe7cbae2d', '9781621154976'), -- Vampire Hunter D 11
    ('fab5cbf1-2724-40e1-91f9-f0aa1b6a9231', '9781621154983'), -- Vampire Hunter D 12
    ('aab1ba09-9343-46f1-a303-9381da81bed8', '9781621154990'), -- Vampire Hunter D 13
    ('512f4edc-0e4d-417c-a62a-d2ab60eb0941', '9781621155003'), -- Vampire Hunter D 14
    ('b90cf506-b95b-4c0f-9ce1-950134b475df', '9781621155027'), -- Vampire Hunter D 16
    ('0c687501-b83d-466d-ab07-99644df1ca9d', '9781621156765'), -- Vampire Hunter D 19
    ('88d121e4-7ed7-40f4-bec4-de718e72f83d', '9781621157724') -- Vampire Hunter D 20
;

-- 1. 544 wrong ones. Noted first, while the volumes still say what they were.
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

-- Vampire Hunter D: the manga has 8 volumes; every later one was a novel.
delete from public.volumes v using public.series s
where s.id = v.series_id and s.title_display = 'Vampire Hunter D' and v.edition = 'standard' and v.number > 8
  and v.isbn is null and v.source is distinct from 'manual'
  and not exists (select 1 from public.user_volumes u where u.volume_id = v.id);

-- 2. Right ones the check can't confirm by itself (pen names, other spellings of a title).
with book (id, isbn) as (
  values
    ('87d93177-1e56-494e-96dd-b77704d9b137'::uuid, '9781646515622'), -- 10 DANCE 8
    ('4b3c1f70-7d01-4f25-8fc2-b876e6f4f467', '9781626921771'), -- 12 Beast 1
    ('22b140c0-2071-481c-8fd2-ef1843f00a08', '9781626921788'), -- 12 Beast 2
    ('e79d246d-d663-4973-822b-ae6feb51718c', '9781626922617'), -- 12 Beast 3
    ('e33ce96f-e44a-4b66-88e3-7133eac8607f', '9781626923126'), -- 12 Beast 4
    ('3a1b8835-dd0c-4f6b-b164-69d176e9e433', '9781626924451'), -- 12 Beast 5
    ('b03d8f44-4035-40dd-a84d-cf8b627355fc', '9781626928008'), -- 12 Beast 6
    ('dae61721-636d-4767-b076-e131c8146770', '9781642750102'), -- 12 Beast 7
    ('4dc8e73e-3b5d-45bf-b56d-d38439cbb44e', '9798993347646'), -- A Gatherer's Adventure in Isekai 2
    ('59cd5d0a-9fbc-4d2e-96c2-801b8ae63db5', '9798993347653'), -- A Gatherer's Adventure in Isekai 3
    ('080c0d5f-e29b-4ade-a90f-76f35832bfaa', '9798225060688'), -- A Snow Fox at the Northern Fort 1
    ('63d4ff12-1898-4542-af65-639da4233c66', '9781421538761'), -- Ai Ore! Love Me! 4
    ('03ae52bc-a183-4dc4-84f3-d8f1311b5cc7', '9780345508188'), -- Air Gear (omnibus) 1
    ('a49a2498-57ae-40b0-91eb-7ecf14fd6b4e', '9780345492784'), -- Air Gear 1
    ('7d2f67ee-98f9-465a-b65c-c9cb7bb103f9', '9780345492791'), -- Air Gear 2
    ('79d3e546-5002-422b-b389-52f7db33ba80', '9780345492807'), -- Air Gear 3
    ('d4eea642-9729-4266-8bbe-6f46331c6404', '9780345492814'), -- Air Gear 4
    ('40f596b2-c9c4-4350-a6d9-866ae7dc5c9b', '9780345492821'), -- Air Gear 5
    ('004c0265-52d7-4178-a1c8-75e042e07093', '9780345492838'), -- Air Gear 6
    ('032901f8-fb29-48e4-be7f-42e21dc96ec5', '9780345499097'), -- Air Gear 7
    ('dd42ace7-d680-4b7b-a6f9-c5fcea5f74b5', '9780345499103'), -- Air Gear 8
    ('a4717ecd-f8f6-4d99-bb37-11463b2f3e32', '9780345501950'), -- Air Gear 9
    ('d88abcd0-1314-4129-8193-eec0579a9322', '9780345508133'), -- Air Gear 10
    ('a9466b79-e433-4259-95e3-94662db576dc', '9780345508140'), -- Air Gear 11
    ('56f0c989-bc22-42c9-a14b-2f310a124b60', '9780345508157'), -- Air Gear 12
    ('1e983467-5827-47e2-942c-4fe00ffa64ac', '9780345508164'), -- Air Gear 13
    ('b3fe945b-cc53-4f62-9ce2-f2a39c02b947', '9780345508171'), -- Air Gear 14
    ('7ac3c6ca-d61d-457d-9eab-ece621abd2bb', '9781935429098'), -- Air Gear 18
    ('0d85ecfd-3ada-471f-8455-5d5ca5797243', '9781935429104'), -- Air Gear 19
    ('a8e6c959-751b-4332-ab21-dc6676a48834', '9781935429111'), -- Air Gear 20
    ('9a6985f5-32ec-4331-b854-d50e3f24e16e', '9781935429128'), -- Air Gear 21
    ('4e5b7e7c-7cb2-4a8c-b4bf-6f50f3d2fb35', '9781612620275'), -- Air Gear 22
    ('d0929240-0d47-4ecf-a3ba-7e35bebb7b42', '9781612620282'), -- Air Gear 23
    ('22af3216-5423-4f2c-8a79-a18c6741129a', '9781612620299'), -- Air Gear 24
    ('8c29b8ce-6533-4eb6-b005-18dc8d970dbb', '9781612620305'), -- Air Gear 25
    ('90f5e380-d56f-4af8-8a1b-a2f634795260', '9781612620312'), -- Air Gear 26
    ('d093288f-727c-435b-8b2b-0a0468e0c997', '9781612620329'), -- Air Gear 27
    ('86304349-8db2-456a-85ba-c1460422897b', '9781612620336'), -- Air Gear 28
    ('02558a05-8f3c-4dc2-811d-47378f73eab5', '9781612620343'), -- Air Gear 29
    ('0b6db527-be4c-41c2-93cc-e7bfce534a04', '9781612620350'), -- Air Gear 30
    ('e905706a-d2e8-4ac9-b81b-1c7767add85c', '9781612622460'), -- Air Gear 31
    ('8512fe54-1e4f-46e9-8b73-0a285c38cd8b', '9781612622477'), -- Air Gear 32
    ('05325f73-03ab-4c11-bb4c-01de3f5f7ee5', '9781612622484'), -- Air Gear 33
    ('017a2167-dfe9-439a-8d11-5396f38640bf', '9781612621043'), -- Air Gear 34
    ('3b1c51f9-1eb5-4364-ab9c-21a3cbb27c33', '9781612621050'), -- Air Gear 35
    ('45c6ec61-7591-4ecb-83da-edc28bb473c5', '9781612621067'), -- Air Gear 36
    ('9fe5d71f-4f8b-45a7-864f-281ee77d6bef', '9781612621074'), -- Air Gear 37
    ('b7b4e55f-1595-4f5c-83e6-011674db192c', '9781911081302'), -- Akai Yoru 1
    ('63b12b42-5dc7-4431-9109-1ecc901270b3', '9781569715284'), -- Akira 6
    ('506cad1e-137a-4fcc-974d-e4f28eda8473', '9780316229203'), -- Alice in the Country of the Heart: My Fanatic Rabbit 1
    ('18111988-7cea-41c7-bbd1-f13757e0e2e5', '9780316234924'), -- Alice in the Country of the Heart: My Fanatic Rabbit 2
    ('29421c55-3c24-402e-a5d2-028ef3b0aa4f', '9781974758319'), -- Animal Crossing: New Horizons - Deserted Island Diary 9
    ('eb40497c-6931-4577-8318-b78d31957f54', '9781569702802'), -- Ano Koro no Mama de Ite 1
    ('fdeba95f-1239-4c05-944f-3d8945446827', '9781560600046'), -- Appleseed 1
    ('6118708f-fee3-4deb-8fba-ece4d4ec2b71', '9781560601142'), -- Appleseed 3
    ('3d63735c-29c1-4e0f-ab84-33a9872ba082', '9781569703151'), -- As Many as There Are Stars 1
    ('a081365d-cb9f-42da-bef9-6378f2d46954', '9781302904531'), -- Avengers: Zombies Assemble 1
    ('683bbab3-8348-4486-b6c9-f55841b649d9', '9781569700587'), -- Awaken Forest 1
    ('6cc77e47-a942-495d-9fe5-9b047a42e6a7', '9781770463295'), -- Bad Friends 1
    ('571519eb-1bc3-4c2f-b1ba-7b449b8ca79b', '9781947194977'), -- Bakemonogatari 1
    ('5d6bfd18-9d6c-455d-8279-7d44ba1696b6', '9781949980028'), -- Bakemonogatari 2
    ('37fb123b-bec4-42dc-902a-6be42eb72b84', '9781949980165'), -- Bakemonogatari 3
    ('2865f8b5-4a14-4bb5-bc0f-410533d923ee', '9781949980400'), -- Bakemonogatari 4
    ('2f13132b-5ea3-4ca6-81b1-e987004eae19', '9781949980509'), -- Bakemonogatari 5
    ('d66fd78f-016b-43b1-be38-a99ecb78cbbb', '9781949980684'), -- Bakemonogatari 6
    ('54d33260-9363-49be-8748-8e3ce2d27439', '9781949980691'), -- Bakemonogatari 7
    ('16c8118b-54ce-4a9a-a277-a79c2180084c', '9781949980707'), -- Bakemonogatari 8
    ('842b65ef-ad54-46ff-ac99-e576777cbc6a', '9781949980998'), -- Bakemonogatari 9
    ('cc27beec-a491-49b2-a03f-bfa6a6de95cf', '9781647290078'), -- Bakemonogatari 10
    ('71a66d2b-e2ca-4c2b-8fe8-8dbd538e7d45', '9781647290641'), -- Bakemonogatari 11
    ('2ec9d571-30d1-467c-9fb6-aee5af0f1da7', '9781647290658'), -- Bakemonogatari 12
    ('8368b614-e91d-4994-bfcf-5083405d0620', '9781647290870'), -- Bakemonogatari 13
    ('50d25fec-6e40-43f8-8624-215f3840c317', '9781647290887'), -- Bakemonogatari 14
    ('bc159b25-b32d-4452-9900-a7d004ad6b42', '9781647290894'), -- Bakemonogatari 15
    ('373f9e95-f824-4695-a5da-2581aa31068a', '9781647291549'), -- Bakemonogatari 16
    ('854b33d4-0a01-4977-83ce-54b4f6c87de0', '9781647291969'), -- Bakemonogatari 17
    ('24ff1e45-65ed-49d9-bbcf-04324fdb8b91', '9781647292188'), -- Bakemonogatari 18
    ('3a35a345-db7b-4383-ac57-2769cac761df', '9781647292195'), -- Bakemonogatari 19
    ('c1abea6e-2117-40bc-beea-b1c3a6a722cc', '9781647292201'), -- Bakemonogatari 20
    ('7155c006-f168-4147-988f-5afb97422e53', '9781647292973'), -- Bakemonogatari 21
    ('528c676b-40ed-4300-802c-79a32867c029', '9781647292980'), -- Bakemonogatari 22
    ('d401e797-0a72-48d9-b93a-5e895e55ef51', '9781685795009'), -- Barbarities 2
    ('d829ba97-d53f-452a-80d9-e64da60b9dcb', '9781427804334'), -- Barefoot Waltz 1
    ('135bcacd-e685-4b0b-8b1a-7d39c7975748', '9780345482709'), -- Basilisk: The Kouga Ninja Scrolls 1
    ('1c1ee014-e820-4e7e-b69f-d1a1d2ccdc2c', '9780345482723'), -- Basilisk: The Kouga Ninja Scrolls 3
    ('1f0340c0-8dd4-490a-b3d0-8bbe0666db0b', '9781401284695'), -- Batman and Justice League 1
    ('bf4d2258-1728-493c-84e3-d9ab5603d0f2', '9781401290597'), -- Batman and Justice League 2
    ('1d51bf4e-3b5d-4b6b-9525-02e95f0a446a', '9781569312438'), -- Battle Angel Alita 8
    ('ff5d206f-221c-49f1-b262-054acf59e916', '9781421529189'), -- Battle Angel Alita: Last Order 12
    ('c5291db3-a781-4f5b-918b-936c9ef7954e', '9781421537955'), -- Battle Angel Alita: Last Order 14
    ('ea852cd4-c1ee-48f6-bb44-6b5b299708cc', '9781975397548'), -- Be My Worst Nightmare! 1
    ('6bcbfaa6-b634-4fb4-835c-d8790f60ac62', '9781975397562'), -- Be My Worst Nightmare! 2
    ('0fee2d09-31c5-4b5e-9163-d41b0c170689', '9781975397609'), -- Be My Worst Nightmare! 4
    ('b29354fc-7777-4584-bdcc-21970e51b187', '9781600099809'), -- Behind Story 1
    ('fe21bc99-25ca-4ee3-8e43-b1949dd11e6b', '9781600099816'), -- Behind Story 2
    ('ff10ded1-fc02-496a-aecd-a4eb04cd19a3', '9781600099823'), -- Behind Story 3
    ('5c364be7-7bc6-49de-9d61-1d78fd6737d0', '9781595327437'), -- Bizenghast 1
    ('9aab93d8-4002-4a94-b7c5-0d81f5d1e254', '9781595327444'), -- Bizenghast 2
    ('2dc9ce19-d5bf-47a2-972b-7dcee8b79d74', '9781595327451'), -- Bizenghast 3
    ('a8240f03-56dc-47fd-8f5d-35c2d544ffbb', '9781427804846'), -- Bizenghast 4
    ('0a519752-bf42-4e61-b11e-9d4acf48604c', '9781427804853'), -- Bizenghast 5
    ('f7f4a75b-0219-4c23-983d-c6c6b5dba2af', '9781427815361'), -- Bizenghast 6
    ('5823e6df-e570-4300-98b3-0867de215595', '9781427817662'), -- Bizenghast 7
    ('8ff19f3c-257a-4ca8-8946-760f3f3d75f2', '9781427832061'), -- Bizenghast 8
    ('bb19bc90-2190-453b-8410-f05508a2b366', '9781569714447'), -- Blade of the Immortal 5
    ('ab0b6c57-6acd-4e13-91ec-ac436312bc34', '9781593079697'), -- Blade of the Immortal 19
    ('0452f5ee-c584-4e12-b2bf-729dbd52ff74', '9781595823236'), -- Blade of the Immortal 21
    ('2527d1c5-a4f3-4201-b160-70196f5573ab', '9781595824431'), -- Blade of the Immortal 22
    ('eb637bc9-df1d-476c-9a62-0d0b77aad52e', '9781595826718'), -- Blade of the Immortal 23
    ('21a1d06b-2f13-4bf2-9ceb-25a3381f721d', '9781595828835'), -- Blade of the Immortal 25
    ('14cb66b7-132a-4d62-b823-56b3d33fe249', '9781421585338'), -- Bleach (omnibus) 16
    ('0d74b4d2-e48d-4b15-81fa-955e88468ae8', '9781421585819'), -- Bleach (omnibus) 17
    ('225bbe27-3e24-422e-8ac4-ad8b41bc4ac7', '9781421590967'), -- Bleach (omnibus) 19
    ('bc8fefab-095f-4ace-a837-b8a2bde69a93', '9798855422658'), -- Bocchi the Rock! Comic Anthology 3
    ('c9959fb7-f2b6-4859-bf79-4ea9d2b554c2', '9781648276453'), -- Boy Meets Maria 1
    ('94a59b52-00ab-459b-966e-4ee116fe0009', '9781561634484'), -- Buja's Diary 1
    ('a503259c-c726-4da9-ab2d-3e958096d27b', '9781569709498'), -- Café Kichijoji de 1
    ('a46f3461-8549-4365-b7c2-0470b0aa1a7c', '9781569709481'), -- Café Kichijoji de 2
    ('b7c68872-bbd6-4770-8524-e10de9ee96d6', '9781569709474'), -- Café Kichijoji de 3
    ('8f66ea44-83f2-4b4d-8a84-40d957fd53f3', '9781718332522'), -- Campfire Cooking in Another World with My Absurd Skill (omnibus) 3
    ('e09a64c6-b977-42a1-affd-92c1df8de86e', '9781718337893'), -- Campfire Cooking in Another World with My Absurd Skill 9
    ('71460e9f-2e5c-4b87-8cfe-d236e1f1310c', '9781642750218'), -- Captain Harlock: Dimension Voyage 8
    ('e06f83c6-6dc7-4db9-af0f-63e4340a6e0a', '9781421532066'), -- Chou yo Hana yo 4
    ('1e234215-0bcb-40e8-bd21-f9ad79a6caa3', '9781421532080'), -- Chou yo Hana yo 6
    ('65e6c4d1-fca5-4c38-8794-21d2034fd4c8', '9781427868077'), -- Chéri, My Destiny! 1
    ('645799ec-e3af-46a2-92bc-3d77e9e8d13c', '9780316182836'), -- Cirque Du Freak 12
    ('98c79f93-2c1b-436b-84ec-10bfcc492671', '9781626921320'), -- Clover no Kuni no Alice: Kuroi Tokage to Nigai Aji 1
    ('29a9b99d-8229-4714-9c3d-3e97d0fbb4d0', '9781600091674'), -- Core Scramble 1
    ('f2f3127d-6281-47ea-ad94-4753eb550050', '9781600091681'), -- Core Scramble 2
    ('3757e4eb-0372-4127-8741-a3eac4f9af2a', '9781600091698'), -- Core Scramble 3
    ('baca8839-234d-4f2b-b700-a1ba42110343', '9798855417821'), -- Corpse Knight Gunther 1
    ('5a94214b-8419-4e56-9e78-7b0f7f547391', '9781591826767'), -- Cyborg 009 1
    ('e305ee27-fa73-436b-a84d-80748edbe28e', '9781421506234'), -- D.Gray-man 1
    ('1f94c679-4340-4c38-aa89-06e8c3eed905', '9781421506241'), -- D.Gray-man 2
    ('fc465dab-9f1d-4924-ad60-be30442ffbbf', '9781421506258'), -- D.Gray-man 3
    ('331adb4d-2cc7-4ccc-9d6d-bb8d96a32370', '9781421510521'), -- D.Gray-man 4
    ('f7313d8f-e9e1-4c0f-b13e-8a8150194df1', '9781421510538'), -- D.Gray-man 5
    ('c40b54ba-9837-4dd5-9d72-92d21ee3e8ee', '9781421510545'), -- D.Gray-man 6
    ('4a490094-0236-4029-9241-a98f9d44a25a', '9781421510552'), -- D.Gray-man 7
    ('789c402f-3cd9-4cc7-9372-0a841896de62', '9781421515434'), -- D.Gray-man 8
    ('47a64ddb-909b-413f-bc73-982890a13754', '9781421516103'), -- D.Gray-man 9
    ('83d90b82-2fda-454d-bac8-b4d663f0fdea', '9781421519371'), -- D.Gray-man 10
    ('77517977-bfa0-42f4-a242-9f657bafa1b5', '9781421519982'), -- D.Gray-man 11
    ('426fd528-3f6e-459e-bb6f-5f7b08d6a692', '9781421523897'), -- D.Gray-man 12
    ('34dbc1d1-5df9-4296-9cb5-e910ab620121', '9781421525990'), -- D.Gray-man 13
    ('825c47ef-286d-454b-92ed-c7fdcf0f4269', '9781421526003'), -- D.Gray-man 14
    ('0d87caf2-4447-4112-be10-32ed94f39602', '9781421527741'), -- D.Gray-man 15
    ('a3436375-b481-436d-bc31-0013010f2025', '9781421530383'), -- D.Gray-man 16
    ('7c2de846-2eaf-410c-a5bb-1428f6f874b0', '9781421531601'), -- D.Gray-man 17
    ('7aa038be-65a3-4c52-8961-471a34511bf1', '9781421535432'), -- D.Gray-man 18
    ('4cb1300b-9f4f-4352-80ed-59c8c1fc557c', '9781421537733'), -- D.Gray-man 19
    ('67c356b3-4e19-471d-acfa-6950e3d4370a', '9781421539195'), -- D.Gray-man 20
    ('eef85626-e2bd-4590-a55f-829b9df2a43c', '9781421540771'), -- D.Gray-man 21
    ('636c7d06-899a-45f7-baa3-b154d523f368', '9781421542102'), -- D.Gray-man 22
    ('391af353-3c98-4053-b7c5-9fed11933513', '9781421550855'), -- D.Gray-man 23
    ('5efb14f4-2180-47aa-b816-9f03ca2d473b', '9781421563121'), -- D.Gray-man 24
    ('21312919-cd07-4b3a-8f40-d00f09e163d8', '9781421592701'), -- D.Gray-man 25
    ('88d58ecc-8400-4238-8300-9c50e13cf791', '9781974710737'), -- D.Gray-man 26
    ('609b70f2-806b-439f-a4e2-785ce1abc120', '9781974722792'), -- D.Gray-man 27
    ('7f90945b-ff46-454a-a0d8-6dde7d1b54e8', '9781974740758'), -- D.Gray-man 28
    ('3a987016-387b-4d58-9d70-024fb288f0dc', '9781421518886'), -- Death Note 13
    ('152e7375-5bf2-4848-8741-b687abd4a03f', '9781935429296'), -- Deltora Quest 2
    ('41ae7e4c-a025-4415-b55a-2f2a9961f25d', '9781612620121'), -- Deltora Quest 6
    ('b286dc64-2992-4ae1-9b3e-708a5414d97d', '9781427802996'), -- Demon Flowers 2
    ('29e913f3-f252-4b8e-905d-228b184939d5', '9798855403138'), -- Detroit: Become Human -Tokyo Stories- 1
    ('ef872f9b-9c4d-4a72-981e-b4634ac0e9d2', '9798855403152'), -- Detroit: Become Human -Tokyo Stories- 2
    ('53857d42-9b6a-4dc2-89f7-2811b316489b', '9781974723522'), -- Devil's Candy 1
    ('bf45b584-680a-47e3-a743-95cddc34e19a', '9781974726592'), -- Devil's Candy 2
    ('73e81808-fadc-4f4a-8322-95ec6b181f02', '9781974726608'), -- Devil's Candy 3
    ('415c98d9-e8e7-4706-9e4e-3722b61d06cb', '9781974726615'), -- Devil's Candy 4
    ('ea0c72b7-3dc3-479c-a6f9-86faab76eea7', '9781974726622'), -- Devil's Candy 5
    ('2b457637-b566-4923-a958-c7c27d9dc70c', '9781421526485'), -- Dinosaur Hour! 1
    ('2ab9be40-49ef-4348-a181-32577ec85ee3', '9781421532547'), -- Dinosaur King 2
    ('92272799-6d77-4280-8536-35b2a4a00e87', '9781926778723'), -- Disgaea 3: School of Devils 1
    ('84c5b4a7-9208-4cbf-aa15-8a4469d5aeba', '9781926778792'), -- Disgaea 3: School of Devils 2
    ('e8fac92b-d779-4d65-b4be-ade9dbea6a62', '9781934876381'), -- Dive in the Vampire Bund 1
    ('7397138c-c7a0-47b3-8282-07979c7086c0', '9781421527031'), -- Dogs: Bullets & Carnage 1
    ('ba2b474e-a129-4625-8af0-b9f39e417db0', '9781421527819'), -- Dogs: Bullets & Carnage 3
    ('12055bb9-7de4-42c5-89d4-a77ec662d4c2', '9781421549187'), -- Dogs: Bullets & Carnage 7
    ('4dd57152-62b7-4532-aed9-4381c4574ebd', '9781421559063'), -- Dogs: Bullets & Carnage 8
    ('75b16111-4def-4b70-b0e1-4879099abf2c', '9781421580357'), -- Dogs: Bullets & Carnage 10
    ('470dc8fd-a031-4015-8487-9ef27f3a013d', '9781421593777'), -- Don't Be Cruel (omnibus) 3
    ('18d286e9-e182-4ed9-8cc5-aaf122a6169b', '9781421593784'), -- Don't Be Cruel (omnibus) 4
    ('aaa7fc01-d53b-4c26-add2-b54995e3d5a6', '9781421593791'), -- Don't Be Cruel (omnibus) 5
    ('6cb3364c-ab7e-4dcf-9676-18c9a6a27a7e', '9781974708321'), -- Don't Be Cruel (omnibus) 6
    ('12ab407a-15c1-4ba0-b0a8-a6aec9d288d0', '9781974725267'), -- Don't Be Cruel (omnibus) 8
    ('70a9097d-c5ef-4e6b-9486-8a072c73cc1b', '9781990259883'), -- Doom Breaker 1
    ('61ef193e-2f5d-431e-a6d9-eb45536168ac', '9781421564722'), -- Dragon Ball (omnibus) 7
    ('4efbcce4-f272-433b-b21c-575e2fbc7612', '9781421564739'), -- Dragon Ball (omnibus) 8
    ('f2886b8d-601d-47b8-844d-a3964195cf6b', '9781421578750'), -- Dragon Ball (omnibus) 9
    ('3264c30b-5116-451c-99a7-6ecad899fa2c', '9781421578767'), -- Dragon Ball (omnibus) 10
    ('a8ee8b73-58ab-4564-a739-79d81eef445d', '9781421578774'), -- Dragon Ball (omnibus) 11
    ('5e9456e2-1841-4c9f-b564-bddafe4d5024', '9781591823018'), -- Duklyon: Clamp School Defenders 1
    ('5dbc2ad8-c376-4f54-91a1-56a7a6610724', '9781645059448'), -- Dungeon Toilet 1
    ('1203370c-cb54-4c44-8766-41b990a3c3a6', '9781648279133'), -- Dungeon Toilet 2
    ('0a022de9-1b24-4cf5-8dc6-2e13837fe3ea', '9781648273278'), -- Dungeon Toilet 3
    ('60a1e50b-0def-4575-85d8-662b800a4d0c', '9781569709733'), -- Edu-Manga: Ludwig van Beethoven 1
    ('82068a43-7baf-49a0-87b8-6da14c701b56', '9781506733838'), -- Emanon Wanderer 4
    ('425e34b7-3ccc-46fa-a0ae-5d0b174f6919', '9781427882653'), -- Eternal Covenant 1
    ('8b06fd3f-865a-4510-ad0e-92a54c126723', '9781427882943'), -- Eternal Covenant 2
    ('7c4f1957-5a10-4f15-af1a-865e17b4812d', '9781638380801'), -- Ever After 1
    ('613f7f37-e698-438f-9211-8cfa35f3f191', '9781421519555'), -- Eyeshield 21 22
    ('51dbcdb9-c8c6-4659-b8e3-77249f08607b', '9781421523941'), -- Eyeshield 21 25
    ('b506d077-dfa2-4c99-9408-8abc82bbd4b8', '9781421526218'), -- Eyeshield 21 26
    ('eeb88fce-058b-4716-84bc-157c75a94ae5', '9781421526232'), -- Eyeshield 21 28
    ('5e96ba7e-45f2-4ac8-8f0e-091bfc286783', '9781421528137'), -- Eyeshield 21 30
    ('de78dce6-4021-4f17-97e0-cb3eb0d88319', '9781421529271'), -- Eyeshield 21 31
    ('701c3ee8-70e4-493c-b089-b5ebdf449981', '9781632363374'), -- Fairy Tail (named:Master's Edition) 4
    ('1bae48cc-b23e-4809-993f-977be36767f5', '9780345501332'), -- Fairy Tail 1
    ('64ca94d8-5c30-4850-a9dd-c5131ffb144a', '9780345503305'), -- Fairy Tail 2
    ('09bc3472-9589-4e8e-88a9-ca6be77926ee', '9780345505569'), -- Fairy Tail 3
    ('0c5ae8f6-cdf6-4c21-9873-66030aea30ed', '9780345505576'), -- Fairy Tail 4
    ('d1e796a7-4eff-4542-8b9f-fa2dbc76afd1', '9780345505583'), -- Fairy Tail 5
    ('feb0dcac-c052-4751-99e3-706792bf1af2', '9780345506818'), -- Fairy Tail 6
    ('8323ae0e-8aeb-4716-98f0-916fb8173b1b', '9780345510396'), -- Fairy Tail 7
    ('6eb6f39e-73e3-401c-9a2d-58a059892fba', '9780345510396'), -- Fairy Tail 7
    ('9379a76d-8faf-4c1d-a2bb-d31954bfa84f', '9780345510402'), -- Fairy Tail 8
    ('5fadba69-6f41-4961-95f7-1ac21a4f5e17', '9780345510402'), -- Fairy Tail 8
    ('7040a467-cd2c-40c4-9a46-bcd0883eda0c', '9780345512338'), -- Fairy Tail 9
    ('a69cdc12-6596-49e4-ad58-6b107792453f', '9780345514578'), -- Fairy Tail 10
    ('7733bf5f-9e64-408c-b089-b00f31f3e6cb', '9780345514578'), -- Fairy Tail 10
    ('57f1454b-eb43-4f20-90bb-c6926d9ee11e', '9780345519924'), -- Fairy Tail 11
    ('a2ccbec0-21b6-48a0-a2db-b88aef14440a', '9780345519931'), -- Fairy Tail 12
    ('d74909ac-67e7-45dc-bd4c-f602311259df', '9781935429326'), -- Fairy Tail 13
    ('673a7693-7c5e-473c-9d71-39dcb6be53a0', '9781935429333'), -- Fairy Tail 14
    ('4e153bea-5aa4-497f-b655-d4d7ede58c19', '9781935429340'), -- Fairy Tail 15
    ('b0c82cf6-0325-4c05-b9ad-b0d15af8726b', '9781935429357'), -- Fairy Tail 16
    ('0da6d963-edf5-4394-b6ee-94582454e82e', '9781612620541'), -- Fairy Tail 17
    ('e2d21195-490c-471b-8726-4f3b8242c82f', '9781612620558'), -- Fairy Tail 18
    ('f0d49023-7eab-4e02-b4a1-bce85da0b661', '9781612620565'), -- Fairy Tail 19
    ('7518ee5b-0ec3-4ad8-94ef-33a156ce38b7', '9781612620572'), -- Fairy Tail 20
    ('6893fcc2-f2cb-4079-92bd-4e0009fc8084', '9781612620589'), -- Fairy Tail 21
    ('04ae9d81-4869-4695-8e90-28d9ca169865', '9781612620596'), -- Fairy Tail 22
    ('da61b770-b035-4634-9aa4-4216a2380f48', '9781612620602'), -- Fairy Tail 23
    ('a99bd9c1-39c2-497a-8e9b-ab5bd86360ce', '9781612622668'), -- Fairy Tail 24
    ('434f9f6b-99c0-4606-b721-cf75666dfdb9', '9781612622675'), -- Fairy Tail 25
    ('0a60aaf4-db04-45c8-9cd7-af1ca6eec8d1', '9781612622682'), -- Fairy Tail 26
    ('0308f43c-3b13-4d2d-89e2-170fabad723e', '9781612622699'), -- Fairy Tail 27
    ('770167fd-b809-47ae-9722-a99b98e531d2', '9781612622705'), -- Fairy Tail 28
    ('cc6f6a74-a352-4fcf-b268-ea581761f496', '9781612624068'), -- Fairy Tail 29
    ('f5551dbe-58fd-4bdf-9fc3-bb7b7ee0f954', '9781612624075'), -- Fairy Tail 30
    ('085d77cc-6487-4c69-ab08-e7c91a4dbe5d', '9781612624082'), -- Fairy Tail 31
    ('f8a3422e-e124-42c1-bcba-4410052d0c0e', '9781612624099'), -- Fairy Tail 32
    ('7f0b53b9-2e36-4e21-8518-5f56368e07b0', '9781612624105'), -- Fairy Tail 33
    ('23f48d5b-8f11-425f-a5bc-be84b835154b', '9781612624112'), -- Fairy Tail 34
    ('eef1f1e6-a96e-4968-bac0-d6423316a13f', '9781612624129'), -- Fairy Tail 35
    ('3a071359-6059-4059-8c06-d3ff17f3252f', '9781612624327'), -- Fairy Tail 36
    ('43c79db7-8a4a-4984-b0b0-20ca19698553', '9781612624334'), -- Fairy Tail 37
    ('9208a569-3a83-4b2f-bd86-b1ff28a13ef9', '9781612624341'), -- Fairy Tail 38
    ('45c05a67-08db-4a98-9e4f-2091b6017750', '9781612624174'), -- Fairy Tail 40
    ('6741feb5-e5eb-4a28-aa5e-40017ae36d53', '9781612624372'), -- Fairy Tail 41
    ('670ba560-cac0-4bd5-be90-b754106d6b44', '9781612625614'), -- Fairy Tail 42
    ('2be195f9-5a02-4e3c-a047-2ad592498f0a', '9781612625621'), -- Fairy Tail 43
    ('eec1c6fc-e092-43f4-8a15-ae10c230f78b', '9781612625638'), -- Fairy Tail 44
    ('9ca64b62-dca0-46be-b477-d0f8e5e4aff4', '9781612625645'), -- Fairy Tail 45
    ('f5864a4a-9544-4088-b6b0-39ed54d7a37a', '9781612627977'), -- Fairy Tail 46
    ('e1420b12-ddd4-4e0a-bec5-bbf30ae1d2c7', '9781612627984'), -- Fairy Tail 47
    ('5296c935-f3e2-495f-a06c-aa0d77e8b442', '9781612628196'), -- Fairy Tail 48
    ('55064ba7-ef7a-48af-be08-fbc971dc1290', '9781612629858'), -- Fairy Tail 49
    ('53fef328-5798-424e-abf5-84653bc0202e', '9781612629865'), -- Fairy Tail 50
    ('667b580b-1731-49db-b035-7365e0c99b2e', '9781632361141'), -- Fairy Tail 51
    ('af0f0fe9-b941-44d8-ab57-28a3a90745d3', '9781632361158'), -- Fairy Tail 52
    ('8186863b-6165-4842-941b-d345a438726c', '9781632361264'), -- Fairy Tail 53
    ('a4793cd2-0f66-4ea4-b3d3-cdcf64f38a85', '9781632362155'), -- Fairy Tail 54
    ('61c6e1c1-7b1e-42ed-9cee-1bb3e29fab5e', '9781632362629'), -- Fairy Tail 55
    ('20cdd94c-0bc8-4c9a-bd4d-cb938b78ac10', '9781632362902'), -- Fairy Tail 56
    ('d5abc09b-df4d-4650-93dc-c9108dd1f673', '9781632362919'), -- Fairy Tail 57
    ('e64d6501-5b1b-40c5-aa1d-02b6b9796cb6', '9781632363343'), -- Fairy Tail 58
    ('ef39c350-abde-4633-9f35-61c39c93bdc8', '9781632363350'), -- Fairy Tail 59
    ('0ddc7cd5-7878-4018-8c2b-2b3e94ee26a5', '9781632363367'), -- Fairy Tail 60
    ('baef5be8-0e41-49b9-9bef-2cdbe9df5e42', '9781632364302'), -- Fairy Tail 61
    ('efc7937a-b1bb-48ef-b084-48d7d84d56fe', '9781632364753'), -- Fairy Tail 62
    ('30914a34-7eff-49d1-9f9f-803078aa7451', '9781632364760'), -- Fairy Tail 63
    ('13aafcc1-ba54-4c79-8238-3a9201c9d65c', '9781632366092'), -- Fairy Tail S 1
    ('37b0df7f-3ec2-4583-bf26-818d45855e1e', '9781632366108'), -- Fairy Tail S 2
    ('b019499e-6404-40c6-a9e4-1c728992f7e2', '9781632363596'), -- Fairy Tail Side Stories 1
    ('f64ebd42-5ae4-4d85-a956-0d60558fd465', '9781632365248'), -- Fairy Tail Side Stories 2
    ('a7fa0e60-33d9-4e69-8419-ea725a6463e0', '9781632366924'), -- Fairy Tail Side Stories 3
    ('3d8d933f-0965-4411-9474-33b0b8f9cffe', '9781684971756'), -- Fight Class 3 (omnibus) 2
    ('34f29119-5da8-47cb-99f8-56993378c79d', '9780316269254'), -- Final Fantasy Type-0 Side Story 5
    ('02d3c920-50c7-4a4e-8f4e-22c7ad32cb5c', '9781427804983'), -- FLCL 1
    ('49843875-b5ca-40af-b9a6-3d790351b5e3', '9781427804990'), -- FLCL 2
    ('e1e43bcb-b072-4c91-8510-078cebdc6ef0', '9781427805003'), -- FLCL 3
    ('f6a05dbd-cf1e-424a-8494-374268475acf', '9781626921986'), -- Freezing (omnibus) 2
    ('bd478dec-9d71-44cd-9189-a5dd6a9c5f54', '9781626922211'), -- Freezing (omnibus) 3
    ('74d1ca81-8a4f-4e52-8287-8bc8dadb791f', '9781626922495'), -- Freezing (omnibus) 4
    ('a0a01ea8-4945-4df3-a2b0-2f74277014d3', '9781626922754'), -- Freezing (omnibus) 5
    ('2fe50735-a1ea-43b6-b7dd-2024abe4a00a', '9781626923416'), -- Freezing (omnibus) 6
    ('1fc462d4-cf2f-40b3-8f9d-8ff59a5c224a', '9781626924154'), -- Freezing (omnibus) 7
    ('8cb5d88a-06db-42ad-a783-f7f92b43681d', '9781626924901'), -- Freezing (omnibus) 8
    ('3cab880c-d9ed-4b30-b0b8-b96d3d504db6', '9781626925564'), -- Freezing (omnibus) 9
    ('72e46853-158d-41a0-a8eb-56ba614efcd9', '9781626926868'), -- Freezing (omnibus) 10
    ('b9106f35-f8da-403f-a1fe-452f9ec06d70', '9781626928039'), -- Freezing (omnibus) 11
    ('d9af1a2c-edd1-4060-b48c-a5222d4c8517', '9781626929548'), -- Freezing (omnibus) 12
    ('06dd1482-f848-41c4-938d-239b0238a0b0', '9781642757200'), -- Freezing (omnibus) 13
    ('9789c05f-3e0b-4024-8b50-41a39f313fa7', '9781974727254'), -- Frieren: Beyond Journey’s End 4
    ('0ce5f10c-5ec0-4380-98da-03f72d53a676', '9781591169284'), -- Full Moon 1
    ('905fe440-e945-4743-ad3d-0fb683c32141', '9781421500362'), -- Full Moon 2
    ('48419cdd-9b6a-4aad-8d0c-2caa30ec489c', '9781421500591'), -- Full Moon 3
    ('53dc29d6-13d5-4b46-98ff-a51d59ca9df7', '9781421502663'), -- Full Moon 5
    ('2636001c-877c-4641-8f40-e4ff147490a7', '9781421503974'), -- Full Moon 6
    ('70787def-936e-4de6-9d6c-479f35ad7a04', '9781421504766'), -- Full Moon 7
    ('b94860a2-2120-41bf-bd5d-ad81fc8bbe5e', '9781569319574'), -- Fushigi Yûgi 1
    ('9df525b6-288c-456b-8be1-22d07b0ffbb8', '9781569319581'), -- Fushigi Yûgi 2
    ('0a19cc1e-62cf-4fa7-b271-b0cb42ddab10', '9781975348663'), -- Gahi-chan! 1
    ('88fc37ab-6cdc-4ef4-b964-169b536e1545', '9781975364946'), -- Gahi-chan! 2
    ('f60bb460-c7a3-4015-98f7-a6b502b7be6d', '9781975398194'), -- Gahi-chan! 3
    ('49c5be5f-62a6-46bb-8bb8-fd8b1788037f', '9798855416770'), -- Gahi-chan! 4
    ('0ebc3073-7668-4081-9cc2-cce5e797a97a', '9798855422894'), -- Gals Can’t Be Kind to Otaku!? 2
    ('ce99ee3a-5693-46bf-b384-a6b3ad0a5df1', '9781421556901'), -- Gekijou Pocket Monster - Kyurem vs Seikenshi keldeo 1
    ('db0914a1-c6d5-4e5b-a649-001861b6a5fc', '9781935429371'), -- Genshiken (omnibus) 2
    ('b016a7e6-f009-4634-84ec-b61705440a5b', '9781632364821'), -- Genshiken Nidaime - The Society for the Study of Modern Visual Culture II 20
    ('b058c71e-7a9b-49c1-8c8b-b6d2b9d66b71', '9781974729760'), -- Ghost Reaper Girl 1
    ('85915ae7-9c7f-4c6d-b0c8-58236902e088', '9781974734078'), -- Ghost Reaper Girl 2
    ('6ec6af41-ff4f-4032-bb8a-1c40f87d83d9', '9781974734085'), -- Ghost Reaper Girl 3
    ('9fa8cb58-d236-49e6-8c44-6be023f0d00c', '9781974734733'), -- Ghost Reaper Girl 4
    ('070e5cc6-64ef-4c03-b8d0-60c48d22b98f', '9781626920927'), -- Girls und Panzer: Little Army 1
    ('ebc04773-c97f-4c41-946c-44d5b3c4eab9', '9781626921184'), -- Girls und Panzer: Little Army 2
    ('0b96eb2e-2caa-4b3a-a0d9-858fb07bc2c9', '9781787741409'), -- Grace Rosa 1
    ('90bd57ab-5156-428f-8ef3-3652eb4bf1c9', '9781646511457'), -- Granblue Fantasy 7
    ('d9870fe6-9287-4bee-bc12-422b4e3c55cc', '9781648279195'), -- Grandmaster of Demonic Cultivation: Mo Dao Zu Shi 1
    ('d11e6827-f3c9-45f8-a24f-5cad09ea3df2', '9781932234886'), -- GTO: 14 Days in Shonan 1
    ('603025a2-5ab7-4a2f-8d04-f03230834b11', '9781932234800'), -- Guin Saga: The Seven Magi 1
    ('cdb47179-f0c8-4d07-bf6a-fa419c1e765a', '9781934287088'), -- Guin Saga: The Seven Magi 3
    ('57eeee57-c5c2-4c34-ae88-b8408d53c5c5', '9781935934226'), -- GUNSLINGER GIRL (omnibus) 1
    ('54137061-b232-4915-b934-36f0c43694bc', '9781935934141'), -- GUNSLINGER GIRL (omnibus) 2
    ('df11e94a-5dca-469c-9f21-b6b3c3a40b2c', '9781935934837'), -- GUNSLINGER GIRL (omnibus) 3
    ('69993e6f-32e4-43b5-aa68-0d966d3524f6', '9781937867072'), -- GUNSLINGER GIRL (omnibus) 4
    ('7b450ea8-cd85-4942-9e6d-d33816f5d9d3', '9781975321017'), -- Hard-Boiled Stories from the Cat Bar 1
    ('fc7620cb-2718-488d-baac-6704237e513b', '9781616554125'), -- Hatsune Miku: Unofficial Hatsune Mix 1
    ('18bdb685-a698-453c-9e6b-f09d53189ffc', '9781621150633'), -- Hellboy 10
    ('94cd698a-1433-4dbd-b74f-c640f0641786', '9781621150169'), -- Hellboy 12
    ('a15401fc-ea72-49d4-bede-e9e4394d6d81', '9781421566269'), -- High School Debut (omnibus) 1
    ('1412ef12-ae05-43f2-9b05-81d5582506da', '9781648272523'), -- High-Rise Invasion 21
    ('940a5c74-b903-4362-bc86-368ebbc76e51', '9781648272523'), -- High-Rise Invasion 19
    ('a30a46bb-e918-4c99-93df-039d95ad4fd3', '9781600093166'), -- His House 1
    ('f850f7ca-3edc-4272-92a5-797bf84fc137', '9781600093173'), -- His House 2
    ('31bda7e4-6992-43aa-8064-b2e3d4080038', '9781600093180'), -- His House 3
    ('d879ddd3-0c42-4b9a-a0da-466926d218a4', '9781569703311'), -- His Rose Colored Life 1
    ('388d5c0b-3002-40eb-bae1-3cb34bca59c5', '9781593074616'), -- Holding on to Alex 1
    ('a5b10d01-9ac8-46cb-ab1e-25212682c55e', '9781451713343'), -- Honey Hunt 6
    ('3e30f255-e282-403c-bc22-c1dd3a40f45f', '9781718341012'), -- How a Realist Hero Rebuilt the Kingdom (omnibus) 1
    ('75847e2b-298a-4e93-b3d2-4111343fdd63', '9781718341036'), -- How a Realist Hero Rebuilt the Kingdom (omnibus) 2
    ('86c8030a-a891-486e-8a3b-29665d01737b', '9781718341111'), -- How a Realist Hero Rebuilt the Kingdom (omnibus) 6
    ('ec95f3da-31e5-4410-87c1-9998057b95b5', '9781421500928'), -- Howl's Moving Castle 2
    ('b0c707c5-f708-4240-808f-d16ff0b68ca2', '9781421500935'), -- Howl's Moving Castle 3
    ('06364df3-8110-4313-adef-3955ad0c0b35', '9781421500942'), -- Howl's Moving Castle 4
    ('452aaea7-175c-4f5e-a939-eaad355e3ab0', '9781974759255'), -- Hu Yan Zhuan 1
    ('046b262a-e4ff-47f5-8fc6-76bbae3a9729', '9781974762392'), -- Hu Yan Zhuan 2
    ('3cea2e8e-1d9d-4b94-b700-1893202daab7', '9798400904141'), -- I Love Amy 1
    ('945cb599-469a-46d3-a799-95f6a1de21dd', '9781975397838'), -- I Picked Up This World's Strategy Guide 1
    ('8c4709ed-fc32-40d2-beb2-e7f2201827c5', '9798895614464'), -- I Won't Let Mistress Suck My Blood 1
    ('da6a6d6c-1b41-4659-ae66-b7f6e708a2f0', '9781417663767'), -- Imadoki! 1
    ('77d306ad-0586-4ec8-a2e2-96d83bd5a3d5', '9781632363589'), -- Interviews with Monster Girls 1
    ('a88a6c5a-f49d-40a5-8016-f59b70ce1a5a', '9781632363879'), -- Interviews with Monster Girls 2
    ('75f142d0-b1a6-4b32-a7a2-43650960b6b8', '9781632363886'), -- Interviews with Monster Girls 3
    ('f0a2c61c-b598-4903-a1bb-15901f0ae4e8', '9781632363893'), -- Interviews with Monster Girls 4
    ('7f968923-7667-4689-b78b-f0ffbb27db6d', '9781632364357'), -- Interviews with Monster Girls 5
    ('6b58ec6a-f652-4110-a7f1-9c8808b32b4d', '9781632364876'), -- Interviews with Monster Girls 6
    ('c49443f4-7204-43a3-ae44-a4b700829caa', '9781632364883'), -- Interviews with Monster Girls 7
    ('c0c8c0b6-78a9-41e9-a683-31351a611393', '9781646510504'), -- Interviews with Monster Girls 8
    ('80f82d30-1ed7-4988-95aa-1232b9dccbf4', '9781646512393'), -- Interviews with Monster Girls 9
    ('0f78ca34-b975-4220-9249-3542e9c5f380', '9781646514809'), -- Interviews with Monster Girls 10
    ('08d398ab-3381-4d80-8fac-aa682438ab4b', '9781646515806'), -- Interviews with Monster Girls 11
    ('68d373e2-4f91-46d8-a3d9-e3bdbeeb3132', '9780316447997'), -- Is It Wrong to Try to Pick Up Girls in a Dungeon? On the Side: Sword Oratoria 4
    ('afaab5e1-dd2f-4897-be88-d098e7025ba9', '9798400901409'), -- Itaewon Class 1
    ('06ac0360-18ba-4064-8547-431b4fca8a7d', '9798400901423'), -- Itaewon Class 2
    ('6199a05b-5745-4f36-a74d-8ef3c9fc3227', '9798400901447'), -- Itaewon Class 3
    ('9b29c513-190d-4b44-bdbe-e3b5fc0560ea', '9798400901461'), -- Itaewon Class 4
    ('78281e63-56cd-401d-8114-248141c16ee9', '9798400901508'), -- Itaewon Class 6
    ('f371dd90-113b-44c7-9163-c2a99e43adf1', '9798400901522'), -- Itaewon Class 7
    ('6e65ff9f-110c-406c-84e5-523f5530c79f', '9798400901546'), -- Itaewon Class 8
    ('defc0d80-6233-4616-9b39-5069bf61782d', '9781647293772'), -- I’m Giving the Disgraced Noble Lady I Rescued a Crash Course in Naughtiness: I’ll Spoil Her with Delicacies and Style to Make Her the Happiest Woman in the World! 7
    ('bd1acbe0-8667-4a4b-abe2-1a610b945300', '9781569708750'), -- J-BOY by Biblos 1
    ('31cfc2ba-045c-4194-869c-0a4f36e23b70', '9781573210065'), -- Japan Inc.: An Introduction to Japanese Economics 2
    ('d07d2750-daf4-41d9-a6c1-fca121d111e5', '9781413900521'), -- JINKI: EXTEND 1
    ('03e88131-46a3-4571-9a12-2bf0725abfe3', '9781413900903'), -- JINKI: EXTEND 2
    ('bea11586-455b-4b1b-8127-ef46a27be571', '9781413901085'), -- JINKI: EXTEND 3
    ('44e2f2b1-0914-439f-97ab-d72561a3ff6a', '9781421578804'), -- JoJo's Bizarre Adventure Part 1: Phantom Blood 2
    ('518488b9-067f-4792-bf33-04a68757270f', '9781421578811'), -- JoJo's Bizarre Adventure Part 1: Phantom Blood 3
    ('483b4114-7d75-4e1f-94c3-34510b8cc63b', '9781421578828'), -- JoJo's Bizarre Adventure Part 2: Battle Tendency 1
    ('53fe0fc0-f090-4472-b9fb-7a9d1ec491db', '9781421578835'), -- JoJo's Bizarre Adventure Part 2: Battle Tendency 2
    ('4f090280-94fd-4110-8af2-9962c187463c', '9781421578859'), -- JoJo's Bizarre Adventure Part 2: Battle Tendency 4
    ('21c4ec37-c5ac-45f8-84c4-5c6ce099a626', '9781591167549'), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 13
    ('16c528fc-e373-4777-9265-0a7073f794e9', '9781591168508'), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 14
    ('41cff231-57ab-4d34-a780-86250812a046', '9781421503363'), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 15
    ('38ed5f78-6dd9-44b8-bf95-a5da4fa74f6f', '9781421506531'), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 16
    ('2d5dc2b5-b08f-4ede-819b-8492114d5a88', '9781421506548'), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 17
    ('dbb7c9a9-4669-4e63-91ef-e3cabe6cc319', '9781421506555'), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 18
    ('9c057d1b-cc57-42b3-a01a-c1f3e7c5fae9', '9781421510781'), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 19
    ('30bc0d70-77f8-4b3a-af50-50259ce47edf', '9781421510798'), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 20
    ('36c327cb-d8b9-4fe7-98f9-618e918dd714', '9781421510804'), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 21
    ('bfbcb432-690e-417e-8f56-3f2c97d9d709', '9781421516325'), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 23
    ('76470013-0ec6-4b45-abb8-1003e1de885a', '9781421516332'), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 24
    ('64246d79-fa3f-4090-90fe-b3be5bae1fb0', '9781421524061'), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 25
    ('67e5d3ae-225d-41de-bd3f-d7b52b7a84bb', '9781421524078'), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 26
    ('0c967fec-68dd-4e51-95d9-11a89c432b44', '9781421524085'), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 27
    ('392ae12c-a88e-4b6a-b44b-4eb5cfd2aa1f', '9781421530840'), -- JoJo's Bizarre Adventure Part 3: Stardust Crusaders 28
    ('ae135ebe-d5de-41ca-b8fe-388f6ecf5d72', '9781645058359'), -- Kageki Shojo!! The Curtain Rises (omnibus) 1
    ('dcb600c9-79f1-4af7-aacf-fecd270bd78c', '9798893735376'), -- Kaya-chan Isn’t Scary 3
    ('032fee61-2d13-43e5-aecf-a02af7fb6b6f', '9781962201124'), -- Kerberos In The Silver Rain 1
    ('f7d492b5-cc8c-4ff6-a436-c3bee1fab619', '9781962201254'), -- Kerberos In The Silver Rain 3
    ('d35f5063-52d4-433e-9bc1-433730cfd21d', '9781646512041'), -- Kimi wa Natsu no Naka 1
    ('fce6621d-8937-477b-bb7b-a6afcb70f115', '9781646512447'), -- Kimi wa Natsu no Naka 2
    ('e99fdfe1-1661-4ca7-afb8-171acf265c92', '9798891602304'), -- Kiraide Isasete 1
    ('d70135f7-95a9-4c61-8c0a-d118db15032c', '9798891602311'), -- Kiraide Isasete 2
    ('e4d118d3-cf82-42a5-b04d-f07cddf7f1ff', '9798891605534'), -- Kiraide Isasete 3
    ('6791dadc-78e0-4025-8cb1-d78350e031f7', '9798891605541'), -- Kiraide Isasete 4
    ('fd326925-e33e-4197-8e80-e83a69fd7337', '9798893736274'), -- Kiraide Isasete 5
    ('cb02fa61-878e-4e45-9271-2ad5cc12eba3', '9781937867317'), -- Kisses, Sighs, and Cherry Blossom Pink (omnibus) 1
    ('7805a610-58dd-44c3-8f98-3b0250b92d90', '9798895617694'), -- Kitayama and Minamiya 3
    ('3e897594-fcdd-4a79-8971-468eb08df4d6', '9781642733808'), -- Kurokiya-san Wants to Lead Him Around by the Nose 1
    ('413d9d24-2f61-48e1-aadf-7c490c3fe9be', '9781642734485'), -- Kurokiya-san Wants to Lead Him Around by the Nose 3
    ('aee94a67-df18-4b3e-a5d7-d616752fdd54', '9798855428780'), -- Kyoukai no Melody 1
    ('b95b895c-df7c-4dd0-901d-e7b4ef27d36e', '9781427867698'), -- Laughing Under the Clouds 1
    ('74ba344d-90dd-40b8-ace6-1f70e3ec01af', '9781427867704'), -- Laughing Under the Clouds 2
    ('3a0a6853-985a-45bf-913e-445aa6a0c073', '9781427867711'), -- Laughing Under the Clouds 3
    ('eff67750-a5b6-4965-93f0-6b7b9a2e3c0e', '9781427867728'), -- Laughing Under the Clouds 4
    ('db42c877-fcfb-4894-a46a-e49c22fe1a26', '9781427867735'), -- Laughing Under the Clouds 5
    ('e18e1b94-7ead-413e-878f-67a3f046b7b1', '9781427867742'), -- Laughing Under the Clouds 6
    ('db710021-0108-4947-84e4-dec015e30950', '9781421576954'), -- LBX: Little Battlers eXperience 1
    ('4a7da84a-c9d8-4382-88a7-4b44d34e681c', '9781646511167'), -- LDK (omnibus) 1
    ('e4b3be83-9f9d-47ee-ac39-753347b5b60e', '9781646511181'), -- LDK (omnibus) 2
    ('c7c35622-a3ad-4d86-ab74-eb1eeb3e1dcf', '9781646511204'), -- LDK (omnibus) 3
    ('dd9dd82a-ceb9-4fc1-bcd5-35b9e74d1edf', '9781646511228'), -- LDK (omnibus) 4
    ('775d0ead-babb-46ae-809a-790a45558d05', '9781600090547'), -- LETHE 1
    ('40201c0b-a81b-42f5-97cf-13cfeb9f6cfa', '9798855413854'), -- Level Up with the Gods 1
    ('79713a5a-8172-4955-8d68-50132fe0741e', '9781616552008'), -- Lone Wolf and Cub (omnibus) 3
    ('1cf6ee49-9988-4571-8b07-a5d0ada0dfac', '9781616553920'), -- Lone Wolf and Cub (omnibus) 4
    ('cd4c700d-0697-475d-9a22-10ecfb001c28', '9798893739466'), -- Lost in the Cloud 2
    ('a5a82c57-5d77-422c-aee0-ee1a393050fd', '9798893739473'), -- Lost in the Cloud 3
    ('52261bf3-3a7c-41e0-a70e-035be1e2fd98', '9781935429470'), -- Love Hina (omnibus) 1
    ('21456d26-efe9-43a7-afa1-fea7de95de10', '9781645054672'), -- Love Me for Who I Am 1
    ('ad546b9d-eb7d-4d8e-91f0-ad421cd443a7', '9781645057628'), -- Love Me for Who I Am 2
    ('ed946f90-3c5a-4a6f-85dd-88cfb854cf45', '9781648271014'), -- Love Me for Who I Am 3
    ('aa11ccc1-2958-4fd9-9dc4-4a603130e24f', '9781648273315'), -- Love Me for Who I Am 4
    ('93462014-4911-456d-ae04-6dc201411cf5', '9781648275784'), -- Love Me for Who I Am 5
    ('95ff5154-b70f-4817-9b7b-7f8e083a270e', '9781421549903'), -- Loveless (omnibus) 1
    ('e0dafeb6-d582-4182-aaa6-77a868b843e8', '9781421549910'), -- Loveless (omnibus) 2
    ('ac6c10d8-6745-49cf-a61a-9740f97c8640', '9781421549927'), -- Loveless (omnibus) 3
    ('83280df6-02cb-4326-b344-1ecb7972f179', '9781421549934'), -- Loveless (omnibus) 4
    ('0adb35bc-7141-490a-acd8-3898ab068bcb', '9781598162219'), -- Loveless 1
    ('67267037-905c-4ec6-8875-1292abecf51e', '9781598162226'), -- Loveless 2
    ('847d7355-0dbf-49f4-9cd6-47d0bf511eaf', '9781598162233'), -- Loveless 3
    ('e00726da-75f8-4ffa-9f3d-fe5deaf493ed', '9781598162240'), -- Loveless 4
    ('f2793b7c-eff7-4958-9494-023d00cdbb6a', '9781598162257'), -- Loveless 5
    ('33f44428-9928-4fb6-a1cf-dacdcdff2a84', '9781598168648'), -- Loveless 6
    ('f06ab2a3-b85b-4cc5-ad0a-9736c0a09df0', '9781427804570'), -- Loveless 7
    ('90f30c26-9d8e-41e0-b59e-9f6c99170cac', '9781427813022'), -- Loveless 8
    ('7be0b4f6-218b-496c-8287-2af4faf313e5', '9781421543246'), -- Loveless 9
    ('65bda15c-1c31-47eb-bb34-f6e24f481f99', '9781421543253'), -- Loveless 10
    ('03bac563-8f9d-4e33-8ab9-ab6425768cab', '9781421553818'), -- Loveless 11
    ('d4934683-8c2f-487a-8b60-863cc2e9cb11', '9781421573496'), -- Loveless 12
    ('68030307-5a28-434f-93d7-546f2d2706c8', '9781974700677'), -- Loveless 13
    ('02eb8175-cbcb-4ff5-b791-de136e624938', '9781604961126'), -- Lucky Star 1
    ('20263dad-25d4-483f-b2c7-4917760e38b4', '9781604962307'), -- Lucky Star 2
    ('5146d1fe-4d6f-45a6-b740-69d758e77dcf', '9781604961140'), -- Lucky Star 3
    ('74ce622a-6df4-4c6f-a86e-116244716a52', '9798855414844'), -- Lycoris Recoil Official Comic Anthology: Repeat 1
    ('f633a9e8-ef2d-47dc-83eb-5ca75822486a', '9798855414868'), -- Lycoris Recoil Official Comic Anthology: Repeat 2
    ('dfd75891-7d22-4750-bb58-e7ac334c8486', '9781772943443'), -- Manga Biographies: Charles M. Schulz 1
    ('ca5260df-2af0-44f0-9f1b-d13a66066271', '9781421534329'), -- Maoh: Juvenile Remix 5
    ('dab23e83-ce5b-4405-9aa5-9321bf3841b2', '9781421534961'), -- Maoh: Juvenile Remix 8
    ('e4d4bb27-ad18-47ee-8dfe-a5b251802560', '9781421540382'), -- Maoh: Juvenile Remix 9
    ('89497760-4aea-48b6-be16-e9c55610494c', '9781975329679'), -- Mermaid Boys 2
    ('04cf49d8-57e5-466f-83e3-e11ed29ec973', '9781569311622'), -- Message to Adolf 5
    ('1d62641d-50f3-436e-af4c-ca5935c03d42', '9780316258562'), -- Milkyway Hitchhiking 1
    ('ea9545e0-b7ed-4a1e-a167-46a8e282dcb3', '9781427857828'), -- Miriya & Marie 1
    ('ddba8a09-1015-492f-a48a-7d011c1d9b87', '9781626923485'), -- Miss Kobayashi's Dragon Maid 1
    ('f18d235f-4303-457e-b299-3151fd6f0096', '9781626924314'), -- Miss Kobayashi's Dragon Maid 2
    ('e013f529-3e4b-4ef9-86bf-231b34e5ab30', '9781626924857'), -- Miss Kobayashi's Dragon Maid 3
    ('5d1ebb3b-e12b-49e8-b07c-34e38db1fe4a', '9781626925465'), -- Miss Kobayashi's Dragon Maid 4
    ('bcf4ebf9-42fc-423e-9dbe-cd78b9ab5ebc', '9781626926745'), -- Miss Kobayashi's Dragon Maid 5
    ('bcadfab8-8d22-482c-8014-8831ab62c63d', '9781626927841'), -- Miss Kobayashi's Dragon Maid 6
    ('9417a0e5-8535-416e-8d6c-fde447e023a2', '9781626928985'), -- Miss Kobayashi's Dragon Maid 7
    ('0fc220f6-7d0d-409b-ba87-7fa79514e427', '9781626929944'), -- Miss Kobayashi's Dragon Maid 8
    ('f5df14db-14c0-4d96-81a8-4194eaac0e82', '9781642751185'), -- Miss Kobayashi's Dragon Maid 9
    ('84e2bdd6-4001-49d9-8de3-13f313918a53', '9781645057840'), -- Miss Kobayashi's Dragon Maid 10
    ('402afc26-9c1c-4a21-bb87-514377d8aedc', '9781648274633'), -- Miss Kobayashi's Dragon Maid 11
    ('8f8c18ee-6556-42b0-adcf-9b9cdf0b855b', '9781638586074'), -- Miss Kobayashi's Dragon Maid 12
    ('16314c2c-61b5-4ce1-a321-414b56de19f0', '9781685794712'), -- Miss Kobayashi's Dragon Maid 13
    ('369d0293-da82-45a1-bb30-220226d66ece', '9798888433706'), -- Miss Kobayashi's Dragon Maid 14
    ('4fd02416-46fb-4681-bc25-2965ae3b9934', '9798891606432'), -- Miss Kobayashi's Dragon Maid 15
    ('a801dabc-b09d-4660-b5a4-80a1771fa6bc', '9798895616895'), -- Miss Kobayashi's Dragon Maid 16
    ('2ac62864-607e-4596-a5c2-dabedf6f4add', '9798897655472'), -- Miss Kobayashi's Dragon Maid 17
    ('e5d033fa-4a24-46c4-8857-20a64376ad31', '9798898632038'), -- Miss Kobayashi's Dragon Maid 18
    ('ecaa02a2-d64f-46e7-87f7-7fc780bebf9a', '9781685793401'), -- Miss Kobayashi’s Dragon Maid in COLOR! – Chromatic Edition 1
    ('dc8a4f6f-a99b-4436-9cbf-48093ff97eae', '9798888430262'), -- Miss Kobayashi’s Dragon Maid in COLOR! – Double-Chromatic Edition 1
    ('4637d4ed-ca1d-41e2-8ffe-86c94a7a3642', '9781638589518'), -- Miss Kobayashi’s Dragon Maid: Fafnir the Recluse 1
    ('4f866bd8-fb84-4e0f-8ece-5f1e0f492897', '9781685795184'), -- Miss Kobayashi’s Dragon Maid: Fafnir the Recluse 2
    ('8b5ab45e-46db-4c26-a9c1-abfa57759b3a', '9798888430422'), -- Miss Kobayashi’s Dragon Maid: Fafnir the Recluse 3
    ('dbb8549f-08d7-4bd8-9915-6eb0949ed5ec', '9798888437674'), -- Miss Kobayashi’s Dragon Maid: Fafnir the Recluse 4
    ('13cfa95e-6872-4e8e-949b-bd05a3d5ae8e', '9781945054358'), -- Mobile Suit Gundam Wing Endless Waltz: Glory of the Losers 2
    ('765ad3b2-341b-4e07-85c4-5aa20d53b851', '9781945054365'), -- Mobile Suit Gundam Wing Endless Waltz: Glory of the Losers 3
    ('85d03b27-c15d-49fc-ae23-3ea4378b0d45', '9781945054372'), -- Mobile Suit Gundam Wing Endless Waltz: Glory of the Losers 4
    ('805ee549-2260-42be-b5a3-915323767f83', '9781945054389'), -- Mobile Suit Gundam Wing Endless Waltz: Glory of the Losers 5
    ('93a36339-cc79-4070-a669-112fa113bdd1', '9781945054396'), -- Mobile Suit Gundam Wing Endless Waltz: Glory of the Losers 6
    ('c92b93f7-52f9-480b-9f8a-ad9738d1e7e6', '9781947194076'), -- Mobile Suit Gundam Wing Endless Waltz: Glory of the Losers 7
    ('64612a43-c792-4d69-9062-1d70aeb6d606', '9781947194168'), -- Mobile Suit Gundam Wing Endless Waltz: Glory of the Losers 8
    ('c835a685-1443-4117-b900-ff9a2618acf7', '9781947194229'), -- Mobile Suit Gundam Wing Endless Waltz: Glory of the Losers 9
    ('3a6d9213-8fdb-493f-a8cf-5698f876f391', '9781947194274'), -- Mobile Suit Gundam Wing Endless Waltz: Glory of the Losers 10
    ('8c8f9d1d-a965-42be-82aa-973d24877f75', '9781947194496'), -- Mobile Suit Gundam Wing Endless Waltz: Glory of the Losers 11
    ('e44b2567-5936-46a2-a07a-e68ea2d26a1c', '9781947194502'), -- Mobile Suit Gundam Wing Endless Waltz: Glory of the Losers 12
    ('1fa57733-5bdd-4496-a3c8-2b180b7dcee7', '9781947194656'), -- Mobile Suit Gundam Wing Endless Waltz: Glory of the Losers 13
    ('2160f35c-097b-459a-b201-7e49bba840ab', '9781947194793'), -- Mobile Suit Gundam Wing Endless Waltz: Glory of the Losers 14
    ('a1dc8748-d99b-48b9-90c5-a91378332fda', '9781647293901'), -- Mobile Suit Gundam: Cucuruz Doan's Island 1
    ('b53d82fd-00d9-4729-9dad-607d0b04f95b', '9781647293918'), -- Mobile Suit Gundam: Cucuruz Doan's Island 2
    ('bdf0bddc-ce65-4029-89f2-e08b3c6310d7', '9781647293949'), -- Mobile Suit Gundam: Cucuruz Doan's Island 5
    ('51292d8e-9559-4c06-967e-07589e657032', '9781935654872'), -- Mobile Suit Gundam: The Origin 1
    ('b4cef687-24ec-4296-9726-f21c240ad0c2', '9781626928152'), -- Mononoke Sharing 2
    ('a838535c-6f7b-4aec-ae9d-c602ff7622d8', '9781626929272'), -- Mononoke Sharing 3
    ('a9a4afc6-875e-42c1-bf5c-126f16e8d55f', '9781626929838'), -- Mononoke Sharing 4
    ('6511928a-c35c-43a4-91d4-ee072f826dcc', '9798895618714'), -- Monster Musume (deluxe) 1
    ('5ee4d997-e98d-4854-a529-a061ebf40677', '9781937867904'), -- Monster Musume 1
    ('faeeabbb-22cc-4c97-ab08-56d07ae42808', '9781626920033'), -- Monster Musume 2
    ('3b56fb8a-460b-4a16-a6f5-4bf951a39885', '9781626920316'), -- Monster Musume 3
    ('1359f836-1887-43f6-b664-be528b07bd1d', '9781626920460'), -- Monster Musume 4
    ('46318c47-56ba-4d8e-9c7e-93a691283ee4', '9781626921061'), -- Monster Musume 5
    ('402aa971-f0c4-45a1-814d-396962652a22', '9781626921207'), -- Monster Musume 6
    ('3fd72761-117e-492a-a104-17ed428a67a0', '9781626921603'), -- Monster Musume 7
    ('f4caa012-4423-472e-8f17-deeffbf5a86b', '9781626922136'), -- Monster Musume 8
    ('1bb0b38e-8f7d-454f-b455-b7299aecf214', '9781626922785'), -- Monster Musume 9
    ('7a2d32a9-2769-4eab-bb49-405851570377', '9781626924390'), -- Monster Musume 10
    ('b88805a8-890c-4c45-bd24-adce7d873d6d', '9781626924666'), -- Monster Musume 11
    ('13b20a90-3337-402d-a5ea-794abff8c361', '9781626925175'), -- Monster Musume 12
    ('55b2ef35-0fb0-46df-90b2-e0bfac0a9610', '9781626927049'), -- Monster Musume 13
    ('4af57e88-910f-4d8f-8842-e8e3a1b6ad04', '9781626928312'), -- Monster Musume 14
    ('2e351fb5-1896-449b-8287-e2d1980cbe2a', '9781626929630'), -- Monster Musume 15
    ('2d3af1e6-e416-43c5-a224-b19a385ecba6', '9781645052371'), -- Monster Musume 16
    ('573ec929-29b9-4e07-a6e8-686f6ed544fd', '9781648279287'), -- Monster Musume 17
    ('eee6648a-94a0-4cc9-953e-7a1adcf92f80', '9798895616949'), -- Monster Musume 20
    ('6cfbed59-9639-4854-808a-bffe5a54df95', '9798898632083'), -- Monster Musume 21
    ('52b5dde2-9128-4474-94fe-8a5249d426b1', '9781646090976'), -- My Isekai Life: I Gained a Second Character Class and Became the Strongest Sage in the World! 1
    ('c3a6a3e1-637b-4726-abdc-853e3db71dec', '9781646090983'), -- My Isekai Life: I Gained a Second Character Class and Became the Strongest Sage in the World! 2
    ('31c8e316-dced-44f1-b4f9-bea4bd416edd', '9781646090990'), -- My Isekai Life: I Gained a Second Character Class and Became the Strongest Sage in the World! 3
    ('8fa4b6bf-3bd3-4e2d-a948-94898452e8f2', '9781646091003'), -- My Isekai Life: I Gained a Second Character Class and Became the Strongest Sage in the World! 4
    ('0c28eb45-fcea-4d30-bf9a-5bbf4fd56f52', '9781646091010'), -- My Isekai Life: I Gained a Second Character Class and Became the Strongest Sage in the World! 5
    ('b5b903b5-9ea0-437e-9885-95848b80607e', '9781646091027'), -- My Isekai Life: I Gained a Second Character Class and Became the Strongest Sage in the World! 6
    ('92a5b676-cfd6-4cb4-9c4b-917ff230f616', '9781646091034'), -- My Isekai Life: I Gained a Second Character Class and Became the Strongest Sage in the World! 7
    ('d8096be2-e23d-448d-a492-733933c83c43', '9781646091140'), -- My Isekai Life: I Gained a Second Character Class and Became the Strongest Sage in the World! 8
    ('5cec8c5b-16a9-4feb-820c-08bedef86491', '9781646091164'), -- My Isekai Life: I Gained a Second Character Class and Became the Strongest Sage in the World! 9
    ('5fbf107f-e047-4496-b923-6b51bb504c02', '9781646091256'), -- My Isekai Life: I Gained a Second Character Class and Became the Strongest Sage in the World! 10
    ('09e614ac-a7a8-49bb-8fb6-e52e6a597ae5', '9781646091485'), -- My Isekai Life: I Gained a Second Character Class and Became the Strongest Sage in the World! 11
    ('ef364a71-329b-4272-add0-b3e62d54b3c3', '9781646091669'), -- My Isekai Life: I Gained a Second Character Class and Became the Strongest Sage in the World! 12
    ('8894864c-e919-4f8a-a45d-111176b21984', '9781646092154'), -- My Isekai Life: I Gained a Second Character Class and Became the Strongest Sage in the World! 14
    ('8628c8bc-c090-4a08-9093-9abd2eff887d', '9781646092161'), -- My Isekai Life: I Gained a Second Character Class and Became the Strongest Sage in the World! 15
    ('a47c4c5b-cb5f-40d9-955c-1815542d939f', '9781646092178'), -- My Isekai Life: I Gained a Second Character Class and Became the Strongest Sage in the World! 16
    ('f1588884-ac7e-4b08-9e64-ab882106be58', '9781646093380'), -- My Isekai Life: I Gained a Second Character Class and Became the Strongest Sage in the World! 17
    ('f6852901-45ae-4583-b620-66af4f701559', '9781646093403'), -- My Isekai Life: I Gained a Second Character Class and Became the Strongest Sage in the World! 19
    ('0afb4080-b436-48b8-81c2-75ac85bafe9b', '9781646093427'), -- My Isekai Life: I Gained a Second Character Class and Became the Strongest Sage in the World! 21
    ('11f50cec-5b45-42ac-80c6-91c93702ee05', '9781646093434'), -- My Isekai Life: I Gained a Second Character Class and Became the Strongest Sage in the World! 22
    ('7cb8905a-acd8-456b-957c-fa0672274a8c', '9781638582571'), -- My Next Life as a Villainess Side Story: Girls Patch 1
    ('01d31c7c-a951-4cf2-a566-056ba17f1d3d', '9781685799687'), -- Nanse Usagi wa Koinu ni Muchuu 1
    ('6f4922e0-590d-4aa6-bd98-71a3380bd280', '9781421554884'), -- Naruto (omnibus) 4
    ('8aa888f3-55b2-41cd-a902-e48972bca05e', '9781421554891'), -- Naruto (omnibus) 5
    ('edabaf19-80ba-4afd-8da6-f3e94e4cfb3a', '9781421554907'), -- Naruto (omnibus) 6
    ('6756128d-5905-46b6-8622-ed90a1d3bf4c', '9781421554952'), -- Naruto (omnibus) 7
    ('bcd4442b-62df-4104-a662-2693f9562c67', '9781421573816'), -- Naruto (omnibus) 11
    ('f3dd7b8b-5735-42f1-9132-4ffa3bfddb84', '9781421573823'), -- Naruto (omnibus) 12
    ('469c9454-f992-44d7-b50e-07c17e203043', '9781421582535'), -- Naruto (omnibus) 13
    ('7505651b-8974-40f5-a2d4-06e84234052e', '9781421582542'), -- Naruto (omnibus) 14
    ('3b4d0512-e948-4fbf-8c01-a6b8352613eb', '9781421583419'), -- Naruto (omnibus) 15
    ('78b06db1-6254-4f97-a1b2-22ea1966c353', '9781421597065'), -- Naruto (omnibus) 23
    ('fb1f63af-2174-4d2f-a5db-4a87b8d4c71b', '9780929279589'), -- Nausicaä of the Valley of the Wind 1
    ('74c41472-3b76-4dc3-90ac-84021c1430c2', '9780929279596'), -- Nausicaä of the Valley of the Wind 2
    ('ba3d1929-9517-4d32-9180-5f401a1ce15e', '9780929279602'), -- Nausicaä of the Valley of the Wind 3
    ('748312ac-5f76-4bdf-b328-e4d06dc77b06', '9780929279619'), -- Nausicaä of the Valley of the Wind 4
    ('f36bb879-dee9-4628-bad9-ef0d691b3d83', '9781569707234'), -- Necratoholic 1
    ('87ae5156-bcd2-48cb-b151-93569392b470', '9780099504160'), -- Negima! 2
    ('8b623d07-4d49-497a-b590-c02c5714ccc5', '9780099506546'), -- Negima! 3
    ('031232df-09fd-4a9e-bbe5-85a21badb3b3', '9780099505006'), -- Negima! 4
    ('24531f1f-6adc-4d64-8cf2-ac8e787a2eb5', '9780345477859'), -- Negima! 5
    ('c2fd5f8e-a22f-429e-ac52-03715fa06d27', '9780099505037'), -- Negima! 6
    ('0e41f096-43f2-4b0e-be2d-075d9875fed0', '9780099505044'), -- Negima! 7
    ('fd4d63a4-6b1a-4dde-9d41-2b38a237eca1', '9781612621104'), -- Negima! 9
    ('7470e27d-dda6-42d7-84d6-b6ada93ac369', '9781612621111'), -- Negima! 10
    ('9d163589-b3cb-494b-a306-fdd99e6bdbcb', '9781612621128'), -- Negima! 11
    ('dec79f77-da75-494c-8ba2-130c1c890f0f', '9780345494634'), -- Negima! 12
    ('5d378833-d392-4417-8369-0bb3d161658b', '9780099506676'), -- Negima! 14
    ('1d06bda1-d0ad-4274-9f7c-9410e87bab86', '9780345496157'), -- Negima! 15
    ('bc4cb498-a1f1-484d-b48b-491887fbdc0d', '9780345499240'), -- Negima! 16
    ('0a31be9b-c78a-4e7a-bc1a-fe8883c9a624', '9781612623009'), -- Negima! 19
    ('370c97ab-1d5a-4152-9747-8d333c3dc711', '9780345505279'), -- Negima! 20
    ('0e6b19eb-8242-4227-91cb-7f532fb35a0e', '9781612623023'), -- Negima! 22
    ('5abfbe30-65c0-4e06-bfa8-dee243ee2773', '9781612623030'), -- Negima! 23
    ('b3847632-6454-4029-8fd7-3209ff9946c8', '9781612623047'), -- Negima! 24
    ('415dcc4e-f58f-4a84-a9c2-3b11800b9e6f', '9781612623054'), -- Negima! 25
    ('ca1e0a69-85f9-472c-9cab-69a38fd4b90f', '9780345521118'), -- Negima! 26
    ('fb619430-ae59-494c-9827-0fa63feee054', '9781612623078'), -- Negima! 27
    ('ada0e6e5-4c44-40fc-b6c5-69bece8543ed', '9780345521606'), -- Negima! 28
    ('ef286e6c-b685-4f15-b13e-e461148d614e', '9781935429579'), -- Negima! 30
    ('b22e997f-1a70-42f8-a1fc-f6166b036b2a', '9781935429586'), -- Negima! 31
    ('7df5c22b-558d-4f47-b8bc-ff4da2c86a14', '9781935429593'), -- Negima! 32
    ('27de4d85-3fa0-46f6-8141-295f0c3ac698', '9781612621159'), -- Negima! 33
    ('ff9ad0c8-1a72-423a-a7d9-62ac273df626', '9781612621166'), -- Negima! 34
    ('6e4fb148-8960-4870-8be3-26468f4f9802', '9781612622392'), -- Negima! 36
    ('2a17fd2d-dd7a-47f1-a07c-a8a6f22f7b0d', '9781612622439'), -- Negima! 38
    ('0719b9c1-6d11-4cb6-a959-7c62a9015382', '9781935429647'), -- Negima! Magister Negi Magi (omnibus) 3
    ('ab3d37de-96e0-4e0b-93a3-f3f9383f701b', '9781612620671'), -- Negima! Magister Negi Magi (omnibus) 4
    ('75bebef5-b2d4-4846-9486-98e6013685ef', '9781612620688'), -- Negima! Magister Negi Magi (omnibus) 5
    ('bca51e3c-05e2-4e67-a393-9ec9eeb66ad6', '9781612620695'), -- Negima! Magister Negi Magi (omnibus) 6
    ('87f88c6d-5d5d-4a16-81cb-644452ea2e28', '9781612629995'), -- Negima! Magister Negi Magi (omnibus) 7
    ('db5126a6-a502-4430-9ef2-9c9821400123', '9780345477859'), -- Negima! Magister Negi Magi 5
    ('fe8e79f0-3a7b-4dae-89eb-011262513093', '9780345499240'), -- Negima! Magister Negi Magi 16
    ('4f867dd4-74ec-4637-8b70-d93cd1af4c6e', '9780345521606'), -- Negima! Magister Negi Magi 28
    ('cec550dd-9865-4b4a-9602-84baa6d065f0', '9781935429579'), -- Negima! Magister Negi Magi 30
    ('8589f99d-aaf4-49ee-91ee-179217b73da9', '9781935429593'), -- Negima! Magister Negi Magi 32
    ('c7a30fbb-43a6-4f6e-bb2a-2857c9d2c1af', '9781612622392'), -- Negima! Magister Negi Magi 36
    ('4018f850-b865-44de-a884-be767a53b491', '9781612622439'), -- Negima! Magister Negi Magi 38
    ('85ef225c-b558-4e4c-8ca9-ce45f57917c3', '9781595825308'), -- Neon Genesis Evangelion: Campus Apocalypse 1
    ('b25c98e0-1585-4a0c-aac9-91750087c244', '9781595826619'), -- Neon Genesis Evangelion: Campus Apocalypse 2
    ('3acd79c8-84f1-42cb-bacd-8660cc1d839f', '9781595826800'), -- Neon Genesis Evangelion: Campus Apocalypse 3
    ('b3c4296d-1c96-419b-aeff-1bc090ce9524', '9781595826893'), -- Neon Genesis Evangelion: Campus Apocalypse 4
    ('9227b25a-02c8-4645-8792-01a252c167ae', '9781595825957'), -- Neon Genesis Evangelion: The Shinji Ikari Raising Project 7
    ('9007d1b0-3fe8-4b28-88b8-b24c43be436f', '9781632360861'), -- Ninja Slayer Kills 1
    ('80152e1a-ce17-42cc-a348-b67161ee6943', '9781974720774'), -- No. 5 (omnibus) 1
    ('9b4e81f7-e7fc-493f-a18a-029e57e58e0a', '9781632362797'), -- Noragami: Stray Stories 1
    ('a22b6d72-52e5-48f9-88c6-fe51656c68fb', '9781647292041'), -- Ochikadzuki ni Naritai Miyazen-san 1
    ('b1f50b08-a6e8-49ab-a9f9-2b748f0e9f1a', '9781647291426'), -- Ochikadzuki ni Naritai Miyazen-san 2
    ('1907d40c-04e5-4c3f-adc4-27065b3c69f4', '9781647291730'), -- Ochikadzuki ni Naritai Miyazen-san 3
    ('4bc05b27-e9c2-4504-8e6a-5c124381aa07', '9781647292133'), -- Ochikadzuki ni Naritai Miyazen-san 4
    ('48ed1738-be24-42ea-a701-5583220a24b0', '9781569714218'), -- Oh My Goddess!: Adventures of the Mini-Goddesses 1
    ('265b31d0-f189-4165-93a2-6076e26a3714', '9781569312599'), -- One or Double 1
    ('48ddd264-c828-4c8d-b7c8-f162e9101b85', '9781427864086'), -- Ossan Idol?! 1
    ('1b3d9807-2a4b-44f0-8d0f-bbb6c20c2d66', '9781685796013'), -- Outbride: Beauty and the Beasts 4
    ('6b0e5213-eaa9-4e65-a989-8474da73f3ce', '9781626922600'), -- Pandora In The Crimson Shell: Ghost Urn 4
    ('ca7afafe-7224-45d8-b306-d522999b4315', '9781935654728'), -- Paradise Kiss (named:Glamour Edition) 2
    ('8f29b6d7-a2c2-4ce3-a074-83c7ca60f4ad', '9781935654735'), -- Paradise Kiss (named:Glamour Edition) 3
    ('b3af79ae-d7e6-4368-a72f-24fdc5b8f098', '9781591824961'), -- Peach Girl 15
    ('59490633-8ba8-4e7e-8e9e-96c522c88ca1', '9781591824978'), -- Peach Girl 16
    ('6425333b-3c84-46c8-b037-da04f9e20ca2', '9781591824985'), -- Peach Girl 17
    ('560080ed-731f-4859-ab98-a9bbf77a07aa', '9781591824992'), -- Peach Girl 18
    ('9c578a00-c235-4028-be83-6e4d7c196e0e', '9781632361837'), -- Persona Q Shadow of the Labyrinth Side: P3 1
    ('de046d6b-2b8c-4c84-82fd-685b945e6e41', '9781632362766'), -- Persona Q Shadow of the Labyrinth Side: P3 2
    ('ca67e2e5-8aca-4479-a3f7-ff8cfa08bcc0', '9781974703838'), -- Pocket Monsters the Movie: I Choose You! Remix 1
    ('7ceabc62-d66b-480a-9708-5526b1f0f29f', '9781421538167'), -- Pokémon Adventures 30
    ('1bab91c6-2f72-443e-ad97-8d1a29225ae6', '9781421538174'), -- Pokémon Adventures 31
    ('9cafc740-7341-4249-9872-e869e5cb25a4', '9781421538181'), -- Pokémon Adventures 32
    ('fd31d29b-427a-4b33-8eb1-5c3831a095a4', '9781421539126'), -- Pokémon Adventures 33
    ('7db4aa1f-62b0-4758-b9fc-ed8048b7bdb7', '9781421539133'), -- Pokémon Adventures 34
    ('c4401da7-a1ad-41b5-abc3-070b5fdf3e14', '9781421539140'), -- Pokémon Adventures 35
    ('ad7f8129-e9bd-42e0-acd5-7b2aec62803e', '9781421542478'), -- Pokémon Adventures 36
    ('d63232aa-ca51-4141-a05e-a9b433498078', '9781421554044'), -- Pokémon Adventures 37
    ('746c33ca-7aa0-4e50-b640-f041c8ef8f0f', '9781421554051'), -- Pokémon Adventures 38
    ('590eaed0-765e-4808-87db-e3ee0b01ccb6', '9781421554068'), -- Pokémon Adventures 39
    ('98d64522-ed51-4476-afcd-04edb17a6e1b', '9781421561790'), -- Pokémon Adventures 40
    ('445bf041-b416-48ea-b65f-981a155cc74f', '9781421559001'), -- Pokémon Adventures 41
    ('9d19e601-0cb7-4670-8549-d8db1b911721', '9781421559018'), -- Pokémon Adventures 42
    ('70017df8-4589-4137-b1bf-bc0615b4a45f', '9781421584379'), -- Pokémon Adventures 52
    ('a932746d-94b0-4680-8314-0cbfd81c4fe1', '9781421584386'), -- Pokémon Adventures 53
    ('f62e44bd-c9c3-4135-98ff-6100f97f9377', '9781974721085'), -- Pokémon Adventures 54
    ('c8980501-f9a4-485b-a23a-52dc7738bf1e', '9781974721092'), -- Pokémon Adventures 55
    ('e1a39daa-02cf-4ff0-bd37-f8b8f7b94371', '9781974725854'), -- Pokémon Adventures 56
    ('588f7171-51e3-456e-bbea-666f4fa8f49c', '9781974726639'), -- Pokémon Adventures 57
    ('56025a2c-0aa1-46b6-97d1-df47e5519f05', '9781974727261'), -- Pokémon Adventures 58
    ('d18072f2-8487-49a7-8864-78dec005b8a3', '9781974729975'), -- Pokémon Adventures 59
    ('093adfdb-468a-4420-b019-9c49383db9cb', '9781974734603'), -- Pokémon Adventures 60
    ('99802321-86ff-4038-bab4-df54c143b61c', '9781974736409'), -- Pokémon Adventures 61
    ('064c5939-0d49-48bb-bb0a-fbc5660cc4a9', '9781536427059'), -- Pokémon Adventures: Omega Ruby and Alpha Sapphire 5
    ('0b8aff63-1fb1-4048-871d-04c33dacb772', '9781947194250'), -- Pop Team Epic 2
    ('1ebeb1a9-f417-4465-80f0-d82b50553b5f', '9798993347660'), -- Possibly the Greatest Alchemist of All Time 1
    ('3c03516b-9115-480e-8269-bb47b1ab2c7b', '9798993347677'), -- Possibly the Greatest Alchemist of All Time 2
    ('770e138d-a463-4a6d-9846-30866b35bd26', '9781626928183'), -- Precarious Woman Executive Miss Black General 1
    ('d5fb4f54-0bd4-4eba-a598-454c60fee044', '9781626929029'), -- Precarious Woman Executive Miss Black General 2
    ('2a302b23-db9f-4792-8f02-6f63b0e693cd', '9781626929975'), -- Precarious Woman Executive Miss Black General 3
    ('691b08f0-7870-46c6-a6ed-3d5636c1db11', '9781642751239'), -- Precarious Woman Executive Miss Black General 4
    ('b455b288-efde-40c3-935f-0bd3f7db6f7c', '9781645052418'), -- Precarious Woman Executive Miss Black General 5
    ('9fd92a42-b97e-4b1c-ba3b-3cad8ecb4e1d', '9781645057895'), -- Precarious Woman Executive Miss Black General 6
    ('edee7330-0fc2-4c08-a279-e09c8592682a', '9781648272936'), -- Precarious Woman Executive Miss Black General 7
    ('fae2a9df-a7bb-4d4c-8f40-478d13764b37', '9781638583318'), -- Precarious Woman Executive Miss Black General 8
    ('dcb4eb6c-94ab-48df-87fc-c7e23bf8f73c', '9781685795962'), -- Precarious Woman Executive Miss Black General 9
    ('ef3af6d3-5265-49be-b2ff-c9394077aceb', '9798888436295'), -- Precarious Woman Executive Miss Black General 10
    ('27f6813a-d1cd-4586-852a-3913c5792dc5', '9798891606500'), -- Precarious Woman Executive Miss Black General 11
    ('dee3fc15-5ad6-4e59-b4fd-6a5dc6305356', '9798893733204'), -- Precarious Woman Executive Miss Black General 12
    ('0a6ffe30-6e30-4c3f-a9c5-5cb679445378', '9780316270618'), -- Puella Magi Suzune Magica 3
    ('3e6e2dc0-ea79-43b2-86bc-cb2260200b89', '9798897659319'), -- Puniru is a Kawaii Slime (omnibus) 2
    ('8ca5c4a4-03ab-4be2-8c4a-bb527760b4bd', '9781569702055'), -- Rabbit Man 1
    ('af0f2de7-0e84-475a-aa5f-1fd6a10104ad', '9781569702062'), -- Rabbit Man 2
    ('815f0bf8-8d65-46cd-996d-487c609e536d', '9781421518909'), -- Ral Ω Grad 1
    ('22332b81-350e-4bc9-9db0-ad814047d1e9', '9781897376386'), -- Reading Club 1
    ('8704fa64-9b96-4fea-9c52-a445b78336ff', '9781897376393'), -- Reading Club 2
    ('ab1f9412-d9bb-4a35-b221-f71d8035445a', '9781634428217'), -- Renjoh Desperado 1
    ('02b5cd88-a52a-460f-a3d4-a141afe9d733', '9781634428231'), -- Renjoh Desperado 2
    ('23788278-e74e-4f1e-b710-c5e58faa6434', '9781646513659'), -- Rent-A-(Really Shy!)-Girlfriend 1
    ('92e94ba9-9147-43eb-a35c-9d7fa7753340', '9781591165002'), -- Revolutionary Girl Utena: The Adolescence of Utena 1
    ('5feeb527-09e6-48f8-b9db-122b5a8a6b25', '9781598163988'), -- Roadsong 1
    ('39deb66d-3642-4014-aa3c-5e605404145e', '9781598163995'), -- Roadsong 2
    ('c6dbcc26-c473-4320-a659-d8b64f354460', '9781427865991'), -- Roadsong 3
    ('095ac4e8-1d6f-4994-9101-a15c0cf84656', '9781421538310'), -- Rosario+Vampire: Season II 6
    ('7065b79c-3eac-495b-88d2-f25335e1db7a', '9781561635016'), -- Run, Bong-Gu, Run 1
    ('1cd4a731-ad20-46ad-888d-0652689167fb', '9781598168341'), -- Rure 1
    ('8f6a78f1-772f-442d-b5c0-5adb427cbf5c', '9781598168358'), -- Rure 2
    ('fe90678a-f8f3-43a4-83eb-17da9258f3f4', '9781598168365'), -- Rure 3
    ('00725128-f8d8-4bf4-a405-2fde6235e518', '9781892213129'), -- Sailor Moon 12
    ('df83e723-94bc-4bbc-a248-6dc2f084dd32', '9781892213242'), -- Sailor Moon 13
    ('883ef08b-9b1a-411b-90f6-7e1e004d8f8c', '9781892213266'), -- Sailor Moon 14
    ('c0814c9b-2485-4cf1-9bb6-e0c0d231e6cd', '9781892213396'), -- Sailor Moon 15
    ('a91953c8-a443-49e4-8f62-d97e440b51c4', '9781892213488'), -- Sailor Moon 16
    ('c04335f2-2345-4cfa-94ba-5a687372cdfa', '9781892213709'), -- Sailor Moon 17
    ('bb127d7e-a78b-46d6-b2ab-2e80bb0ec759', '9781892213976'), -- Sailor Moon 18
    ('aa3024bc-7e3d-4d2c-9540-9b7421dd6469', '9781594095238'), -- Samurai Champloo Film Manga 1
    ('07775bb1-5f5b-4c8f-bf4f-4ff9fe1d979d', '9781594095245'), -- Samurai Champloo Film Manga 2
    ('c08f4e93-bd62-4400-80ed-30165dc23fa2', '9781594095252'), -- Samurai Champloo Film Manga 3
    ('49834522-46de-4cf6-ab6f-148350cd325e', '9780345518132'), -- Sayonara, Zetsubou-Sensei 7
    ('d7b58547-1d7c-43ab-9dec-060d6befcd8d', '9781935429791'), -- Sayonara, Zetsubou-Sensei 9
    ('295f2431-a87a-48bc-90e9-c8623c87a0ab', '9781935429814'), -- Sayonara, Zetsubou-Sensei 11
    ('f24475ee-0eff-4f97-b20b-aac4e537879b', '9781787747401'), -- Scavengers Another Sky 1
    ('0fbbe5fc-be63-40a4-8765-31f3cf5bef6b', '9780316272223'), -- Scumbag Loser 1
    ('76c5bc07-bd58-44d8-8cdb-5faa4fed6da8', '9781974763931'), -- Seraph of the End: Vampire Reign 34
    ('cd65a973-b0a3-41dc-8daf-921cc333ffbd', '9798888775479'), -- Sheeta's Little Big World 1
    ('75c2f5b7-13a5-4ad2-95d9-0e35622cfdc5', '9798888775486'), -- Sheeta's Little Big World 2
    ('e037ba50-5bc2-41ad-b9d4-ccd00ea642b9', '9798891602335'), -- Shima-chan Chi no Tsugai Jijou 1
    ('930bd7d9-aae5-490a-ad7f-de69bbe78061', '9798891602342'), -- Shima-chan Chi no Tsugai Jijou 2
    ('5e071049-6a61-4ad9-9e25-d280bc82e198', '9781414316826'), -- Shinyaku Seisho 2
    ('64438a61-d617-47e3-9749-78995f02afd0', '9781414316819'), -- Shinyaku Seisho 3
    ('c40532b2-1609-4f6f-90ed-1744a0f50206', '9781414316833'), -- Shinyaku Seisho 4
    ('97a4dea2-bc7d-4919-b60f-02d56bcbfa06', '9781414316840'), -- Shinyaku Seisho 5
    ('f036872a-d2a6-4d27-a66f-3684e071db4f', '9781496420107'), -- Shinyaku Seisho 6
    ('16b3eace-5579-4eb2-b531-8ef5666320e0', '9798888770146'), -- Sketchy 1
    ('c51dbfde-f1a3-4ed8-ba71-d4dd8a499d44', '9798888770153'), -- Sketchy 2
    ('c84fca99-d237-4c5b-819b-964d9869a4c5', '9798888770160'), -- Sketchy 3
    ('60f4a65c-0f55-48a3-9053-58040a3a3238', '9798888770177'), -- Sketchy 4
    ('4a5792ce-90ee-4fc0-aa5e-63ab7281dbb9', '9798888770191'), -- Sketchy 6
    ('d3b2e408-a6cf-4dd8-b102-3a9ef560b1a4', '9781591826842'), -- Snow Drop 1
    ('d83af850-4601-4e70-8a92-ee45bece86af', '9781591826859'), -- Snow Drop 2
    ('f1784818-f68c-463b-b79b-deac5a0de970', '9781591826866'), -- Snow Drop 3
    ('2427b890-fd82-494f-8796-9626a2e1d090', '9781591826873'), -- Snow Drop 4
    ('cdec5245-e056-4bde-b30b-915a300d4c14', '9781591826880'), -- Snow Drop 5
    ('fa44f3da-ed96-44a9-aed1-9c15514289be', '9781591826897'), -- Snow Drop 6
    ('06263e14-9ec8-46d8-b4cb-d0ce6e3eca20', '9781595320438'), -- Snow Drop 7
    ('fc8c1bbb-902b-4ed2-9ca2-abbd6d5eab8a', '9781595320445'), -- Snow Drop 8
    ('589682bb-18f0-406f-b777-c9f48f48d69d', '9781595320452'), -- Snow Drop 9
    ('8eab1547-3e65-4f92-8cc4-2079796d98c2', '9781595320469'), -- Snow Drop 10
    ('e78472dd-c17a-4f56-bf0d-9f28636634b6', '9781595320476'), -- Snow Drop 11
    ('1b721acd-65c0-4660-827d-293eae7071c5', '9781595320483'), -- Snow Drop 12
    ('a24b0a66-67ce-418c-a22f-ef06dbbb8114', '9781974743773'), -- Snowball Earth 1
    ('1430cb58-b817-4dc9-ae65-ea8ea57301ed', '9781974746156'), -- Snowball Earth 2
    ('929e93e5-fe91-4b0a-81eb-1a13e7f7fc43', '9781974749140'), -- Snowball Earth 3
    ('97615d41-53e8-4012-9d7a-32e42e864ce4', '9781974751648'), -- Snowball Earth 4
    ('e50cbfcc-4cd5-4c36-94b2-0236250f6465', '9781974755264'), -- Snowball Earth 6
    ('f8e7f3ba-c9b7-45ef-928a-6358820a4f30', '9781974759040'), -- Snowball Earth 7
    ('5ce51fe0-9136-4082-b105-0e2d0727faec', '9781974761418'), -- Snowball Earth 8
    ('984939a4-6a13-4892-bcbe-757fb1ee8f54', '9798400902550'), -- Solo Leveling 11
    ('20b0f0d8-fe3d-45aa-9463-929b5d52b5d7', '9780759529151'), -- Spiral: Bonds of Reasoning 8
    ('ee5f24c3-e889-40b1-ba75-e5b5f0e60e63', '9780759529168'), -- Spiral: Bonds of Reasoning 9
    ('424c0faa-5bb4-484f-97fc-06e1f2bef068', '9780759529199'), -- Spiral: Bonds of Reasoning 12
    ('6e79262a-b539-4448-8f2d-62fdd0359c72', '9780759529212'), -- Spiral: Bonds of Reasoning 14
    ('09957ae7-a987-43a8-9a48-05ebcbcf21ab', '9780759529229'), -- Spiral: Bonds of Reasoning 15
    ('76889ae7-03b5-430d-9536-f8cc484ddcfa', '9781569713945'), -- Star Wars: Return of the Jedi 1
    ('3513b35c-c45d-4fc9-a42a-b6fa90379eef', '9781569713952'), -- Star Wars: Return of the Jedi 2
    ('fa031d66-d14a-4e76-90d6-589f5904721c', '9781569713976'), -- Star Wars: Return of the Jedi 4
    ('65b0df90-e1ec-4f20-a131-0122613b383a', '9781599616100'), -- Star Wars: The Phantom Menace 3
    ('8340ca14-d152-4a01-8601-3a80809658f9', '9781975399702'), -- Stomp, Kick, Love 1
    ('a4a6a335-2ad8-43a5-b818-a638110a30e5', '9781975399719'), -- Stomp, Kick, Love 2
    ('2f10dfad-5a21-4621-bef7-8aedcbfcaa34', '9781975399726'), -- Stomp, Kick, Love 3
    ('b156a22f-0680-46c7-bc88-b6478262370f', '9781975399733'), -- Stomp, Kick, Love 4
    ('4767466b-614f-47ab-80bd-4a44b686ea1b', '9781787742680'), -- Sword of the Titans 1
    ('8d50be98-58b6-4699-bd49-63ab700dd861', '9781569701348'), -- Taimashin: The Red Spider Exorcist 1
    ('01868a61-4908-438c-b369-2724efa2410e', '9781974740345'), -- Takopi's Original Sin (omnibus) 1
    ('46ed76da-c0e4-4630-9b66-96859aab88df', '9781421529134'), -- Tegami Bachi 1
    ('0de7ca98-a897-473c-8b7a-e8c231091d32', '9781421529509'), -- Tegami Bachi 2
    ('840fb82e-cbab-4a85-bb75-f7e7bf80ae82', '9781421529523'), -- Tegami Bachi 4
    ('56c83b4c-a708-491c-b678-c6d05240fd1e', '9781421533391'), -- Tegami Bachi 6
    ('5f1d8403-3654-49ac-990c-84ba4214c093', '9781421579696'), -- Tegami Bachi 18
    ('5ae0a8b9-e02e-4f2b-90b0-e757c8de24d9', '9798855416176'), -- The Alchemist Who Survived Now Dreams of a Quiet City Life: Cycle of the Elixir 3
    ('252046bf-babd-4c0c-84b5-a4513b9cee41', '9798400900082'), -- The Boxer 1
    ('4f57421b-40c2-4bc4-88b5-eca07f276c30', '9798400900112'), -- The Boxer 2
    ('eae3ecb8-466f-45e2-bcc3-ea48b2efcafe', '9798400904370'), -- The Boxer 13
    ('24dfe18c-4d98-4773-8cef-44aee1425698', '9781421508993'), -- The Cain Saga 5
    ('2efb3e46-a3a5-4724-a1f0-2c9a6208ed20', '9781648278440'), -- The Country Without Humans 1
    ('01784ca1-762c-48c8-b72e-7eedad1f16bf', '9781638581611'), -- The Country Without Humans 2
    ('c1a47271-3201-4487-ae7b-77469514b01b', '9781638583608'), -- The Country Without Humans 3
    ('b41194e3-596d-43ab-9c58-977572031d01', '9781638589839'), -- The Country Without Humans 4
    ('dd7f1594-d3bc-4c2d-8551-edce61a1d372', '9798888437742'), -- The Country Without Humans 5
    ('918cbd0e-8644-48a2-88db-6af1f8a32d63', '9781421511832'), -- The Gentlemen's Alliance † 1
    ('6771b074-e5b2-475e-bdea-1903bdf7284f', '9781421511849'), -- The Gentlemen's Alliance † 2
    ('5c65079f-5f8f-4891-abb9-06a641b80eef', '9781421511856'), -- The Gentlemen's Alliance † 3
    ('a391b923-b5f7-401b-985a-938abdc4bf5b', '9781421511863'), -- The Gentlemen's Alliance † 4
    ('c3f2d0b3-8fe6-454e-8fdf-e22db15dfcb4', '9781421517308'), -- The Gentlemen's Alliance † 5
    ('6d04b12f-4945-4f76-b23c-4178fd3646f2', '9781421519395'), -- The Gentlemen's Alliance † 6
    ('9aee9883-28c5-4942-9499-fa5deeecea39', '9781421519739'), -- The Gentlemen's Alliance † 7
    ('f2716849-4339-4544-a8e4-8afb7a2561d3', '9781421522579'), -- The Gentlemen's Alliance † 8
    ('bd6da342-3742-4950-89ab-be31c653ea18', '9781421525969'), -- The Gentlemen's Alliance † 9
    ('11857e98-aab5-40f1-814e-3e6eb8bdc0b6', '9781421530765'), -- The Gentlemen's Alliance † 10
    ('11cb5b18-9b7e-4680-9208-2d0ede86da87', '9781685796556'), -- The Great Snake’s Bride 1
    ('0792a6b3-ad11-48ef-977a-180aef13e604', '9798888430460'), -- The Great Snake’s Bride 2
    ('2a8a7761-b4fd-48f6-978e-8ee0ad7a12b0', '9798888433911'), -- The Great Snake’s Bride 3
    ('188e5b89-973c-4265-b4f4-dbc087031dea', '9798891600584'), -- The Great Snake’s Bride 4
    ('83e08e8d-70dd-43a4-8b29-7072275a64c2', '9781975380328'), -- The Hachioji Specialty: Tengu's Love 1
    ('e9c8f446-39d9-4f7c-be44-16a7f9c0c9fc', '9781685794651'), -- The Invisible Man and His Soon-to-Be Wife 1
    ('6fe90d55-4791-4f21-ae09-04e8e6e5d743', '9781685794606'), -- The Invisible Man and His Soon-to-Be Wife 2
    ('50809636-a632-4e2f-9f50-df84db8ad64e', '9798888433928'), -- The Invisible Man and His Soon-to-Be Wife 3
    ('e647fa5f-7f7c-4dd8-bfc8-af7cb37c52d0', '9798891604940'), -- The Invisible Man and His Soon-to-Be Wife 4
    ('17bc9d02-84b4-487d-8ad4-c0ab9e230cb9', '9798891602922'), -- The Lady Knight and the Beast-Eared Child 1
    ('f4f7939c-1e67-44dc-8318-4fa1bdf86b87', '9798891602939'), -- The Lady Knight and the Beast-Eared Child 2
    ('3d7370cc-1ab1-4432-b5ab-658493afcb72', '9798891609525'), -- The Lady Knight and the Beast-Eared Child 3
    ('87ecb5b2-e529-47ea-ac1f-f423c30129cd', '9798893735390'), -- The Lady Knight and the Beast-Eared Child 4
    ('dddecb20-b43d-44c2-8a3f-1c8b05f44792', '9781421523323'), -- The Legend of Zelda: Four Swords 1
    ('25e887d8-9dfb-4c8c-9fb5-3283c6595885', '9781421523279'), -- The Legend of Zelda: Ocarina of Time 1
    ('dffed75b-62ea-4ca7-9246-836b963e5b06', '9781421523286'), -- The Legend of Zelda: Ocarina of Time 2
    ('270a5667-0e95-4c2a-940d-a29176f4b8e1', '9781421537245'), -- The Legend of Zelda: Phantom Hourglass 1
    ('f7cc80da-1f66-49d1-a833-a855fac1105b', '9798855406962'), -- The Other World's Books Depend on the Bean Counter 5
    ('7d1bee44-11bf-45ad-b725-90b7add33431', '9798400901607'), -- The Perks of Being an S-Class Heroine 1
    ('b9f7bf4e-9ae7-4bab-9630-445eb1de844d', '9798400901928'), -- The Perks of Being an S-Class Heroine 2
    ('e4bb5f17-b732-40ed-8eb9-6f67c13aa228', '9798400902260'), -- The Perks of Being an S-Class Heroine 3
    ('cd95cd02-ec8b-407d-a96d-43d0d1fd2c4e', '9798400903250'), -- The Perks of Being an S-Class Heroine 4
    ('cd1af748-fcab-4132-8018-8239fd594c90', '9798400903267'), -- The Perks of Being an S-Class Heroine 5
    ('f7e411b1-bb89-495e-97b4-be9b738995be', '9798400903274'), -- The Perks of Being an S-Class Heroine 6
    ('4da9e178-c04b-487c-b60a-3ba2315660d1', '9781896597850'), -- The Push Man 1
    ('0478703c-7cc2-421b-8611-99c4683f9036', '9798400905254'), -- The Remarried Empress 10
    ('5c0f1a4a-53c0-4577-84ef-3348dfc45bd2', '9781593073060'), -- The Ring 0: Birthday 1
    ('9e0e5f3c-bbd6-48c1-aca1-e2b3dd77120f', '9781593072674'), -- The Ring 4: Birthday 1
    ('8fd7fbcb-79b9-41ee-bd64-cce6bdfbc525', '9781427872289'), -- The Snake Who Loved a Sparrow 1
    ('356ff60d-e74c-4f9f-b172-51ec111fffe7', '9781569700365'), -- The Spiral of Sand 1
    ('71dc7bcb-38cc-4ee3-8ace-caa614463575', '9781975360542'), -- The Summer Hikaru Died 1
    ('b6d341db-2c49-471c-9394-b6e68b81ea10', '9781975371036'), -- The Summer Hikaru Died 2
    ('4b05343f-1200-4501-bb1f-7ce767dc8d3f', '9781975392765'), -- The Summer Hikaru Died 3
    ('afbbaef1-dc7d-4c54-8835-4e85f451d48b', '9781975398620'), -- The Summer Hikaru Died 4
    ('7586687c-3c0f-46b0-9790-d351b598c993', '9798855414592'), -- The Summer Hikaru Died 5
    ('fd76577f-6965-4a7c-8ea7-1487c9b4fd37', '9798855419757'), -- The Summer Hikaru Died 6
    ('24183c51-1d20-4e8c-aec6-9c35e8c88ec8', '9798855430646'), -- The Summer Hikaru Died 7
    ('c09c49b9-2104-4a1b-8032-ab152c0fe45d', '9798855437799'), -- The Summer Hikaru Died 8
    ('840264de-6b3b-45f1-af6e-e955be577b3e', '9798400901300'), -- The Uncanny Counter 1
    ('5c6aff94-4498-4055-ab5f-e2075eda2088', '9798400901324'), -- The Uncanny Counter 2
    ('bbd28dfa-05db-4b03-8f53-f2807c3bdcb5', '9798400901348'), -- The Uncanny Counter 3
    ('90c56ded-eb02-4c64-aad5-fa30ad950eef', '9798400901379'), -- The Uncanny Counter 4
    ('b0389abd-e2b3-473a-87ba-b59a7f11dd86', '9798400901386'), -- The Uncanny Counter 5
    ('80eb2597-9d6c-43c4-8c39-ce177154578a', '9798400900808'), -- The Villainess Turns the Hourglass 1
    ('8276d803-7314-4adc-a67e-c1dfdbf566e2', '9798400900983'), -- The Villainess Turns the Hourglass 2
    ('723e9bc4-490d-497b-bb01-ccb437eabdf5', '9798400901003'), -- The Villainess Turns the Hourglass 3
    ('9bdc25bc-bc75-4aa8-a2e7-036f45e27002', '9798400901829'), -- The Villainess Turns the Hourglass 4
    ('05623749-3d10-4f12-89a1-eccc099562ae', '9798400901843'), -- The Villainess Turns the Hourglass 5
    ('825936a9-2d5f-41db-a5e5-19c70377754d', '9798400901867'), -- The Villainess Turns the Hourglass 6
    ('3794bdb7-7952-47e2-aea0-bd119599d815', '9798400903380'), -- The Villainess Turns the Hourglass 7
    ('6224207d-f15c-4670-9b82-3c37fef68173', '9781626928206'), -- The Voynich Hotel 1
    ('6e8876a9-711d-4132-8c0a-a44e146bd791', '9781626929296'), -- The Voynich Hotel 2
    ('28fa3cdf-23f3-4390-82da-eeeae437f943', '9781626929876'), -- The Voynich Hotel 3
    ('5d490af9-ebac-4c8e-b544-282a36cbd7f4', '9780345514608'), -- The Wallflower: Yamatonadeshiko Shichihenge (omnibus) 1
    ('ba872154-2392-4025-9597-0f7adc91c5ad', '9798898632632'), -- The Weakest Tamer Began a Journey to Pick Up Trash 8
    ('6c8532f3-6dd4-4539-8b9e-5d4dd2e5dbff', '9798855428285'), -- The World's Strongest Rearguard: Labyrinth Country's Novice Seeker 9
    ('d8b2208f-7d1b-443a-8a29-e97fd3559c05', '9781647294007'), -- Thunder 3 1
    ('adba2dbe-a7dd-4a08-b330-41aa6a99fa5c', '9781647293864'), -- Thunder 3 2
    ('87a6dc25-ba0d-4dae-b460-0571374efe25', '9781647294434'), -- Thunder 3 3
    ('ab4622b3-172f-4980-8bb5-06c80e19e54b', '9781647294441'), -- Thunder 3 4
    ('b781383c-45cb-4a8e-9b9a-9825f1cdca0d', '9781647294458'), -- Thunder 3 5
    ('137c8595-983a-435f-92a4-b3f925cc6859', '9781647294632'), -- Thunder 3 6
    ('135ae956-5c08-4c69-abf2-fa6363a4be09', '9781647294915'), -- Thunder 3 7
    ('069af0df-f938-4aa4-808b-86fcb8e9463e', '9781685793357'), -- Thunderbolt Fantasy (omnibus) 1
    ('5b0e71f9-61e1-41dc-ad97-f1f8dba7d70f', '9781685793364'), -- Thunderbolt Fantasy (omnibus) 2
    ('83ed90bd-89be-47a2-a19d-5b66d71d6ba6', '9781421560755'), -- Tiger & Bunny: The Beginning 1
    ('edd08652-a424-41b3-b475-f645ba719971', '9781947804067'), -- To Love Ru (omnibus) 2
    ('784c5c0c-88c9-4f1a-ae24-f9fb36aad593', '9781947804081'), -- To Love Ru (omnibus) 3
    ('9d275d1f-a0a4-4443-93eb-733f2fa17f06', '9781947804111'), -- To Love Ru (omnibus) 4
    ('7d74dd04-f3e3-4494-9bd9-a11fc3b7f4b3', '9781947804159'), -- To Love Ru (omnibus) 5
    ('7539dda9-5d91-449b-8ce9-22c430627d46', '9781947804234'), -- To Love Ru (omnibus) 6
    ('b9e2c2ee-6965-4f5a-88f3-38db691031d8', '9781947804319'), -- To Love Ru (omnibus) 7
    ('717703bb-9331-41ab-97c8-471b441737eb', '9781947804340'), -- To Love Ru (omnibus) 8
    ('0da04a5e-8fd1-4b30-9c9f-4ba30daead4c', '9781947804395'), -- To Love Ru (omnibus) 9
    ('8643b269-bdd8-4405-aab1-f4147383ee8a', '9781975373252'), -- Tokyo Babylon (named:CLAMP Premium Collection) 1
    ('7228b4fe-b842-4c94-a753-bba7c674e901', '9781975373276'), -- Tokyo Babylon (named:CLAMP Premium Collection) 2
    ('e88e8b9b-916d-4980-b8c6-7f8a4b42f699', '9781975373290'), -- Tokyo Babylon (named:CLAMP Premium Collection) 3
    ('7e5214ad-1bd8-42b2-a7e1-e35367238468', '9781975373337'), -- Tokyo Babylon (named:CLAMP Premium Collection) 5
    ('a93c298d-ae11-4c2e-a086-9f1232d9b920', '9781975373351'), -- Tokyo Babylon (named:CLAMP Premium Collection) 6
    ('931cdb05-2834-4fb5-ac62-cf147dfe74d2', '9798891604858'), -- Tokyo Revengers (omnibus) 15
    ('f544fc53-66e6-4362-aad5-9a0fa9d1559f', '9798893733938'), -- Tomo-chan is a Girl! (omnibus) 1
    ('a6f424f1-29cd-49a4-b83b-cb6ad479223c', '9798893733945'), -- Tomo-chan is a Girl! (omnibus) 2
    ('bfbbce0b-1806-4cae-856d-bb644a492482', '9781616557362'), -- Tony Takezaki's Neon Genesis Evangelion 1
    ('0607c8b1-f66d-4101-b0d2-512c6587e7cd', '9781974746064'), -- Twisted-Wonderland: The Manga—Anthology 2
    ('4128a215-c216-4a1d-9ca4-3fc6fdca2b2a', '9781626927483'), -- Ultra Kaiju Anthropomorphic Project feat. POP Comic code 1
    ('bf16af4f-dce0-4161-a727-d1a0fdbb071b', '9781626928091'), -- Ultra Kaiju Anthropomorphic Project feat. POP Comic code 2
    ('4c7671d3-4299-4795-afa1-8f7192fedf96', '9781626929234'), -- Ultra Kaiju Anthropomorphic Project feat. POP Comic code 3
    ('025943a4-9a51-4a45-9cda-3404dc32fd76', '9781642757514'), -- Ultra Kaiju Anthropomorphic Project feat. POP Comic code 4
    ('c2e5b6b3-7d96-40d6-9842-3371efa145a5', '9781772940572'), -- Umehara: Fighting Gamers! 1
    ('5d4dec2f-0dc9-4f9d-95c1-1b4f1fda5ea2', '9781772940589'), -- Umehara: Fighting Gamers! 2
    ('983e1aea-e78b-4f62-8800-ce8351ae7820', '9781772941876'), -- Umehara: Fighting Gamers! 3
    ('a3e619ce-0607-4f53-81b8-6fa4b4b022b8', '9781772941883'), -- Umehara: Fighting Gamers! 4
    ('8746de94-b3c6-41a0-85c5-c38ba4968deb', '9781772942460'), -- Umehara: Fighting Gamers! 5
    ('6fabe98a-1dcd-4d30-b9e7-f79ff59a916b', '9781911720263'), -- Under the Oak Tree 3
    ('36424cf2-2c94-4b0e-9479-3c034b9ede39', '9781546110477'), -- Unico 2
    ('b407bd15-01d8-4e8b-8f23-ba64d6b40c00', '9781772943610'), -- Veil 1
    ('fe8c521b-85c2-47fa-b79d-381f69872c22', '9781772943696'), -- Veil 2
    ('0cd4a4de-cc85-4abe-9b22-52e6e09d54ce', '9781772943870'), -- Veil 4
    ('24d2d081-ab95-49e5-8da3-5bd3e00a4f90', '9781598165296'), -- Voices of a Distant Star 1
    ('3c639a35-b016-4ad4-bbbd-7d075fed2923', '9781427890023'), -- Waiting for You at the End of the Runway 1
    ('e5a755a6-a932-4571-ac39-897cb00eeaec', '9781427872470'), -- Welcome Back, Aureole 1
    ('d1ea1964-74cf-4c9a-8514-2837aad602d5', '9798893733907'), -- What It Means to Be You 1
    ('a459f30a-15c4-4cda-9f14-63f92a482c4f', '9798893737943'), -- What It Means to Be You 2
    ('5db1f1f4-34dc-4060-bf99-4b07bd92a4bb', '9798893737967'), -- What It Means to Be You 4
    ('7335774f-5bf2-4f2c-9ff2-4589850884d4', '9781975389185'), -- When the Villainess Seduces the Main Heroine 1
    ('08fe1d46-8089-44da-9e95-944fad7b3c37', '9798855406948'), -- When the Villainess Seduces the Main Heroine 2
    ('e70e5de5-7d0e-43e5-bab2-2ef2f4c1e1f5', '9781596970816'), -- Witch Class 1
    ('7428528d-695f-4d2c-8a5f-1b3f5ebf52f8', '9781596970823'), -- Witch Class 2
    ('78329b8f-1cac-4b57-a5f6-83d01cf573b6', '9781591165910'), -- Wolf's Rain 1
    ('aa9934cc-558a-4459-92f6-39420a82a760', '9781591167181'), -- Wolf's Rain 2
    ('d1e351be-cdd4-4b5d-be11-8f9cbde8f4c1', '9781632368614'), -- Wotakoi: Love is Hard for Otaku (omnibus) 4
    ('764eff5f-abd2-4521-8c5f-826f8c8b6d9c', '9781646510153'), -- Yamada-kun and the Seven Witches (omnibus) 5
    ('70f16378-ba90-4c06-ba2e-08b37f0eb958', '9781591166146'), -- Yu-Gi-Oh! 8
    ('cb159eeb-4ec2-453f-8c90-66b7536ddf8b', '9781591167716'), -- Yu-Gi-Oh! 10
    ('1cb9f3df-1b7b-483b-8e9b-1ab66d4b871a', '9781421502779'), -- Yu-Gi-Oh! 20
    ('7668ef96-4010-4bd0-b06e-3c97668aa76c', '9781591168782'), -- Yu-Gi-Oh! 32
    ('810be6d2-25b5-44b6-a5df-3406d317415e', '9781421501512'), -- Yu-Gi-Oh! 33
    ('e731ce49-f4e2-4116-8cdd-9e5b60452af7', '9781421504094'), -- Yu-Gi-Oh! 34
    ('9879fb4a-9acd-47d5-b4f7-c593e8bc8a36', '9781421506937'), -- Yu-Gi-Oh! 35
    ('e3273313-3775-48e8-b931-3cb51a592fdc', '9781421506944'), -- Yu-Gi-Oh! 36
    ('758988ee-6f1c-4081-8556-06e8ef5af4c7', '9781421513287'), -- Yu-Gi-Oh! 37
    ('81aa3fb2-1685-4d93-bd42-0eeb801473a1', '9781421515151'), -- Yu-Gi-Oh! 38
    ('f3eb87fe-c4e2-4584-bb37-e8c3ecfc3bdb', '9781975357276'), -- Yuri Life 1
    ('06155c59-16c1-4278-9d57-680f7b3b5d76', '9781975359126'), -- Éclair: A Girls' Love Anthology That Resonates in Your Heart 4
    ('df6c0664-4f4f-4d57-8284-1c4fa021560d', '9781975318741') -- Éclair: A Girls' Love Anthology That Resonates in Your Heart 5
)
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, why, checked_by, rules)
select distinct on (v.series_id, v.isbn) v.series_id, v.isbn, v.edition, v.number, 'confirmed', null, 'person', 2
from book b join public.volumes v on v.id = b.id and v.isbn = b.isbn
on conflict (series_id, isbn) do update
set verdict = excluded.verdict, why = excluded.why, checked_by = 'person', checked_at = now();

-- 3. Loveless was linked to another manga of that name (by Rie Arai); its books are Yun Kouga's.
update public.series
set anilist_id = 30090, title_romaji = 'LOVELESS', title_english = 'Loveless', title_native = 'LOVELESS',
    status = 'RELEASING', genres = '{Fantasy,Mystery}', cover_color = '#f19343',
    cover_url = 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/medium/bx30090-kM4pN28Mi0Nx.png'
where id = 'abd83744-5a54-434f-afaf-9e25a2dbf15b' and anilist_id = 40113
  and not exists (select 1 from public.series o where o.anilist_id = 30090);
