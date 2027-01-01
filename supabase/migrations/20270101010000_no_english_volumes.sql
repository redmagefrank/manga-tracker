-- The series flagged "No English volumes found", sorted by hand 2027-01-01. Adds the books found for
-- 249 of them, and removes 408: 346 never printed in English and 62 with no book of their own (a one-shot or
-- side story inside another book). Each book was checked against Open Library's record of its ISBN, and its
-- number against its cover. Most were missed because the record names the publisher's parent (CMX as
-- WildStorm, Kuma as FAKKU, Deux as Aurora) or spells the title or author another way.

create temp table nv_books (series_id uuid, edition text, number int, isbn text, released date, covers_from int, covers_to int, source text);
insert into nv_books values
  ('33e41d2f-9c19-4b53-a71d-2ad11fd84add', 'standard', 1, '9781569705940', null, null, null, 'imported'), -- Shards of Affection 1
  ('05fcd89a-14e5-4126-b510-3a6ea35d847f', 'standard', 1, '9781569707791', '2008-01-16', null, null, 'imported'), -- Party (KAIYA Tatsumi) 1
  ('3b726f7d-06e1-40cb-927f-ecad68d57eed', 'standard', 2, '9781586648848', '2003-06-04', null, null, 'imported'), -- Youkoso Lodoss Shima e! 2
  ('3181a1af-206e-4e88-833f-821e66a549f1', 'standard', 1, '9781897376935', null, null, null, 'imported'), -- Swans in Space 1
  ('3181a1af-206e-4e88-833f-821e66a549f1', 'standard', 2, '9781897376942', null, null, null, 'imported'), -- Swans in Space 2
  ('3181a1af-206e-4e88-833f-821e66a549f1', 'standard', 3, '9781897376959', null, null, null, 'imported'), -- Swans in Space 3
  ('9765d84c-5f52-4153-9842-6b7eb6d66126', 'standard', 1, '9781401222147', null, null, null, 'imported'), -- Genghis Khan: To The Ends Of The Earth And The Sea 1
  ('fc740139-07a5-449c-b2c0-64af9733ca68', 'standard', 1, '9781427804969', '2008-03-04', null, null, 'imported'), -- Devil's Bride (KIM Sae-Young) 1
  ('e8f075cd-4edc-4a88-8e0f-4b5558d4d659', 'standard', 1, '9781586649517', '2004-06-09', null, null, 'imported'), -- Couple (PARK Jae-Sung) 1
  ('e8f075cd-4edc-4a88-8e0f-4b5558d4d659', 'standard', 2, '9781586649524', '2005-04-13', null, null, 'imported'), -- Couple (PARK Jae-Sung) 2
  ('e8f075cd-4edc-4a88-8e0f-4b5558d4d659', 'standard', 3, '9781586649531', '2004-12-08', null, null, 'imported'), -- Couple (PARK Jae-Sung) 3
  ('562075c9-5818-4bb4-abee-ce0533daf808', 'standard', 1, '9781600090554', '2006-04-25', null, null, 'imported'), -- Not so Bad 1
  ('562075c9-5818-4bb4-abee-ce0533daf808', 'standard', 2, '9781600090561', '2006-07-01', null, null, 'imported'), -- Not so Bad 2
  ('1671a05a-1fda-47c8-8932-cd6f1bd44e9b', 'standard', 1, '9798985182378', null, null, null, 'imported'), -- Panorama of Hell 1
  ('75a386c7-3e98-45ce-a9ba-466815b1a1a8', 'standard', 1, '9781598831252', '2007-09-19', null, null, 'imported'), -- Dog Style 1
  ('75a386c7-3e98-45ce-a9ba-466815b1a1a8', 'standard', 3, '9781598834550', null, null, null, 'imported'), -- Dog Style 3
  ('838c82c1-6c07-4a27-8a23-cf156e415748', 'standard', 1, '9781591161561', '2003-10-29', null, null, 'imported'), -- Tenchi Muyo! Sasami Stories 1
  ('94f2cfa7-29ea-4004-967b-fd858895e12d', 'standard', 1, '9781569708071', '2007-09-01', null, null, 'imported'), -- Sunflower 1
  ('94f2cfa7-29ea-4004-967b-fd858895e12d', 'standard', 2, '9781569700143', null, null, null, 'imported'), -- Sunflower 2
  ('c05ff876-63cf-4b7f-8aa4-21808814ba46', 'standard', 1, '9781953629005', '2020-10-01', null, null, 'imported'), -- Ripples 1
  ('e11b5990-de4f-452c-b3a9-c9e35689a75b', 'standard', 1, '9781598167085', '2006-10-31', null, null, 'imported'), -- Gakuen Heaven (HIGURI You) 1
  ('61abed52-2878-4a66-bd5c-18b32a531e8f', 'standard', 1, '9781591827962', '2005-06-30', null, null, 'imported'), -- Sweat and Honey 1
  ('ce54b6fe-7dea-4908-940c-847a4f93cac7', 'standard', 1, '9781401224400', null, null, null, 'imported'), -- Diamond Girl 1
  ('d25fdbbb-ec78-4d50-ad13-d87c7c652076', 'standard', 1, '9781626927353', '2017-12-19', null, null, 'imported'), -- The Count Of Monte Cristo 1
  ('70bfe8de-6fd8-474a-a780-930e670ceea9', 'standard', 1, '9781974734641', '2022-09-20', null, null, 'imported'), -- Look Back (FUJIMOTO Tatsuki) 1
  ('0ea01680-d505-4f09-beb4-fa0159dc1f1a', 'standard', 1, '9781506720722', null, null, null, 'imported'), -- Mob Psycho 100: Reigen 1
  ('9154fd9d-70cb-45a6-ac4a-3ee63df541d2', 'standard', 1, '9781770467316', null, null, null, 'imported'), -- Dog Days (GENDRY-KIM Keum Suk) 1
  ('946e9eba-9af8-44c9-a04b-b87211b0441d', 'standard', 1, '9781401215941', null, null, null, 'imported'), -- Chikyuu Koushinkyoku 1
  ('946e9eba-9af8-44c9-a04b-b87211b0441d', 'standard', 2, '9781401215958', null, null, null, 'imported'), -- Chikyuu Koushinkyoku 2
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'standard', 1, '9781401205607', null, null, null, 'imported'), -- Tenjo Tenge 1
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'standard', 2, '9781401205614', '2005-06-01', null, null, 'imported'), -- Tenjo Tenge 2
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'standard', 3, '9781401205621', null, null, null, 'imported'), -- Tenjo Tenge 3
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'standard', 4, '9781401205638', null, null, null, 'imported'), -- Tenjo Tenge 4
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'standard', 5, '9781401205645', null, null, null, 'imported'), -- Tenjo Tenge 5
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'standard', 6, '9781401208516', null, null, null, 'imported'), -- Tenjo Tenge 6
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'standard', 7, '9781401208523', null, null, null, 'imported'), -- Tenjo Tenge 7
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'standard', 8, '9781401208530', null, null, null, 'imported'), -- Tenjo Tenge 8
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'standard', 9, '9781401208547', '2006-08-16', null, null, 'imported'), -- Tenjo Tenge 9
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'standard', 10, '9781401208554', null, null, null, 'imported'), -- Tenjo Tenge 10
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'standard', 11, '9781401208561', null, null, null, 'imported'), -- Tenjo Tenge 11
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'standard', 12, '9781401210199', '2007-02-14', null, null, 'imported'), -- Tenjo Tenge 12
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'standard', 13, '9781401212858', null, null, null, 'imported'), -- Tenjo Tenge 13
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'standard', 14, '9781401213039', null, null, null, 'imported'), -- Tenjo Tenge 14
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'standard', 15, '9781401213046', '2007-08-08', null, null, 'imported'), -- Tenjo Tenge 15
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'standard', 16, '9781401213992', '2007-11-14', null, null, 'imported'), -- Tenjo Tenge 16
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'standard', 17, '9781401215323', '2008-03-12', null, null, 'imported'), -- Tenjo Tenge 17
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'standard', 18, '9781401222703', null, null, null, 'imported'), -- Tenjo Tenge 18
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'omnibus', 2, '9781421540092', '2011-08-16', 3, 4, 'imported'), -- Tenjo Tenge (omnibus) 2
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'omnibus', 3, '9781421540108', '2011-10-18', 5, 6, 'imported'), -- Tenjo Tenge (omnibus) 3
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'omnibus', 4, '9781421540115', '2011-12-20', 7, 8, 'imported'), -- Tenjo Tenge (omnibus) 4
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'omnibus', 5, '9781421540122', null, 9, 10, 'imported'), -- Tenjo Tenge (omnibus) 5
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'omnibus', 6, '9781421540139', null, 11, 12, 'imported'), -- Tenjo Tenge (omnibus) 6
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'omnibus', 10, '9781421540177', '2012-12-18', 19, 20, 'imported'), -- Tenjo Tenge (omnibus) 10
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'omnibus', 1, '9781421540085', null, 1, 2, 'imported'), -- Tenjo Tenge (omnibus) 1
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'omnibus', 7, '9781421540146', null, 13, 14, 'imported'), -- Tenjo Tenge (omnibus) 7
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'omnibus', 8, '9781421540153', null, 15, 16, 'imported'), -- Tenjo Tenge (omnibus) 8
  ('e03b48eb-d337-4867-973e-9abf8f878a00', 'omnibus', 9, '9781421540160', null, 17, 18, 'imported'), -- Tenjo Tenge (omnibus) 9
  ('f77953b3-7fda-4cda-8dbf-5973ee812ce5', 'standard', 1, '9781953629166', null, null, null, 'imported'), -- En Kore Nite 1
  ('e20c5f97-47ce-46ec-a385-125ea42e1aca', 'standard', 1, '9798985182316', null, null, null, 'imported'), -- Young, Alive, in Love 1
  ('e20c5f97-47ce-46ec-a385-125ea42e1aca', 'standard', 2, '9798985182354', null, null, null, 'imported'), -- Young, Alive, in Love 2
  ('fe56167b-008c-48e0-85d4-0c299f701ce1', 'standard', 1, '9781569701669', null, null, null, 'imported'), -- Alice The 101st 1
  ('fe56167b-008c-48e0-85d4-0c299f701ce1', 'standard', 2, '9781569701690', null, null, null, 'imported'), -- Alice The 101st 2
  ('fe56167b-008c-48e0-85d4-0c299f701ce1', 'standard', 3, '9781569702901', null, null, null, 'imported'), -- Alice The 101st 3
  ('fe56167b-008c-48e0-85d4-0c299f701ce1', 'standard', 4, '9781569702918', null, null, null, 'imported'), -- Alice The 101st 4
  ('e4c76e10-d40c-4414-bb10-053265fd710b', 'standard', 1, '9781929090259', '2003-06-03', null, null, 'imported'), -- Death is a Kiss 1
  ('b0e450b8-87a9-46fc-a08c-8ba257add229', 'standard', 1, '9781588994059', null, null, null, 'imported'), -- Sister Red 1
  ('b0e450b8-87a9-46fc-a08c-8ba257add229', 'standard', 2, '9781588994066', null, null, null, 'imported'), -- Sister Red 2
  ('65186e91-7533-48db-81ac-29d3b23b3045', 'standard', 1, '9780867198812', null, null, null, 'imported'), -- Heaven's Door (KOIKE Keiichi) 1
  ('d2113a19-4aec-47e7-8a88-781c9ecd5c33', 'standard', 1, '9780345503558', '2008-08-26', null, null, 'imported'), -- Phoenix Wright: Ace Attorney Official Casebook 1
  ('d2113a19-4aec-47e7-8a88-781c9ecd5c33', 'standard', 2, '9780345503565', null, null, null, 'imported'), -- Phoenix Wright: Ace Attorney Official Casebook 2
  ('612c96ee-1898-4dc3-8753-3e56fe3240e9', 'standard', 1, '9780373180042', '2006-11-07', null, null, 'imported'), -- Three Wishes 1
  ('43c2cb89-e8e4-4053-9092-f7b1f4ebc591', 'standard', 1, '9781569705858', null, null, null, 'imported'), -- Double Trouble 1
  ('76f61a9a-415a-440c-9c13-7e14bb902cf3', 'standard', 1, '9781632362803', '2016-03-15', null, null, 'imported'), -- Forget Me Not 1
  ('76f61a9a-415a-440c-9c13-7e14bb902cf3', 'standard', 2, '9781632362810', '2016-05-17', null, null, 'imported'), -- Forget Me Not 2
  ('76f61a9a-415a-440c-9c13-7e14bb902cf3', 'standard', 3, '9781632363138', '2016-07-12', null, null, 'imported'), -- Forget Me Not 3
  ('76f61a9a-415a-440c-9c13-7e14bb902cf3', 'standard', 4, '9781632363145', '2016-09-13', null, null, 'imported'), -- Forget Me Not 4
  ('76f61a9a-415a-440c-9c13-7e14bb902cf3', 'standard', 5, '9781632363152', '2016-11-22', null, null, 'imported'), -- Forget Me Not 5
  ('76f61a9a-415a-440c-9c13-7e14bb902cf3', 'standard', 6, '9781632363381', '2017-01-24', null, null, 'imported'), -- Forget Me Not 6
  ('76f61a9a-415a-440c-9c13-7e14bb902cf3', 'standard', 7, '9781632363398', '2017-03-21', null, null, 'imported'), -- Forget Me Not 7
  ('71baaf0e-6f09-43dc-8c66-dfed670967b6', 'standard', 1, '9781634422574', null, null, null, 'imported'), -- Chu Chu macaron, lonely pie 1
  ('fe46dfee-8131-4737-99c8-c24077a99f57', 'omnibus', 1, '9781593077471', '2006-01-24', null, null, 'manual'), -- One Missed Call (omnibus) 1
  ('39457677-7034-4926-9903-428192301e60', 'standard', 1, '9780759529489', null, null, null, 'imported'), -- Rabu Kue 1
  ('ec70ee4a-09a9-468a-a2a0-e0f621a31ce0', 'omnibus', 1, '9781427812070', null, null, null, 'manual'), -- Haru Hana (omnibus) 1
  ('d19512f4-ac90-47a9-afac-5306c9b6e22f', 'standard', 1, '9781569700273', null, null, null, 'imported'), -- Pure Heart 1
  ('de7b879f-40ff-4282-aefd-a7df093257d3', 'standard', 1, '9781569707142', '2008-05-27', null, null, 'imported'), -- Red (ROKUYA Sanae) 1
  ('b21afeb3-3d9b-40e9-a5ec-e9f8058e6c9c', 'standard', 1, '9781598165258', null, null, null, 'imported'), -- Marie to Elie no Atelier - Zarlburge no Renkinjutsushi 1
  ('b21afeb3-3d9b-40e9-a5ec-e9f8058e6c9c', 'standard', 2, '9781598165265', null, null, null, 'imported'), -- Marie to Elie no Atelier - Zarlburge no Renkinjutsushi 2
  ('b21afeb3-3d9b-40e9-a5ec-e9f8058e6c9c', 'standard', 3, '9781598165272', '2008-04-08', null, null, 'imported'), -- Marie to Elie no Atelier - Zarlburge no Renkinjutsushi 3
  ('2b898076-d7a6-4083-9b1b-6d825c3358a4', 'standard', 1, '9781934496299', '2008-07-25', null, null, 'imported'), -- Mister Mistress 1
  ('2b898076-d7a6-4083-9b1b-6d825c3358a4', 'standard', 2, '9781934496435', null, null, null, 'imported'), -- Mister Mistress 2
  ('cef5d2a0-79c0-4ef4-b6a5-614c203664e1', 'standard', 1, '9781569707197', '2008-07-08', null, null, 'imported'), -- Aoi Sora ga Areba Soredeii 1
  ('64716d64-39bc-4003-84ed-8e9e96cd1c9c', 'standard', 1, '9781569703854', null, null, null, 'imported'), -- Tutor Me, Please 1
  ('ea919104-a303-42cb-87ac-167eac442957', 'standard', 1, '9781569702581', null, null, null, 'imported'), -- Good Morning (NATSUMIZU Ritsu) 1
  ('18748065-60ba-478a-b3f4-f2ff7a949093', 'standard', 1, '9781974734580', null, null, null, 'imported'), -- Old-Fashioned Cupcake 1
  ('de740c06-bd10-476d-929a-95cb58d8570c', 'standard', 1, '9781569704066', null, null, null, 'imported'), -- ROMEO 1
  ('925e2bed-0903-4160-9aa0-0753e029c0e8', 'standard', 1, '9781427818232', null, null, null, 'imported'), -- Calling (OTSUKI Miu) 1
  ('ff53b602-767e-43f4-8a17-a61b26a87dc1', 'standard', 1, '9781421505978', '2006-09-12', null, null, 'imported'), -- Mononoke Hime 1
  ('ff53b602-767e-43f4-8a17-a61b26a87dc1', 'standard', 2, '9781421505985', '2006-10-10', null, null, 'imported'), -- Mononoke Hime 2
  ('ff53b602-767e-43f4-8a17-a61b26a87dc1', 'standard', 3, '9781421505992', '2006-11-14', null, null, 'imported'), -- Mononoke Hime 3
  ('ff53b602-767e-43f4-8a17-a61b26a87dc1', 'standard', 4, '9781421506005', '2006-11-14', null, null, 'imported'), -- Mononoke Hime 4
  ('ff53b602-767e-43f4-8a17-a61b26a87dc1', 'standard', 5, '9781421506012', null, null, null, 'imported'), -- Mononoke Hime 5
  ('1361ad1b-8b05-4449-ac2a-30c47a33cf73', 'omnibus', 1, '9781506738246', null, 1, 3, 'imported'), -- Innocent (SAKAMOTO Shinichi) (omnibus) 1
  ('1361ad1b-8b05-4449-ac2a-30c47a33cf73', 'omnibus', 2, '9781506738253', null, 4, 6, 'imported'), -- Innocent (SAKAMOTO Shinichi) (omnibus) 2
  ('1361ad1b-8b05-4449-ac2a-30c47a33cf73', 'omnibus', 3, '9781506738260', null, 7, 9, 'imported'), -- Innocent (SAKAMOTO Shinichi) (omnibus) 3
  ('52f13890-8b30-4d91-a7b5-a9ce59f8bc19', 'standard', 1, '9780867197006', null, null, null, 'imported'), -- Little Fluffy Gigolo PELU 1
  ('52f13890-8b30-4d91-a7b5-a9ce59f8bc19', 'standard', 2, '9780867197433', null, null, null, 'imported'), -- Little Fluffy Gigolo PELU 2
  ('47dc97db-7adb-4d66-b245-6e9adad2c058', 'standard', 1, '9781647293611', null, null, null, 'imported'), -- Ningyo Ouji (OZAKI Kaori) 1
  ('a1a8e8b3-d20b-457f-b8b3-9d4816c0898c', 'standard', 1, '9781421532196', null, null, null, 'imported'), -- La Quinta Camera 1
  ('27b6bb9d-9564-4b8b-80c7-8273c48fdb08', 'standard', 1, '9781413900446', null, null, null, 'imported'), -- Dark Water 1
  ('3378bae0-7129-49cf-9bd3-023402929dc7', 'standard', 1, '9781545819036', null, null, null, 'imported'), -- Indigo (Chi Kit Kwong) 1
  ('e48ef346-91d8-4e75-84f3-7232ad3bde2e', 'standard', 1, '9781569702895', null, null, null, 'imported'), -- Love Makes Everything Right 1
  ('53317228-037b-49c7-92e1-6a6143cd60bc', 'standard', 2, '9781401211424', '2007-01-10', null, null, 'imported'), -- Densha Otoko: The Story of a Train Man Who Fell in Love With A Girl 2
  ('53317228-037b-49c7-92e1-6a6143cd60bc', 'standard', 1, '9781401211417', null, null, null, 'imported'), -- Densha Otoko: The Story of a Train Man Who Fell in Love With A Girl 1
  ('53317228-037b-49c7-92e1-6a6143cd60bc', 'standard', 3, '9781401211431', '2007-04-11', null, null, 'imported'), -- Densha Otoko: The Story of a Train Man Who Fell in Love With A Girl 3
  ('b4f5d810-f909-4d2d-bd62-e46da7d83ca4', 'standard', 1, '9780976604587', null, null, null, 'imported'), -- Empty Heart: False Love 1
  ('6e7d4f08-155d-410c-be8f-71d3b4bfb296', 'standard', 1, '9781569702970', null, null, null, 'imported'), -- Caramel (OKUYAMA Puku) 1
  ('41e411fd-5c4e-471e-b3cb-57a8f71d98ab', 'standard', 1, '9781401220587', '2009-06-09', null, null, 'imported'), -- Ballad of a Shinigami 1
  ('41e411fd-5c4e-471e-b3cb-57a8f71d98ab', 'standard', 2, '9781401220594', null, null, null, 'imported'), -- Ballad of a Shinigami 2
  ('41e411fd-5c4e-471e-b3cb-57a8f71d98ab', 'standard', 3, '9781401220600', null, null, null, 'imported'), -- Ballad of a Shinigami 3
  ('ebc4f89c-4354-48c4-aea7-4346acbf6826', 'standard', 1, '9781974743858', null, null, null, 'imported'), -- Engage (MINADUKI Yuu) 1
  ('ebc4f89c-4354-48c4-aea7-4346acbf6826', 'standard', 2, '9781974746033', null, null, null, 'imported'), -- Engage (MINADUKI Yuu) 2
  ('a545c3f4-cce3-4fce-a671-0ea9dd7c65a8', 'named:Perfect Collection', 1, '9781569310700', null, null, null, 'manual'), -- Mai, The Psychic Girl (named:Perfect Collection) 1
  ('a545c3f4-cce3-4fce-a671-0ea9dd7c65a8', 'named:Perfect Collection', 2, '9781569310663', null, null, null, 'manual'), -- Mai, The Psychic Girl (named:Perfect Collection) 2
  ('a545c3f4-cce3-4fce-a671-0ea9dd7c65a8', 'named:Perfect Collection', 3, '9781569310595', null, null, null, 'manual'), -- Mai, The Psychic Girl (named:Perfect Collection) 3
  ('e5f4c51e-8f98-4770-9941-4de2c3ad19c7', 'omnibus', 1, '9781962201353', null, null, null, 'manual'), -- Astro Biologist Pratess (omnibus) 1
  ('57c4ecd4-ca48-4b61-8071-2766b4a2fb6d', 'standard', 1, '9781634424820', null, null, null, 'imported'), -- Wolf Pack 1
  ('e8f8658d-8134-44ad-af2d-78a5b38bd35e', 'standard', 1, '9781569701157', null, null, null, 'imported'), -- Fafner: Dead Aggressor 1
  ('e8f8658d-8134-44ad-af2d-78a5b38bd35e', 'standard', 2, '9781569701164', null, null, null, 'imported'), -- Fafner: Dead Aggressor 2
  ('365f4f18-5fa2-4fc7-9aad-d11b80314ef5', 'standard', 1, '9781569702307', null, null, null, 'imported'), -- Mr. Tiger and Mr. Wolf 1
  ('365f4f18-5fa2-4fc7-9aad-d11b80314ef5', 'standard', 2, '9781569702512', null, null, null, 'imported'), -- Mr. Tiger and Mr. Wolf 2
  ('b97bf1a5-4d40-4db2-ab73-c6ab13f3b33d', 'standard', 1, '9781642734386', null, null, null, 'imported'), -- I Want Your Mother to be With Me! 1
  ('503213e4-1f63-4440-8037-ffa6ab8561bc', 'standard', 1, '9781401220433', null, null, null, 'imported'), -- Fire Investigator Nanase 1
  ('503213e4-1f63-4440-8037-ffa6ab8561bc', 'standard', 2, '9781401220440', null, null, null, 'imported'), -- Fire Investigator Nanase 2
  ('503213e4-1f63-4440-8037-ffa6ab8561bc', 'standard', 3, '9781401220457', null, null, null, 'imported'), -- Fire Investigator Nanase 3
  ('503213e4-1f63-4440-8037-ffa6ab8561bc', 'standard', 4, '9781401220464', null, null, null, 'imported'), -- Fire Investigator Nanase 4
  ('4012eb95-d009-48e2-9c05-785423eb1839', 'standard', 1, '9781427857712', null, null, null, 'imported'), -- WALL-E 1
  ('88fc87b3-a9f4-4c3b-9415-e8075cf48156', 'standard', 1, '9781634424462', null, null, null, 'imported'), -- Te wo Nobashitara, Tsubasa 1
  ('f5ff6408-3c3f-4cd3-b6c1-d0fd704170e8', 'standard', 1, '9780929279978', '2004-05-08', null, null, 'imported'), -- Sanctuary 1
  ('f5ff6408-3c3f-4cd3-b6c1-d0fd704170e8', 'standard', 2, '9780929279992', null, null, null, 'imported'), -- Sanctuary 2
  ('f5ff6408-3c3f-4cd3-b6c1-d0fd704170e8', 'standard', 3, '9781569310427', null, null, null, 'imported'), -- Sanctuary 3
  ('f5ff6408-3c3f-4cd3-b6c1-d0fd704170e8', 'standard', 4, '9781569310397', '1995-05-06', null, null, 'imported'), -- Sanctuary 4
  ('f5ff6408-3c3f-4cd3-b6c1-d0fd704170e8', 'standard', 5, '9781569311127', '1996-08-05', null, null, 'imported'), -- Sanctuary 5
  ('f5ff6408-3c3f-4cd3-b6c1-d0fd704170e8', 'standard', 6, '9781569311998', '1997-01-05', null, null, 'imported'), -- Sanctuary 6
  ('f5ff6408-3c3f-4cd3-b6c1-d0fd704170e8', 'standard', 7, '9781569311844', null, null, null, 'imported'), -- Sanctuary 7
  ('f5ff6408-3c3f-4cd3-b6c1-d0fd704170e8', 'standard', 8, '9781569312070', '1997-11-05', null, null, 'imported'), -- Sanctuary 8
  ('f5ff6408-3c3f-4cd3-b6c1-d0fd704170e8', 'standard', 9, '9781569312353', null, null, null, 'imported'), -- Sanctuary 9
  ('bbe787a8-4d60-4212-93bd-29d13b547cb5', 'standard', 1, '9781974726011', null, null, null, 'imported'), -- Sayonara Game (MINADUKI Yuu) 1
  ('8f8bcf9b-44cb-4a65-a196-cd80e0fbcde3', 'standard', 1, '9781969884214', null, null, null, 'imported'), -- Payback (SAMK & Fujoking) 1
  ('8f8bcf9b-44cb-4a65-a196-cd80e0fbcde3', 'standard', 2, '9781969884221', null, null, null, 'imported'), -- Payback (SAMK & Fujoking) 2
  ('c01d5522-dbbd-447d-a887-45f797bc5074', 'standard', 1, '9781787747999', null, null, null, 'imported'), -- Ghostly Darkness of Kanata 1
  ('7635f2d7-759e-46e3-be4e-15e19985ed02', 'standard', 1, '9798855416558', '2025-07-22', null, null, 'imported'), -- Delicious in Dungeon World Guide: The Adventurer's Bible, Complete Edi 1
  ('86ab2c81-29d1-47dd-9fd0-cc8d3b4c08c0', 'omnibus', 1, '9781427856562', null, null, null, 'manual'), -- Alice in Wonderland (ABE Jun) (omnibus) 1
  ('38f724e2-3f7c-42fa-8bb7-fb83a3b199ce', 'standard', 1, '9781964456034', null, null, null, 'imported'), -- Suburban Hell 1
  ('c8d7608b-0c39-4c88-a4bc-424f545c0dda', 'standard', 1, '9781952241710', null, null, null, 'imported'), -- Blue Archive: Problem Solver 68 Business Diary 1
  ('defd7ab3-3776-4920-81e9-e83b1c84b7ea', 'standard', 1, '9781975383671', null, null, null, 'imported'), -- Kominami Shoutarou, Ie kara Deru o Hajimemashita. - Sensei to Issho 1
  ('566d26de-8ffb-4c1c-830a-a97a71d6e0a3', 'standard', 1, '9781569707258', '2008-04-15', null, null, 'imported'), -- Love Control 1
  ('566d26de-8ffb-4c1c-830a-a97a71d6e0a3', 'standard', 2, '9781569701294', null, null, null, 'imported'), -- Love Control 2
  ('ac11e6d8-c136-472b-b13d-0159ba8109a0', 'standard', 1, '9781934496152', '2008-04-25', null, null, 'imported'), -- Nephylym (HANAMAKI Anna) 1
  ('ac11e6d8-c136-472b-b13d-0159ba8109a0', 'standard', 2, '9781934496275', '2008-07-25', null, null, 'imported'), -- Nephylym (HANAMAKI Anna) 2
  ('c260c74c-f28f-445a-85a7-14a2b5e05b9a', 'standard', 1, '9781595325310', '2006-05-09', null, null, 'imported'), -- Death Jam! 1
  ('c260c74c-f28f-445a-85a7-14a2b5e05b9a', 'standard', 2, '9781595325327', '2006-08-29', null, null, 'imported'), -- Death Jam! 2
  ('c260c74c-f28f-445a-85a7-14a2b5e05b9a', 'standard', 3, '9781595325334', '2007-01-02', null, null, 'imported'), -- Death Jam! 3
  ('8949af54-8f93-4419-9815-225701aaf913', 'standard', 1, '9781974767465', '2026-06-16', null, null, 'imported'), -- cocoon (KYOU Machiko) 1
  ('25b4d7dd-ee15-491d-ade2-88e0509f7e55', 'standard', 1, '9781933809236', '2006-12-06', null, null, 'imported'), -- Virtuoso di Amore 1
  ('29fe237e-52c8-4ddd-a76b-9c23335fadee', 'standard', 1, '9780929279442', null, null, null, 'imported'), -- Area 88 1
  ('ee9870b4-5d07-4405-a58e-cd2eb3ed316e', 'standard', 1, '9781598831870', null, null, null, 'imported'), -- Family (Yuuya) 1
  ('128a2101-e192-45cb-8bed-71a4be767b5f', 'standard', 1, '9781591823254', '2004-01-13', null, null, 'imported'), -- The Rules of Love 1
  ('4d86fbee-c7ad-4de2-9aef-0c626a21965d', 'standard', 1, '9781569709559', '2005-10-19', null, null, 'imported'), -- Princess Ninja Scroll 1
  ('4d86fbee-c7ad-4de2-9aef-0c626a21965d', 'standard', 2, '9781569709542', '2006-01-25', null, null, 'imported'), -- Princess Ninja Scroll 2
  ('56a61ee0-3a4e-4bb6-a36f-1ce0c97ed43b', 'standard', 1, '9781934496411', null, null, null, 'imported'), -- Shiba to Issho. 1
  ('6fe7f958-517c-48c3-be0f-04a8fb11c073', 'standard', 1, '9781421555720', null, null, null, 'imported'), -- Himegoto Asobi 1
  ('6fe7f958-517c-48c3-be0f-04a8fb11c073', 'standard', 2, '9781421558585', null, null, null, 'imported'), -- Himegoto Asobi 2
  ('6fe7f958-517c-48c3-be0f-04a8fb11c073', 'standard', 3, '9781421579689', null, null, null, 'imported'), -- Himegoto Asobi 3
  ('1a8613ee-131a-41f0-a35e-f03184d44ee1', 'standard', 1, '9781974755844', '2025-12-16', null, null, 'imported'), -- Maid to Skate 1
  ('fc709c80-4747-44eb-819c-14161a7e59e6', 'standard', 1, '9780974596181', '2004-09-30', null, null, 'imported'), -- The Collection 1
  ('fc709c80-4747-44eb-819c-14161a7e59e6', 'standard', 2, '9780974596198', null, null, null, 'imported'), -- The Collection 2
  ('bf2846df-cf5a-4524-90d4-27adb66bb60d', 'standard', 1, '9780974596112', null, null, null, 'imported'), -- Bug Boy 1
  ('71dcceac-4ed8-4eb8-8a04-06c96a8cd77e', 'standard', 1, '9781401221058', null, null, null, 'imported'), -- Jihai 1
  ('71dcceac-4ed8-4eb8-8a04-06c96a8cd77e', 'standard', 2, '9781401221065', null, null, null, 'imported'), -- Jihai 2
  ('71dcceac-4ed8-4eb8-8a04-06c96a8cd77e', 'standard', 3, '9781401222253', null, null, null, 'imported'), -- Jihai 3
  ('dee4d24b-b67e-4dac-8e61-4bd63bdc043e', 'omnibus', 1, '9781935548386', null, 1, 3, 'imported'), -- Black Bard (omnibus) 1
  ('7449887d-725c-4eec-84ba-387036f72c3b', 'standard', 1, '9781569312124', '1997-12-06', null, null, 'imported'), -- Super Street Fighter II - Cammy Gaiden 1
  ('c476ba4b-70c8-4c6c-a510-dc5fc05f046a', 'standard', 1, '9781737826408', null, null, null, 'imported'), -- Bat Kid 1
  ('3b00e1c8-a40a-4f6f-b692-6aba8f79c335', 'standard', 1, '9781401211615', '2007-03-28', null, null, 'imported'), -- Time Guardian 1
  ('3b00e1c8-a40a-4f6f-b692-6aba8f79c335', 'standard', 2, '9781401211622', '2007-06-27', null, null, 'imported'), -- Time Guardian 2
  ('e9a6a880-4938-4a11-a4b6-5740621d8da7', 'standard', 1, '9781770466173', null, null, null, 'imported'), -- Artist 1
  ('3adb2693-6578-441f-9bdd-4d3cb1dcd401', 'standard', 1, '9781427811851', '2008-10-14', null, null, 'imported'), -- Koihime Soushi 1
  ('544dd899-f0d9-41d4-8338-a958e782a218', 'standard', 1, '9781897376683', null, null, null, 'imported'), -- Mega Man ZX 1
  ('544dd899-f0d9-41d4-8338-a958e782a218', 'standard', 2, '9781926778037', null, null, null, 'imported'), -- Mega Man ZX 2
  ('13f7be31-2786-4f2d-9bc3-1c5dc50ea455', 'standard', 1, '9781427862273', null, null, null, 'imported'), -- Replay (TSUKAHARA Saki) 1
  ('e571c156-0fb7-46bb-818f-f671c44e7b4c', 'standard', 1, '9781770460782', '2012-04-10', null, null, 'imported'), -- Good-bye (TATSUMI Yoshihiro) 1
  ('8595d5ef-0680-48fd-89d6-1c6799cd7ae4', 'standard', 1, '9781569705964', null, null, null, 'imported'), -- Intriguing Secrets 1
  ('8888a5bf-91a1-438c-9bcc-aa64d38927e8', 'standard', 1, '9781591823209', null, null, null, 'imported'), -- Angel 1
  ('cd7cccc4-786f-42b2-9601-c8464a833710', 'standard', 1, '9781569316283', '2001-09-09', null, null, 'imported'), -- El Hazard - The Magnificent World 1
  ('cd7cccc4-786f-42b2-9601-c8464a833710', 'standard', 2, '9781569317716', '2002-11-05', null, null, 'imported'), -- El Hazard - The Magnificent World 2
  ('cd7cccc4-786f-42b2-9601-c8464a833710', 'standard', 3, '9781569318478', '2002-12-10', null, null, 'imported'), -- El Hazard - The Magnificent World 3
  ('e4fb87d1-3276-4619-9cb0-84b453780abd', 'standard', 1, '9781569709085', '2006-04-12', null, null, 'imported'), -- The Art of Loving 1
  ('efc68490-6c60-4030-8a13-267fe39ce961', 'standard', 1, '9781588993427', null, null, null, 'imported'), -- My Sassy Girl 1
  ('efc68490-6c60-4030-8a13-267fe39ce961', 'standard', 2, '9781588993434', null, null, null, 'imported'), -- My Sassy Girl 2
  ('efc68490-6c60-4030-8a13-267fe39ce961', 'standard', 3, '9781588993441', null, null, null, 'imported'), -- My Sassy Girl 3
  ('efc68490-6c60-4030-8a13-267fe39ce961', 'standard', 4, '9781588993458', null, null, null, 'imported'), -- My Sassy Girl 4
  ('efc68490-6c60-4030-8a13-267fe39ce961', 'standard', 5, '9781588993465', null, null, null, 'imported'), -- My Sassy Girl 5
  ('52e30e57-2036-4a7a-892e-0705945fce76', 'standard', 1, '9781929090037', null, null, null, 'imported'), -- Dragon Wars: The Tale of Lufiak Duell 1
  ('6d4c8667-e3c0-4ac9-99dd-056fb27ea5b9', 'standard', 1, '9781401219000', null, null, null, 'imported'), -- Suihelibe! 1
  ('6d4c8667-e3c0-4ac9-99dd-056fb27ea5b9', 'standard', 2, '9781401219017', null, null, null, 'imported'), -- Suihelibe! 2
  ('f4decd75-3f46-4829-9e45-0b11398f6925', 'standard', 1, '9781939130150', null, null, null, 'imported'), -- Summer Wars 1
  ('f4decd75-3f46-4829-9e45-0b11398f6925', 'standard', 2, '9781939130167', null, null, null, 'imported'), -- Summer Wars 2
  ('f4decd75-3f46-4829-9e45-0b11398f6925', 'omnibus', 1, '9781947194571', '2018-11-06', null, null, 'manual'), -- Summer Wars (omnibus) 1
  ('cec64619-2636-426f-a94e-58a779049dc8', 'standard', 1, '9781569703762', null, null, null, 'imported'), -- Metamorphose (TEZUKA Osamu) 1
  ('fe96bf34-bcff-41f7-ab41-1267fb8e23c0', 'standard', 1, '9781413901948', '2004-11-30', null, null, 'imported'), -- The First King Adventure 1
  ('2437188d-0da0-4613-92e7-2a4d6e9ef651', 'standard', 1, '9781934496251', null, null, null, 'imported'), -- Lovely Baby (KAMURO Koreaki) 1
  ('dcb969d4-407d-45fe-9401-69d3caa848db', 'standard', 1, '9781427882912', null, null, null, 'imported'), -- Yotsuya Ghost Night 1
  ('0c937f1d-b152-4f22-84ee-6a5f2554092c', 'standard', 4, '9780759528833', null, null, null, 'imported'), -- Hissing 4
  ('0c937f1d-b152-4f22-84ee-6a5f2554092c', 'standard', 5, '9780759528840', null, null, null, 'imported'), -- Hissing 5
  ('0c937f1d-b152-4f22-84ee-6a5f2554092c', 'standard', 6, '9780759528857', null, null, null, 'imported'), -- Hissing 6
  ('29a1f7f0-6392-4135-87f0-3d949803c5b3', 'standard', 1, '9781632363664', null, null, null, 'imported'), -- Neo Parasyte f 1
  ('0f74534a-fd21-44e9-b308-c490569bca05', 'standard', 1, '9781588990129', null, null, null, 'imported'), -- Mani Road 1
  ('0f74534a-fd21-44e9-b308-c490569bca05', 'standard', 2, '9781588990143', null, null, null, 'imported'), -- Mani Road 2
  ('0f74534a-fd21-44e9-b308-c490569bca05', 'standard', 3, '9781588990150', null, null, null, 'imported'), -- Mani Road 3
  ('fdce2312-935f-49fd-be2b-50f2f65d2cb1', 'standard', 1, '9781569703540', null, null, null, 'imported'), -- Melody of Iron 1
  ('bd1ab434-b3f7-4280-8442-fac8bc639112', 'standard', 1, '9781934496398', null, null, null, 'imported'), -- HH Remix 1
  ('52777370-1586-4817-8786-4862aef7f5a4', 'standard', 1, '9781569700853', null, null, null, 'imported'), -- Happy Boys 1
  ('52777370-1586-4817-8786-4862aef7f5a4', 'standard', 2, '9781569701577', null, null, null, 'imported'), -- Happy Boys 2
  ('96b99a9a-4ae0-4ce3-8be1-539cf12a8c2f', 'standard', 1, '9781427877147', null, null, null, 'imported'), -- Heat x Beat - Hikikomori Omega ga Idol ni!? 1
  ('df4214fe-9593-400b-949f-5e9e4d4322ce', 'standard', 1, '9781427810953', null, null, null, 'imported'), -- Animal Academy 1
  ('df4214fe-9593-400b-949f-5e9e4d4322ce', 'standard', 2, '9781427810960', null, null, null, 'imported'), -- Animal Academy 2
  ('df4214fe-9593-400b-949f-5e9e4d4322ce', 'standard', 3, '9781427810977', null, null, null, 'imported'), -- Animal Academy 3
  ('df4214fe-9593-400b-949f-5e9e4d4322ce', 'standard', 4, '9781427810984', null, null, null, 'imported'), -- Animal Academy 4
  ('df4214fe-9593-400b-949f-5e9e4d4322ce', 'standard', 5, '9781427816313', null, null, null, 'imported'), -- Animal Academy 5
  ('df4214fe-9593-400b-949f-5e9e4d4322ce', 'standard', 6, '9781427816320', null, null, null, 'imported'), -- Animal Academy 6
  ('df4214fe-9593-400b-949f-5e9e4d4322ce', 'standard', 7, '9781427816337', null, null, null, 'imported'), -- Animal Academy 7
  ('912e1797-acac-46a3-8e42-21dda8aa79ef', 'standard', 1, '9781931514811', null, null, null, 'imported'), -- Mobile Suit Gundam: The Last Outpost 1
  ('a6045a12-b6b6-42d5-be0e-cf9d7ecb6644', 'standard', 1, '9780373180073', '2007-01-09', null, null, 'imported'), -- Heart on Fire 1
  ('079b9bec-dd0c-4fe7-a436-70abecdf957f', 'standard', 1, '9781569702826', null, null, null, 'imported'), -- Barbara 1
  ('eaa95ef9-7779-4151-9c71-ad2904fa4c9e', 'standard', 1, '9781591165088', null, null, null, 'imported'), -- Kanyou Shoujo (KAWAHARA Yumiko) 1
  ('eaa95ef9-7779-4151-9c71-ad2904fa4c9e', 'standard', 2, '9781591166702', null, null, null, 'imported'), -- Kanyou Shoujo (KAWAHARA Yumiko) 2
  ('eaa95ef9-7779-4151-9c71-ad2904fa4c9e', 'standard', 3, '9781591167693', null, null, null, 'imported'), -- Kanyou Shoujo (KAWAHARA Yumiko) 3
  ('eaa95ef9-7779-4151-9c71-ad2904fa4c9e', 'standard', 4, '9781591168669', '2005-08-16', null, null, 'imported'), -- Kanyou Shoujo (KAWAHARA Yumiko) 4
  ('4f16a133-3229-409c-b54b-98dc6a18a156', 'standard', 1, '9781427814630', null, null, null, 'imported'), -- Orange (BENJAMIN) 1
  ('3ab7e825-06f1-4ebe-8fb2-9d8539dada9b', 'standard', 1, '9781569705810', '2008-08-26', null, null, 'imported'), -- A Gentleman's Kiss 1
  ('3ab7e825-06f1-4ebe-8fb2-9d8539dada9b', 'standard', 2, '9781569705827', null, null, null, 'imported'), -- A Gentleman's Kiss 2
  ('5933bea9-6fc6-433a-8dcf-bdd9c70a2851', 'standard', 1, '9781569709801', '2004-09-01', null, null, 'imported'), -- Only the Ring Finger Knows 1
  ('ac11fa73-56b9-4625-8b7a-47afe93b9b2e', 'standard', 1, '9781427817976', null, null, null, 'imported'), -- Songs to Make You Smile 1
  ('da9cc280-c273-4d35-9e3a-f2db272d48b1', 'standard', 1, '9781953629180', null, null, null, 'imported'), -- Mermaid Town 1
  ('5d9c5baa-0146-4d81-acb1-9aa5fa46c401', 'standard', 1, '9780929279398', null, null, null, 'imported'), -- PINEAPPLE ARMY 1
  ('2136c772-b846-48ea-82ed-bacceb0497a7', 'standard', 1, '9781427816078', null, null, null, 'imported'), -- .hack//4koma 1
  ('64044863-c73c-4cc4-a005-b167ccd07dac', 'standard', 1, '9781427814111', null, null, null, 'imported'), -- You Will Drown in Love 1
  ('64044863-c73c-4cc4-a005-b167ccd07dac', 'standard', 2, '9781427818041', null, null, null, 'imported'), -- You Will Drown in Love 2
  ('f7823c0f-51e6-4498-bb64-6eedb997006c', 'standard', 1, '9781934496350', null, null, null, 'imported'), -- Future Lovers 1
  ('f7823c0f-51e6-4498-bb64-6eedb997006c', 'standard', 2, '9781934496626', null, null, null, 'imported'), -- Future Lovers 2
  ('1ecb6bc3-8292-464b-8970-4de092e26cac', 'standard', 1, '9781591821663', null, null, null, 'imported'), -- Mobile Fighter G Gundam 1
  ('1ecb6bc3-8292-464b-8970-4de092e26cac', 'standard', 2, '9781591821670', null, null, null, 'imported'), -- Mobile Fighter G Gundam 2
  ('21b64cab-8fb9-4cca-8d14-3d6f194de9f6', 'standard', 1, '9781427806086', '2008-03-04', null, null, 'imported'), -- Sarangboda Areumdaun Yuhok 1
  ('21b64cab-8fb9-4cca-8d14-3d6f194de9f6', 'standard', 2, '9781427806093', '2008-07-15', null, null, 'imported'), -- Sarangboda Areumdaun Yuhok 2
  ('0b0fb94b-a79e-42b6-8862-7fe97a7fb738', 'standard', 1, '9781933809250', null, null, null, 'imported'), -- Crimson Wind 1
  ('67edc7d3-9eff-4a26-b00f-0816f8299f72', 'standard', 1, '9781586649760', '2005-01-12', null, null, 'imported'), -- Over The Rainbow 1
  ('a74eb567-c358-423b-a57d-276610b9bf72', 'standard', 1, '9781569705797', null, null, null, 'imported'), -- Tameiki no Kuchizuke; Sighing Kiss 1
  ('896a17dc-549c-415e-9b02-024e0f7f240e', 'standard', 1, '9781421555614', null, null, null, 'imported'), -- Tiger & Bunny (SAKAKIBARA Mizuki) 1
  ('896a17dc-549c-415e-9b02-024e0f7f240e', 'standard', 2, '9781421555621', null, null, null, 'imported'), -- Tiger & Bunny (SAKAKIBARA Mizuki) 2
  ('896a17dc-549c-415e-9b02-024e0f7f240e', 'standard', 3, '9781421555638', null, null, null, 'imported'), -- Tiger & Bunny (SAKAKIBARA Mizuki) 3
  ('896a17dc-549c-415e-9b02-024e0f7f240e', 'standard', 4, '9781421562353', null, null, null, 'imported'), -- Tiger & Bunny (SAKAKIBARA Mizuki) 4
  ('896a17dc-549c-415e-9b02-024e0f7f240e', 'standard', 6, '9781421576800', null, null, null, 'imported'), -- Tiger & Bunny (SAKAKIBARA Mizuki) 6
  ('95b61740-9c7a-4b21-9fd8-9be44c80288f', 'standard', 1, '9781421596440', '2017-10-10', null, null, 'imported'), -- Jackass! 1
  ('6727587a-e484-48a7-9f44-c686a2dcdf53', 'standard', 1, '9781597410632', '2007-12-28', null, null, 'imported'), -- Sex Friend 1
  ('c309aaf3-851d-47a4-a7c5-b02654969a40', 'standard', 1, '9781962201148', null, null, null, 'imported'), -- Fake Rebellion 1
  ('c309aaf3-851d-47a4-a7c5-b02654969a40', 'standard', 2, '9781962201179', null, null, null, 'imported'), -- Fake Rebellion 2
  ('3b34dfef-c99b-439c-9dca-dfd2c2a44f41', 'standard', 1, '9781421585680', null, null, null, 'imported'), -- School Judgement: Gakkyu Hotei 1
  ('bdc2ba38-23eb-4dc1-b049-e47d2c7ea6ee', 'standard', 1, '9780984589258', null, null, null, 'imported'), -- Color Engineering 1
  ('5fcb3526-3210-4b77-ae5d-70595c171891', 'standard', 1, '9780373180004', null, null, null, 'imported'), -- No Competition 1
  ('a293315e-5194-42b6-8954-b3d4c9febb47', 'standard', 1, '9781634421928', null, null, null, 'imported'), -- Canis: Dear Mr. Rain 1
  ('0c1b83b3-3a88-445c-b5e9-c69c27f7d9da', 'standard', 1, '9781770462106', null, null, null, 'imported'), -- Shigeru Mizuki’s Hitler 1
  ('2d341a44-77d9-473e-b77e-436eb472ed92', 'standard', 1, '9781569701225', null, null, null, 'imported'), -- Angelic Runes 1
  ('2d341a44-77d9-473e-b77e-436eb472ed92', 'standard', 2, '9781569702215', null, null, null, 'imported'), -- Angelic Runes 2
  ('d76fd00f-a498-4009-b628-70867d7880dc', 'omnibus', 1, '9780345515773', null, 1, 3, 'imported'), -- Wild @ Heart (omnibus) 1
  ('33f56a28-56d2-4e54-94e7-8c03f15636a6', 'standard', 1, '9781934496244', '2008-07-25', null, null, 'imported'), -- Oh My God! 1
  ('33f56a28-56d2-4e54-94e7-8c03f15636a6', 'standard', 2, '9781934496442', null, null, null, 'imported'), -- Oh My God! 2
  ('8acabf67-e99f-4ae9-9668-32be1499f4ae', 'standard', 1, '9781634422512', null, null, null, 'imported'), -- Wild Wild Wild Life 1
  ('817b8250-dcdd-4e8b-9db5-1c5dfc3a45f1', 'standard', 1, '9781681120348', null, null, null, 'imported'), -- Sennen no Tsubasa, Hyakunen no Yume - Les Gardiens du Louvre 1
  ('0da12253-f7ee-465b-a550-2c2fb6a55430', 'standard', 1, '9781892213105', null, null, null, 'imported'), -- Mobile Suit Gundam Sidestory: The Blue Destiny 1
  ('54193ba7-5663-44f1-9a1c-c672797eabd3', 'standard', 1, '9781594097836', '2007-06-27', null, null, 'imported'), -- Witchblade Takeru 1
  ('54193ba7-5663-44f1-9a1c-c672797eabd3', 'standard', 2, '9781594097843', '2007-09-15', null, null, 'imported'), -- Witchblade Takeru 2
  ('a737c03f-87bb-4e8b-9e83-2d0b33c50ccc', 'standard', 1, '9781569312636', '1998-07-06', null, null, 'imported'), -- Metal Guardian Faust 1
  ('eb69dfe4-36cf-4a64-87e3-4fd1a72e5d8b', 'standard', 2, '9781588991751', null, null, null, 'imported'), -- Crouching Tiger, Hidden Dragon 2
  ('eb69dfe4-36cf-4a64-87e3-4fd1a72e5d8b', 'standard', 3, '9781588991768', null, null, null, 'imported'), -- Crouching Tiger, Hidden Dragon 3
  ('eb69dfe4-36cf-4a64-87e3-4fd1a72e5d8b', 'standard', 4, '9781588993052', '2003-05-16', null, null, 'imported'), -- Crouching Tiger, Hidden Dragon 4
  ('2aa36f53-872a-49f5-9c85-5801157413f1', 'standard', 1, '9781604962192', null, null, null, 'imported'), -- Code Geass: Hangyaku no Lelouch Koushiki Comic Anthology: Knight - for 1
  ('2aa36f53-872a-49f5-9c85-5801157413f1', 'standard', 2, '9781604962208', null, null, null, 'imported'), -- Code Geass: Hangyaku no Lelouch Koushiki Comic Anthology: Knight - for 2
  ('2aa36f53-872a-49f5-9c85-5801157413f1', 'standard', 3, '9781604962215', null, null, null, 'imported'), -- Code Geass: Hangyaku no Lelouch Koushiki Comic Anthology: Knight - for 3
  ('2aa36f53-872a-49f5-9c85-5801157413f1', 'standard', 4, '9781604962222', null, null, null, 'imported'), -- Code Geass: Hangyaku no Lelouch Koushiki Comic Anthology: Knight - for 4
  ('2aa36f53-872a-49f5-9c85-5801157413f1', 'standard', 5, '9781604962239', null, null, null, 'imported'), -- Code Geass: Hangyaku no Lelouch Koushiki Comic Anthology: Knight - for 5
  ('bcd52de6-32b4-4880-9a03-f2fc95bb88c1', 'standard', 1, '9781598166637', null, null, null, 'imported'), -- Ra-i 1
  ('41c6e202-905d-4506-bb8f-952247f6f0ab', 'standard', 1, '9781600093104', null, null, null, 'imported'), -- There's Something About Sunyool 1
  ('69660499-5c32-452f-94be-9127160e2290', 'standard', 1, '9781588991973', '2002-11-01', null, null, 'imported'), -- Saint Legend 1
  ('69660499-5c32-452f-94be-9127160e2290', 'standard', 2, '9781588992116', '2002-12-01', null, null, 'imported'), -- Saint Legend 2
  ('69660499-5c32-452f-94be-9127160e2290', 'standard', 3, '9781588992123', '2003-01-01', null, null, 'imported'), -- Saint Legend 3
  ('69660499-5c32-452f-94be-9127160e2290', 'standard', 4, '9781588992130', '2003-03-01', null, null, 'imported'), -- Saint Legend 4
  ('69660499-5c32-452f-94be-9127160e2290', 'standard', 5, '9781588992147', '2003-05-16', null, null, 'imported'), -- Saint Legend 5
  ('69660499-5c32-452f-94be-9127160e2290', 'standard', 6, '9781588992154', '2003-09-12', null, null, 'imported'), -- Saint Legend 6
  ('69660499-5c32-452f-94be-9127160e2290', 'standard', 7, '9781588992956', '2003-12-12', null, null, 'imported'), -- Saint Legend 7
  ('a43d25e3-8409-4eaa-a2af-c0ee718b5a0e', 'standard', 1, '9781974732258', null, null, null, 'imported'), -- Moon and Sun (ABE Akane) 1
  ('a43d25e3-8409-4eaa-a2af-c0ee718b5a0e', 'standard', 2, '9781974732289', null, null, null, 'imported'), -- Moon and Sun (ABE Akane) 2
  ('ece88def-2712-45fc-b441-2ee436fe5602', 'standard', 1, '9781569709757', '2006-12-13', null, null, 'imported'), -- Edu-Manga: Albert Einstein 1
  ('31fa9891-32ac-4570-bda4-1338487d6605', 'standard', 1, '9781598167610', null, null, null, 'imported'), -- Good Luck 1
  ('31fa9891-32ac-4570-bda4-1338487d6605', 'standard', 2, '9781598167627', '2007-05-01', null, null, 'imported'), -- Good Luck 2
  ('31fa9891-32ac-4570-bda4-1338487d6605', 'standard', 3, '9781598167634', '2007-09-04', null, null, 'imported'), -- Good Luck 3
  ('31fa9891-32ac-4570-bda4-1338487d6605', 'standard', 4, '9781598167641', '2008-01-02', null, null, 'imported'), -- Good Luck 4
  ('31fa9891-32ac-4570-bda4-1338487d6605', 'standard', 5, '9781598167658', '2008-05-06', null, null, 'imported'), -- Good Luck 5
  ('3bdcca62-1dff-4aba-97b3-ba22969240b5', 'standard', 1, '9781588990938', '2001-08-31', null, null, 'imported'), -- Redmoon 1
  ('3bdcca62-1dff-4aba-97b3-ba22969240b5', 'standard', 2, '9781588990945', '2001-08-31', null, null, 'imported'), -- Redmoon 2
  ('3bdcca62-1dff-4aba-97b3-ba22969240b5', 'standard', 3, '9781588990952', '2001-08-31', null, null, 'imported'), -- Redmoon 3
  ('3bdcca62-1dff-4aba-97b3-ba22969240b5', 'standard', 4, '9781588990969', '2001-09-28', null, null, 'imported'), -- Redmoon 4
  ('3bdcca62-1dff-4aba-97b3-ba22969240b5', 'standard', 5, '9781588990976', '2001-10-31', null, null, 'imported'), -- Redmoon 5
  ('3bdcca62-1dff-4aba-97b3-ba22969240b5', 'standard', 6, '9781588990983', '2001-11-30', null, null, 'imported'), -- Redmoon 6
  ('93b58f56-1ecb-4191-bbc2-37de48073378', 'standard', 1, '9781421513867', '2008-02-19', null, null, 'imported'), -- Be With You 1
  ('c8c377a8-1b90-4d1f-b45b-fce9122d66c5', 'standard', 1, '9781934496466', null, null, null, 'imported'), -- Saitou-kun and Satou-kun; FreshMen; Fresh Men 1
  ('4121a572-07da-42fc-a41b-053fa5d15e65', 'standard', 1, '9781588991881', '2002-10-01', null, null, 'imported'), -- Weapons of the Gods 1
  ('4121a572-07da-42fc-a41b-053fa5d15e65', 'standard', 2, '9781588991935', '2002-12-01', null, null, 'imported'), -- Weapons of the Gods 2
  ('4121a572-07da-42fc-a41b-053fa5d15e65', 'standard', 3, '9781588992031', '2002-12-01', null, null, 'imported'), -- Weapons of the Gods 3
  ('4121a572-07da-42fc-a41b-053fa5d15e65', 'standard', 4, '9781588992048', '2003-01-01', null, null, 'imported'), -- Weapons of the Gods 4
  ('4121a572-07da-42fc-a41b-053fa5d15e65', 'standard', 5, '9781588992055', '2003-02-01', null, null, 'imported'), -- Weapons of the Gods 5
  ('4121a572-07da-42fc-a41b-053fa5d15e65', 'standard', 6, '9781588992062', '2003-04-01', null, null, 'imported'), -- Weapons of the Gods 6
  ('4121a572-07da-42fc-a41b-053fa5d15e65', 'standard', 7, '9781588992079', '2003-12-12', null, null, 'imported'), -- Weapons of the Gods 7
  ('4121a572-07da-42fc-a41b-053fa5d15e65', 'standard', 8, '9781588992086', null, null, null, 'imported'), -- Weapons of the Gods 8
  ('4121a572-07da-42fc-a41b-053fa5d15e65', 'standard', 9, '9781588992093', null, null, null, 'imported'), -- Weapons of the Gods 9
  ('4121a572-07da-42fc-a41b-053fa5d15e65', 'standard', 10, '9781588992109', null, null, null, 'imported'), -- Weapons of the Gods 10
  ('6134a8e2-fb45-471d-a69b-d7226c26f1ef', 'standard', 1, '9781600091629', '2006-10-01', null, null, 'imported'), -- The Starry Night 1
  ('b7821eb0-ebd9-4fbf-85f9-9dcb1b3434e0', 'standard', 1, '9781569702437', null, null, null, 'imported'), -- About Love 1
  ('eaaa8c71-5f4f-4ec7-b0cd-06617c9e32ab', 'standard', 1, '9781974700516', '2018-10-09', null, null, 'imported'), -- Coyote (ZARIYA Ranmaru) 1
  ('eaaa8c71-5f4f-4ec7-b0cd-06617c9e32ab', 'standard', 2, '9781974702534', '2019-07-09', null, null, 'imported'), -- Coyote (ZARIYA Ranmaru) 2
  ('eaaa8c71-5f4f-4ec7-b0cd-06617c9e32ab', 'standard', 3, '9781974720057', null, null, null, 'imported'), -- Coyote (ZARIYA Ranmaru) 3
  ('eaaa8c71-5f4f-4ec7-b0cd-06617c9e32ab', 'standard', 4, '9781974734177', null, null, null, 'imported'), -- Coyote (ZARIYA Ranmaru) 4
  ('4e7a637a-c0fe-495e-98d2-2c2e541270c5', 'omnibus', 1, '9781427818829', '2010-09-28', 1, 3, 'imported'), -- Black Gate (omnibus) 1
  ('1e6525eb-396e-4d2a-b486-bd6dce211da5', 'standard', 1, '9781974752850', null, null, null, 'imported'), -- Kaiju No. 8: B-Side 1
  ('1e6525eb-396e-4d2a-b486-bd6dce211da5', 'standard', 2, '9781974758388', null, null, null, 'imported'), -- Kaiju No. 8: B-Side 2
  ('4ae7f987-1b68-4b33-8d00-9ad8b8bb3c3f', 'standard', 1, '9781427882875', null, null, null, 'imported'), -- Koishite Kiss Shite Kanjaitai 1
  ('9a7d374b-e3e8-4207-b361-60d584627363', 'standard', 1, '9781933809175', null, null, null, 'imported'), -- Allure 1
  ('6d745132-a447-4b2a-be21-163c7afd1392', 'standard', 1, '9781634423335', null, null, null, 'imported'), -- Boys of the Dead 1
  ('8005dc23-91de-41e9-9897-c84e7ba0b7a1', 'standard', 1, '9781604961782', null, null, null, 'imported'), -- Kidou Senshi Gundam 00 (OOMORI Kouzou) 1
  ('8005dc23-91de-41e9-9897-c84e7ba0b7a1', 'standard', 2, '9781604961799', null, null, null, 'imported'), -- Kidou Senshi Gundam 00 (OOMORI Kouzou) 2
  ('8005dc23-91de-41e9-9897-c84e7ba0b7a1', 'standard', 3, '9781604962000', null, null, null, 'imported'), -- Kidou Senshi Gundam 00 (OOMORI Kouzou) 3
  ('39ea48c7-9c79-4b73-a912-6fb1805011b0', 'standard', 1, '9781934129876', null, null, null, 'imported'), -- Wild Boyfriend 1
  ('69d6f766-2d97-4802-8d4a-94f50c97b728', 'standard', 1, '9781569713198', '1997-10-15', null, null, 'imported'), -- You’re Under Arrest! 1
  ('29b6d359-fe2c-4900-9b86-8cdee9adbeee', 'standard', 1, '9781641080200', '2018-12-18', null, null, 'imported'), -- Frog 1
  ('8a2e8a0d-2eac-4f67-889e-b4d2c70df801', 'standard', 1, '9781597410267', '2007-01-26', null, null, 'imported'), -- Galaxy Angel II 1
  ('8a2e8a0d-2eac-4f67-889e-b4d2c70df801', 'standard', 2, '9781597410274', '2007-05-08', null, null, 'imported'), -- Galaxy Angel II 2
  ('8a2e8a0d-2eac-4f67-889e-b4d2c70df801', 'standard', 3, '9781597410281', '2007-10-28', null, null, 'imported'), -- Galaxy Angel II 3
  ('c8cf23f7-bda5-4e54-8734-7fac7369ca76', 'standard', 1, '9781953629258', null, null, null, 'imported'), -- Final Testament to the Moon 1
  ('e0dd2bb3-3e65-4afc-aca1-5169202ae9a6', 'standard', 1, '9781562199272', '2000-06-01', null, null, 'imported'), -- Seijuu Denshou Dark Angel 1
  ('e0dd2bb3-3e65-4afc-aca1-5169202ae9a6', 'standard', 2, '9781586649265', '2004-04-21', null, null, 'imported'), -- Seijuu Denshou Dark Angel 2
  ('e0dd2bb3-3e65-4afc-aca1-5169202ae9a6', 'standard', 3, '9781562199449', '2001-09-01', null, null, 'imported'), -- Seijuu Denshou Dark Angel 3
  ('e0dd2bb3-3e65-4afc-aca1-5169202ae9a6', 'standard', 4, '9781586649425', '2004-10-13', null, null, 'imported'), -- Seijuu Denshou Dark Angel 4
  ('e0dd2bb3-3e65-4afc-aca1-5169202ae9a6', 'standard', 5, '9781586649784', '2005-01-26', null, null, 'imported'), -- Seijuu Denshou Dark Angel 5
  ('c57fa647-6906-4b33-856c-21c7871dce22', 'standard', 1, '9781933809199', '2007-01-30', null, null, 'imported'), -- Last Portrait 1
  ('7c317dd6-a1b2-4f15-a1a5-f162d4d195f5', 'standard', 1, '9780973865257', '2006-05-24', null, null, 'imported'), -- Onimusha: Night Of Genesis 1
  ('7c317dd6-a1b2-4f15-a1a5-f162d4d195f5', 'standard', 2, '9780973865264', '2007-01-17', null, null, 'imported'), -- Onimusha: Night Of Genesis 2
  ('2fe8f2a1-9af1-4484-80e6-d35926771f5b', 'standard', 1, '9781598166705', null, null, null, 'imported'), -- Utopia's Avenger 1
  ('2fe8f2a1-9af1-4484-80e6-d35926771f5b', 'standard', 2, '9781598166712', '2007-04-10', null, null, 'imported'), -- Utopia's Avenger 2
  ('2fe8f2a1-9af1-4484-80e6-d35926771f5b', 'standard', 3, '9781427801159', '2007-08-07', null, null, 'imported'), -- Utopia's Avenger 3
  ('2fe8f2a1-9af1-4484-80e6-d35926771f5b', 'standard', 4, '9781427803948', '2007-11-13', null, null, 'imported'), -- Utopia's Avenger 4
  ('2fe8f2a1-9af1-4484-80e6-d35926771f5b', 'standard', 5, '9781427811745', '2008-06-10', null, null, 'imported'), -- Utopia's Avenger 5
  ('f8d48e14-574e-46cf-98ea-00ef5ccfbc03', 'standard', 1, '9781634422895', null, null, null, 'imported'), -- Kimiarite Kouhuku 1
  ('ec76a05d-a6fc-429f-a21b-db24beb1fbe6', 'standard', 1, '9781897376867', null, null, null, 'imported'), -- Ninja Baseball Kyuma 1
  ('ec76a05d-a6fc-429f-a21b-db24beb1fbe6', 'standard', 2, '9781897376874', null, null, null, 'imported'), -- Ninja Baseball Kyuma 2
  ('ec76a05d-a6fc-429f-a21b-db24beb1fbe6', 'standard', 3, '9781897376881', null, null, null, 'imported'), -- Ninja Baseball Kyuma 3
  ('572559b3-da81-4d5b-962e-e9808c580d29', 'standard', 1, '9781595322340', '2004-12-07', null, null, 'imported'), -- President Dad 1
  ('572559b3-da81-4d5b-962e-e9808c580d29', 'standard', 2, '9781595322357', '2005-03-08', null, null, 'imported'), -- President Dad 2
  ('572559b3-da81-4d5b-962e-e9808c580d29', 'standard', 3, '9781595322364', '2005-06-07', null, null, 'imported'), -- President Dad 3
  ('572559b3-da81-4d5b-962e-e9808c580d29', 'standard', 4, '9781595322371', '2005-10-11', null, null, 'imported'), -- President Dad 4
  ('572559b3-da81-4d5b-962e-e9808c580d29', 'standard', 5, '9781595322388', '2006-02-07', null, null, 'imported'), -- President Dad 5
  ('572559b3-da81-4d5b-962e-e9808c580d29', 'standard', 6, '9781595326584', '2006-08-01', null, null, 'imported'), -- President Dad 6
  ('572559b3-da81-4d5b-962e-e9808c580d29', 'standard', 7, '9781598162103', '2007-11-13', null, null, 'imported'), -- President Dad 7
  ('be981a1a-a277-4387-bd8a-e1afbd4b4841', 'standard', 1, '9781605100050', null, null, null, 'imported'), -- CROWN 1
  ('be981a1a-a277-4387-bd8a-e1afbd4b4841', 'standard', 2, '9781605100067', null, null, null, 'imported'), -- CROWN 2
  ('f6a3230b-8bea-4c3f-8a1f-bc77ed300c24', 'standard', 1, '9781932480078', '2003-11-25', null, null, 'imported'), -- Di Gi Charat Theater: Dejiko's Summer Vacation 1
  ('f6a3230b-8bea-4c3f-8a1f-bc77ed300c24', 'standard', 2, '9781932480085', '2003-12-25', null, null, 'imported'), -- Di Gi Charat Theater: Dejiko's Summer Vacation 2
  ('7de56c06-ea0d-47f8-ab29-5afda6804018', 'standard', 1, '9781427869074', null, null, null, 'imported'), -- Double (NODA Ayako) 1
  ('7de56c06-ea0d-47f8-ab29-5afda6804018', 'standard', 2, '9781427869098', null, null, null, 'imported'), -- Double (NODA Ayako) 2
  ('7de56c06-ea0d-47f8-ab29-5afda6804018', 'standard', 3, '9781427869173', null, null, null, 'imported'), -- Double (NODA Ayako) 3
  ('7de56c06-ea0d-47f8-ab29-5afda6804018', 'standard', 4, '9781427869197', null, null, null, 'imported'), -- Double (NODA Ayako) 4
  ('7de56c06-ea0d-47f8-ab29-5afda6804018', 'standard', 5, '9781427879165', null, null, null, 'imported'), -- Double (NODA Ayako) 5
  ('2dccfda7-8637-4a39-92ef-b2c2c7e408b9', 'standard', 1, '9781974726080', null, null, null, 'imported'), -- Love Nest (MINADUKI Yuu) 1
  ('2dccfda7-8637-4a39-92ef-b2c2c7e408b9', 'standard', 2, '9781974726097', null, null, null, 'imported'), -- Love Nest (MINADUKI Yuu) 2
  ('3c5da0f6-0634-45fe-8aff-ca230b76356e', 'standard', 1, '9781427800534', '2008-09-16', null, null, 'imported'), -- Castlevania: Curse of Darkness 1
  ('3c5da0f6-0634-45fe-8aff-ca230b76356e', 'standard', 2, '9781427802149', null, null, null, 'imported'), -- Castlevania: Curse of Darkness 2
  ('ef75ab77-4285-4791-813a-75a391a19046', 'standard', 1, '9781935654193', null, null, null, 'imported'), -- No Longer Human 1
  ('ef75ab77-4285-4791-813a-75a391a19046', 'standard', 3, '9781935654377', null, null, null, 'imported'), -- No Longer Human 3
  ('ef75ab77-4285-4791-813a-75a391a19046', 'standard', 2, '9781935654223', null, null, null, 'imported'), -- No Longer Human 2
  ('4df0ee81-96a9-4e4f-b231-31bef6815941', 'standard', 1, '9781634429788', null, null, null, 'imported'), -- Lil' Leo 1
  ('cf5552bb-567b-46bc-b736-d0d709079d6b', 'standard', 1, '9781892213037', null, null, null, 'imported'), -- Ice Blade 1
  ('cf5552bb-567b-46bc-b736-d0d709079d6b', 'standard', 2, '9781892213143', null, null, null, 'imported'), -- Ice Blade 2
  ('cf5552bb-567b-46bc-b736-d0d709079d6b', 'standard', 3, '9781892213198', null, null, null, 'imported'), -- Ice Blade 3
  ('378ebef0-5c7e-4b5e-9201-bc7a157aa8cf', 'standard', 1, '9781569701133', null, null, null, 'imported'), -- Electric Hands 1
  ('f797f637-221f-4574-9f4f-078e687dd354', 'standard', 1, '9781770462601', null, null, null, 'imported'), -- Uncomfortably Happily 1
  ('a79a5488-b12d-4877-be39-ebd359e7f7a8', 'standard', 2, '9781634428101', null, null, null, 'imported'), -- Mobile Suit Gundam: Char's Counterattack - Beltorchika's Children 2
  ('a79a5488-b12d-4877-be39-ebd359e7f7a8', 'standard', 1, '9781634428095', null, null, null, 'imported'), -- Mobile Suit Gundam: Char's Counterattack - Beltorchika's Children 1
  ('07ddd4bd-a5ef-445f-9b96-91b2308c0dab', 'omnibus', 1, '9781646516322', null, 1, 2, 'imported'), -- PTSD Radio (omnibus) 1
  ('07ddd4bd-a5ef-445f-9b96-91b2308c0dab', 'omnibus', 2, '9781646516339', null, 3, 4, 'imported'), -- PTSD Radio (omnibus) 2
  ('07ddd4bd-a5ef-445f-9b96-91b2308c0dab', 'omnibus', 3, '9781646516520', null, 5, 6, 'imported'), -- PTSD Radio (omnibus) 3
  ('50e2bcab-4dbb-4f7a-8dfc-a0fc82dacb12', 'standard', 1, '9780974596129', null, null, null, 'imported'), -- Oninbo and the Bugs From Hell 1
  ('50e2bcab-4dbb-4f7a-8dfc-a0fc82dacb12', 'standard', 2, '9780974596136', null, null, null, 'imported'), -- Oninbo and the Bugs From Hell 2
  ('878059e4-530e-405d-ad71-8216957fd8d8', 'standard', 1, '9781593271893', null, null, null, 'imported'), -- The Manga Guide to Statistics 1
  ('8eadc920-c840-446d-8249-2974f76fadea', 'standard', 1, '9781427815521', null, null, null, 'imported'), -- Game x Rush 1
  ('8eadc920-c840-446d-8249-2974f76fadea', 'standard', 2, '9781427815538', null, null, null, 'imported'), -- Game x Rush 2
  ('c13f9869-0e86-4436-8e0e-9de2848448ef', 'standard', 1, '9781600092275', '2016-08-09', null, null, 'imported'), -- Intense 1
  ('c13f9869-0e86-4436-8e0e-9de2848448ef', 'standard', 2, '9781600092282', '2016-08-09', null, null, 'imported'), -- Intense 2
  ('c13f9869-0e86-4436-8e0e-9de2848448ef', 'standard', 3, '9781600092299', '2016-08-09', null, null, 'imported'), -- Intense 3
  ('c13f9869-0e86-4436-8e0e-9de2848448ef', 'standard', 4, '9781600092305', '2016-08-09', null, null, 'imported'), -- Intense 4
  ('78eafd20-048a-4322-9bf1-174281a65cc3', 'standard', 1, '9781596434585', null, null, null, 'imported'), -- The Color of Earth 1
  ('78eafd20-048a-4322-9bf1-174281a65cc3', 'standard', 3, '9781596434608', null, null, null, 'imported'), -- The Color of Earth 3
  ('78eafd20-048a-4322-9bf1-174281a65cc3', 'standard', 2, '9781596434592', null, null, null, 'imported'), -- The Color of Earth 2
  ('a8c8a383-9a8a-4d37-9ef5-d9198a197997', 'standard', 1, '9781634424844', null, null, null, 'imported'), -- Haberdashery Ginmokusei 1
  ('a8c8a383-9a8a-4d37-9ef5-d9198a197997', 'standard', 2, '9781634424868', null, null, null, 'imported'), -- Haberdashery Ginmokusei 2
  ('a6a093b0-1226-4274-968a-96f476b72c2a', 'standard', 1, '9781569311301', null, null, null, 'imported'), -- Samurai Crusader 1
  ('a6a093b0-1226-4274-968a-96f476b72c2a', 'standard', 2, '9781569311646', '1997-04-05', null, null, 'imported'), -- Samurai Crusader 2
  ('a6a093b0-1226-4274-968a-96f476b72c2a', 'standard', 3, '9781569312360', null, null, null, 'imported'), -- Samurai Crusader 3
  ('b62d13fa-95a3-4f82-b0d2-40deb962afb8', 'standard', 1, '9781545819043', null, null, null, 'imported'), -- Infini-T Force: Arc to the Future 1
  ('b62d13fa-95a3-4f82-b0d2-40deb962afb8', 'standard', 2, '9781545819050', null, null, null, 'imported'), -- Infini-T Force: Arc to the Future 2
  ('b62d13fa-95a3-4f82-b0d2-40deb962afb8', 'standard', 3, '9781545819067', null, null, null, 'imported'), -- Infini-T Force: Arc to the Future 3
  ('b62d13fa-95a3-4f82-b0d2-40deb962afb8', 'standard', 4, '9781545820438', null, null, null, 'imported'), -- Infini-T Force: Arc to the Future 4
  ('b62d13fa-95a3-4f82-b0d2-40deb962afb8', 'standard', 5, '9781545821022', null, null, null, 'imported'), -- Infini-T Force: Arc to the Future 5
  ('2d77bf74-805e-49d5-989a-7757f978ad4e', 'deluxe', 1, '9781974702640', '2018-12-18', null, null, 'manual'), -- Abara (deluxe) 1
  ('8e6729f3-3a78-488d-bd5c-2af93261fe1b', 'standard', 1, '9781560976301', '2005-04-30', null, null, 'imported'), -- Anywhere But Here 1
  ('a9d09be8-4233-4a3e-af0f-90db59f917b8', 'standard', 1, '9781569700792', null, null, null, 'imported'), -- Mysterious Love 1
  ('8f14236a-fa02-4509-ae11-01aa43415ce9', 'standard', 2, '9781638581147', null, null, null, 'imported'), -- Seaside Stranger: Harukaze no Étranger 2
  ('8f14236a-fa02-4509-ae11-01aa43415ce9', 'standard', 3, '9781638582458', null, null, null, 'imported'), -- Seaside Stranger: Harukaze no Étranger 3
  ('8f14236a-fa02-4509-ae11-01aa43415ce9', 'standard', 4, '9781638586142', '2022-08-02', null, null, 'imported'), -- Seaside Stranger: Harukaze no Étranger 4
  ('8f14236a-fa02-4509-ae11-01aa43415ce9', 'standard', 5, '9781638587873', '2022-11-22', null, null, 'imported'), -- Seaside Stranger: Harukaze no Étranger 5
  ('8f14236a-fa02-4509-ae11-01aa43415ce9', 'standard', 6, '9781685795979', null, null, null, 'imported'), -- Seaside Stranger: Harukaze no Étranger 6
  ('8f14236a-fa02-4509-ae11-01aa43415ce9', 'standard', 7, '9798891606548', null, null, null, 'imported'), -- Seaside Stranger: Harukaze no Étranger 7
  ('f64e16ce-8dcc-4c23-9f10-c71bae3cdebf', 'standard', 2, '9781569314111', null, null, null, 'imported'), -- Pokémon: The Electric Tale of Pikachu 2
  ('f64e16ce-8dcc-4c23-9f10-c71bae3cdebf', 'standard', 3, '9781569314364', null, null, null, 'imported'), -- Pokémon: The Electric Tale of Pikachu 3
  ('472f16d3-1af2-4782-8fd4-9c976aab32f5', 'standard', 1, '9781421502687', null, null, null, 'imported'), -- Kamikaze Girls 1
  ('cff44e44-a18a-4569-af59-fc7cf05cf016', 'standard', 1, '9781588991911', '2002-11-01', null, null, 'imported'), -- Legendary Couple 1
  ('cff44e44-a18a-4569-af59-fc7cf05cf016', 'standard', 2, '9781588992291', '2003-01-01', null, null, 'imported'), -- Legendary Couple 2
  ('cff44e44-a18a-4569-af59-fc7cf05cf016', 'standard', 4, '9781588991812', '2002-07-03', null, null, 'imported'), -- Legendary Couple 4
  ('d508224e-8da2-49d0-8a21-438900e77f79', 'standard', 1, '9781770463844', '2020-04-28', null, null, 'imported'), -- The Swamp 1
  ('a284ae0a-edf2-4719-98a9-ba97281c3a3a', 'standard', 1, '9781591828570', '2004-06-08', null, null, 'imported'), -- Seikai Trilogy 1
  ('a284ae0a-edf2-4719-98a9-ba97281c3a3a', 'standard', 2, '9781591828587', null, null, null, 'imported'), -- Seikai Trilogy 2
  ('a284ae0a-edf2-4719-98a9-ba97281c3a3a', 'standard', 3, '9781591828594', '2004-10-12', null, null, 'imported'), -- Seikai Trilogy 3
  ('86e1986f-216f-45f7-b271-a0bc7a00b4c5', 'standard', 1, '9781598166200', null, null, null, 'imported'), -- The Good Witch of the West 1
  ('86e1986f-216f-45f7-b271-a0bc7a00b4c5', 'standard', 2, '9781598166217', null, null, null, 'imported'), -- The Good Witch of the West 2
  ('86e1986f-216f-45f7-b271-a0bc7a00b4c5', 'standard', 3, '9781598166224', null, null, null, 'imported'), -- The Good Witch of the West 3
  ('86e1986f-216f-45f7-b271-a0bc7a00b4c5', 'standard', 4, '9781598168877', null, null, null, 'imported'), -- The Good Witch of the West 4
  ('86e1986f-216f-45f7-b271-a0bc7a00b4c5', 'standard', 5, '9781427802033', null, null, null, 'imported'), -- The Good Witch of the West 5
  ('86e1986f-216f-45f7-b271-a0bc7a00b4c5', 'standard', 6, '9781427808899', '2008-05-06', null, null, 'imported'), -- The Good Witch of the West 6
  ('74577d50-ea39-4507-9397-b8d239bacc0e', 'standard', 1, '9781785856150', null, null, null, 'imported'), -- Sherlock 1
  ('74577d50-ea39-4507-9397-b8d239bacc0e', 'standard', 3, '9781785859168', null, null, null, 'imported'), -- Sherlock 3
  ('74577d50-ea39-4507-9397-b8d239bacc0e', 'standard', 4, '9781787733169', null, null, null, 'imported'), -- Sherlock 4
  ('74577d50-ea39-4507-9397-b8d239bacc0e', 'standard', 5, '9781785865497', null, null, null, 'imported'), -- Sherlock 5
  ('74577d50-ea39-4507-9397-b8d239bacc0e', 'standard', 2, '9781785856167', null, null, null, 'imported'), -- Sherlock 2
  ('02a7a05f-41b4-4cdd-b86d-7c24ed1192ce', 'standard', 1, '9781562199135', null, null, null, 'imported'), -- Slayers: Medieval Mayhem 1
  ('b392dd5d-a05b-4375-ac44-b091af68667a', 'standard', 1, '9781974734658', null, null, null, 'imported'), -- Mermaid Scales and the Town of Sand 1
  ('87929d07-48d1-4096-85bb-333d24fbd061', 'standard', 1, '9781598162134', null, null, null, 'imported'), -- Mobile Suit Gundam: Lost War Chronicles 1
  ('87929d07-48d1-4096-85bb-333d24fbd061', 'standard', 2, '9781598162141', null, null, null, 'imported'), -- Mobile Suit Gundam: Lost War Chronicles 2
  ('eec90999-572e-4a87-9417-ba28040701ea', 'standard', 1, '9780983951346', '2013-03-15', null, null, 'imported'), -- Suugaku Girl 1
  ('eec90999-572e-4a87-9417-ba28040701ea', 'standard', 2, '9780983951353', '2016-11-02', null, null, 'imported'), -- Suugaku Girl 2
  ('a2f9cef1-d25d-4d09-bf08-3f4832635ad5', 'standard', 1, '9781933809205', '2006-10-30', null, null, 'imported'), -- Your Honest Deceit 1
  ('a2f9cef1-d25d-4d09-bf08-3f4832635ad5', 'standard', 2, '9781933809212', null, null, null, 'imported'), -- Your Honest Deceit 2
  ('e440cb67-4e3e-4f82-a4d2-4dbe3a686d22', 'standard', 1, '9781598161649', '2006-03-07', null, null, 'imported'), -- Made in Heaven 1
  ('e440cb67-4e3e-4f82-a4d2-4dbe3a686d22', 'standard', 2, '9781598163407', '2006-05-09', null, null, 'imported'), -- Made in Heaven 2
  ('675bccb8-f709-46a0-b8a4-ec8f3f181b82', 'standard', 1, '9781897376478', null, null, null, 'imported'), -- Devil Kings 1
  ('14073b4f-2ae5-4fd9-8432-1af5ecfd511e', 'standard', 1, '9781569703908', '2021-02-09', null, null, 'imported'), -- The Day I Was Forced to Marry God 1
  ('b8fec40d-4e6f-4e80-9fb2-c67a248ddfc5', 'standard', 1, '9798985182330', null, null, null, 'imported'), -- Shuumatsu no Osouji 1
  ('ee1d254a-85c1-4d89-9bd7-f16384b9f2b9', 'standard', 1, '9781413903331', '2006-07-26', null, null, 'imported'), -- A Little Snow Fairy Sugar 1
  ('ee1d254a-85c1-4d89-9bd7-f16384b9f2b9', 'standard', 2, '9781413903515', '2006-11-01', null, null, 'imported'), -- A Little Snow Fairy Sugar 2
  ('ee1d254a-85c1-4d89-9bd7-f16384b9f2b9', 'standard', 3, '9781413903546', '2007-01-24', null, null, 'imported'), -- A Little Snow Fairy Sugar 3
  ('f675b371-d9c9-417e-80b0-14ef44850d0b', 'standard', 2, '9781595321008', '2005-01-11', null, null, 'imported'), -- Boys Be: Second Season 2
  ('f675b371-d9c9-417e-80b0-14ef44850d0b', 'standard', 3, '9781595321015', '2005-03-08', null, null, 'imported'), -- Boys Be: Second Season 3
  ('f675b371-d9c9-417e-80b0-14ef44850d0b', 'standard', 4, '9781595321022', '2005-05-10', null, null, 'imported'), -- Boys Be: Second Season 4
  ('f675b371-d9c9-417e-80b0-14ef44850d0b', 'standard', 5, '9781595321039', '2005-07-12', null, null, 'imported'), -- Boys Be: Second Season 5
  ('f675b371-d9c9-417e-80b0-14ef44850d0b', 'standard', 6, '9781595321046', '2005-09-13', null, null, 'imported'), -- Boys Be: Second Season 6
  ('f675b371-d9c9-417e-80b0-14ef44850d0b', 'standard', 7, '9781595321053', '2005-11-08', null, null, 'imported'), -- Boys Be: Second Season 7
  ('f675b371-d9c9-417e-80b0-14ef44850d0b', 'standard', 8, '9781595321060', '2006-02-07', null, null, 'imported'), -- Boys Be: Second Season 8
  ('f675b371-d9c9-417e-80b0-14ef44850d0b', 'standard', 9, '9781595321077', '2006-05-09', null, null, 'imported'), -- Boys Be: Second Season 9
  ('f675b371-d9c9-417e-80b0-14ef44850d0b', 'standard', 10, '9781595321084', '2006-08-01', null, null, 'imported'), -- Boys Be: Second Season 10
  ('f675b371-d9c9-417e-80b0-14ef44850d0b', 'standard', 11, '9781595321091', '2006-10-31', null, null, 'imported'), -- Boys Be: Second Season 11
  ('f675b371-d9c9-417e-80b0-14ef44850d0b', 'standard', 12, '9781595321107', '2007-01-30', null, null, 'imported'), -- Boys Be: Second Season 12
  ('f675b371-d9c9-417e-80b0-14ef44850d0b', 'standard', 13, '9781595321114', '2007-05-01', null, null, 'imported'), -- Boys Be: Second Season 13
  ('f675b371-d9c9-417e-80b0-14ef44850d0b', 'standard', 14, '9781595321121', '2007-08-07', null, null, 'imported'), -- Boys Be: Second Season 14
  ('f675b371-d9c9-417e-80b0-14ef44850d0b', 'standard', 15, '9781595321138', '2007-11-13', null, null, 'imported'), -- Boys Be: Second Season 15
  ('f675b371-d9c9-417e-80b0-14ef44850d0b', 'standard', 16, '9781595321145', '2008-02-05', null, null, 'imported'), -- Boys Be: Second Season 16
  ('f675b371-d9c9-417e-80b0-14ef44850d0b', 'standard', 17, '9781595321152', '2008-08-05', null, null, 'imported'), -- Boys Be: Second Season 17
  ('8d15e273-7da0-4950-9c02-6c6be4e82753', 'standard', 1, '9781588993182', null, null, null, 'imported'), -- Shaolin Soccer 1
  ('8d15e273-7da0-4950-9c02-6c6be4e82753', 'standard', 2, '9781588993199', null, null, null, 'imported'), -- Shaolin Soccer 2
  ('e844d335-a83b-4197-8165-f213e3d8b268', 'omnibus', 1, '9780316245913', null, null, null, 'manual'), -- Another (omnibus) 1
  ('da551c02-05c8-4963-bed6-8e69b56393bf', 'standard', 1, '9781591823230', null, null, null, 'imported'), -- Sheets no Sukima (SAKURAZAWA Erica) 1
  ('f3f7ca22-6f77-409a-b213-d5d83b6910cb', 'standard', 1, '9781427878335', '2024-11-05', null, null, 'imported'), -- A Tail's Tale 1
  ('2b2a8d1a-625e-4025-a614-e8352359d64b', 'standard', 1, '9781595325761', null, null, null, 'imported'), -- Mobile Suit Gundam SEED Astray R 1
  ('2b2a8d1a-625e-4025-a614-e8352359d64b', 'standard', 2, '9781595325778', null, null, null, 'imported'), -- Mobile Suit Gundam SEED Astray R 2
  ('2b2a8d1a-625e-4025-a614-e8352359d64b', 'standard', 3, '9781595325785', null, null, null, 'imported'), -- Mobile Suit Gundam SEED Astray R 3
  ('2b2a8d1a-625e-4025-a614-e8352359d64b', 'standard', 4, '9781595329974', '2005-11-08', null, null, 'imported'), -- Mobile Suit Gundam SEED Astray R 4
  ('81b91d28-a706-49e1-a1c5-f7e199e34782', 'standard', 1, '9781561636129', null, null, null, 'imported'), -- Stargazing Dog 1
  ('3d749607-d05d-4f68-9b60-5f227006ee25', 'standard', 1, '9781597960793', '2006-05-10', null, null, 'imported'), -- Zheng Jia Gongzhu 1
  ('3d749607-d05d-4f68-9b60-5f227006ee25', 'standard', 2, '9781597960809', '2006-08-30', null, null, 'imported'), -- Zheng Jia Gongzhu 2
  ('3d749607-d05d-4f68-9b60-5f227006ee25', 'standard', 3, '9781597960816', '2006-11-15', null, null, 'imported'), -- Zheng Jia Gongzhu 3
  ('3d749607-d05d-4f68-9b60-5f227006ee25', 'standard', 4, '9781597960823', '2007-02-07', null, null, 'imported'), -- Zheng Jia Gongzhu 4
  ('3d749607-d05d-4f68-9b60-5f227006ee25', 'standard', 5, '9781597960830', '2007-05-23', null, null, 'imported'), -- Zheng Jia Gongzhu 5
  ('2ca37e4d-4cfb-4a88-b0a7-9f975a72c576', 'standard', 2, '9781421521404', null, null, null, 'imported'), -- Oishinbo 2
  ('2ca37e4d-4cfb-4a88-b0a7-9f975a72c576', 'standard', 4, '9781421521428', null, null, null, 'imported'), -- Oishinbo 4
  ('2ca37e4d-4cfb-4a88-b0a7-9f975a72c576', 'standard', 6, '9781421521442', null, null, null, 'imported'), -- Oishinbo 6
  ('2ca37e4d-4cfb-4a88-b0a7-9f975a72c576', 'standard', 7, '9781421521459', null, null, null, 'imported'), -- Oishinbo 7
  ('2ca37e4d-4cfb-4a88-b0a7-9f975a72c576', 'standard', 1, '9781421521398', null, null, null, 'imported'), -- Oishinbo 1
  ('2ca37e4d-4cfb-4a88-b0a7-9f975a72c576', 'standard', 3, '9781421521411', null, null, null, 'imported'), -- Oishinbo 3
  ('2ca37e4d-4cfb-4a88-b0a7-9f975a72c576', 'standard', 5, '9781421521435', null, null, null, 'imported'), -- Oishinbo 5
  ('207527c6-70d5-4a77-a5e2-5baa416bd4d0', 'standard', 1, '9781933809229', '2007-03-30', null, null, 'imported'), -- Love Me Sinfully 1
  ('2e28ea7c-b97d-455d-9898-3e63e129c231', 'standard', 1, '9780759529403', null, null, null, 'imported'), -- Step (YU Yanshu) 1
  ('84333f09-5dfe-4737-a332-c1c8dc59b424', 'standard', 1, '9781595325167', '2005-04-12', null, null, 'imported'), -- In Dream World 1
  ('84333f09-5dfe-4737-a332-c1c8dc59b424', 'standard', 2, '9781595325174', '2005-07-12', null, null, 'imported'), -- In Dream World 2
  ('84333f09-5dfe-4737-a332-c1c8dc59b424', 'standard', 3, '9781595325181', '2005-10-11', null, null, 'imported'), -- In Dream World 3
  ('bd51d890-8baf-4d51-8ec3-de7d183eabcf', 'standard', 1, '9781569701256', null, null, null, 'imported'), -- Great Place High School-Student Council 1
  ('bd51d890-8baf-4d51-8ec3-de7d183eabcf', 'standard', 3, '9781569702000', null, null, null, 'imported'), -- Great Place High School-Student Council 3
  ('bd51d890-8baf-4d51-8ec3-de7d183eabcf', 'standard', 4, '9781569702475', null, null, null, 'imported'), -- Great Place High School-Student Council 4
  ('3ba0e060-b70a-400b-917f-dbfba517499d', 'standard', 1, '9781634429337', null, null, null, 'imported'), -- Vampeerz 1
  ('3ba0e060-b70a-400b-917f-dbfba517499d', 'standard', 2, '9781634429351', null, null, null, 'imported'), -- Vampeerz 2
  ('3ba0e060-b70a-400b-917f-dbfba517499d', 'standard', 3, '9781634428323', null, null, null, 'imported'), -- Vampeerz 3
  ('3ba0e060-b70a-400b-917f-dbfba517499d', 'standard', 4, '9781634428347', null, null, null, 'imported'), -- Vampeerz 4
  ('3ba0e060-b70a-400b-917f-dbfba517499d', 'standard', 5, '9781634428620', null, null, null, 'imported'), -- Vampeerz 5
  ('3ba0e060-b70a-400b-917f-dbfba517499d', 'standard', 6, '9781634428774', null, null, null, 'imported'), -- Vampeerz 6
  ('f7697d44-b458-472b-8acc-3a68a6f8bfd8', 'standard', 1, '9781569702864', null, null, null, 'imported'), -- Secret Thorns 1
  ('182379b3-10cc-4002-83b5-8d1717377bad', 'standard', 1, '9781569313220', null, null, null, 'imported'), -- Tekkonkinkreet: Black & White 1
  ('182379b3-10cc-4002-83b5-8d1717377bad', 'allinone', 1, '9781421518671', '2007-09-25', 1, 3, 'imported'), -- Tekkonkinkreet: Black & White (allinone) 1
  ('182379b3-10cc-4002-83b5-8d1717377bad', 'named:30th Anniversary Edition', 1, '9781974738816', null, null, null, 'manual'), -- Tekkonkinkreet: Black & White (named:30th Anniversary Edition) 1
  ('4cdb6fd5-a75c-4b05-9b60-3d1dc64df35e', 'standard', 1, '9781933809182', '2006-07-30', null, null, 'imported'), -- The Judged 1
  ('dcaa6527-6ccb-4a28-a812-576396ebe678', 'standard', 4, '9781569700709', null, null, null, 'imported'), -- Kabuki 4
  ('dcaa6527-6ccb-4a28-a812-576396ebe678', 'standard', 3, '9781569700693', null, null, null, 'imported'), -- Kabuki 3
  ('e7111d83-0f71-4d58-bc2b-7aea58eadcfd', 'standard', 1, '9781586648947', null, null, null, 'imported'), -- Record of Lodoss War: The Lady of Pharis 1
  ('e7111d83-0f71-4d58-bc2b-7aea58eadcfd', 'standard', 2, '9781586648978', null, null, null, 'imported'); -- Record of Lodoss War: The Lady of Pharis 2
create temp table nv_out (series_id uuid, mu_id bigint, why text);
insert into nv_out values
  ('41ac3e62-4329-466a-89d9-0c75d2c92f1e', 2867637606, 'no book of its own'), -- Aero (Keng)
  ('5e64bf8e-d400-4398-b12b-0f81785fd293', 17383616855, 'no book of its own'), -- Another 0
  ('c4b75c8a-012a-46e4-a20d-e8e9c4d143f6', 74124357762, 'no book of its own'), -- Avengers: Electric Rain
  ('1a0022ed-c15b-40cf-80e9-b19b7eb6329d', 32082757986, 'no book of its own'), -- Changeling
  ('5a6f9cbf-7370-4432-9ed7-5326976a7704', 9901104180, 'no book of its own'), -- Chronowar
  ('0719a570-e091-42f8-947d-12076306c857', 6279374590, 'no book of its own'), -- Cross Epoch
  ('acae3462-a90e-476d-88f1-e3e7d6a5fde5', 72082922962, 'no book of its own'), -- Dandelion (SORACHI Hideaki)
  ('e44bab2e-b643-4fc4-9955-5a0b19960fe1', 56083927359, 'no book of its own'), -- Deadline Summoner
  ('9323c8a0-499b-4bb1-9180-440557db5c62', 56314384276, 'no book of its own'), -- E no Genten: Starting Point
  ('3f8f09ec-ab8a-4e1b-ae41-363c40362b07', 73211843894, 'no book of its own'), -- El Viento Del Norte
  ('cea8bcff-5c8e-45ac-b4d2-8f37039b171f', 22917821850, 'no book of its own'), -- F-Ken
  ('8876d6b7-f01e-4e69-a480-1ccf7862a2ee', 31289881140, 'no book of its own'), -- Flight (TSURITA Kuniko)
  ('86808d07-0121-4c73-9939-a2448de3985c', 74493850799, 'no book of its own'), -- For Our Farewell Is Near
  ('0f5b1fdc-fd80-488c-b590-1a98d96e01f7', 9036882846, 'no book of its own'), -- Fruits Basket: The Three Musketeers Arc
  ('692c588e-a2e3-4056-a826-a6c84271b844', 64849199456, 'no book of its own'), -- Getter Robo Go
  ('66be6283-9387-4652-ada3-71fd033c3f68', 12545336988, 'no book of its own'), -- Good Morning, Great Old One
  ('87e86152-e7cb-4a3c-a4cd-359d132d2e72', 2003799674, 'no book of its own'), -- Hanazakari no Kimitachi e: After School
  ('45d2104c-b9f6-46b2-8348-ad8359b8266e', 32474958889, 'no book of its own'), -- Hanshin: Half-God
  ('09e5d867-863f-4687-83ec-e78f989c2293', 61439166310, 'no book of its own'), -- Horan
  ('1a041565-8bb7-4066-8564-656c449e4962', 53641370515, 'no book of its own'), -- I Am a Turtle
  ('40d07969-dc1b-4aa2-92b6-bb2c3bd4a2bb', 60794781738, 'no book of its own'), -- Inishie no Horobimon: Ancient Ruined Crests
  ('3a1f479d-8fc2-43b5-96fb-7bc84754278a', 77469579925, 'no book of its own'), -- Itaitashii Love
  ('9b748b37-550d-4d7e-8fa9-9cac9ec03046', 863610672, 'no book of its own'), -- Itoshi no Living Dead
  ('f4388e0d-a2a5-41ca-acf3-fc47c82bde2f', 14583554237, 'no book of its own'), -- Just Listen to the Song
  ('af4fceec-0f55-4662-87ba-a6d024b57259', 58069183327, 'no book of its own'), -- Justy
  ('e65e3384-a186-4083-8581-65b41f247140', 45891950238, 'no book of its own'), -- Kaiju No. 8: Hoshina’s Day Off
  ('1ad454c1-5d70-4ff2-bd43-03b3a2549768', 59375496133, 'no book of its own'), -- Karakuri
  ('6caad2cc-9769-43b7-9ce8-b9030e9430ce', 12455963442, 'no book of its own'), -- Kintoki: Toki of the Kinme Clan
  ('a599b571-483c-4bb6-ac24-7b21f8cfc500', 32109063403, 'no book of its own'), -- Koi no Annainin
  ('1668fae0-7029-4d1b-83c9-48d64649c65c', 30218851505, 'no book of its own'), -- Mabui
  ('37f8271b-c2f8-4ee0-b02a-6473bf9769f7', 8066226635, 'no book of its own'), -- Magical Boy X
  ('7f636abc-7d54-4a60-9129-e9ee881580c5', 2604617726, 'no book of its own'), -- Mazinger (USA)
  ('58e456c0-e42b-46a0-853d-d548baf36600', 15677576157, 'no book of its own'), -- Mizu ga Kooru ni Naru Toki
  ('4181ffc0-5b61-4221-8ae1-fe9747e08dbf', 13846556983, 'no book of its own'), -- Natsuyasumi 00-nichime
  ('6f6e8cf2-d927-46f0-bb11-76c235fa6a43', 39998881058, 'no book of its own'), -- Nisekyu!!
  ('4b644f07-630d-47cb-b797-6df86c36f8c6', 72256872933, 'no book of its own'), -- Noirstorborg
  ('2b260bfe-085e-4760-9307-9b3e148e32a0', 69465560784, 'no book of its own'), -- One Piece x Toriko: Taste of the Devil Fruit
  ('0ee3f73a-c61b-4460-afe6-9bc86179d6cd', 53242286658, 'no book of its own'), -- Otter No. 11
  ('fe64bf66-4f03-403c-839e-8b79bad6876f', 74038606778, 'no book of its own'), -- Palepoli
  ('7b8ccb29-37ea-469d-b8b4-86467b77bc41', 23817636861, 'no book of its own'), -- Pre-Lunatics
  ('490c872c-2292-4ce7-b2e7-a1acd58ebfb2', 21330912615, 'no book of its own'), -- Protocol RyuGu (One-Shot)
  ('350c7d3d-6e1f-4b70-8a8d-d020e6d830a2', 36580505149, 'no book of its own'), -- Quit Laughing, Shijima
  ('bd1e5d61-93a8-46f4-ba8b-2304fbc87be5', 71048810088, 'no book of its own'), -- Raise Me, Hero!
  ('63fc9b57-4b9f-4c0f-9b9a-9e14181a2126', 60065561635, 'no book of its own'), -- Ring Ring Tanuki
  ('551a40b8-f1fd-4386-9e8a-93c3e25acd47', 64100389959, 'no book of its own'), -- Sachie-chan Guu!!
  ('d478cb4d-6034-4632-9a1d-161ed23b1e24', 72359398560, 'no book of its own'), -- Saikyou Densetsu
  ('11ca4dbb-0e77-403a-859b-59a2fda2fefc', 284679824, 'no book of its own'), -- Science vs. Magic
  ('673140da-bab3-4b14-831c-d82c24cebe26', 48967248268, 'no book of its own'), -- Serial Experiments Lain: The Nightmare of Fabrication
  ('c1b73120-d8d8-43d5-adf8-35e79dd245f1', 59594202819, 'no book of its own'), -- Suna no Tsurugi
  ('10b95217-ffac-4987-b8bd-5bb53d40b4ba', 861436808, 'no book of its own'), -- Super Dimensional Fortress Macross II
  ('23b04c55-3664-48ca-8fb1-81a07a51e4ec', 20539824836, 'no book of its own'), -- The Age of the Flying Boat
  ('c2807965-dd4d-4c02-8385-c2b5f0916cf2', 34720819159, 'no book of its own'), -- The Mountain of Remains on Planet Triangle
  ('0776082a-30e1-44da-a049-f975af948b80', 38597767923, 'no book of its own'), -- Toki Doki
  ('b9d598f1-106e-4dba-9c98-0f001fc6eeb6', 33339968753, 'no book of its own'), -- Tokyo Flowchart
  ('af3ae1de-9296-4dcd-aa5d-ee680531d31f', 2667192935, 'no book of its own'), -- Umibe no Machi: Sasaki Maki no Manga 1967-81
  ('1d2d7ded-8f8a-4357-9870-b7dbb2fcc916', 26500296927, 'no book of its own'), -- Waltz (OSHIMI Shuzo)
  ('a4acf2b6-4dbd-4766-a548-2dbbc24838f5', 48990964225, 'no book of its own'), -- What's the Answer?
  ('b684ae95-3206-4fab-9d83-020ad19a7b0d', 67822217435, 'no book of its own'), -- White Beard and Boobs
  ('70573c2f-9710-43af-a8a7-2c352086f32e', 39834224414, 'no book of its own'), -- Witch and Whim
  ('a3fc53ae-d0ac-4751-a330-b9a544f59570', 49269934295, 'no book of its own'), -- Young Magazine USA: Special Issue
  ('361d02da-a2bd-4e13-8e0c-2d693b35e99c', 48767761921, 'no book of its own'), -- Yugen's All-Ghouls Homeroom
  ('e2c3510b-5a70-4794-b2f3-71d68fe407e7', 45263735021, 'no book of its own'), -- orange to Yumemiru Taiyou
  ('980361f8-b7b3-4264-95d1-a2e855dfd071', 32815013574, 'never printed in English'), -- +α no Jijou
  ('d75a4bd4-1be8-4be1-8c53-04d371ceadb5', 44565458097, 'never printed in English'), -- 13th Prince
  ('8f3dd674-540a-4716-b60f-69d9c988dda4', 49720685334, 'never printed in English'), -- 20 Nenburi ni Netemitara
  ('bb83ae8e-f2f4-4fb3-89a2-2b6f8eff4f1c', 15583883273, 'never printed in English'), -- 5000 Man Yen no Hanayome
  ('d1dfd276-7a1c-42ce-b9f8-933631871a80', 41026605778, 'never printed in English'), -- A Death Wish and an Alien
  ('92a10728-e261-4101-9474-80d130fabdd9', 41506543672, 'never printed in English'), -- A Furious Race for Love: Flirting With a Macho Guy
  ('ab4f0a99-4875-46c6-87d1-6bd7317c4a2f', 19431466799, 'never printed in English'), -- A Good Day to Go Crazy
  ('eb14a274-8f24-4a84-b6f6-2dd47b14d379', 55261226047, 'never printed in English'), -- A Love Story Between My Boss and I
  ('637cb4d0-dc34-4a67-9d60-3eaaf135f8ab', 32902154010, 'never printed in English'), -- A Misogamist's Romance
  ('901499dc-92fd-4513-8e84-717fdca66e3b', 41386917673, 'never printed in English'), -- A Murmur Of The Heart
  ('4419d019-779a-416d-8f7c-a255b7258bb1', 39203862731, 'never printed in English'), -- A STORY OF AN UTTERLY ORDINARY COUPLE
  ('7d6f0541-5bac-45da-8a2d-0603dfe83377', 26157246651, 'never printed in English'), -- A Spoonful of Your Love
  ('5d1a5140-730a-46aa-b72f-c887297b0b81', 28673310426, 'never printed in English'), -- A Tunnel of Spring Rain
  ('7589c159-30c3-411b-95d6-8e95e59f27bc', 59329980650, 'never printed in English'), -- A Waltz In The Clinic
  ('b178c357-01e6-47d8-a5b9-e608f3b3eb8c', 57378789291, 'never printed in English'), -- Abayo: Baby It's You
  ('a410e022-ff3f-4f65-ae7b-7809e6371c27', 23880614336, 'never printed in English'), -- Abyss Rage
  ('20573687-cc31-49c2-bbba-af533d77e92f', 48961485979, 'never printed in English'), -- Admonition from an Elder Brother
  ('b778774d-ef53-4260-b44f-41ac7d05a175', 39026581763, 'never printed in English'), -- Agou and His Curse
  ('1c1861a4-6b11-4027-8395-6463f03c8386', 38116266428, 'never printed in English'), -- Ai wo Kurau Kedamono
  ('048f31c4-d997-4931-b6fa-b9d98e51eef2', 42237033545, 'never printed in English'), -- Aim for Love
  ('6b148861-f8dc-4dab-bfae-790503d8ce2d', 73232292629, 'never printed in English'), -- Akage no Nyanko to Mori no Banken
  ('dc016c52-3292-408f-bb28-bb20f80dc06c', 26561070628, 'never printed in English'), -- Akuma de Iiko de Itai n da
  ('69bf0300-2ffe-4131-9a64-71baf049a50f', 69398472274, 'never printed in English'), -- Alien Headbutt
  ('41e99a62-2fdd-44ca-b721-4ce9ff9b61d4', 37363046300, 'never printed in English'), -- Aliens Area
  ('8edd0fe5-b1b3-4fc6-b2f0-18ae1ebf9abd', 62157754826, 'never printed in English'), -- Alisha doesn't bend her mind.
  ('a8b1462b-dcfc-4587-9ba5-31f350a9069f', 15124273715, 'never printed in English'), -- All About My Two Dads
  ('3e522b72-a6dc-4bfd-b3a5-4a43ba867bff', 12325376045, 'never printed in English'), -- All Hallow's Even
  ('1e24efbf-bffd-475c-be44-defe30600efd', 70805043847, 'never printed in English'), -- Allergic to Love
  ('4a78b93c-8ab7-4a19-9452-669c8e35698b', 28895261611, 'never printed in English'), -- Amaeru Kedamono
  ('169ca986-2d6b-473a-bd7c-ceef742d08a2', 50298259112, 'never printed in English'), -- An Elf, a Motorcycle, and an Imperial Geographic Surveyor and…
  ('68ead256-fe90-4b59-ae25-f182cac5a04e', 27991668860, 'never printed in English'), -- An Eye for an Eye
  ('cc0f84cf-b917-4a67-9f83-e5e517549851', 47970802906, 'never printed in English'), -- An Observation Log of My Wife Who Calls Herself a Villainess
  ('3bd3bbe6-ea90-4456-8fe7-39e436f8c400', 49026927481, 'never printed in English'), -- Anata wa Watashi no Kibou no Hoshi
  ('ca341f7e-0328-4fc1-b336-e76caaec03a5', 3305192967, 'never printed in English'), -- Anesthesiologist Hana
  ('ec2ba9c0-3b29-466a-aaca-e5b6a7d9a007', 74410522256, 'never printed in English'), -- Animal Signal
  ('7fca5d4c-aa82-4160-af13-adc251eaa4be', 36057815223, 'never printed in English'), -- Anonymous Forum
  ('1309c74c-69be-41f9-986a-8ab52a023bd2', 77082236908, 'never printed in English'), -- Apples and the Beast
  ('a6714ca7-7cb0-483b-baf6-b466bce184ff', 70486939777, 'never printed in English'), -- Around the Tiger
  ('691e7254-209a-41be-9c76-adf99a61cb6c', 902781797, 'never printed in English'), -- Astro Baby
  ('07173095-dbf2-4f95-bc31-ee23c4e82337', 20093043859, 'never printed in English'), -- Baby Maybe
  ('068eca20-461c-41da-9434-30227a11d192', 76446301458, 'never printed in English'), -- Bakuon!!
  ('fcfe02aa-a35f-4581-8226-23f1f8f176db', 69576717411, 'never printed in English'), -- Barom One
  ('c7e4063f-a7ef-4c1e-8245-83d2124ea97a', 75424224068, 'never printed in English'), -- Bartlet Fairy Basslet
  ('8921ca7a-ac21-4cab-86d8-04721d8352a9', 65611965575, 'never printed in English'), -- Beauty as the Beast
  ('30ebceaf-5da4-4a85-9f63-73bcccbb7e82', 77211678681, 'never printed in English'), -- Beyond (LEE Hae)
  ('ae6aac0d-ea83-4b97-86f5-cff7b8c90557', 77472524292, 'never printed in English'), -- Biting the Tiger
  ('c1c5f38d-2c27-4349-96af-40bca349b84b', 71574015906, 'never printed in English'), -- Bloodivores
  ('735d33a7-1172-4b29-9c39-77437c75542e', 73119657440, 'never printed in English'), -- Blue Sky Wars
  ('e79b0b15-0779-4315-bab4-a47ef7c37e39', 10315356137, 'never printed in English'), -- Blue, Black, Sky
  ('27bdd1b9-ffe9-4565-965e-e1ddeb02f9c6', 28489324742, 'never printed in English'), -- Bluffing
  ('98fba48c-713b-464c-bc8f-a6f15ff18f1c', 27340304393, 'never printed in English'), -- Boku no Lucky Star
  ('41dff1d8-df7b-402d-8c14-6b79254ae48e', 50428663524, 'never printed in English'), -- Boring Ninomiya
  ('399f73c8-5246-4495-8c5b-afc676a031f1', 64076352378, 'never printed in English'), -- Bouncer
  ('edd17a0c-eef4-4fb3-a385-01f68b3cb88c', 72326952454, 'never printed in English'), -- Bring the Love
  ('cf88a726-cc3b-4186-b069-6eb2d0cadca4', 4746216927, 'never printed in English'), -- Brocken Blood
  ('c2779a7a-6171-40cf-b847-6289552efc79', 71417729735, 'never printed in English'), -- Broken Betrothal: My Beloved Was Bewitched
  ('907b3254-ecea-47b8-9923-58cac8a02b39', 17148827685, 'never printed in English'), -- Buffalo 5-nin Musume
  ('b1a55d9c-574c-478c-a2dd-5299a1e322c9', 73020145971, 'never printed in English'), -- Bukiyou ni Koishite
  ('15e5de9d-a906-438a-9aa1-0bea369dd602', 19132461471, 'never printed in English'), -- Came With the Wind - Secret Mission
  ('d25e7227-e37f-4eb8-b17a-60fa1f4096ec', 53161459822, 'never printed in English'), -- Can I take your photo?
  ('b7910ecd-18cf-4f71-81e0-dadb403dc3b6', 41747833733, 'never printed in English'), -- Can the Grand Duke and the Marquis be Friends?
  ('217b2068-c841-4620-8f3f-9f60ed0a7063', 34852581475, 'never printed in English'), -- Can't Take My Eyes off of You
  ('425a678a-efa3-4c87-a57e-294036bd8677', 11722896451, 'never printed in English'), -- Candy Flurry
  ('c28975aa-7a0f-47b4-ac34-9171cffc24eb', 55441896728, 'never printed in English'), -- Cannon Master
  ('9d07c9b5-6e7c-4558-832d-567568a578a2', 16354735346, 'never printed in English'), -- Captain Tsubasa
  ('ed0a72ad-3ec2-48fa-80ec-cd4668ac7f84', 59162612510, 'never printed in English'), -- Cat Prince
  ('9c5d1d07-4947-4aa7-a7ca-edc29792d7ee', 13849313315, 'never printed in English'), -- Cells at Work: Bacteria!
  ('87852a4c-4ba3-47a9-96a4-420ebdee8578', 61552014506, 'never printed in English'), -- Cherry and Skirt
  ('85922926-272a-4164-abc4-55705c98c389', 11362407367, 'never printed in English'), -- Chibimono - Chibi no Mononoke
  ('7eb650e8-9ad8-4832-9449-0389b0727d81', 76218093051, 'never printed in English'), -- Chime
  ('2491b7f4-a6fc-42c9-b8a6-95d17e1dbfa9', 61655415011, 'never printed in English'), -- Class 2-B Hero Destroyerz
  ('68128017-019f-447c-ba1f-506fe15c57db', 30985302447, 'never printed in English'), -- Clean with Passion for Now
  ('b931480f-f8e9-4360-b9a4-fd68b1c01e0f', 16208183449, 'never printed in English'), -- Climax Necromance
  ('edddb64c-afd0-4ed9-87f7-ba5242849085', 71403810855, 'never printed in English'), -- Collide
  ('e8c519c6-b98e-4e44-836f-08a0889feee4', 12824636451, 'never printed in English'), -- Come Be My Teacher
  ('21c0c00e-f984-435f-8b3b-862f69302bc8', 76423922693, 'never printed in English'), -- Conrad
  ('160b3f16-3d0d-4ee3-8834-b8cbce08dc63', 58915531909, 'never printed in English'), -- Crime and Punishment: A Falsified Romance
  ('f959ebed-dd30-4065-8c32-52c35f058559', 37587689705, 'never printed in English'), -- Cross the Line
  ('169e704f-2321-4cf8-b345-d3cf83e36dcb', 40535342312, 'never printed in English'), -- Crown Prince's Marriage Proposal
  ('d5793f9a-ea1a-4412-8977-b888f4918427', 3534628768, 'never printed in English'), -- Curse of Lust
  ('a9875cf5-9e56-44e9-8414-5b65ac73bebc', 49886674875, 'never printed in English'), -- Cynical Hysterie Hour
  ('b89657f3-0ef8-4eed-b2d1-a84ef912d425', 37272803153, 'never printed in English'), -- DAYS
  ('d21a2baf-0f2d-4407-a03c-41562a417460', 23935261693, 'never printed in English'), -- Dalgeun, the Invincible
  ('22405bb6-49c5-40db-9f6b-3e8ed99688f2', 75096944417, 'never printed in English'), -- Darling Husband, Don't You Think It's Time We Get Divorced?
  ('681c8de0-3ee1-4e3c-9189-58f5addb580c', 36342522435, 'never printed in English'), -- Date on Christmas
  ('0bde4c02-6b6f-4c8f-a3f1-32990126202e', 27616781136, 'never printed in English'), -- Dealing with Mikadono Sisters Is a Breeze
  ('cc1e005a-e8d6-422c-8aa1-07de62819b1b', 48142219058, 'never printed in English'), -- Dear Anemone
  ('c5f2ffb5-81ca-4566-84c6-dc952c32c9b5', 57162084658, 'never printed in English'), -- Delivery Hug Therapy
  ('fdc544dc-8221-43de-ba7b-c75142e5e0d8', 67153425705, 'never printed in English'), -- Demon Prince Poro's Diaries
  ('ccf95768-3c2f-41eb-8616-4dde94e12f8a', 44815494058, 'never printed in English'), -- Devil of a Saint
  ('ca17aa6e-9e98-4f12-9b98-95a682d145f0', 55159359706, 'never printed in English'), -- Do Retry
  ('1e6b48bd-c912-46d0-84dd-11bd6259d952', 12646910325, 'never printed in English'), -- Do You Like Painfully Awkward Women?
  ('1b04e79b-f588-4015-8876-51aa4ac9991b', 33131068159, 'never printed in English'), -- Dokebi Cafe
  ('95587893-a270-4ee1-88c4-8f282853e37d', 49277527923, 'never printed in English'), -- Don't Fall for Idol-sama!
  ('a8bef00f-d536-4dd1-8e10-02cf443efa17', 16265155741, 'never printed in English'), -- Don't Look for Me
  ('236f9649-e92f-48dc-a2ea-4fd504731556', 51939486832, 'never printed in English'), -- Doron Dororon
  ('bb044f91-f1f4-44c6-8fd4-a80fbd8456b8', 76537331946, 'never printed in English'), -- Drawn to the Fire
  ('0d758441-2221-4aef-86a3-ccf1961cd081', 38127468785, 'never printed in English'), -- Dreams of the Days
  ('9a2b94fb-c8e6-4461-bb97-13d30c21b60d', 26833888737, 'never printed in English'), -- Dubious Moon
  ('54abac52-a8a6-40ee-b823-cdee0d54037c', 41727315866, 'never printed in English'), -- Earthchild
  ('b450800b-6bc7-4ed7-8c5f-4814e087f193', 59878713412, 'never printed in English'), -- Edge (BENISAKO Harumi)
  ('ec466451-bac0-44f7-a051-0eb510d6c65d', 26329113061, 'never printed in English'), -- Embers
  ('e38038f1-e972-4355-a110-01b96c20aa57', 47245228259, 'never printed in English'), -- Every Morning at 8
  ('4929dced-9f2a-488a-b5fc-011bc45a2a53', 28988477196, 'never printed in English'), -- Fall For Me
  ('490550d9-9451-4b91-80d2-e334d5cf4dc3', 50049209700, 'never printed in English'), -- Final Impression
  ('bd75458f-b83f-4291-900d-8a5565e1c2af', 30627868538, 'never printed in English'), -- Food Wars!: Shokugeki no Soma ~Le Dessert~
  ('7112b024-e042-419e-885e-fdde9d51fbf4', 6585979708, 'never printed in English'), -- For My Adorable Fiance's Sake.
  ('dc05fd0f-6564-4285-96d4-fa2fa62c7285', 11662372038, 'never printed in English'), -- For Stella
  ('b2d6f617-2ec9-4944-8047-c23c3a68fc8f', 5076465194, 'never printed in English'), -- Four Kisses, in Secret
  ('5d40c316-178b-4efe-a098-c14adc3613eb', 7247158207, 'never printed in English'), -- Fragrant Office Life
  ('b0a3eb31-b642-4afd-aa0f-4b332cc3238c', 56996678070, 'never printed in English'), -- Fresh!
  ('ac79e91d-a2cb-48d4-a761-3c4becb3e4c4', 55569063890, 'never printed in English'), -- Friends at First
  ('f74a58f7-78df-4493-a4c4-9a97eeedb257', 72420230399, 'never printed in English'), -- From Bureaucrat to Villainess: Dad's Been Reincarnated!
  ('007440e8-84a3-4c4c-ad9b-b9df5aaa5529', 28930156136, 'never printed in English'), -- Full Moon Alchemist
  ('22f3b3b7-1c46-4cb8-943d-b3a1b9954876', 21026390513, 'never printed in English'), -- Gal-kun Will Definitely Fall in Love!
  ('a5ac4b20-ce72-452f-9c59-27c7ce211ebc', 7894606941, 'never printed in English'), -- Get The Key To My Heart
  ('6aa9f5a5-2810-49fc-b566-0c8b4aba40e0', 4368030563, 'never printed in English'), -- Ghost Wedding
  ('d07c14be-4c3f-40a5-a8af-512d47c6dd92', 54932174811, 'never printed in English'), -- Ginka & Glüna
  ('b7c857b5-6b7c-4fc7-8bb7-08a3a444d52d', 31838460017, 'never printed in English'), -- Ginza Neon Paradise
  ('3812c56f-56e6-49fe-8135-20072f81f62d', 6854241495, 'never printed in English'), -- Girls' Student Council
  ('e6b8e765-9c3e-4713-b508-fced5119f1f7', 57840322572, 'never printed in English'), -- Gonron Egg
  ('0f526ca5-ca67-4d70-a2b0-2d06edb3eb47', 6238839865, 'never printed in English'), -- Good Dog, Cerberus!
  ('9c69ae69-55c7-4969-b1e8-a8b794af8a41', 62317403427, 'never printed in English'), -- Graykeith: Translator Daemonica
  ('4164421b-4db2-4cc1-946b-90defbc77152', 258217851, 'never printed in English'), -- Green Green Greens
  ('ec35b854-1203-4d83-acc2-f4ac8681c5f2', 29952044606, 'never printed in English'), -- Guardian of the Witch
  ('416c0bb6-b279-41fc-ae4d-828b0165178c', 28433865337, 'never printed in English'), -- Hakugetsu no Banni
  ('7d94d523-3cbe-4306-a581-cd15f374bbf0', 13642135864, 'never printed in English'), -- Hal Formula
  ('1c57c271-1ada-46b3-bdef-38580686f64c', 32791214124, 'never printed in English'), -- Hana Ikeru Doutei-kun
  ('69675c75-1f72-44fb-be6e-5fab6bdade8c', 14385837422, 'never printed in English'), -- Hatsukoi o Shiyou
  ('17223a69-68e3-4921-ba21-7837fb9bb8db', 37116411203, 'never printed in English'), -- Haunted Peak
  ('cb3cd992-90bf-48c3-8764-2f2885b22612', 62967349050, 'never printed in English'), -- Hizuki of the Ginza Patrol
  ('98cb8ad7-ea8e-4d28-8fd8-6f1ffd07b8ec', 12762072449, 'never printed in English'), -- Hold on, Crown Prince!
  ('3a8fd411-e086-4a02-b5ac-3225f6410f2d', 2590439256, 'never printed in English'), -- I Have A Boyfriend
  ('709a4969-a75b-433c-9a81-51bacc53fa42', 9915186400, 'never printed in English'), -- I Love You Enough to Tie You Up
  ('c00aaca9-c373-4851-8cd2-eda28e0cc210', 53992673405, 'never printed in English'), -- I'm From Japan
  ('cc7e7e1a-ba09-495d-9f2a-e043ef4a446d', 12259302320, 'never printed in English'), -- Ice Lamp - The Chronicles of Kira
  ('ec2e668e-0755-4a7f-98a2-7da792fefc73', 14886087905, 'never printed in English'), -- Ice-Head Gill
  ('607cae2f-b5a2-40aa-b2a9-6f4cfb58e992', 31097369600, 'never printed in English'), -- Ichigoki's Under Control!!
  ('57ade09f-6ef8-484c-902d-524f4d85d97c', 49277802194, 'never printed in English'), -- Idol Keyboard Warriror
  ('307e13e7-4c92-4119-8c27-faf1e0fdff73', 45233839833, 'never printed in English'), -- Idol-kun ni Dakaretai!
  ('901766b9-e936-45e7-97ee-4bfb066f3760', 69428990050, 'never printed in English'), -- If I Hadn't Fallen in Love With You
  ('a7c23d82-cc59-4650-82d2-7676fb63e620', 12068839962, 'never printed in English'), -- If You Could See Love
  ('a67d33df-b9e1-4576-afd9-17655cef3363', 6662598814, 'never printed in English'), -- If You Do Not Obey Me
  ('782279a8-3b3a-40dd-b6dd-ee82150dc7b5', 41585806192, 'never printed in English'), -- India Calling Me Now
  ('db231d93-8750-403d-a19e-4a17ca215a5b', 61118978875, 'never printed in English'), -- Inu mo Kuwanai
  ('fcbef845-6e55-48f5-8fec-9397ad6a5c01', 5389362673, 'never printed in English'), -- Irresistible Mistakes
  ('7b944069-d27c-4817-bc9a-423c76e451cf', 48613696993, 'never printed in English'), -- Is It Just Me?!
  ('b61cff02-c69c-413a-8896-3fffec60131b', 4530603623, 'never printed in English'), -- Ishibashi Defense Corps Individual
  ('67a99c53-915c-4489-a3e3-f5b0911baae7', 56565650664, 'never printed in English'), -- Itoshi Koishi Kimi dake ni
  ('f9dfd9d1-e20e-456f-ae36-4ec7dc984a75', 72321703963, 'never printed in English'), -- I’d Like to Write About Love
  ('9571754d-d8cc-4a5c-b846-09ced724e11d', 73122348294, 'never printed in English'), -- JIN
  ('95a7b0c1-ac92-4e5f-ab10-aabb426eae29', 37577374936, 'never printed in English'), -- JK Yuusha to Inkyo Maou
  ('6955d3aa-ad2d-4c10-ab61-b55655dc3ba1', 5587152009, 'never printed in English'), -- Jan Is in Danger!
  ('a466bf0f-68fa-4fa0-911d-8fe195c41b78', 43571209566, 'never printed in English'), -- Jiangshi X
  ('153fd9db-f413-484d-9ace-46237eb210fc', 13048747325, 'never printed in English'), -- Joint Class
  ('558bd7f5-dedc-4d1f-ae05-f0ae5c38de35', 30118232635, 'never printed in English'), -- Jujutsu Kaisen Modulo
  ('d7023c8e-57c3-4587-8707-d8bb3e9c5c8e', 2358910680, 'never printed in English'), -- Junai Ninkyou Nobaragumi!
  ('622ea496-c18a-43ad-bb93-ed28d675f32d', 17751999363, 'never printed in English'), -- June's Love
  ('ef93243b-f0ff-4cd3-9181-4f001996f82e', 5980188694, 'never printed in English'), -- Junjou Danshi to Fushidara Joufu
  ('e4e06df0-9834-4e5b-a3d5-c8d250ab8ca5', 3210848155, 'never printed in English'), -- KPOP Idol
  ('cc7110f8-0dc2-4125-97e9-21a2c43ecea0', 12754319540, 'never printed in English'), -- Kabukicho Bad Trip: Ikeda and Rio
  ('af329674-955f-4af3-9200-0f7f757d54d2', 49836313398, 'never printed in English'), -- Kamikakushi Inc.: Agents of the Supernatural
  ('6fcd387c-bd8e-4a60-acfb-cf9f625cb0df', 45344794394, 'never printed in English'), -- Kiite Yuru Kara Itte mi na?
  ('87efb3a4-c7bc-4660-957a-22b770a4a229', 53626022560, 'never printed in English'), -- Kimi ni Shizumu
  ('3539ee6f-b541-4e26-90b8-661a0cdd44d6', 48227856789, 'never printed in English'), -- Kimi ni Sosogu 100dB
  ('f63af55b-c2b9-4327-abcd-20ae6c9318dc', 56191180691, 'never printed in English'), -- Kimi no Sumire: Your Spring Flower
  ('07c2af6e-0db4-465e-afdc-5c9b2b0071b6', 62567268396, 'never printed in English'), -- Kimi wa Boku no Ohimesama
  ('d5ec00b9-11a4-437e-867f-0fa445d3ff13', 9555162830, 'never printed in English'), -- Kinai - Kemonohito Omegaverse
  ('020bc1eb-90e7-42ee-9bba-5de45eb18c4e', 64946855841, 'never printed in English'), -- Kinato's Magic
  ('116252e1-2d83-4705-b572-3397b09feead', 24189798889, 'never printed in English'), -- Kiraware Oujo wa Juo-sama Okiniiri
  ('589e2cfe-3a12-4c54-b14b-bf2ac9cc611e', 52418003136, 'never printed in English'), -- Kirin ga Oka no Kokoro Ya
  ('438cdc48-6ae9-4253-809c-908bffa19901', 4178868328, 'never printed in English'), -- Kiss Me Crying
  ('3095db14-b62b-4f4d-901b-21b67770ae85', 59768356283, 'never printed in English'), -- Kiss My Blood
  ('e716e235-8e22-4dc5-b7cf-30539d7a7b29', 60921325947, 'never printed in English'), -- Kiss Through The Mask
  ('7a83c7ee-a85e-4169-a5ce-c09a4b4e937a', 13927614475, 'never printed in English'), -- Koetama
  ('7bc664a3-35c2-44ad-a4a2-cbbd852d37f6', 13169199860, 'never printed in English'), -- Koi Tsunagi
  ('4d72e28f-8cd6-422b-a106-d8708afbf6fd', 42902508250, 'never printed in English'), -- Korean Cooking
  ('1492d148-248e-4e1f-8cbd-5c549f2a88ba', 49369383880, 'never printed in English'), -- Kukulcan The Greatest Strategy
  ('32bb5528-24c2-4d91-8d02-e180a1d994e1', 13994559301, 'never printed in English'), -- Kurumizawa's Folly
  ('1f21cc01-2ca1-46e3-a13c-226c5f9ddf25', 55778018011, 'never printed in English'), -- Land of Monsters
  ('34b9ff22-d455-406b-879c-9a788d170c3c', 16819155173, 'never printed in English'), -- Lifeless Man
  ('0daaf299-1758-4a97-bb06-68f161e98049', 36426259334, 'never printed in English'), -- Living With the Wizard
  ('c0f036d1-c3ad-4ca7-b240-1af2497ce3da', 26211264827, 'never printed in English'), -- Look Back at the Embers
  ('d7bb2b18-9fcc-4ff4-be87-edac0b4fb059', 4739610587, 'never printed in English'), -- Lose Your Touch
  ('7b64becb-a87a-40d0-b399-1b6863791378', 30612334296, 'never printed in English'), -- Love Beyond Time
  ('06fae366-ac9f-4afb-a502-f955161c7271', 27818176015, 'never printed in English'), -- Lovely Ugly
  ('54c33329-091e-498f-8712-0759d4d8abe9', 7491325951, 'never printed in English'), -- Lovers, Cats, and the Killer
  ('4f482c60-6b21-4c8b-9510-bf35b8870fdb', 34696990712, 'never printed in English'), -- Mad Venus and My Honey
  ('42555e28-f28d-4722-97e1-e10ae8a8552b', 62957707541, 'never printed in English'), -- Magic Soup
  ('ac1a4cfe-e822-452b-82a8-b54eb39a4b33', 18151967588, 'never printed in English'), -- Makeup is Not (Just) Magic: A Manga Guide to Cosmetics and Skin Care
  ('064113c0-3111-4ffc-9700-07edf19dbdb0', 9136208692, 'never printed in English'), -- MamaYuyu
  ('545a57e5-b257-409b-bc1e-de6e93ffa34d', 60577138113, 'never printed in English'), -- Martial Master Asumi
  ('642f49da-9b7d-4038-bdbd-34624cf34a5b', 69744260627, 'never printed in English'), -- Match Made In Heaven
  ('63a3925a-58d4-4f39-8047-27f2f62c9d95', 64283599808, 'never printed in English'), -- Me & Roboco
  ('23ba6f29-96e6-499b-a494-9d25e3ed1b0c', 52697309457, 'never printed in English'), -- Megane no Mama Kimi to Netai
  ('6858c672-0afb-42d7-a5ee-76400a74a612', 54011277902, 'never printed in English'), -- Memoirs of Amorous Gentlemen
  ('4cfe6e19-883d-4e50-bcfb-e3264ad75883', 23899499631, 'never printed in English'), -- Merin the Mermaid
  ('4eeb9fe1-ffe7-4dff-942a-3894061cc77f', 25787720681, 'never printed in English'), -- Midday Moon
  ('8984e19b-df14-4301-abbc-a6447f6d0a60', 61024490340, 'never printed in English'), -- Midnight Partner
  ('366a742d-aa9d-4361-bc4b-3ba6121b1024', 2300382770, 'never printed in English'), -- Mr. Policeman and the Missing Kids
  ('3e3eb786-994f-4db7-a018-8c885db63994', 73278460483, 'never printed in English'), -- Mr. Unlucky Has No Choice but to Kiss!
  ('bf752c7d-99ed-43ae-8104-c2549ecd2ed7', 47189779162, 'never printed in English'), -- Mumyeonggi
  ('93245ff5-b9ed-420d-8f2d-270ee05c4b56', 53346511374, 'never printed in English'), -- Murky Boundaries
  ('7ad764ab-c001-490d-98d0-331943646f5c', 47885897355, 'never printed in English'), -- My Brother Left Behind Someone We Loved
  ('72fd1647-7b90-44ca-9b07-6ed5485b65e3', 75426599800, 'never printed in English'), -- My Classmate Ren-kun is Kinda Scary
  ('f43d7517-3e63-4413-b51e-b3cc966c6211', 43683851563, 'never printed in English'), -- My Darling, the Company President
  ('23393b8e-a80e-4276-8d3c-82180678d5e2', 66347754585, 'never printed in English'), -- My Ex, Client
  ('dd9d875b-db48-4c2a-9b2c-4036b4de4c4c', 77978428159, 'never printed in English'), -- My Fair Maid
  ('2f9ab66f-e3db-486b-a1e5-06e9bad3a2be', 72275279200, 'never printed in English'), -- My Golden Knight
  ('309b3cb2-9721-41cb-a804-a466f7012266', 34489996006, 'never printed in English'), -- My K
  ('cb9faac8-3283-4964-8939-b3ee08267e6c', 69501511330, 'never printed in English'), -- My Sadistic Boyfriend
  ('ab95dbd9-d74f-4c8c-9f4f-288a3a6db2aa', 54571744166, 'never printed in English'), -- My Sempai
  ('1decf5ec-8c06-4653-ad11-67290973ac5e', 1752429261, 'never printed in English'), -- My Student Is So Not Cute
  ('efb41fbf-38d3-412c-9ac1-19c9a3d7feff', 5958480811, 'never printed in English'), -- My Student Is So Not Cute
  ('c2717ba6-a901-45a8-8570-e446cf05cee1', 47351667347, 'never printed in English'), -- Mysophobia Diary
  ('e8a3c384-da9a-45f3-b2fa-aadfdb121f0e', 22480384536, 'never printed in English'), -- Namen na yo!
  ('aaf229a9-6ad4-499c-8c5a-432c22ce64c5', 69831552321, 'never printed in English'), -- Neru: Way of the Martial Artist
  ('62b78f26-6dd4-4e9c-9b31-6cfc6bc85e0c', 38782999289, 'never printed in English'), -- Nibelung no Yubiwa
  ('a6193b74-9577-4685-b1d0-31551456f673', 34661405240, 'never printed in English'), -- Nice Prison
  ('53425da9-9efd-4686-b4c2-34275017cf6d', 73667961320, 'never printed in English'), -- Nihon Chinbotsu (SAITO Puro)
  ('3a864c1e-f9a1-4ad9-b6f0-9c70f92e15c1', 61109533477, 'never printed in English'), -- Ninja Soccer
  ('85bfcb59-cdcf-4893-af20-27174ecff639', 50264520888, 'never printed in English'), -- Noona Fan
  ('b055ffa4-7937-458c-8537-367a256ba785', 28795482380, 'never printed in English'), -- Nure Nezumi-tachi no Koi
  ('f60de9a0-719d-43f8-b69a-1ebc04d6a5ed', 615723114, 'never printed in English'), -- On the Emperor's Lap
  ('b5c8bc36-a1f1-47fb-aea4-f9d36a373e2d', 50425009910, 'never printed in English'), -- One Piece: Boichi Covers Zolo vs. Mihawk
  ('72fb4db3-df98-4603-83a9-f695037eecb1', 23132291942, 'never printed in English'), -- One-Week Family
  ('49e0945c-25cf-4d59-b918-c4650e5dd658', 75920626355, 'never printed in English'), -- Ore no Senpai ga Shinzo ni Warui
  ('52a0c883-bf17-4ad0-bdaa-c2a5acef1c7f', 74805181141, 'never printed in English'), -- Ore to Buka no Koi no Saki
  ('f6b1a723-8d9f-45d5-8e52-fb5f737972d2', 38676894092, 'never printed in English'), -- Otokosenmon Wakaresaseya.
  ('4cc6e266-3132-423d-b0f1-c35989d9e12a', 76714556528, 'never printed in English'), -- Otr of the Flame
  ('1ad81e30-0538-423e-a2c8-f1f6291c3709', 13797572005, 'never printed in English'), -- Our Blood Oath
  ('9a7d5617-4271-4999-86e9-47d312f754dd', 53384879647, 'never printed in English'), -- Out of Control
  ('6ff12193-eefd-46f6-91f9-def8339b72f2', 23187641901, 'never printed in English'), -- Papa, Me & Ayumu-chan
  ('c5ba2fae-ffa6-451e-85a9-371b691f04ea', 49348817588, 'never printed in English'), -- Peacock King
  ('bf0e6c2a-db8e-41b1-9abd-adcbfa18fea3', 67294595185, 'never printed in English'), -- Personal Immorality
  ('b3b0c04f-2e04-4246-98c5-e8514072bcd7', 22629121110, 'never printed in English'), -- Please Heal My Heart Too
  ('cc4b5702-aa76-4f80-b0e8-ffb8a17fe173', 29477025183, 'never printed in English'), -- Poguri
  ('1808c559-2fd8-46e8-9964-a2a7cbbac498', 27966752964, 'never printed in English'), -- Psych House
  ('5f6b46f3-e8f6-45f0-a45f-a8415af4f931', 30794398282, 'never printed in English'), -- Public Sex
  ('b54058ee-8621-45b5-8332-97dac87fc8a1', 64227438617, 'never printed in English'), -- Rainy Day Love
  ('cfd47614-52fc-4594-9d15-cc0cae765b86', 19982662939, 'never printed in English'), -- Red Fox
  ('feeef4b4-c47b-4791-b0ec-af0ddcb7c362', 36234440968, 'never printed in English'), -- Red Haired James
  ('7e09a455-eccd-4a95-ba49-758df4ce7e7f', 9181963951, 'never printed in English'), -- Red and Blue Eyes
  ('9aac8717-4d2e-4486-ba8e-cfe9780a949c', 60667191362, 'never printed in English'), -- Renai Rettousei no Ecchi Keikaku
  ('21316c8d-2991-4a83-a9b9-767be1948d50', 17631704446, 'never printed in English'), -- Renaissance Eve
  ('8d7e4733-09df-4aa7-91a1-d94de6a92b12', 32088708536, 'never printed in English'), -- Reset
  ('427ef0b9-f962-4eb3-86af-305aa69374e6', 33996935489, 'never printed in English'), -- Roku's House of Oddities
  ('ee856971-96c5-4289-8e66-956fb82a5be3', 23359408091, 'never printed in English'), -- Romance (TAKAMI Mako)
  ('8e88dd0e-a821-4571-9189-99e9dd362a0d', 60396456680, 'never printed in English'), -- Royal Wedding (Bamilssi)
  ('5c4a03f9-a0aa-44e7-9f76-03a8e05f2b52', 19441374301, 'never printed in English'), -- Sailor-Style School Uniform Secrets
  ('52300765-ccee-4c0b-a6c1-e81d9715753b', 24399132369, 'never printed in English'), -- Salad Days (Seolnamu)
  ('2adbda13-52f2-4d4d-9eac-faa148f0fe81', 32983225106, 'never printed in English'), -- Sand Castle
  ('14edb010-0f55-4045-94f3-3479f3e91cca', 77424457827, 'never printed in English'), -- Sasori to Otome: Scorpio & Virgo
  ('0216bc0d-8908-448e-97de-cc029aed37ca', 6410177953, 'never printed in English'), -- School Knights
  ('cfd541d2-5ef0-483b-b775-757bec7ba6df', 37304011354, 'never printed in English'), -- Searching for My Perfect Brother
  ('02a3fd73-cf9c-413f-89e6-911330118278', 63257631230, 'never printed in English'), -- Seiji Tanaka Secretary to the Managing President, General Time Industries
  ('6c7a0c84-82cc-417e-81e4-3af6fd12658e', 21358994010, 'never printed in English'), -- Seishun Kanon
  ('45adcf16-4e86-48b7-ac34-9de51b46f130', 51577018599, 'never printed in English'), -- Sense no (Kari) Oshigoto
  ('657f698d-bbfd-44fe-ad84-fc00cd6a3e40', 5782872724, 'never printed in English'), -- Sentimental Reasons
  ('4ae9c71e-fea2-4108-955b-417623eecf78', 1011578052, 'never printed in English'), -- Sex Friend, Yappa nashi de!
  ('cd8b15de-8899-47ce-80af-794a2de5aac8', 9444762022, 'never printed in English'), -- Shadow Eliminators
  ('abe69be0-8e65-4e12-a695-344ac6657e45', 28966507249, 'never printed in English'), -- Shilly-shally
  ('41a3c193-58d5-429d-9ceb-857fb938ee94', 76916936493, 'never printed in English'), -- Shojo Null
  ('32f74ff7-ba7a-4823-b1e9-8c16d9a6da10', 39449000992, 'never printed in English'), -- Some Kind Of Marriage
  ('031cf4f1-078a-4232-9729-bca53fcf287f', 18609772377, 'never printed in English'), -- Stay Gold -Love Lesson A to Z-
  ('cca9dea3-1f9e-45dd-bb0e-8d5fdd21dc59', 6619198659, 'never printed in English'), -- Strawberry Kiss Melt
  ('efdf1287-65f0-45b6-ab6a-85c354aa4479', 73262878550, 'never printed in English'), -- Stray Cat's Dinner
  ('5a78bdad-f779-4fb6-a84a-a095bb85b2e4', 44591705986, 'never printed in English'), -- Stupid Love Comedy
  ('3e338f4d-17c8-4d19-a4ed-9468606bc9fc', 38212222040, 'never printed in English'), -- Suki tte Itta no Omae Darou ga!
  ('f3fb163b-bd7e-4c98-ba86-6777520ce0c3', 77031800957, 'never printed in English'), -- Suki, Dakara Furetai.
  ('3dc7d1bf-abf6-4d86-9ce9-fb71767b13d1', 64386692293, 'never printed in English'), -- Super Smartphone
  ('4bb15127-3a4f-492b-b6ff-bcc917edb5c0', 16467342403, 'never printed in English'), -- Survival Marriage
  ('64297980-f563-402d-8574-11cdf3bc4a78', 27658816376, 'never printed in English'), -- Survivor's Guilt - Asobinin no Koi
  ('0b4c5cd8-2256-49fe-aaf7-fd5766f4dc8d', 74718935114, 'never printed in English'), -- Sweet Blood Abduction
  ('57d1417e-b722-41ae-948a-4757e0be239d', 36307162105, 'never printed in English'), -- Sweet Caress
  ('b191e8a5-b8b6-4888-8a29-669dccc0811f', 62937218909, 'never printed in English'), -- Sweet Sweet Revenge
  ('391f0ee7-a4ed-43e1-9740-9f4b1aa4731d', 30496725195, 'never printed in English'), -- Tada Massugu ni Kimi o Omou
  ('e3b8d342-a9bf-428f-8bf0-eb1d89f91cc0', 26432795519, 'never printed in English'), -- Teacup Toy Boy
  ('5d732593-4a38-4fa3-a47f-77a04c828c14', 34073733156, 'never printed in English'), -- Teenage Renaissance! David
  ('cad6b8ab-00e3-4f8d-b10a-07b3fc85090b', 7271749200, 'never printed in English'), -- Temee no Sono me wa Hansoku da!!
  ('d1524316-8536-4d4e-81da-2e30c2b4d530', 77578244632, 'never printed in English'), -- That Cute Kid is Mine and Mine
  ('bebb1bc1-1a21-44c2-bc70-87fb65aba50a', 37056750840, 'never printed in English'), -- That Time I Got Reincarnated (Again!) as a Workaholic Slime
  ('32ede719-14c1-4eab-b1a3-567dfff635eb', 62601906185, 'never printed in English'), -- The 13th Night
  ('80f04737-45b1-45ec-9132-126ca6185f55', 33212394561, 'never printed in English'), -- The Angel, the Devil, and Me
  ('b7626b2d-067e-4e59-85dd-c4377794f028', 54505717977, 'never printed in English'), -- The Blue Snake and the Red Moon
  ('2f3a2fdd-8889-41af-a58e-bdffcca2dd07', 20768988954, 'never printed in English'), -- The Destroyer Fell in Love with Me
  ('8da61d84-397c-4dae-ae4e-3978f3ebb1cf', 43236153128, 'never printed in English'), -- The Elf Husband and Dwarf Wife
  ('4ab13e4b-416c-4da7-a63a-37514fe084c4', 50305145188, 'never printed in English'), -- The Emperor's Woman
  ('3913cd2c-9bc6-4faf-98cb-8a2860905e38', 65783841512, 'never printed in English'), -- The Friendship Dilemma
  ('503fe285-c582-40b2-9cde-475748b26ba3', 15516375356, 'never printed in English'), -- The Ichinose Family's Deadly Sins
  ('ebbec9e0-d8fb-494b-9d2b-38758ae5675d', 72264949998, 'never printed in English'), -- The Keystone Romantic Combination
  ('9b665127-fc32-4fd5-8a2f-b38c2b7908cb', 32364767316, 'never printed in English'), -- The Knight's Unfulfilled Dreams
  ('01d4464d-5f7f-45d5-92c4-34613ee04604', 15914211432, 'never printed in English'), -- The Love and Creed of Sae Maki
  ('d4be7387-b370-4b7a-8d22-6b9e4422c002', 70930093503, 'never printed in English'), -- The Mage Next Door
  ('7bb728cc-970d-4102-b177-8b2632c64051', 72457733087, 'never printed in English'), -- The Maid and the Vampire
  ('e092b0df-ddab-420b-b38d-b7030e19fd24', 75852507938, 'never printed in English'), -- The More Useless He is, The More I Love Him
  ('bce653ef-384b-4ae2-9b67-f1d3f62232a5', 75966712573, 'never printed in English'), -- The Odds of This Love
  ('85626f62-06de-414e-a528-de6415ebab6c', 55835296872, 'never printed in English'), -- The Other Men
  ('702563fb-79ca-4eeb-be49-3530695b9c91', 42859063396, 'never printed in English'), -- The Palace of Bardo
  ('6427b30c-9bbc-4c77-bbf3-eebb10b5a326', 10458254629, 'never printed in English'), -- The Perfect Combo
  ('c86d44d7-fa7d-427e-9736-45622e235aa5', 28373238536, 'never printed in English'), -- The Rest is a Love Thing?!
  ('53dd9626-bea2-4425-88da-b65361714e45', 46295925495, 'never printed in English'), -- The Retired Hero
  ('5fa8cbe2-368f-48c0-851c-7595a8e0c2c7', 13321879571, 'never printed in English'), -- The Right Relationship
  ('eb1e9f3b-6b9a-457a-993e-3da46afb4273', 43444819188, 'never printed in English'), -- The Ring of The Nibelung
  ('91a0a752-7774-450c-900e-a4e8de7b38a6', 32836092604, 'never printed in English'), -- The Rule of Standing on Tiptoe
  ('775997c8-78a6-4443-aecb-d6f189198b1e', 47589062052, 'never printed in English'), -- The Scandalous Saeki Wants to Fall in Love with Him
  ('ca47a091-6090-41d1-ab8d-04e941d4a12a', 77065900654, 'never printed in English'), -- The Scent of Spring
  ('25cf3426-e9c9-4904-8869-f369bccc09b7', 45472579073, 'never printed in English'), -- The Shadowman
  ('f4f0f3fb-0788-4ce8-9dff-6323ef7f3658', 2393353682, 'never printed in English'), -- The Story of Dr. Donghyun
  ('a1a19b0e-c290-4933-9ffd-ae7ed87285f5', 30165958694, 'never printed in English'), -- The Uninvited Cat and His Fickle Master
  ('13650cbd-b925-43d2-ad13-5c76ae7528de', 30595740576, 'never printed in English'), -- The Ura Files
  ('651aceb7-2c25-41b6-ac39-3d924b4ca53f', 54651733692, 'never printed in English'), -- The Vampire Dies in No Time
  ('3dcc1784-f31c-4e5a-809a-6a37a3656b1d', 59916860092, 'never printed in English'), -- The Villainess Behind the Mask
  ('b50a46fc-c184-4728-b8d8-78e002fd52c1', 62032684826, 'never printed in English'), -- The Warrior Maiden and the Thunder Emperor
  ('9c1be35c-2e0f-4962-b998-a3476516b034', 49889039506, 'never printed in English'), -- The World's End
  ('1b1d18a5-77e3-425d-b98f-8cca8bfd22c4', 60190701200, 'never printed in English'), -- This Can't Be First Love
  ('5a2b2c81-90da-4a37-8efa-2d349f90bad6', 67568751006, 'never printed in English'), -- To Catch a Falling Star
  ('676119e4-10ca-4183-b4cd-bbbd1360be69', 65532809900, 'never printed in English'), -- Tokyo Demon Bride Story
  ('9a9385cb-d862-431f-bc14-4fbb83cbce0e', 22032712520, 'never printed in English'), -- Tokyo Lastochika
  ('53b698cc-cabc-4bc0-a198-a3b94a692fb3', 35906738537, 'never printed in English'), -- Tottemo Love Voice
  ('6d220ebf-30f4-4bb5-956e-f41d94529f30', 38833354906, 'never printed in English'), -- Triggering Idle Desires
  ('6842a33d-2111-4bd9-9ec9-c1ef03136979', 14709646844, 'never printed in English'), -- Twilight Blade
  ('55dc61c1-a2d7-48ee-96db-cf013a2f7ef9', 6097080898, 'never printed in English'), -- Two on Ice
  ('32090c29-85d8-4513-ab98-2e6a78790e62', 64243057422, 'never printed in English'), -- U Don't Know Me
  ('329d98f4-d1f8-4642-8de9-d61d41a31e7f', 73677187429, 'never printed in English'), -- Unknown (YOSHIMURA Tsumuzi)
  ('096e08c6-d458-4aed-a0b0-2c5f9bd09a0a', 38848924654, 'never printed in English'), -- Unquenchable Thirst
  ('714ee32d-bed9-4468-a534-8d0cad96c786', 59164861488, 'never printed in English'), -- Vampire of the East
  ('248f4cd0-d05f-43c6-96d9-c942d5f762f2', 29295722804, 'never printed in English'), -- Virgin Teacher
  ('2e7fe4d7-0688-4d9a-b6cb-91f7d1339d2a', 34747698552, 'never printed in English'), -- Wanna Be a Star!
  ('abe0ec08-15d6-4be1-a9dd-11dd3d68a2b7', 46631982840, 'never printed in English'), -- Warriors vs. Warriors
  ('57a03076-2aa2-4de4-8427-6c75436f734f', 21644891626, 'never printed in English'), -- We're On Our Own From Here
  ('b821d969-3405-4f00-9249-c1c4dd3ae2d1', 14831889437, 'never printed in English'), -- Whimsical Jaguar
  ('c6033d54-c322-44a0-a762-312d398c08cd', 34635277608, 'never printed in English'), -- Wild Strawberry (YONEMOTO Ire)
  ('5241d411-3d21-4482-bcaf-6a65226b3730', 7594454032, 'never printed in English'), -- Wish of God
  ('011e0060-4539-4371-9137-24419559b1b9', 69798715426, 'never printed in English'), -- Woof for a Headpat
  ('2fffe293-1f03-4f5f-b7f7-53e4fcb1003d', 23542460185, 'never printed in English'), -- Work, Fight and Love
  ('b1bca721-5669-49e8-b211-2e0741de007d', 6762786629, 'never printed in English'), -- Yajuu Danshi
  ('733785f4-f4bd-43ca-93b4-73d228d902af', 36129360882, 'never printed in English'), -- Yellow/R
  ('ecad5a29-8ff2-41e5-930a-e67ad204f8cf', 29373474206, 'never printed in English'), -- Yeonwoo
  ('07688692-1907-4346-ba2b-6e48ba4a3ec4', 60656616212, 'never printed in English'), -- Yokai Buster Murakami
  ('1ac9093a-04fd-4d06-b80b-31089e5ac8eb', 15986467119, 'never printed in English'), -- Yokubou Suiei Danshi
  ('0272cda6-55e1-434d-92f6-65d0dc92b326', 74057243152, 'never printed in English'), -- You Are My Masterpiece!
  ('84bd8bf7-af08-4683-884a-f573601d7eef', 17260159445, 'never printed in English'), -- Yuuki o Dashite
  ('79ede7e9-8b8e-4828-8e8e-5e9a7e93bae5', 27907664, 'never printed in English'), -- ZIPMAN!!
  ('5c66a887-9a6d-4f24-b230-a2976e8e4262', 63938745196, 'never printed in English'), -- Zetsurin Jigoku - Mou Ichido, Ore no Ko o Migomore.
  ('f7307e55-5f10-41af-9705-900f061eac59', 69215217058, 'never printed in English'); -- e-Choco
-- Only series that are here (an empty database gets nothing). One a reader has added since, or marked a book of, stays,
-- and so does one that has since got a paper book's ISBN.
delete from nv_books b where not exists (select 1 from public.series s where s.id = b.series_id);
delete from nv_out e where not exists (select 1 from public.series s where s.id = e.series_id)
  or exists (select 1 from public.user_series u where u.series_id = e.series_id)
  or exists (select 1 from public.volumes v where v.series_id = e.series_id and v.isbn is not null)
  or exists (select 1 from public.user_volumes u join public.volumes v on v.id = u.volume_id where v.series_id = e.series_id);

insert into admin.no_english_volumes_20270101 (id, series_row, volumes, titles, isbn_checks)
select s.id, to_jsonb(s),
  (select jsonb_agg(to_jsonb(v)) from public.volumes v where v.series_id = s.id),
  (select jsonb_agg(to_jsonb(t)) from public.series_titles t where t.series_id = s.id),
  (select jsonb_agg(to_jsonb(c)) from public.isbn_checks c where c.series_id = s.id)
from public.series s
where s.id in (select series_id from nv_books union select series_id from nv_out union select 'cd5a1cc9-01e3-4286-810a-5fd02d6d41cd')
on conflict (id) do nothing;

-- 1. The books. One saved meanwhile (here or under another series) stays where it is.
delete from nv_books b where exists (select 1 from public.volumes o where o.isbn = b.isbn);
update public.volumes v set isbn = b.isbn, release_date = coalesce(b.released, v.release_date),
  date_approximate = case when b.released is null then v.date_approximate else false end,
  covers_from = coalesce(v.covers_from, b.covers_from), covers_to = coalesce(v.covers_to, b.covers_to),
  source = case when v.source = 'manual' then 'manual' else b.source end, cover_url = null, cover_checked_at = null
from nv_books b where v.series_id = b.series_id and v.edition = b.edition and v.number = b.number and v.isbn is null;
insert into public.volumes (series_id, edition, number, isbn, release_date, covers_from, covers_to, source)
select series_id, edition, number, isbn, released, covers_from, covers_to, source from nv_books
on conflict (series_id, number, edition) do nothing;
-- Looked at by a person, so a later search can't swap it.
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, checked_by, rules)
select b.series_id, b.isbn, b.edition, b.number, 'confirmed', 'person', 2 from nv_books b
join public.volumes v on v.series_id = b.series_id and v.isbn = b.isbn
on conflict (series_id, isbn) do update set verdict = 'confirmed', why = null, checked_by = 'person', checked_at = now();
-- Empty volumes that were never books: printed only as the collection above (Wild @ Heart, Black Gate, PTSD Radio,
-- Another), one book in English (The Count of Monte Cristo), novels (Only the Ring Finger Knows 2-4), and Seaside
-- Stranger 1, which is its own series (Umibe no Étranger).
delete from public.volumes v where v.edition = 'standard' and v.isbn is null and ((v.series_id = 'd76fd00f-a498-4009-b628-70867d7880dc' and v.number in (1))
  or (v.series_id = '4e7a637a-c0fe-495e-98d2-2c2e541270c5' and v.number in (1))
  or (v.series_id = '07ddd4bd-a5ef-445f-9b96-91b2308c0dab' and v.number in (1, 2, 3, 4, 5, 6))
  or (v.series_id = 'e844d335-a83b-4197-8165-f213e3d8b268' and v.number in (1, 2, 3, 4))
  or (v.series_id = '8f14236a-fa02-4509-ae11-01aa43415ce9' and v.number in (1))
  or (v.series_id = 'd25fdbbb-ec78-4d50-ad13-d87c7c652076' and v.number in (2, 3))
  or (v.series_id = '5933bea9-6fc6-433a-8dcf-bdd9c70a2851' and v.number in (2, 3, 4)))
  and exists (select 1 from public.volumes o where o.series_id = v.series_id and o.isbn is not null)
  and not exists (select 1 from public.user_volumes u where u.volume_id = v.id);
-- Inside Mari 3 had its ebook's ISBN.
update public.volumes set isbn = '9781634429047', cover_url = null, cover_checked_at = null
where series_id = 'cd5a1cc9-01e3-4286-810a-5fd02d6d41cd' and edition = 'standard' and number = 3 and isbn = '9781634429054'
  and not exists (select 1 from public.volumes o where o.isbn = '9781634429047');
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, why, checked_by, rules)
select s.id, x.isbn, 'standard', 3, x.verdict, x.why, 'person', 2
from public.series s, (values ('9781634429047', 'confirmed', null), ('9781634429054', 'refused', 'the ebook')) x (isbn, verdict, why)
where s.id = 'cd5a1cc9-01e3-4286-810a-5fd02d6d41cd'
on conflict (series_id, isbn) do update set verdict = excluded.verdict, why = excluded.why, checked_by = 'person', checked_at = now();

-- 2. The series with no printed book. Their list entries are held, so they aren't added again.
create temp table nv_gone as
select s.id, s.anilist_id, coalesce(s.mangaupdates_id, e.mu_id) mu_id, e.why from nv_out e join public.series s on s.id = e.series_id;
update public.title_index t set english_print = false from nv_gone g where t.anilist_id = g.anilist_id;
update public.english_index e set print = false, print_proof = null, anilist_id = null, series_id = null, held = g.why,
  matched_at = coalesce(e.matched_at, now()), added_at = coalesce(e.added_at, now()), add_note = 'removed: ' || g.why
from nv_gone g where e.anilist_id = g.anilist_id or e.mu_id = g.mu_id or e.series_id = g.id;
delete from public.series s using nv_gone g where s.id = g.id;

-- 3. Waiting to be added on the old print check's word, with a publisher it got wrong: asked again under the new one.
update public.english_index e set print = null
where e.print and e.print_proof is null and e.held is null and e.added_at is null and e.series_id is null
  and not exists (select 1 from public.series s where s.anilist_id = e.anilist_id or s.mangaupdates_id = e.mu_id)
  and e.publishers::text ~* '(net ?comics|jun(e|é)"|animate int|manga ?plus|orange inc|shusuisha|beaglee|no\.? ?9|creek)';

drop table nv_books, nv_out, nv_gone;
