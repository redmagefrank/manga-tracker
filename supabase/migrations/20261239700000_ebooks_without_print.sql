-- The 387 books saved under an ebook's ISBN with no print ISBN found (Frank, Dec 26: clear 229,
-- remove 158). Each row is matched by its id and the ebook's ISBN, so one that has been corrected
-- since is left alone, and the migration is safe to run again.

-- 1. Probably printed, but the print ISBN wasn't found (24 of them held a light novel's ebook):
--    only the ebook's ISBN and cover go, so the volume is looked up again. The volume and its
--    marks stay. One entered by hand stays marked as such, so no lookup can remove it.
with book (id, ebook) as (
  values
    ('5ac35223-71f8-4e57-a317-6befbf9bbb61'::uuid, '9798895619001'), -- 100 Ghost Stories That Will Lead to My Own Death 2
    ('ccd0562e-5b65-46fb-a02b-10d8444b8fcb'::uuid, '9781636992129'), -- 1122: For a Happy Marriage 7
    ('e12c7685-6bbd-47c3-aff7-bc0318684963'::uuid, '9781636990224'), -- A Condition Called Love 7
    ('c54a7eb3-99e8-4bed-ad5a-889fd1c47739'::uuid, '9781636993461'), -- A Condition Called Love 8
    ('65a0f3de-d510-43a1-ab65-3a7defe7fa54'::uuid, '9781636996028'), -- A Condition Called Love 9
    ('243156e3-1e42-485c-9911-f8045b1a752d'::uuid, '9781684913978'), -- A Condition Called Love 10
    ('ea4c4b81-20e7-4610-9ded-795bab2b70d0'::uuid, '9798894784915'), -- A Condition Called Love 16
    ('d494a379-fc40-444a-9a4e-eb4bbe87e82c'::uuid, '9781974767229'), -- A Star Brighter Than the Sun 6
    ('c0b8698d-d2d0-426f-9154-b5354c69a251'::uuid, '9781648278488'), -- Alice in the Country of Clover - Cheshire Cat Waltz 2
    ('216f4e75-3125-46f6-b544-4551c32b90d7'::uuid, '9781648278495'), -- Alice in the Country of Clover - Cheshire Cat Waltz 3
    ('008ce345-1aa3-491c-b9bb-a6b7b910d0b4'::uuid, '9781648278501'), -- Alice in the Country of Clover - Cheshire Cat Waltz 4
    ('58500c89-e75d-455a-baaf-3d50e877720e'::uuid, '9781648278518'), -- Alice in the Country of Clover - Cheshire Cat Waltz 5
    ('8e1a825b-ae0a-464d-9bc4-23f5b5c645f7'::uuid, '9781648278525'), -- Alice in the Country of Clover - Cheshire Cat Waltz 6
    ('10d70720-4441-4f9c-b20d-51546ee027a3'::uuid, '9781648278532'), -- Alice in the Country of Clover - Cheshire Cat Waltz 7
    ('b77ddb4e-c85e-4568-aa9a-8efaf039ea3a'::uuid, '9781648278556'), -- Alice in the Country of Clover: Knight’s Knowledge 2
    ('b51aa03e-0baa-4afa-936e-5a375badb233'::uuid, '9781648278563'), -- Alice in the Country of Clover: Knight’s Knowledge 3
    ('c360f5df-7659-4ea7-941f-e8c6259459ac'::uuid, '9781648278662'), -- Alice in the Country of Hearts: The Mad Hatter's Late Night Tea Party 2
    ('eceb6af4-9090-4cb5-b298-cd883bce612c'::uuid, '9781648278686'), -- Alice in the Country of Joker: Circus and Liar’s Game 2
    ('09c61554-ffb4-4e95-91d8-f13f882f1b74'::uuid, '9781648278693'), -- Alice in the Country of Joker: Circus and Liar’s Game 3
    ('5597af77-4e85-4790-a540-b8812673561d'::uuid, '9781648278709'), -- Alice in the Country of Joker: Circus and Liar’s Game 4
    ('a03ce3d6-3b69-413e-bed1-df2e59dd1e71'::uuid, '9781648278716'), -- Alice in the Country of Joker: Circus and Liar’s Game 5
    ('d72e263d-10d4-4a72-a2b9-474d4866d02c'::uuid, '9781648278723'), -- Alice in the Country of Joker: Circus and Liar’s Game 6
    ('8377f6e2-e028-46d5-9bf7-bbe0ce3776bb'::uuid, '9781648278730'), -- Alice in the Country of Joker: Circus and Liar’s Game 7
    ('ade78fbc-4bfe-4392-ba31-2e807602c028'::uuid, '9798894783352'), -- Ashita no Joe: Fighting for Tomorrow 1
    ('0c9d453d-fba3-4d4b-8815-6e61d6340c57'::uuid, '9798894785417'), -- Ashita no Joe: Fighting for Tomorrow 2
    ('40f2da24-d870-4f05-aaef-07c8aa12c9f4'::uuid, '9798894786780'), -- Ashita no Joe: Fighting for Tomorrow 3
    ('196368c9-6f1a-4972-951a-a721c32d2174'::uuid, '9781975312480'), -- Banished from the Hero's Party, I Decided to Live a Quiet Life in the Countryside 2
    ('a73d9297-8ce9-4f21-a02f-af955a3d84e2'::uuid, '9798855434026'), -- Banished from the Hero's Party, I Decided to Live a Quiet Life in the Countryside 15
    ('04d68530-8f85-471e-95cf-c98cf0b3ebc3'::uuid, '9781974702312'), -- Bloody+Mary 10
    ('f76b4011-b85c-4fb1-a649-2cbaf2eb2e2a'::uuid, '9798889334880'), -- Blue Lock 25
    ('32c0d8a1-c549-4a25-aa80-db40bc1cf8ba'::uuid, '9798894784212'), -- Blue Lock 30
    ('7d98fa3d-b1b0-4344-9394-5917845a73dd'::uuid, '9798894785189'), -- Blue Lock 31
    ('3065569b-5b00-48c4-9afc-4ab2c47124f7'::uuid, '9798894785820'), -- Blue Lock 32
    ('a9f3ddd7-a043-4737-83c4-4dd807b1eb08'::uuid, '9798894786834'), -- Blue Lock 33
    ('e49301de-f224-42eb-b144-b08b9420c0c0'::uuid, '9798894787626'), -- Blue Lock 34
    ('f9da50e9-b008-49d5-ac07-31f833b5d485'::uuid, '9798894788357'), -- Blue Lock 35
    ('d479fc1c-673d-4948-b5f1-5db5c0d2bbec'::uuid, '9798898300340'), -- Blue Lock 36
    ('1a2eb362-9285-45ae-84a6-90f7ff15d828'::uuid, '9781718369320'), -- By the Grace of the Gods 18
    ('f6a37575-0bfe-4cb0-9c7b-c2108013d090'::uuid, '9781718343245'), -- Campfire Cooking in Another World with My Absurd Skill 13
    ('e1633c4c-4023-475f-a433-44c142ab1e88'::uuid, '9781642733259'), -- Captain Corinth: The Galactic Navy Officer Becomes an Adventurer 4
    ('67e4ad2a-68ec-4969-95aa-34c6fddeccd6'::uuid, '9781642733761'), -- Captain Corinth: The Galactic Navy Officer Becomes an Adventurer 6
    ('c21d3c3f-f11b-4b2d-a799-6727eaa7a65c'::uuid, '9781636992297'), -- Cells at Work: Platelets! 3
    ('74d8f781-52c3-4e98-bad0-3b965aa40130'::uuid, '9781636994680'), -- Cells at Work: Platelets! 4
    ('f27ba370-353d-460e-9952-a732e48e113c'::uuid, '9781975333737'), -- Cirque Du Freak 5
    ('13569bd5-c288-4ea7-947a-6cf3974b62cb'::uuid, '9798887079868'), -- City Hunter (omnibus) 1
    ('ced0ee62-7511-49c3-bd43-8443ad6e4da8'::uuid, '9798887079448'), -- City Hunter 1
    ('8dc0392f-6a53-4952-be7d-39455c7fe6d6'::uuid, '9798887079448'), -- City Hunter 2
    ('870a9d87-37bb-4a8e-999e-f09ea6a5ecaf'::uuid, '9798887079448'), -- City Hunter 3
    ('40767ebf-317d-4058-8525-619dbfeeb77d'::uuid, '9798887079851'), -- City Hunter 4
    ('24dc9823-6fe4-4d88-823c-b8a892d2394a'::uuid, '9798887079851'), -- City Hunter 5
    ('f1d35727-1539-4c08-8f1b-ba49146f3a5b'::uuid, '9798887079851'), -- City Hunter 6
    ('9aeb4cec-3d40-4a87-bfc3-e2283b5e7383'::uuid, '9781974767991'), -- Colette Decides to Die 8
    ('fcd5fdb4-3c0e-44e0-9f88-0422f67eaf95'::uuid, '9781427861382'), -- Dark Metro 3
    ('4ba9b321-7ff4-424a-87d6-4833b6d1c6f6'::uuid, '9781975320850'), -- Death March to the Parallel World Rhapsody 16
    ('e51f7251-e592-4a30-82df-f41a8dbc72b2'::uuid, '9781975320874'), -- Death March to the Parallel World Rhapsody 17
    ('7799139f-a4df-42bc-a57c-9fe4a1a4171e'::uuid, '9781975343965'), -- Death March to the Parallel World Rhapsody 18
    ('f9808f0b-0c01-429e-bb59-4308438be601'::uuid, '9781975362706'), -- Death March to the Parallel World Rhapsody 25
    ('dc6b81fd-03ea-4aa3-bd00-84b52ce74602'::uuid, '9781974751136'), -- Demon Slayer: Kimetsu Academy 4
    ('b46173af-32fd-42c2-9b99-96d05d66eec4'::uuid, '9781974754250'), -- Demon Slayer: Kimetsu Academy 5
    ('5d2f9323-90b6-460e-a359-9600bcbeb7a2'::uuid, '9781974729852'), -- Demon Slayer: Kimetsu no Yaiba - Stories of Water and Flame 1
    ('dee5011c-1bcb-47b1-8a82-ad2870b11318'::uuid, '9781421562742'), -- Detective Conan 1
    ('f3c2f2d1-44b0-4552-a8b0-7a9692f9a2b4'::uuid, '9781421562759'), -- Detective Conan 2
    ('8e885f24-aac7-461b-8639-6e0b4b910192'::uuid, '9781636990583'), -- Dr. Ramune: Mysterious Disease Specialist 4
    ('ce792c1d-2a23-4704-9888-af65b2890c23'::uuid, '9781636993669'), -- Dr. Ramune: Mysterious Disease Specialist 5
    ('5eabc716-1de4-49ca-bdba-732eb9a826f1'::uuid, '9781964174099'), -- Dragon's Crown 4
    ('040e5769-f3aa-4736-a403-870e0a7a3e44'::uuid, '9781545814727'), -- Fairies (omnibus) 1
    ('783d15e4-38c6-401c-a0f0-b9fd73be37f3'::uuid, '9781642732627'), -- Farming Life in Another World 7
    ('af0266ed-1c83-4a69-ab5d-7c5592214278'::uuid, '9781642736106'), -- Farming Life in Another World 12
    ('96512f75-42c3-40b9-ae1c-a2d521b805ed'::uuid, '9781952241680'), -- Gacha Girls Corps 6
    ('65d87629-c1a8-4192-bf18-78fad0813a2c'::uuid, '9781952241727'), -- Gacha Girls Corps 7
    ('f0e9e408-35ca-4104-a7c5-f974f7fa6e7c'::uuid, '9798898301507'), -- Grand Blue Dreaming 24
    ('ef572579-5b50-4a2e-802e-45aed28e371f'::uuid, '9781975365196'), -- Hakumei & Mikochi: Tiny Little Life in the Woods 5
    ('457033d7-636a-4063-846e-d55be510b82a'::uuid, '9781975365202'), -- Hakumei & Mikochi: Tiny Little Life in the Woods 6
    ('e79a5392-d9b7-4569-a6ff-f6231554d232'::uuid, '9781975313173'), -- Hatsu*Haru 6
    ('097fca0c-3055-47a6-9a0d-9f2c29183c7c'::uuid, '9780316237666'), -- Higurashi WHEN THEY CRY: Beyond Midnight Arc 1
    ('1ca5111c-40cd-4b4f-9675-ab585b578b5c'::uuid, '9780316237611'), -- Higurashi WHEN THEY CRY: Curse Killing Arc 1
    ('b0553383-1c5b-4729-b172-214d4fa7e96c'::uuid, '9780316237635'), -- Higurashi WHEN THEY CRY: Curse Killing Arc 2
    ('a5fef9a5-06f3-4c64-bf11-fe9772398cff'::uuid, '9780316229432'), -- Higurashi WHEN THEY CRY: Demon Exposing Arc 1
    ('5fc44b64-b739-4cce-95a7-1354ea15d093'::uuid, '9780316237703'), -- Higurashi WHEN THEY CRY: Eye Opening Arc 3
    ('1f50614e-c0ef-4cfd-ac32-0295caa3de75'::uuid, '9780316237772'), -- Higurashi WHEN THEY CRY: Massacre Arc 1
    ('54548c44-94a3-48a7-b385-acaf00ea40be'::uuid, '9780316237789'), -- Higurashi WHEN THEY CRY: Massacre Arc 2
    ('521f83c4-691f-4ec9-98f1-fcf11d5a6c9b'::uuid, '9780316237796'), -- Higurashi WHEN THEY CRY: Massacre Arc 3
    ('c74b46dc-1151-4f2f-be8e-0578d0cb719d'::uuid, '9780316237642'), -- Higurashi WHEN THEY CRY: Time Killing Arc 1
    ('483ecf54-cf11-45e5-b9ee-d76240fa9fde'::uuid, '9780316237659'), -- Higurashi WHEN THEY CRY: Time Killing Arc 2
    ('f5fc21b8-dd4e-4dec-9edf-7a98ca6db035'::uuid, '9781642730296'), -- Hinamatsuri 2
    ('39bcd7cb-d3d4-41f1-bf80-a17857396fa1'::uuid, '9781642730517'), -- Hinamatsuri 4
    ('19b71ace-e1d5-477b-88ca-097d3b0aa3b0'::uuid, '9781642730746'), -- Hinamatsuri 7
    ('e00b39c6-7a93-4261-bcfd-33143c3b1424'::uuid, '9781642730876'), -- Hinamatsuri 8
    ('76c59a48-01af-4054-baf8-f26cb90394a8'::uuid, '9781642731224'), -- Hinamatsuri 12
    ('2e3d95ea-81b3-430f-8e49-9a332325ee9f'::uuid, '9781642731552'), -- Hinamatsuri 13
    ('c7e8ed7a-0eb0-4aa9-9af3-11e5e67f8b5c'::uuid, '9781642732092'), -- Hinamatsuri 15
    ('a9ef1cdd-fe53-44cc-b959-a3540e28b8e8'::uuid, '9781642732467'), -- Hinamatsuri 17
    ('fea3950b-21ad-4439-a772-e95b11bf1fd0'::uuid, '9781642733051'), -- Hinamatsuri 18
    ('2d543d15-b8ee-4ff4-8351-11cf8c353b24'::uuid, '9781642733617'), -- Hinamatsuri 19
    ('9532e530-b116-4460-a1f0-8ed635e87bfe'::uuid, '9781718341081'), -- How a Realist Hero Rebuilt the Kingdom (omnibus) 3
    ('617f13b1-4f7f-4f46-b13b-89ce2356848a'::uuid, '9781718341104'), -- How a Realist Hero Rebuilt the Kingdom (omnibus) 4
    ('cc90b217-ffea-4de8-81cc-8cea62286a97'::uuid, '9781718341128'), -- How a Realist Hero Rebuilt the Kingdom (omnibus) 5
    ('882731dc-5471-49ff-83f6-552099a00a40'::uuid, '9781642735154'), -- I Want Your Mother to be With Me! 1
    ('c03956eb-63eb-4dd0-aef2-04c42fdc9269'::uuid, '9781975338237'), -- If You Could See Love 1
    ('ce985395-63c9-4221-a463-4e8b512ee10d'::uuid, '9781718310346'), -- In Another World With My Smartphone 18
    ('ab068c7f-1b21-48a9-878c-4b1b9667f60d'::uuid, '9781718310360'), -- In Another World With My Smartphone 19
    ('4e718d30-8b1c-45fc-ac61-da0258abd953'::uuid, '9798889335818'), -- Initial D (omnibus) 1
    ('f3cfc4b9-dbd5-4a06-a0c0-da5d7975582f'::uuid, '9798889336402'), -- Initial D (omnibus) 2
    ('d9ae9401-2e0e-4002-b7d3-135b9682afd3'::uuid, '9798894783253'), -- Initial D (omnibus) 4
    ('8e272f57-c757-417f-8271-6a36060838fd'::uuid, '9798894784267'), -- Initial D (omnibus) 5
    ('50b28142-2e3e-4a24-b830-8b3436a85644'::uuid, '9798894787763'), -- Initial D (omnibus) 8
    ('2a1daa3e-8124-4505-9e23-6b2030f5ad67'::uuid, '9798898300067'), -- Initial D (omnibus) 9
    ('a918f4ba-ab0a-4d3d-903e-5d19fc24c5f1'::uuid, '9798898301323'), -- Initial D (omnibus) 10
    ('72b9711d-6dac-4f08-8955-24e09b3be05e'::uuid, '9781975345662'), -- Is it Wrong to Try to Pick Up Girls in a Dungeon? 17
    ('a8a1927e-84a3-4730-8025-07c07d5cced7'::uuid, '9781642734195'), -- It Takes Two Tomorrow, Too 5
    ('8332d728-07df-461f-bafd-6e80ad634fda'::uuid, '9781975388782'), -- I’ve Been Killing Slimes for 300 Years and Maxed Out My Level 18
    ('7bdb1d00-5829-4a5c-b21c-5d09323b782a'::uuid, '9781974704644'), -- Kenka Bancho Otome: Love's Battle Royale 2
    ('1ceab51f-76f2-4317-b2bd-c421330900f0'::uuid, '9781421581897'), -- Kiss of the Rose Princess 2
    ('1915d579-250f-46fd-9fa3-2afd7243cd5d'::uuid, '9781421582870'), -- Kiss of the Rose Princess 3
    ('d31c548f-3b88-43ce-9a83-ecf716db7365'::uuid, '9781421584027'), -- Kiss of the Rose Princess 4
    ('3bd745dc-73a9-42f7-84c4-f06c4a7a38db'::uuid, '9781421585352'), -- Kiss of the Rose Princess 5
    ('931cbf00-9177-4322-8f7f-53fadce26d66'::uuid, '9781421586595'), -- Kiss of the Rose Princess 6
    ('00d5e1e9-a6cd-4f85-917c-81841258aaea'::uuid, '9781421588209'), -- Kiss of the Rose Princess 7
    ('3118ee99-e54a-4ab1-b2fb-6d0d4ee09097'::uuid, '9781421589671'), -- Kiss of the Rose Princess 9
    ('be3d20d7-a1e4-486a-b704-e3ef75c2b231'::uuid, '9781974750511'), -- Koyoharu Gotouge Before Demon Slayer: Kimetsu no Yaiba 1
    ('b117b821-e3fd-4331-a44b-9f5857ebf44f'::uuid, '9781642734591'), -- Kurokiya-san Wants to Lead Him Around by the Nose 2
    ('82457620-f9d5-431c-84ec-02eacce8d350'::uuid, '9781642735086'), -- Kurokiya-san Wants to Lead Him Around by the Nose 4
    ('58c14873-81db-40b1-9f68-6a755d3b61b7'::uuid, '9781975335458'), -- Magical Girl Raising Project 12
    ('32c5d815-9f69-4f38-8838-6619874372c0'::uuid, '9781718345201'), -- Marginal Operation 11
    ('40191901-04a4-4ecb-82fe-d767c454ad71'::uuid, '9781718345225'), -- Marginal Operation 12
    ('f2721e31-36c7-4836-833c-12aba2fcc12b'::uuid, '9781718345249'), -- Marginal Operation 13
    ('b95c7da8-fcf4-4446-8e31-5712651cc015'::uuid, '9781974750443'), -- Moriarty the Patriot 17
    ('9b953b0f-b27f-41c5-a3d9-f9a3f483b928'::uuid, '9781974767939'), -- Moriarty the Patriot 20
    ('af7497bf-eb9f-463e-b534-210753bd62ea'::uuid, '9781974771288'), -- Moriarty the Patriot 21
    ('84dc574c-754b-43ae-ab85-948a96b664f2'::uuid, '9781642731521'), -- Multi-Mind Mayhem: Isekai Tensei Soudouki 1
    ('cbe1f469-c215-4212-8f08-66fb11ad04b2'::uuid, '9781642731866'), -- Multi-Mind Mayhem: Isekai Tensei Soudouki 2
    ('f35ae15c-8507-436b-81ae-15eab6640e43'::uuid, '9781642732252'), -- Multi-Mind Mayhem: Isekai Tensei Soudouki 5
    ('18133521-7f4e-420e-b3e1-ffce26db0355'::uuid, '9781642733723'), -- Multi-Mind Mayhem: Isekai Tensei Soudouki 9
    ('9e68de5c-0b0e-490f-890e-639d910f8d6f'::uuid, '9798889334682'), -- My Journey to Her 1
    ('aa7f3392-69cf-4d68-9e81-dd500c8037d6'::uuid, '9781636995472'), -- My Master Has No Tail 2
    ('67c7cec0-d2b4-4432-be8a-f4e305662e15'::uuid, '9781636996004'), -- My Master Has No Tail 3
    ('3a6d44d7-60a6-4b21-a24b-c866351ada85'::uuid, '9781636996394'), -- My Master Has No Tail 4
    ('692750b1-982f-4abe-a72b-52444283a593'::uuid, '9781684911127'), -- My Master Has No Tail 5
    ('b114991f-cb58-47d2-92f2-f97f680175ce'::uuid, '9781684911585'), -- My Master Has No Tail 6
    ('a13376f9-d246-40a4-ad22-fc925f9983dd'::uuid, '9781684912087'), -- My Master Has No Tail 7
    ('78c55336-9676-4c87-8172-d0c3b8a5bc1a'::uuid, '9781684915811'), -- My Master Has No Tail 8
    ('91a5d483-2de5-4b83-a4a8-cde2f51820dd'::uuid, '9781684919451'), -- My Master Has No Tail 9
    ('b33f7778-6c76-43ef-bedb-1be66822614b'::uuid, '9798889331797'), -- My Master Has No Tail 10
    ('ebe35668-af67-449f-82e7-f515d1bbed59'::uuid, '9798889334521'), -- My Master Has No Tail 11
    ('b1c2d411-3789-4d04-a630-3fd25094395a'::uuid, '9798889336945'), -- My Master Has No Tail 12
    ('8a305099-dd68-4fc9-b19e-fea6c248582c'::uuid, '9781718332225'), -- My Next Life as a Villainess: All Routes Lead to Doom! 12
    ('5a655bce-25a4-4c01-a2df-5b7cf134e2e9'::uuid, '9781718389014'), -- My Stepmom's Daughter Is My Ex 3
    ('ef47fa9c-e1d8-44d3-8d95-72e9f289f77d'::uuid, '9781718389212'), -- My Stepmom's Daughter Is My Ex 13
    ('632272b9-550b-418d-b289-141fd881be12'::uuid, '9780316385640'), -- Nightmare Inspector: Yumekui Kenbun 4
    ('b2926355-9b78-4ef7-ac42-639830fda360'::uuid, '9780316385688'), -- Nightmare Inspector: Yumekui Kenbun 5
    ('0f0bafce-efca-4d63-ace7-d757978c66b2'::uuid, '9780316385701'), -- Nightmare Inspector: Yumekui Kenbun 6
    ('06ef5d9c-59c5-47ba-8995-9faec43b0829'::uuid, '9780316385725'), -- Nightmare Inspector: Yumekui Kenbun 7
    ('da3d010b-39cd-49eb-87b5-85a1b73294a0'::uuid, '9780316385749'), -- Nightmare Inspector: Yumekui Kenbun 8
    ('24ed0fd8-e4cc-495f-9868-35e40f98f072'::uuid, '9780316385770'), -- Nightmare Inspector: Yumekui Kenbun 9
    ('c3bf7ef8-d999-4d16-8761-ac5c4590b692'::uuid, '9781642734294'), -- Nukozuke! 1
    ('27383a4c-d9b0-46f3-9171-7b7418c22d62'::uuid, '9781642733082'), -- Parallel World Pharmacy 1
    ('09be6d40-b9a9-4ff9-87b8-0f1f4b283810'::uuid, '9781642735376'), -- Parallel World Pharmacy 7
    ('cc934161-904c-4be2-9f7b-6d3ed1413150'::uuid, '9798897654673'), -- Pet Shop of Horrors (collector) 3
    ('694cd88f-f611-4ab7-b2bd-ab888d4b89e5'::uuid, '9798897659722'), -- Pet Shop of Horrors (collector) 4
    ('b6ad87dd-4666-4e74-9a89-30c5686b5404'::uuid, '9798898634605'), -- Pet Shop of Horrors (collector) 5
    ('840592a7-ce09-489f-8cfd-cf1ce11d569d'::uuid, '9798902093930'), -- Pet Shop of Horrors (collector) 6
    ('c2527857-b2a5-4270-9df2-2d9c0e854ddf'::uuid, '9798902097594'), -- Pet Shop of Horrors (collector) 7
    ('eea28312-a548-44f6-8ebd-8c706e4e0209'::uuid, '9781974767519'), -- Rainbows After Storms 10
    ('dd74bb6d-118d-4c07-83cf-9265aec0abef'::uuid, '9781974770595'), -- Rainbows After Storms 12
    ('32d22115-2274-45ae-aaa3-ec1af7b4d7e7'::uuid, '9798902093558'), -- Roses and Champagne 3
    ('4fa56166-646c-495d-b378-78b801512eed'::uuid, '9798902096481'), -- Roses and Champagne 4
    ('6150c51a-480b-4c09-8b57-46f99665f3aa'::uuid, '9798902092643'), -- Rozen Maiden (collector) 5
    ('8c8f6e53-b614-4792-bf98-f7ea99bb4587'::uuid, '9781975341930'), -- Sasaki and Miyano 6
    ('96bd0bc2-f07e-4eae-8163-c093ef5ab998'::uuid, '9781975336707'), -- Sex Ed 120% 3
    ('091abb4b-433a-438d-9a78-2df09c4d3a3b'::uuid, '9781974753888'), -- Skip Beat! 50
    ('b0e9bbb5-31eb-49ed-b8d6-bc843aedf933'::uuid, '9781974767502'), -- Steel of the Celestial Shadows 10
    ('91a4466e-dd24-4bb3-a169-5eb7082e3da7'::uuid, '9781642734331'), -- Tales of the Tendo Family 4
    ('61b4dc4b-6d9b-47e5-8fa2-3c2828377fca'::uuid, '9781974750382'), -- Tamon’s B-Side 5
    ('d73ef644-55a2-4997-b994-059350f78715'::uuid, '9781974759804'), -- Tamon’s B-Side 9
    ('c3cabe40-283d-4dad-a8aa-6159ac5aee08'::uuid, '9781974767274'), -- Tamon’s B-Side 11
    ('0e8e5e04-967e-4d97-a766-d838b64f1c70'::uuid, '9781975314804'), -- The Alchemist Who Survived Now Dreams of a Quiet City Life 6
    ('0756d986-25c0-4f91-b1d8-e061dbdecadc'::uuid, '9781975348618'), -- The Asterisk War 16
    ('c4be4096-eb86-483f-896b-8aabf2414792'::uuid, '9781642735857'), -- The B-Rank Adventurer with a Scary Face Becomes a Father for the Hero and His Friends 1
    ('108f733a-5ba4-4ddc-bc83-06b82e698e6b'::uuid, '9781642733730'), -- The Death Mage 4
    ('ab716850-e9aa-4632-b441-292ce2a92f6d'::uuid, '9781642734058'), -- The Death Mage 5
    ('4f0c4030-3e14-4822-bb81-17be9f8b681c'::uuid, '9781642734171'), -- The Death Mage 6
    ('357817d8-ec00-4265-acb9-52180923a943'::uuid, '9781975325787'), -- The Detective is Already Dead 2
    ('346e5063-8b86-4870-937d-1fa5e6f49e59'::uuid, '9798894780191'), -- The Great Cleric 13
    ('8cc0b54b-7053-47ba-be7e-2d1ab13f2934'::uuid, '9798894785233'), -- The Great Cleric 14
    ('6dc4ed0d-fef4-49a0-b6e6-2ff3da0dd6fb'::uuid, '9798894788081'), -- The Great Cleric 15
    ('4ebca1b2-db25-471d-a302-259a56499f63'::uuid, '9781684915187'), -- The Heroic Legend of Arslan 16
    ('29dcc1de-7352-495f-8d97-e7594ce511b3'::uuid, '9798889331179'), -- The Heroic Legend of Arslan 18
    ('ce8df09c-b589-47e9-b2dc-d69c951fb97f'::uuid, '9780316218702'), -- The Melancholy of Haruhi Suzumiya 11
    ('e6a9d724-7653-48f0-a918-07833556bf92'::uuid, '9781718387584'), -- The Misfit of Demon King Academy 5
    ('8ec5a0b8-83ba-4e5f-acd4-d022c901b949'::uuid, '9781718387607'), -- The Misfit of Demon King Academy 6
    ('435ba577-9468-4f7d-a90b-1314879713b0'::uuid, '9781718387744'), -- The Misfit of Demon King Academy 12
    ('76ff2608-a26f-4ed1-90f9-1501f6ddc382'::uuid, '9781642735352'), -- The New Gate 15
    ('724f5eb1-5c1d-4f3b-8b9f-a81961f9661b'::uuid, '9781642735956'), -- The New Gate 16
    ('5da527b6-e0ef-4363-9a2e-022b70a80b34'::uuid, '9781718347908'), -- The Unwanted Undead Adventurer 1
    ('3034031e-f73c-45f2-bd0e-9408905056e3'::uuid, '9781718347915'), -- The Unwanted Undead Adventurer 2
    ('9cab7916-3f6c-41b5-a500-56901847f858'::uuid, '9781718347922'), -- The Unwanted Undead Adventurer 3
    ('aea8728f-9ee7-4181-801e-fe343835e14e'::uuid, '9781718347939'), -- The Unwanted Undead Adventurer 4
    ('0f252b3d-8414-4c2b-ad4d-30764bf8e376'::uuid, '9781718347946'), -- The Unwanted Undead Adventurer 5
    ('e975b304-a400-4ecc-8fee-77d6fca8161c'::uuid, '9781718347953'), -- The Unwanted Undead Adventurer 6
    ('eaa8a4b9-797d-4302-bd11-00898e2f507f'::uuid, '9781718347960'), -- The Unwanted Undead Adventurer 7
    ('51c9efb9-69e6-4f9f-8f2a-b30409002b11'::uuid, '9781718347977'), -- The Unwanted Undead Adventurer 8
    ('89001203-2016-45e6-9dd4-f96fd30b6544'::uuid, '9781718347984'), -- The Unwanted Undead Adventurer 9
    ('69c504fa-82c3-4be3-bddf-4b5f3cb87f4f'::uuid, '9781718347991'), -- The Unwanted Undead Adventurer 10
    ('f2ed07b7-e289-4412-ab74-87d54ece8eaa'::uuid, '9781718348011'), -- The Unwanted Undead Adventurer 12
    ('5598fa39-3b53-425e-9ce2-512efb9e4786'::uuid, '9781718321243'), -- The Unwanted Undead Adventurer 13
    ('00883a71-c056-4587-b357-20c80ee2469b'::uuid, '9781974713899'), -- The Way of the Househusband 1
    ('7345130a-1ada-4547-9f61-ba4967607506'::uuid, '9781975315740'), -- The World's Strongest Rearguard: Labyrinth Country's Novice Seeker 5
    ('40582c1c-f7f5-4ec0-b622-c6f5a72aa618'::uuid, '9781975343941'), -- The World's Strongest Rearguard: Labyrinth Country's Novice Seeker 7
    ('0704926b-3984-4fd8-b672-6eb700555dee'::uuid, '9781975350567'), -- The World's Strongest Rearguard: Labyrinth Country's Novice Seeker 8
    ('a62c93b4-8a1d-4168-b4cd-9aa804becba9'::uuid, '9781952241505'), -- The Yakuza's Guide to Babysitting 6
    ('59d9d988-622c-41d8-b0ee-ee546cbf0a43'::uuid, '9781975302818'), -- Toilet-Bound Hanako-kun 6
    ('09f38a94-6262-4aaf-a81f-03413685be4f'::uuid, '9781975321871'), -- Torture Princess: Fremd Torturchen 8
    ('45bb8051-06fc-4b6e-a800-05baacd9f57e'::uuid, '9781952241772'), -- Two Months Left to Live in Another World 1
    ('f3cf8105-fcf7-4397-932b-22c716c70b2a'::uuid, '9780316241991'), -- Umineko When They Cry Episode 1: Legend of the Golden Witch 2
    ('ff05368d-ded9-4893-8cb9-73277fe92e01'::uuid, '9780316335102'), -- Umineko When They Cry Episode 3: Banquet of the Golden Witch 1
    ('fcf10b73-6f00-48f9-98a0-61128fe37ed3'::uuid, '9781642734744'), -- Usotoki Rhetoric 10
    ('87d03d00-60e6-4a29-8d93-530da56b7c06'::uuid, '9781421556666'), -- Wild Ones 5
    ('12e08841-465e-481c-8b73-108c58fb240f'::uuid, '9781421557564'), -- Wild Ones 6
    ('5dbf8a39-91df-4cc4-b7b9-dcca2984db0f'::uuid, '9781421558066'), -- Wild Ones 7
    ('922607e4-b030-4775-942a-87b18fcc82cb'::uuid, '9781421559247'), -- Wild Ones 8
    ('d470f6bc-5b24-4d8d-8595-8af0cf7b0e50'::uuid, '9781421560274'), -- Wild Ones 9
    ('5d2f2780-6a22-430d-b66a-fd3a020d2363'::uuid, '9781975321734'), -- Wolf & Parchment 5
    ('a826d88f-5996-4a0a-909c-09069ca32e9b'::uuid, '9798855410853'), -- Wolf & Parchment 10
    ('2b279caa-c310-4cb6-8c60-b91629901763'::uuid, '9798855434514'), -- Wolf & Parchment 12
    ('3b8b368f-9096-40bb-9181-1c1d78309964'::uuid, '9798902099406'), -- You Should Be The One To Come Kiss Me 1
    ('a0a2651f-6652-49f6-bff1-1a1cea3f87fd'::uuid, '9781421572536'), -- Yu Yu Hakusho 2
    ('acf8013d-3e71-4364-90c2-009f980a09b6'::uuid, '9781421570754'), -- Yu Yu Hakusho 3
    ('8fd9eaf8-2def-4e9b-b6bf-c847206b62c1'::uuid, '9781421570952'), -- Yu Yu Hakusho 4
    ('898c1757-9760-41d6-babd-e614e8962216'::uuid, '9781974756568') -- Zom 100: Bucket List of the Dead 17
)
update public.volumes v
set isbn = null,
    source = case when v.source = 'manual' then 'manual' else 'inferred' end,
    cover_url = null, cover_path = null, cover_link = null, cover_copy = null, cover_copy_bytes = null,
    cover_checked_at = null
from book b
where v.id = b.id and v.isbn = b.ebook;

-- 2. No print edition seems to exist: the volume goes, and the series remembers its number
--    (digital_only_books), so it isn't added back as an empty volume. A print ISBN found for it
--    later still adds it (see volumes_keep_ebooks_out). One a reader has marked by the time this
--    runs is cleared like the ones above instead, as its marks would go with it.
do $$
declare
  listed uuid[];
  gone uuid[];
begin
  with book (id, ebook) as (
    values
    ('9a52e1e6-d681-4ce0-8073-3fce8595742b'::uuid, '9781974743575'), -- Beat & Motion 1
    ('50bd3b22-5ecc-4d93-8c27-e0d37bbf61f9'::uuid, '9781974752997'), -- Beat & Motion 2
    ('00c8b50b-de81-4ac2-81ab-edc28aafda7f'::uuid, '9781974753000'), -- Beat & Motion 3
    ('ffa9c506-c079-424c-bb0f-9b9ae2d07b72'::uuid, '9781974760930'), -- Beat & Motion 4
    ('d4bf64bf-0dd8-4e10-beeb-2eb887fed508'::uuid, '9781974760947'), -- Beat & Motion 5
    ('a4725ffa-3182-4012-86f7-432c8ac4cb1f'::uuid, '9781974760954'), -- Beat & Motion 6
    ('9a055501-6ca2-437c-aa5f-46ef9c98dd7f'::uuid, '9798898301019'), -- Blue Lock 37
    ('99a9476c-bce1-43e2-bbe0-49bc3f16aae1'::uuid, '9798898302825'), -- Blue Lock 39
    ('af7a8947-c30b-4a9a-86c4-631c39c72367'::uuid, '9781974741380'), -- Fabricant 100 1
    ('ab959e23-5511-4ced-a030-9d6f9eefa95a'::uuid, '9781974747337'), -- Fabricant 100 2
    ('dc557d36-4475-4dcb-a38a-787f40e52e7d'::uuid, '9781974747344'), -- Fabricant 100 3
    ('947b4576-6fdd-4e5c-8afa-9e983511f058'::uuid, '9781974747351'), -- Fabricant 100 4
    ('e7801ce7-9b35-4a0e-af20-0386ddd87d21'::uuid, '9781974747368'), -- Fabricant 100 5
    ('3f851fa5-526e-46e9-bfa5-d6cf0df9dcf1'::uuid, '9780316228367'), -- Highschool of the Dead (Color Edition) 1
    ('183297a8-5bcb-48b1-a46f-d67e42247864'::uuid, '9780316228381'), -- Highschool of the Dead (Color Edition) 2
    ('bdc45733-4065-4701-9e8f-5e6dd33ffd4a'::uuid, '9780316228398'), -- Highschool of the Dead (Color Edition) 3
    ('82116271-42c3-439a-8c8c-fc3de1122446'::uuid, '9780316228404'), -- Highschool of the Dead (Color Edition) 4
    ('c862375b-7c2d-4436-9e95-ec8b155d2804'::uuid, '9780316282598'), -- Highschool of the Dead (Color Edition) 5
    ('c0aeffe2-8de3-4353-927e-605eeb750255'::uuid, '9780316282628'), -- Highschool of the Dead (Color Edition) 6
    ('387299bd-bd84-4d33-be61-72f90cb3efc0'::uuid, '9780316282635'), -- Highschool of the Dead (Color Edition) 7
    ('efc3d3be-5a23-4a16-bda9-3c027c3a0133'::uuid, '9781718341166'), -- How a Realist Hero Rebuilt the Kingdom (omnibus) 7
    ('dec2ffab-db09-4066-9d11-aa44757cef21'::uuid, '9781718341173'), -- How a Realist Hero Rebuilt the Kingdom (omnibus) 8
    ('4c58e717-96b6-4ee0-bf0f-d7dfb1f030b6'::uuid, '9781718341180'), -- How a Realist Hero Rebuilt the Kingdom (omnibus) 9
    ('3999131c-247f-486c-8016-ebe3c69f1fec'::uuid, '9781718341197'), -- How a Realist Hero Rebuilt the Kingdom (omnibus) 10
    ('37e4d1e1-62a9-4206-8d53-1a734c201b77'::uuid, '9781718341203'), -- How a Realist Hero Rebuilt the Kingdom (omnibus) 11
    ('bd02c36b-ac99-4988-aa43-89d7b7639e2f'::uuid, '9781636996622'), -- I Have a Crush at Work 1
    ('ddf12aaa-c42c-461a-b780-5de6c6f676a6'::uuid, '9798889331278'), -- I Have a Crush at Work 2
    ('080d3bb5-2ec5-4140-926d-3671c775c264'::uuid, '9798889331285'), -- I Have a Crush at Work 3
    ('0551781d-e25e-43fc-9b32-f9aaf71678ab'::uuid, '9798889332565'), -- I Have a Crush at Work 4
    ('b3ff6fa6-2cbd-4305-b895-501a922a3b00'::uuid, '9798889334590'), -- I Have a Crush at Work 5
    ('c1ca733d-4415-478b-80e2-ebdb609b623e'::uuid, '9798889334606'), -- I Have a Crush at Work 6
    ('77346475-a1e4-4ed2-ac66-5b8eff2b98ae'::uuid, '9798889334613'), -- I Have a Crush at Work 7
    ('0129c832-8cc1-4c25-a47b-43934cb069b2'::uuid, '9798889336518'), -- I Have a Crush at Work 8
    ('e73b52a9-65b7-4268-aec1-751a54beaa31'::uuid, '9798889336525'), -- I Have a Crush at Work 9
    ('ca2261b9-71bc-4fca-8161-7c4022e48fc4'::uuid, '9798889336532'), -- I Have a Crush at Work 10
    ('34270b5a-76a6-4929-a5df-20759c9076b8'::uuid, '9798894784588'), -- I Have a Crush at Work 11
    ('c1bd8070-7f9a-423a-b5ab-2f13fe8583fb'::uuid, '9798894784595'), -- I Have a Crush at Work 12
    ('0d155cdd-4a9a-4246-adb2-b75c8d5de023'::uuid, '9798894784601'), -- I Have a Crush at Work 13
    ('79e1ecd0-5e91-41e7-afbb-34771e833894'::uuid, '9798894784618'), -- I Have a Crush at Work 14
    ('d7ab7e14-9e7f-41e3-a8da-4510ed2d50af'::uuid, '9798894784625'), -- I Have a Crush at Work 15
    ('89eae29d-c8ab-4a45-8aee-24469ef04cff'::uuid, '9781718326101'), -- Kokoro Connect 6
    ('75aade6d-a7e0-4566-b671-2185af642594'::uuid, '9781718326125'), -- Kokoro Connect 7
    ('064e0e28-bd66-4810-8b5b-c1f768ee4fd8'::uuid, '9781718326149'), -- Kokoro Connect 8
    ('95f5e301-eecd-49c4-b74e-f5175ef9faf7'::uuid, '9781718326163'), -- Kokoro Connect 9
    ('2165ee47-99fc-4b56-8370-c5455b2722d9'::uuid, '9781718326187'), -- Kokoro Connect 10
    ('c45f2664-0855-4585-8a87-37350c3f486f'::uuid, '9781718326200'), -- Kokoro Connect 11
    ('c237a9ec-d579-4435-bd14-5348c8b3e555'::uuid, '9781636994338'), -- MF Ghost 2
    ('112a97a8-69ba-4d60-9fc6-59210426dcc2'::uuid, '9781636994345'), -- MF Ghost 3
    ('70af1e51-97c5-4127-8281-7f4fa4c0d10d'::uuid, '9781636994352'), -- MF Ghost 4
    ('763119a7-4276-45b3-bf3d-66c7ef70b0c3'::uuid, '9781636994369'), -- MF Ghost 5
    ('005f8599-10cf-4e84-abcc-af969d4262b1'::uuid, '9781636994376'), -- MF Ghost 6
    ('85fee91f-cf92-4e97-bb23-270f88306a51'::uuid, '9781636994383'), -- MF Ghost 7
    ('b3df5b5a-41e0-4bca-9e80-fc54e6cf6b5f'::uuid, '9781636994390'), -- MF Ghost 8
    ('a7f070b1-66b8-46da-ab5f-1d3692032d10'::uuid, '9781636994406'), -- MF Ghost 9
    ('48b15955-8f8d-44c9-af57-569aee8f9be1'::uuid, '9781636994413'), -- MF Ghost 10
    ('298756f5-0160-4577-bcb4-fef3776f6e27'::uuid, '9781684918430'), -- MF Ghost 11
    ('372f5557-451a-4d74-9fc0-ae4061ecb422'::uuid, '9781684918812'), -- MF Ghost 12
    ('4a4ea9c2-148b-46d0-9a71-2b1fb1806045'::uuid, '9781684919260'), -- MF Ghost 13
    ('2342d24f-11fa-45ee-bbca-2d0e12de5b15'::uuid, '9781684919604'), -- MF Ghost 14
    ('d815218d-d58a-46a4-acdf-136046e2a642'::uuid, '9798889330257'), -- MF Ghost 15
    ('4e718666-a432-433d-9d2e-a0e789c64b1d'::uuid, '9798889330899'), -- MF Ghost 16
    ('3ab368e2-4827-4724-a842-e064b09441ef'::uuid, '9798889331803'), -- MF Ghost 17
    ('7e61fba3-0a45-4499-9039-fbfd69c41900'::uuid, '9798889334057'), -- MF Ghost 18
    ('7cee0285-5ae7-4e0d-bd7a-ba2d7fac3b43'::uuid, '9798889336211'), -- MF Ghost 19
    ('b9ad7a9d-4dde-453a-b130-4fb03b070556'::uuid, '9798894783178'), -- MF Ghost 20
    ('b52e1a89-5dc0-4efb-a7df-9e448ee39bfd'::uuid, '9798894784328'), -- MF Ghost 21
    ('3ec3ece2-301e-40a0-8e59-d20e09e60bc7'::uuid, '9798894785868'), -- MF Ghost 22
    ('e6d3779e-298a-471b-9a83-ff1ffd9385be'::uuid, '9798894787640'), -- MF Ghost 23
    ('53e8ace8-4efa-4af9-a29e-e51041d846c7'::uuid, '9798894785851'), -- Medaka Kuroiwa is Impervious to My Charms 17
    ('9f9536fb-1a90-4179-858b-bfa22a281757'::uuid, '9798894787299'), -- Medaka Kuroiwa is Impervious to My Charms 18
    ('d5065ace-cd12-4473-979f-81282a192629'::uuid, '9798894788425'), -- Medaka Kuroiwa is Impervious to My Charms 19
    ('dee02108-d683-4495-b478-41054571a799'::uuid, '9798898300333'), -- Medaka Kuroiwa is Impervious to My Charms 20
    ('ad47df9f-6868-4142-8538-69f0fb5da8d6'::uuid, '9798898301071'), -- Medaka Kuroiwa is Impervious to My Charms 21
    ('3bd459cf-d889-4069-aa7b-709bd151aeaa'::uuid, '9798898301743'), -- Medaka Kuroiwa is Impervious to My Charms 22
    ('4e682c2d-ab06-4445-ade7-cb9c632090ab'::uuid, '9798898302856'), -- Medaka Kuroiwa is Impervious to My Charms 23
    ('4c7ea87e-9300-4412-97d3-9debe898b262'::uuid, '9798898302931'), -- Medaka Kuroiwa is Impervious to My Charms 24
    ('6dd63f3b-cc30-457d-851b-b56126124e48'::uuid, '9781684913824'), -- My Home Hero 1
    ('f288f08f-5e84-4848-afdd-8b424f159c86'::uuid, '9781684914364'), -- My Home Hero 2
    ('cf479e66-11c3-4b00-9e34-3e24c99e7e00'::uuid, '9781684914814'), -- My Home Hero 3
    ('ae13b08b-3968-4012-a18d-d0247db12f5f'::uuid, '9781684917693'), -- My Home Hero 4
    ('5540e88a-16dd-41d3-9c05-7deca2da9ec2'::uuid, '9781684917709'), -- My Home Hero 5
    ('22b33934-7414-4836-8701-17bbaf49159d'::uuid, '9781684917716'), -- My Home Hero 6
    ('33eaed4f-3d0a-4f5d-8ae2-8b309c3d87c2'::uuid, '9781684917723'), -- My Home Hero 7
    ('ace6f3dd-0e23-407f-b2b1-84180f840301'::uuid, '9781684917730'), -- My Home Hero 8
    ('1c495cfb-51a6-4372-ac1c-393004809ef3'::uuid, '9781684917747'), -- My Home Hero 9
    ('da1dad63-0026-4ac3-b1fa-37679d573ce1'::uuid, '9781684917754'), -- My Home Hero 10
    ('17403721-ec64-46d4-9b3b-697e4aa49973'::uuid, '9781684917761'), -- My Home Hero 11
    ('92eae5d2-0d39-4b5a-a812-e45c26506293'::uuid, '9781684917778'), -- My Home Hero 12
    ('62ef1309-c57b-44ab-a71f-c81e1e90b03e'::uuid, '9781684917785'), -- My Home Hero 13
    ('30c71d98-00d3-4ced-8f10-272cc024f691'::uuid, '9781684917792'), -- My Home Hero 14
    ('b9506439-56d1-411d-9c58-2ece5bb87da2'::uuid, '9781684917808'), -- My Home Hero 15
    ('deddb99d-1db4-4d4b-bbf1-93d320d97825'::uuid, '9781684917815'), -- My Home Hero 16
    ('b4ac2372-f869-48eb-946f-5299f3f9ce74'::uuid, '9781684917822'), -- My Home Hero 17
    ('ad0d4e59-f9b9-4ee0-a768-c62bbdc1d658'::uuid, '9781684917839'), -- My Home Hero 18
    ('179c0384-6bbd-478d-817e-8c25a358f497'::uuid, '9798889334651'), -- My Home Hero 19
    ('45977425-6180-4971-995d-5cf896defaf9'::uuid, '9798889336587'), -- My Home Hero 20
    ('fc8b0653-cae8-4237-ac0a-d233469aa58b'::uuid, '9798889336594'), -- My Home Hero 21
    ('da3dba82-67d4-44d3-a456-bf5605a0dd0c'::uuid, '9798894782744'), -- My Home Hero 22
    ('ab3415e6-32b4-4069-8946-d665540f1e0a'::uuid, '9798894782751'), -- My Home Hero 23
    ('5dff256f-6d3b-4f2d-ba75-4cef54a6c79c'::uuid, '9798894782768'), -- My Home Hero 24
    ('a24a9414-02af-4657-93c2-1506f49ed008'::uuid, '9798894782775'), -- My Home Hero 25
    ('678aca71-7b3f-49de-858b-348c0d0abb1a'::uuid, '9798894785455'), -- My Home Hero 26
    ('eed2a1c8-d48f-4a53-8e51-2672bbef4757'::uuid, '9781636990200'), -- My Unique Skill Makes Me OP even at Level 1 3
    ('a2305359-54d0-4f3e-ac04-a2e66b0ed79b'::uuid, '9781636990392'), -- My Unique Skill Makes Me OP even at Level 1 4
    ('e9cb9e8e-f487-4869-9a4b-1584e5ee6fff'::uuid, '9781636990880'), -- My Unique Skill Makes Me OP even at Level 1 5
    ('d3098f6a-418e-4185-a092-733639a9b68c'::uuid, '9781636994031'), -- My Unique Skill Makes Me OP even at Level 1 6
    ('59759fd9-c584-493e-94b8-af4d809b57c9'::uuid, '9781636996592'), -- My Unique Skill Makes Me OP even at Level 1 7
    ('ad3192a6-1080-4517-8c33-6e63613bed61'::uuid, '9781684914128'), -- My Unique Skill Makes Me OP even at Level 1 8
    ('ddcd0b09-dea3-4eb1-bd38-d56345d19941'::uuid, '9781684916627'), -- My Unique Skill Makes Me OP even at Level 1 9
    ('c795bf77-98ea-45d5-b543-57f7ed92d717'::uuid, '9781684919611'), -- My Unique Skill Makes Me OP even at Level 1 10
    ('90b19e0b-bdb0-4bfb-8516-5b1892616be4'::uuid, '9798889332664'), -- My Unique Skill Makes Me OP even at Level 1 11
    ('03da1e49-87cc-4c2b-88fe-28a2e1755bf3'::uuid, '9798889333180'), -- My Unique Skill Makes Me OP even at Level 1 12
    ('1d12ef20-194f-439b-8231-f0ac168c926b'::uuid, '9798889335696'), -- My Unique Skill Makes Me OP even at Level 1 13
    ('7048cf92-6c52-4652-88be-deb15615efe2'::uuid, '9798894781037'), -- My Unique Skill Makes Me OP even at Level 1 14
    ('f7dca33b-dedf-443d-80a1-fecc7db25e04'::uuid, '9798894785226'), -- My Unique Skill Makes Me OP even at Level 1 15
    ('f8dc233e-0808-4525-90b8-293c3d3fa832'::uuid, '9781974734122'), -- PPPPPP 1
    ('d22410c7-679c-443d-873c-b5f11e3cc960'::uuid, '9781974738496'), -- PPPPPP 2
    ('8e396937-fb1e-4f0f-ab16-149a422e8423'::uuid, '9781974740055'), -- PPPPPP 3
    ('deda6944-02fe-4edf-a5b8-06068650df65'::uuid, '9781974742110'), -- PPPPPP 4
    ('8f6dc062-7adf-4e98-a95c-0fb806ef8ee8'::uuid, '9781974744497'), -- PPPPPP 5
    ('f9567c4e-c92d-4b3d-9205-1c9992126c4b'::uuid, '9781974745432'), -- PPPPPP 6
    ('d365253f-dc84-402d-a61d-98b5ae679d02'::uuid, '9781974748310'), -- PPPPPP 7
    ('022977fa-d97f-406c-9b03-54b3f446294f'::uuid, '9781974750702'), -- PPPPPP 8
    ('dac5c8cc-6239-4edb-a755-d59b7e113ca9'::uuid, '9781974744183'), -- Tenmaku Cinema 1
    ('6434f376-2821-47ac-810a-200ba1e85c52'::uuid, '9781974753383'), -- Tenmaku Cinema 2
    ('51098378-ec45-41a5-9bb9-490c479679c0'::uuid, '9781974753390'), -- Tenmaku Cinema 3
    ('abd215a5-f84d-4121-8a02-685552f08d55'::uuid, '9781718308046'), -- The Faraway Paladin 3
    ('c17523a6-18c1-4993-9a12-338c551a8e3f'::uuid, '9781636990422'), -- Those Snow White Notes 1
    ('01b82600-ba48-4728-8f21-88328da0e949'::uuid, '9781636990439'), -- Those Snow White Notes 2
    ('5086b33b-f9ad-408f-b607-9d03a84c42ca'::uuid, '9781636990446'), -- Those Snow White Notes 3
    ('b5504c8e-ad11-454a-b2c6-422b0798a75f'::uuid, '9781636990965'), -- Those Snow White Notes 4
    ('06ba394d-76e2-4bc6-af0f-5fad75c0ab01'::uuid, '9781636991115'), -- Those Snow White Notes 5
    ('f9d4eca3-c831-4755-8cc9-a575085c60c1'::uuid, '9781636991474'), -- Those Snow White Notes 6
    ('90fa7eec-9bb4-4a99-afe0-550099f271fe'::uuid, '9781636991610'), -- Those Snow White Notes 7
    ('7ed72e74-aa0a-48f5-b154-23d6cd2ee9e5'::uuid, '9781636992112'), -- Those Snow White Notes 8
    ('1a7f071f-161c-41f9-a202-e2855057cc0e'::uuid, '9781684911967'), -- Those Snow White Notes 9
    ('1dbb3458-19d4-435b-bb60-4a6ad17e70f4'::uuid, '9781684913664'), -- Those Snow White Notes 10
    ('2f147d53-649e-4e33-bc93-6857a84f0ad1'::uuid, '9798889332640'), -- Those Snow White Notes 11
    ('80d3ff32-d37f-430c-b091-132fae994700'::uuid, '9798889332862'), -- Those Snow White Notes 12
    ('ecd85d6f-b2cb-4a07-a22f-ffc42d9b1871'::uuid, '9798889333166'), -- Those Snow White Notes 13
    ('8c48caa6-668c-49a5-8093-31af068780c0'::uuid, '9798889333692'), -- Those Snow White Notes 14
    ('3141c73f-5022-44c7-8f9a-923ce48f05e2'::uuid, '9798889334071'), -- Those Snow White Notes 15
    ('a33b47cf-7679-4e45-8dfc-69e265df8b60'::uuid, '9798889334323'), -- Those Snow White Notes 16
    ('4fa353f5-6522-4c7f-900c-36ba446d16fc'::uuid, '9798889334330'), -- Those Snow White Notes 17
    ('90962ceb-e5e0-4d9c-97b7-6660df0cd2fb'::uuid, '9798889335634'), -- Those Snow White Notes 18
    ('45dfe7ad-f6b8-47fe-9310-a45cd7c6185e'::uuid, '9798889336181'), -- Those Snow White Notes 19
    ('44566828-8fb1-4d65-a758-823f3421bbfa'::uuid, '9798889336907'), -- Those Snow White Notes 20
    ('6fb965e5-c8e6-47e8-a97d-c002efe58303'::uuid, '9798894780085'), -- Those Snow White Notes 21
    ('dccfe0b9-51f8-4c30-81ab-1a59621761af'::uuid, '9798894780993'), -- Those Snow White Notes 22
    ('a2b59ad4-846c-4f15-958c-e36366a229ee'::uuid, '9798894781570'), -- Those Snow White Notes 23
    ('5297f9d3-3b0c-411a-bdd3-94651eae37f2'::uuid, '9798894782959'), -- Those Snow White Notes 24
    ('14e5901e-a811-438f-85d1-b693ece66d1d'::uuid, '9798894783635'), -- Those Snow White Notes 25
    ('d6b894f3-8e2f-44c1-a3e5-0fc9838140e3'::uuid, '9798894784274'), -- Those Snow White Notes 26
    ('e6b0937e-f9b0-4dd3-ba3a-af496f28f95c'::uuid, '9798894784861'), -- Those Snow White Notes 27
    ('21f6d4f8-80ee-4460-9fed-20a0eb318218'::uuid, '9798894784878'), -- Those Snow White Notes 28
    ('6d1afc7e-ac0e-4541-8db4-8f29f8dedc63'::uuid, '9798894784885'), -- Those Snow White Notes 29
    ('3cf8c9d7-d17b-4f97-ba81-abfccccca1c0'::uuid, '9798894784892'), -- Those Snow White Notes 30
    ('de2e9818-be4d-4b89-8c78-b42f20bdc3fd'::uuid, '9798894784908') -- Those Snow White Notes 31
  )
  select coalesce(array_agg(v.id), '{}'),
         coalesce(array_agg(v.id) filter (
           where v.source <> 'manual' and not exists (select 1 from public.user_volumes u where u.volume_id = v.id)
         ), '{}')
  into listed, gone
  from public.volumes v join book b on v.id = b.id and v.isbn = b.ebook;

  update public.series s
  set digital_only_books = s.digital_only_books || d.books
  from (
    select v.series_id, array_agg(v.edition || ':' || v.number order by v.edition, v.number) as books
    from public.volumes v join public.series o on o.id = v.series_id
    where v.id = any (gone) and not (v.edition || ':' || v.number) = any (o.digital_only_books)
    group by v.series_id
  ) d
  where s.id = d.series_id;

  delete from public.volumes where id = any (gone);

  update public.volumes
  set isbn = null,
      source = case when source = 'manual' then 'manual' else 'inferred' end,
      cover_url = null, cover_path = null, cover_link = null, cover_copy = null, cover_copy_bytes = null,
      cover_checked_at = null
  where id = any (listed);
end;
$$;
