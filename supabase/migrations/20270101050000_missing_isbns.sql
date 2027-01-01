-- ISBNs found by hand 2027-01-01 for 227 series that are printed in English but had none: 410 books. Each was
-- checked against a book record, the publisher's page or bookshop listings, and its number against its cover.

create temp table mi_books (series_id uuid, edition text, number int, isbn text, covers_from int, covers_to int);
insert into mi_books values
  ('449bdf61-cdb7-4320-8fb6-fc4d92932414', 'standard', 1, '9781586558055', null, null), -- ...but, I'm Your Teacher 1
  ('67f43060-e1cb-4e51-99ab-54607d445727', 'standard', 1, '9781427887368', null, null), -- 365 Days with the Yokai 1
  ('042605df-bb49-490a-8699-6261ed86162c', 'standard', 1, '9781427875389', null, null), -- 3P Lovers Shared House 1
  ('9f8ecc1c-8cc4-45a4-a477-71abe760534c', 'standard', 1, '9781646094714', null, null), -- A Cat Is a Cat in Any Life 1
  ('96881aa0-3fa1-4cf8-86af-edd4f0e2f551', 'standard', 1, '9781569703045', null, null), -- A Century of Temptation 1
  ('1f2f555a-a7ce-446c-90f0-4d2cc2372165', 'standard', 1, '9781953629197', null, null), -- A Favorable Wind on Full Sails 1
  ('70c9004a-b3f8-4a3f-a910-9e00512a6adf', 'standard', 1, '9781634423618', null, null), -- A Hero in the Demon's Castle 1
  ('e936675a-eae8-49ff-8789-8f039477914b', 'standard', 1, '9781634423595', null, null), -- A Home Far Away 1
  ('7d720236-8eec-4e7c-8321-f0a21d0b026b', 'standard', 1, '9781591828648', null, null), -- A Horse with No Name 1
  ('8d9d3b04-daea-4ee0-ac58-fc934fb3c344', 'standard', 1, '9781427875297', null, null), -- A Kiss that Stains the Innocence 1
  ('d37f651d-4bd0-4904-b910-44740379b121', 'standard', 1, '9781427880598', null, null), -- A Lovestruck Cat Wants to Be Petted 1
  ('db7f82c5-b115-4864-aab1-1fee635080a8', 'standard', 1, '9788496427235', null, null), -- A Patch of Dreams 1
  ('24472568-9d8a-4e4d-b21e-e3d00d6fd426', 'standard', 1, '9781427877192', null, null), -- A Smart and Courageous Child 1
  ('0e64b346-e5d2-40eb-bb09-5f20d84e962b', 'standard', 1, '9781953629524', null, null), -- A Vase of Life 1
  ('00606ef8-5c66-4883-ad6f-d5a05baf8aab', 'standard', 1, '9781834110523', null, null), -- Act Like You Love Me! 1
  ('dc348376-40c9-4405-99c9-f7df52b4e3b5', 'standard', 1, '9781953629531', null, null), -- Akari (KOHINATA Marco) 1
  ('438cc727-5aa4-470b-8395-0c7cd886b0be', 'standard', 1, '9781634425056', null, null), -- Akasaka Buchou no Prince Boy Ikusei Keikaku 1
  ('e4aa79b6-c642-4528-a9bd-97b89f64cbdb', 'standard', 1, '9781642733020', null, null), -- Akuyaku Reijou Level 99: Watashi wa Ura Boss desuga Maou de wa Arimase 1
  ('e4aa79b6-c642-4528-a9bd-97b89f64cbdb', 'standard', 2, '9781642733037', null, null), -- Akuyaku Reijou Level 99: Watashi wa Ura Boss desuga Maou de wa Arimase 2
  ('e4aa79b6-c642-4528-a9bd-97b89f64cbdb', 'standard', 3, '9781642733297', null, null), -- Akuyaku Reijou Level 99: Watashi wa Ura Boss desuga Maou de wa Arimase 3
  ('e4aa79b6-c642-4528-a9bd-97b89f64cbdb', 'standard', 4, '9781642734409', null, null), -- Akuyaku Reijou Level 99: Watashi wa Ura Boss desuga Maou de wa Arimase 4
  ('e4aa79b6-c642-4528-a9bd-97b89f64cbdb', 'standard', 5, '9781642735741', null, null), -- Akuyaku Reijou Level 99: Watashi wa Ura Boss desuga Maou de wa Arimase 5
  ('38341ecf-b794-4e9e-9bb6-6d0894067dc0', 'standard', 1, '9781974716852', null, null), -- Alice in Borderland Retry 1
  ('0997dcd5-b0f5-45f0-bf62-c89519d0b9e4', 'standard', 1, '9781586649241', null, null), -- Alien Nine Emulators 1
  ('c1bb0bdb-c72b-410b-86c3-d83815e5c8cb', 'standard', 1, '9781718335646', null, null), -- All Eyes on Nekoyashiki-kun! Notice Me, Not My Characters 1
  ('2934544c-954d-4bbf-b2f9-6e352bfc33db', 'standard', 1, '9781953629340', null, null), -- And the Strange and Funky Happenings One Day 1
  ('a0e26ca2-03b5-4038-8a54-f760928ee0da', 'standard', 1, '9781974725922', null, null), -- Animal Crossing: New Horizons - Deserted Island Diary 1
  ('a0e26ca2-03b5-4038-8a54-f760928ee0da', 'standard', 2, '9781974727032', null, null), -- Animal Crossing: New Horizons - Deserted Island Diary 2
  ('a0e26ca2-03b5-4038-8a54-f760928ee0da', 'standard', 3, '9781974729074', null, null), -- Animal Crossing: New Horizons - Deserted Island Diary 3
  ('a0e26ca2-03b5-4038-8a54-f760928ee0da', 'standard', 4, '9781974734443', null, null), -- Animal Crossing: New Horizons - Deserted Island Diary 4
  ('a0e26ca2-03b5-4038-8a54-f760928ee0da', 'standard', 5, '9781974738540', null, null), -- Animal Crossing: New Horizons - Deserted Island Diary 5
  ('a0e26ca2-03b5-4038-8a54-f760928ee0da', 'standard', 6, '9781974743148', null, null), -- Animal Crossing: New Horizons - Deserted Island Diary 6
  ('a0e26ca2-03b5-4038-8a54-f760928ee0da', 'standard', 7, '9781974748693', null, null), -- Animal Crossing: New Horizons - Deserted Island Diary 7
  ('a0e26ca2-03b5-4038-8a54-f760928ee0da', 'standard', 8, '9781974752058', null, null), -- Animal Crossing: New Horizons - Deserted Island Diary 8
  ('a0e26ca2-03b5-4038-8a54-f760928ee0da', 'standard', 10, '9781974762538', null, null), -- Animal Crossing: New Horizons - Deserted Island Diary 10
  ('490489a4-0d38-43d4-ba8c-a8c46f33d37c', 'standard', 1, '9781427888174', null, null), -- Aoharu Once More 1
  ('c569dc84-bf13-4d38-894f-79f8c6492275', 'standard', 1, '9781785858581', null, null), -- Assassin's Creed IV: Black Flag - Awakening 1
  ('be4dae69-a50d-467a-b10a-affd6e2d4d81', 'standard', 1, '9781586648534', null, null), -- Astra 1
  ('fab6e2f2-a1a3-4dbd-805f-7d326be916f0', 'standard', 1, '9781506710228', null, null), -- At the Mountains of Madness 1
  ('fab6e2f2-a1a3-4dbd-805f-7d326be916f0', 'standard', 2, '9781506710235', null, null), -- At the Mountains of Madness 2
  ('15771a0e-02fc-493b-a65b-4a169cacc048', 'standard', 1, '9788496427341', null, null), -- Awabi 1
  ('0e063c60-6e9b-4c9d-abb8-3d086698261b', 'standard', 1, '9781787748774', null, null), -- BABY. 1
  ('e3a1373c-b69f-4a95-8386-c7e5d3d3440a', 'omnibus', 1, '9781966523512', 1, 2), -- Baki: The Search of our Strongest Hero omnibus 1
  ('92bc9b39-24bc-4ba3-8e3b-75465ffde5a2', 'standard', 1, '9781953629517', null, null), -- Baku-chan 1
  ('8307f2cd-8fc4-4a37-ba13-71ba3c1abe20', 'standard', 1, '9781401252779', null, null), -- Bat-Manga! 1
  ('8307f2cd-8fc4-4a37-ba13-71ba3c1abe20', 'standard', 2, '9781401255527', null, null), -- Bat-Manga! 2
  ('8307f2cd-8fc4-4a37-ba13-71ba3c1abe20', 'standard', 3, '9781401257569', null, null), -- Bat-Manga! 3
  ('4ddd7f85-31d5-4ad0-b0ed-f9ae420ac0cb', 'standard', 1, '9781646094974', null, null), -- Belle Poupée no Supadari Kon'yaku: "Konomi ja Nai" to Iwareta Ningyou  1
  ('916f6972-9ee4-4725-94b5-46d13fdd7c99', 'standard', 1, '9781427888259', null, null), -- Better the Devil You Know Than the Devil You Don't Know 1
  ('b8f6d4e0-6004-4f65-9a45-e2b777992dab', 'standard', 1, '9781427887832', null, null), -- Bloody Mary, Bloody Mary 1
  ('080fa3cb-b7fc-4af4-8aff-fce8017c0dfb', 'standard', 1, '9788493340971', null, null), -- Blue 1
  ('e444ef07-fd6d-4c1e-9a6a-45261646916d', 'standard', 1, '9781427884923', null, null), -- Bride of Ignat 1
  ('6ce2e0af-38d3-456f-97bd-508048cff32d', 'standard', 1, '9781569700990', null, null), -- Brilliant Blue 1
  ('6ce2e0af-38d3-456f-97bd-508048cff32d', 'standard', 2, '9781569701003', null, null), -- Brilliant Blue 2
  ('e7f6874d-921a-4d9f-a7c2-ae33f24b7103', 'standard', 1, '9781569701843', null, null), -- Café Latte Rhapsody 1
  ('260843c7-f1b6-460b-8347-96208eb0123d', 'standard', 1, '9780714124650', null, null), -- Case Records of Professor Munakata 1
  ('2727ef62-c906-42ad-9abf-f214a9c8d614', 'standard', 1, '9781545821732', null, null), -- Cat Mask Boy 1
  ('8a1a8339-fa89-477c-b58f-a706f93405e0', 'standard', 1, '9781597960854', null, null), -- Claws of Darkness 1
  ('8a1a8339-fa89-477c-b58f-a706f93405e0', 'standard', 2, '9781597960878', null, null), -- Claws of Darkness 2
  ('8a1a8339-fa89-477c-b58f-a706f93405e0', 'standard', 3, '9781597960885', null, null), -- Claws of Darkness 3
  ('8a1a8339-fa89-477c-b58f-a706f93405e0', 'standard', 4, '9781597960892', null, null), -- Claws of Darkness 4
  ('8a1a8339-fa89-477c-b58f-a706f93405e0', 'standard', 5, '9781597960908', null, null), -- Claws of Darkness 5
  ('3452a553-bd98-4320-9faf-5735fe488dba', 'standard', 1, '9781427891044', null, null), -- Cold-Blooded Beast 1
  ('dcab3b11-b8ad-403a-9eec-65e874553910', 'standard', 1, '9781770461352', null, null), -- Comic Shouwashi 1
  ('dcab3b11-b8ad-403a-9eec-65e874553910', 'standard', 2, '9781770461512', null, null), -- Comic Shouwashi 2
  ('dcab3b11-b8ad-403a-9eec-65e874553910', 'standard', 3, '9781770461628', null, null), -- Comic Shouwashi 3
  ('dcab3b11-b8ad-403a-9eec-65e874553910', 'standard', 4, '9781770462014', null, null), -- Comic Shouwashi 4
  ('d3a8af69-6ef0-4a86-9296-874fba3ee6de', 'standard', 1, '9781569705995', null, null), -- Crazy Star 1
  ('3b7e15b5-5308-4130-acc2-3fa13222135a', 'standard', 1, '9781545823170', null, null), -- Cyber Phoenix 1
  ('7456048e-7a21-4d88-ac06-6bed6f4ed719', 'standard', 1, '9781413902013', null, null), -- Daemon Hunters: Hymn for the Dead 1
  ('7456048e-7a21-4d88-ac06-6bed6f4ed719', 'standard', 2, '9781413902198', null, null), -- Daemon Hunters: Hymn for the Dead 2
  ('7456048e-7a21-4d88-ac06-6bed6f4ed719', 'standard', 3, '9781413902433', null, null), -- Daemon Hunters: Hymn for the Dead 3
  ('e05dfbff-75e8-4951-9cef-e0484aa464f0', 'omnibus', 1, '9781806182930', 1, 3), -- Darwin's Game omnibus 1
  ('8afd155f-a539-44c7-b9f2-0657dbf96dcd', 'standard', 1, '9781569702574', null, null), -- Depression of the Anti-romanticist 1
  ('8afd155f-a539-44c7-b9f2-0657dbf96dcd', 'standard', 2, '9781569703205', null, null), -- Depression of the Anti-romanticist 2
  ('23f82e6d-692b-4a62-bd97-1e801ebe47d3', 'standard', 1, '9781427886132', null, null), -- Destiny Paradise Night 1
  ('2b3177bc-98f4-454f-b927-1c6598d1a3ab', 'standard', 1, '9781591826675', null, null), -- Digimon Zero Two 1
  ('2b3177bc-98f4-454f-b927-1c6598d1a3ab', 'standard', 2, '9781591826682', null, null), -- Digimon Zero Two 2
  ('6dc74df1-e5e0-48cd-9922-e0327e9215e3', 'standard', 1, '9788496427426', null, null), -- Disappearance Diary 1
  ('513a432a-292a-48ec-8fb3-f1525850fbf1', 'standard', 1, '9788493340902', null, null), -- Doing Time 1
  ('4e692b43-be58-426c-a73f-405cc6e1ac4e', 'standard', 1, '9781591827108', null, null), -- DOLL: IC in a Doll 1
  ('4e692b43-be58-426c-a73f-405cc6e1ac4e', 'standard', 2, '9781591828877', null, null), -- DOLL: IC in a Doll 2
  ('4e692b43-be58-426c-a73f-405cc6e1ac4e', 'standard', 3, '9781591828884', null, null), -- DOLL: IC in a Doll 3
  ('4e692b43-be58-426c-a73f-405cc6e1ac4e', 'standard', 4, '9781595323903', null, null), -- DOLL: IC in a Doll 4
  ('4e692b43-be58-426c-a73f-405cc6e1ac4e', 'standard', 5, '9781595323910', null, null), -- DOLL: IC in a Doll 5
  ('4e692b43-be58-426c-a73f-405cc6e1ac4e', 'standard', 6, '9781595323927', null, null), -- DOLL: IC in a Doll 6
  ('c6480c54-6a0f-46c5-bcd0-64d40f92ddff', 'standard', 1, '9781569712337', null, null), -- Dominion C1 - No More Noise 1
  ('daa98e7b-6897-4803-9e8a-2d51e44daaa9', 'standard', 1, '9781427871497', null, null), -- Donald Duck Visits Japan! 1
  ('19669760-0cb1-49ef-a2de-7fe0c5bbab56', 'standard', 1, '9781569713020', null, null), -- Drakuun - Dragon Princess Warrior 1
  ('19669760-0cb1-49ef-a2de-7fe0c5bbab56', 'standard', 2, '9781569713686', null, null), -- Drakuun - Dragon Princess Warrior 2
  ('19669760-0cb1-49ef-a2de-7fe0c5bbab56', 'standard', 3, '9781569714065', null, null), -- Drakuun - Dragon Princess Warrior 3
  ('359de704-2304-482d-a888-e1461faac280', 'standard', 1, '9781506753485', null, null), -- Dunwich no Kai 1
  ('4c526f1a-8d6d-49e4-b7d0-e4e4a9e04b1e', 'standard', 1, '9781593076375', null, null), -- Endo Hiroki Tanpenshuu 1
  ('4c526f1a-8d6d-49e4-b7d0-e4e4a9e04b1e', 'standard', 2, '9781593076450', null, null), -- Endo Hiroki Tanpenshuu 2
  ('3dff0994-8ae4-4aed-bf77-fd51fd5babd9', 'standard', 1, '9781427885883', null, null), -- EX-Rank Lover: My Doting Ex-Boyfriend Wants to Make Love to Me Again a 1
  ('0e0da470-318e-429f-a801-2c78e1e36c55', 'standard', 1, '9781427858092', null, null), -- Fairies - Tinker Bell and the Great Fairy Rescue 1
  ('1d44d78c-7d60-4dbb-bd39-892275789264', 'standard', 1, '9781597961912', null, null), -- Feng Shui Academy 1
  ('a8db5240-a252-465e-83e1-750aa624a263', 'standard', 1, '9781953629388', null, null), -- Flash Point 1
  ('696cd2ba-20dd-4343-9f43-4f449a477c43', 'standard', 1, '9781974734771', null, null), -- Fujimoto Tatsuki Tanpenshuu 1
  ('696cd2ba-20dd-4343-9f43-4f449a477c43', 'standard', 2, '9781974734788', null, null), -- Fujimoto Tatsuki Tanpenshuu 2
  ('611b28cd-b5f2-4020-b356-e925dafca514', 'standard', 1, '9781634427272', null, null), -- Fukutsu no Zono 1
  ('6f3d9cdb-8e2f-48f9-8e9e-6923c5763e4e', 'standard', 1, '9781421568041', null, null), -- Gekijouban Pocket Monster - Shinsoku no Genesect - Mewtwo Kakusei 1
  ('593ea9e0-4c61-45f5-86be-b1a18aea2b17', 'standard', 1, '9781569702543', null, null), -- Gentlemen's Agreement Between a Rabbit and a Wolf 1
  ('c907b63e-718a-42ac-a8a2-ea4af7dd7f49', 'standard', 1, '9781427888211', null, null), -- Ghoul Work, Kurose 1
  ('c907b63e-718a-42ac-a8a2-ea4af7dd7f49', 'standard', 2, '9781427890771', null, null), -- Ghoul Work, Kurose 2
  ('15fcdd7e-39e1-470b-ad45-c30d65541b11', 'standard', 1, '9781939799074', null, null), -- Gold Pollen 1
  ('1e44a1f2-da4c-4a11-b293-b80985b97e71', 'standard', 1, '9780345501813', null, null), -- Ground Defence Mao-chan 1
  ('1e44a1f2-da4c-4a11-b293-b80985b97e71', 'standard', 2, '9780345509970', null, null), -- Ground Defence Mao-chan 2
  ('df14534e-f5d2-4c3c-89bb-011afc3d9e51', 'standard', 1, '9781646094776', null, null), -- Haitatsusaki no Oneesan ga Kowasugiru 1
  ('df14534e-f5d2-4c3c-89bb-011afc3d9e51', 'standard', 2, '9781646094783', null, null), -- Haitatsusaki no Oneesan ga Kowasugiru 2
  ('8172af9a-3dea-4871-8968-03bf8072b9d6', 'standard', 1, '9781569318690', null, null), -- Hansel and Gretel 1
  ('aa364e79-c334-4660-9677-b497436847b9', 'standard', 1, '9781684973040', null, null), -- Happy Land 1
  ('aa364e79-c334-4660-9677-b497436847b9', 'standard', 2, '9781684973583', null, null), -- Happy Land 2
  ('a18a2afd-9ff6-4bdf-b019-965d9bda941f', 'standard', 2, '9798891608658', null, null), -- Hatsukoi Note: Love's Luster 2
  ('08ca79cf-ff88-48a3-851f-fa78879c33a1', 'standard', 1, '9780593984369', null, null), -- Heaven Official's Blessing (Bilibili) 1
  ('08ca79cf-ff88-48a3-851f-fa78879c33a1', 'standard', 2, '9780593984390', null, null), -- Heaven Official's Blessing (Bilibili) 2
  ('08ca79cf-ff88-48a3-851f-fa78879c33a1', 'standard', 3, '9780593984420', null, null), -- Heaven Official's Blessing (Bilibili) 3
  ('08ca79cf-ff88-48a3-851f-fa78879c33a1', 'standard', 4, '9780593984451', null, null), -- Heaven Official's Blessing (Bilibili) 4
  ('08ca79cf-ff88-48a3-851f-fa78879c33a1', 'standard', 5, '9780593984482', null, null), -- Heaven Official's Blessing (Bilibili) 5
  ('bdee9d33-e259-43a3-911d-5ebcdc039190', 'standard', 1, '9781642735499', null, null), -- Henkyou Mobu Kizoku no Uchi ni Totsuidekita Akuyaku Reijou ga, Mechaku 1
  ('29e0ca2e-051b-4dc7-a5ad-c3edb7bd6227', 'standard', 1, '9781642733822', null, null), -- Hero Without a Class: Who Even Needs Skills?! 1
  ('29e0ca2e-051b-4dc7-a5ad-c3edb7bd6227', 'standard', 2, '9781642733891', null, null), -- Hero Without a Class: Who Even Needs Skills?! 2
  ('29e0ca2e-051b-4dc7-a5ad-c3edb7bd6227', 'standard', 3, '9781642734447', null, null), -- Hero Without a Class: Who Even Needs Skills?! 3
  ('29e0ca2e-051b-4dc7-a5ad-c3edb7bd6227', 'standard', 4, '9781642734881', null, null), -- Hero Without a Class: Who Even Needs Skills?! 4
  ('29e0ca2e-051b-4dc7-a5ad-c3edb7bd6227', 'standard', 5, '9781642735420', null, null), -- Hero Without a Class: Who Even Needs Skills?! 5
  ('93e1e5d8-6074-4c16-a49b-f7812f00e0e2', 'standard', 1, '9781427881304', null, null), -- Hitori de Yoru wa Koerarenai 1
  ('41b06215-408d-4608-a154-76abe4c99cbe', 'standard', 1, '9781569700761', null, null), -- Honey Colored Pancakes 1
  ('02bd57c0-b7b8-4d14-91e3-2a872be161dd', 'standard', 1, '9781427884930', null, null), -- I Picked Up a No-Good, Useless Prince 1
  ('02bd57c0-b7b8-4d14-91e3-2a872be161dd', 'standard', 2, '9781427887818', null, null), -- I Picked Up a No-Good, Useless Prince 2
  ('c12c1920-62a1-4f74-b6af-a49ecdb31b98', 'standard', 1, '9781427884985', null, null), -- I Want to See Me in Your Eyes 1
  ('79de2264-4e86-4d96-9beb-0d0b64c56575', 'standard', 1, '9798898634940', null, null), -- I Wish I Could Meet You Again on the Hill Where That Flower Blooms 1
  ('d730ef4a-78f1-4978-aa68-b3d1e40833d7', 'standard', 1, '9781787744400', null, null), -- I.L 1
  ('53ef8a10-062a-4455-90a9-a9826c0aaab2', 'standard', 1, '9781427888457', null, null), -- If I Could Write My Love Into You 1
  ('3de943d7-a0fd-421c-a614-4dddd4a413b2', 'standard', 1, '9781427875303', null, null), -- Is This the Kind of Love I Want? 1
  ('ffea8024-10ae-4267-abad-0a160882dd58', 'standard', 1, '9781787749191', null, null), -- It's a Little Hard to be a Villainess of an Otome Game in Modern Socie 1
  ('6711df83-3d47-4ad4-b2c0-49b6a2772f48', 'standard', 1, '9781974749614', null, null), -- Itsuka Koi ni Naru Made 1
  ('6711df83-3d47-4ad4-b2c0-49b6a2772f48', 'standard', 2, '9781974751976', null, null), -- Itsuka Koi ni Naru Made 2
  ('0a598ef5-805c-47b9-941b-9546a10113c3', 'standard', 1, '9788496427167', null, null), -- Japan as Viewed by 17 Creators 1
  ('87e61849-cd7b-436a-80a2-804f6e2010c2', 'standard', 1, '9781593074814', null, null), -- Ju-On: Volume 2 1
  ('50f10a80-57a4-49c1-8821-8d8c827cdbf0', 'standard', 1, '9781953629500', null, null), -- Juji and Aichi 1
  ('d24622e2-ba4e-48e5-9402-9c429cf9d1f9', 'standard', 4, '9781597961349', null, null), -- Junk: Record of the Last Hero 4
  ('d24622e2-ba4e-48e5-9402-9c429cf9d1f9', 'standard', 5, '9781597961356', null, null), -- Junk: Record of the Last Hero 5
  ('67c43b3d-b3d9-4117-967d-2675086a05ed', 'standard', 1, '9781782279846', null, null), -- Kafka 1
  ('eda9738e-fed2-47d3-8b78-170792a19f06', 'standard', 1, '9781934496701', null, null), -- Kemomimi Shouji 1
  ('1b79b789-a669-4ac0-8315-2c2bc9b15367', 'standard', 1, '9781962201636', null, null), -- KILL LOGGER 1
  ('1ff03a9b-694a-4b12-8089-e33815680646', 'standard', 1, '9781834110950', null, null), -- Killer Peter 1
  ('aca679f4-d4be-408a-847f-607c19139fac', 'standard', 1, '9788493309398', null, null), -- Kinderbook 1
  ('2acf58ad-aad7-4ea5-ba81-ffe388b5e9d6', 'standard', 1, '9781962201261', null, null), -- Kinryou Rokku Koudo Amurita 1
  ('2acf58ad-aad7-4ea5-ba81-ffe388b5e9d6', 'standard', 2, '9781962201384', null, null), -- Kinryou Rokku Koudo Amurita 2
  ('2acf58ad-aad7-4ea5-ba81-ffe388b5e9d6', 'standard', 3, '9781962201483', null, null), -- Kinryou Rokku Koudo Amurita 3
  ('aec718a9-29bc-4f7d-a450-1e5d1bd787a3', 'standard', 1, '9781427877246', null, null), -- Koi o Suru ni wa Chika Sugiru 1
  ('c2ee3ba9-e39b-4b50-9747-32fcc73e0c73', 'standard', 1, '9781427872784', null, null), -- Kojirase Omega no Nidome no Koi 1
  ('5acf7770-d71b-473f-a229-d8916dfb4ead', 'standard', 1, '9781427875235', null, null), -- Kono Te o Hanasanaide 1
  ('5acf7770-d71b-473f-a229-d8916dfb4ead', 'standard', 2, '9781427876423', null, null), -- Kono Te o Hanasanaide 2
  ('5acf7770-d71b-473f-a229-d8916dfb4ead', 'standard', 3, '9781427882950', null, null), -- Kono Te o Hanasanaide 3
  ('c923635d-9e17-402b-b31b-e210283e6ddb', 'standard', 1, '9788496427488', null, null), -- Korea as Viewed by 12 Creators 1
  ('34feaedc-130b-4ea7-87d0-8a2006f07000', 'standard', 1, '9781974751686', null, null), -- Kouguu no Omega 1
  ('34feaedc-130b-4ea7-87d0-8a2006f07000', 'standard', 2, '9781974755004', null, null), -- Kouguu no Omega 2
  ('122716a3-98a6-4035-b6b9-c321078e7445', 'standard', 1, '9781974719884', null, null), -- Kubi no Nai Choukoku 1
  ('e3317a2e-804e-41aa-8aba-cedf595a8b95', 'standard', 1, '9781427875501', null, null), -- Kuroki Kemono wa ai ni Otsu 1
  ('cfe960b9-5a14-4256-829d-983fd43b2752', 'standard', 1, '9781427877260', null, null), -- Kurui Naku no wa Boku no Ban 1
  ('d9577e47-10a7-434c-b0e9-11a5a9877eee', 'standard', 1, '9784805319154', null, null), -- Lala the Memory Collector 1
  ('5397ae4f-f4c0-477a-9fb4-70c103cb1412', 'standard', 1, '9781933809588', null, null), -- Lies & Kisses 1
  ('906db2ec-e628-4874-b78d-f7d2c5925d4e', 'standard', 1, '9781569700846', null, null), -- Living for Tomorrow 1
  ('f7c4b71c-8fcf-48d8-b093-da31b9132496', 'standard', 1, '9781427818010', null, null), -- Love Knot 1
  ('79084812-24fb-4185-bce5-2a9340a3761d', 'standard', 1, '9781427882769', null, null), -- Love Me, Love My Dog 1
  ('84b3f684-0a06-44f5-b829-8bc956e90e20', 'standard', 1, '9781966523178', null, null), -- Magica (HOSHIMI Yuzuko) 1
  ('84b3f684-0a06-44f5-b829-8bc956e90e20', 'standard', 2, '9781966523185', null, null), -- Magica (HOSHIMI Yuzuko) 2
  ('12b0683c-809b-448b-8774-1ac7bceb7c75', 'standard', 1, '9780143120247', null, null), -- Mahatma Ghandi 1
  ('e4467ff5-30de-42d0-9d3c-272c701223fa', 'standard', 1, '9781934496329', null, null), -- Make Love & Peace 1
  ('db47be79-0e57-4e7b-9f79-21860dd4e20c', 'standard', 1, '9788493340919', null, null), -- Mariko Parade 1
  ('19dea1a1-50e9-4595-a514-e77fa33fbb82', 'standard', 1, '9781646094158', null, null), -- Mechanical Buddy Universe 1.0 1
  ('19dea1a1-50e9-4595-a514-e77fa33fbb82', 'standard', 2, '9781646094165', null, null), -- Mechanical Buddy Universe 1.0 2
  ('19dea1a1-50e9-4595-a514-e77fa33fbb82', 'standard', 3, '9781646094172', null, null), -- Mechanical Buddy Universe 1.0 3
  ('19dea1a1-50e9-4595-a514-e77fa33fbb82', 'standard', 4, '9781646094615', null, null), -- Mechanical Buddy Universe 1.0 4
  ('ef1b2e9b-5b2c-4800-aa15-fb7edaa401fb', 'standard', 1, '9781569317723', null, null), -- Medarot 2 1
  ('ef1b2e9b-5b2c-4800-aa15-fb7edaa401fb', 'standard', 2, '9781569317730', null, null), -- Medarot 2 2
  ('ef1b2e9b-5b2c-4800-aa15-fb7edaa401fb', 'standard', 3, '9781569318539', null, null), -- Medarot 2 3
  ('ef1b2e9b-5b2c-4800-aa15-fb7edaa401fb', 'standard', 4, '9781569318652', null, null), -- Medarot 2 4
  ('17bb2e30-8bf2-4925-8eec-c1f7a662e9c5', 'standard', 1, '9781561635542', null, null), -- Mijeong 1
  ('a46ce0cc-d24c-414e-a6db-2ed900c3e687', 'standard', 1, '9781569316313', null, null), -- Mobile Suit Gundam Wing: Ground Zero 1
  ('dd39190b-8737-4884-922a-2a40088eae04', 'standard', 1, '9781634423830', null, null), -- Mobyama Aji to Mobtani Crou no Kareinaru Nichijou e no Chousen 1
  ('0b164383-6ebe-4f8a-8396-0b0f7ff64af5', 'standard', 1, '9780985159566', null, null), -- Mohicans Zoku no Saigo 1
  ('421f12df-e048-49fd-acf4-a162860e41b7', 'standard', 1, '9781961581180', null, null), -- Mother, Please Don't Give Birth to a Monster 1
  ('cbcc5c83-2b7f-40fc-95d6-aac8649d2c46', 'standard', 1, '9781953629241', null, null), -- mothers (KUSAHARA Umi) 1
  ('33297df5-216f-4a5a-840b-ae9fc841108e', 'standard', 1, '9781427885012', null, null), -- Nagi-kun to Hayasaki-kun 1
  ('64b0fc59-a7ca-41f8-a11f-a8fe4a315996', 'standard', 1, '9781681379838', null, null), -- Nekojiru Udon 1
  ('e52bee53-41e9-45c4-b6bd-7a7453c24d00', 'standard', 1, '9781974707096', null, null), -- No Longer Human 1
  ('73837d15-0458-42f5-9992-22486ef59c72', 'standard', 1, '9781990778940', null, null), -- Noblesse 1
  ('73837d15-0458-42f5-9992-22486ef59c72', 'standard', 2, '9781990778957', null, null), -- Noblesse 2
  ('73837d15-0458-42f5-9992-22486ef59c72', 'standard', 3, '9781998854523', null, null), -- Noblesse 3
  ('a2fbdf6c-b1ec-4222-8d2b-c2bb354e70bf', 'standard', 1, '9781427883551', null, null), -- Numasugite Mohaya Koi 1
  ('a2fbdf6c-b1ec-4222-8d2b-c2bb354e70bf', 'standard', 2, '9781427886194', null, null), -- Numasugite Mohaya Koi 2
  ('a2fbdf6c-b1ec-4222-8d2b-c2bb354e70bf', 'standard', 3, '9781427888419', null, null), -- Numasugite Mohaya Koi 3
  ('ce0ca450-a3c7-4093-8dea-5f47a5d2c6cc', 'standard', 1, '9781953629654', null, null), -- Occult Detective Club: Graveyard of the Death Dolls 1
  ('9f674da6-9272-4bcb-985c-bcbfd343cbea', 'standard', 1, '9781634428569', null, null), -- Odd Taxi 1
  ('c4846ad1-e89c-4e3a-9fae-4c7a509d7cec', 'standard', 1, '9781427885043', null, null), -- On-the-Job Training 1
  ('c4846ad1-e89c-4e3a-9fae-4c7a509d7cec', 'standard', 2, '9781427887146', null, null), -- On-the-Job Training 2
  ('49611b5b-1dff-45d4-a490-751687ee09ae', 'standard', 1, '9781968054403', null, null), -- Oni & Dawn: Bakumatsu High School Girls 1
  ('49611b5b-1dff-45d4-a490-751687ee09ae', 'standard', 2, '9781968054410', null, null), -- Oni & Dawn: Bakumatsu High School Girls 2
  ('49611b5b-1dff-45d4-a490-751687ee09ae', 'standard', 3, '9781968054427', null, null), -- Oni & Dawn: Bakumatsu High School Girls 3
  ('1a4280c3-771f-44a6-b545-02fc851194e3', 'standard', 1, '9780345514646', null, null), -- Only One Wish 1
  ('0110b326-194f-4697-8107-bf65b2a50bc9', 'standard', 1, '9781834110363', null, null), -- Operation: True Love 1
  ('0110b326-194f-4697-8107-bf65b2a50bc9', 'standard', 2, '9781834110578', null, null), -- Operation: True Love 2
  ('0110b326-194f-4697-8107-bf65b2a50bc9', 'standard', 3, '9781834111100', null, null), -- Operation: True Love 3
  ('aa8c7e80-077a-49de-b0f7-00fc109d36ba', 'standard', 1, '9781616556068', null, null), -- Opus 1
  ('7550e354-33b1-4a16-b013-ccd102c54e94', 'standard', 1, '9781427877161', null, null), -- Ore no Sekai o Hakai Suru Otoko 1
  ('1b496a08-2d79-49a9-8aa3-1aec5f5f7dc4', 'standard', 1, '9781642735055', null, null), -- Ore no Zense no Chishiki de Teihenshoku Tamer ga Joukyuushoku ni Natte 1
  ('1b496a08-2d79-49a9-8aa3-1aec5f5f7dc4', 'standard', 2, '9781642735505', null, null), -- Ore no Zense no Chishiki de Teihenshoku Tamer ga Joukyuushoku ni Natte 2
  ('1b496a08-2d79-49a9-8aa3-1aec5f5f7dc4', 'standard', 3, '9781642735772', null, null), -- Ore no Zense no Chishiki de Teihenshoku Tamer ga Joukyuushoku ni Natte 3
  ('378a83e8-04d0-4ab9-a3eb-3974b5fa76b5', 'standard', 1, '9781598830972', null, null), -- Ou-sama no Lesson 1
  ('8e8879a5-a38a-4673-9bf2-70b65278503a', 'standard', 1, '9798217118311', null, null), -- Our Aimless Nights 1
  ('8e8879a5-a38a-4673-9bf2-70b65278503a', 'standard', 2, '9798217118342', null, null), -- Our Aimless Nights 2
  ('7da5d393-2624-4953-8986-1cdef844f57e', 'standard', 1, '9781427857866', null, null), -- Pirates of the Caribbean Jack Sparrow no Bouken 1
  ('537fc585-8850-41c8-adf1-069464ce5887', 'standard', 1, '9781421580517', null, null), -- Pokémon the Movie XY - Hakai no Mayu to Diancie 1
  ('2d658137-c622-4fd3-a506-6e80601766ce', 'standard', 1, '9781953629562', null, null), -- Prism (ABE Youichi) 1
  ('ccc678bb-51af-49fa-8e19-0b3663d367a9', 'standard', 1, '9781569709580', null, null), -- Project X: 7-Eleven 1
  ('5e1bc6f6-bcdb-4a36-a23c-6ebf9ab19406', 'standard', 1, '9781634424486', null, null), -- Qualia Under the Snow 1
  ('e0434245-3e93-45a4-a92c-0139847dba08', 'standard', 1, '9788952744845', null, null), -- Real Lies 1
  ('f858e1f4-ce10-45c8-9ed0-ddc62735f2ed', 'standard', 1, '9781569703670', null, null), -- Record of the Glass Castle 1
  ('10d61caa-29ca-4a9f-810f-934e99a8815a', 'standard', 1, '9781563898990', null, null), -- Resident Evil Code:Veronica 1
  ('10d61caa-29ca-4a9f-810f-934e99a8815a', 'standard', 2, '9781563899195', null, null), -- Resident Evil Code:Veronica 2
  ('10d61caa-29ca-4a9f-810f-934e99a8815a', 'standard', 3, '9781563899201', null, null), -- Resident Evil Code:Veronica 3
  ('10d61caa-29ca-4a9f-810f-934e99a8815a', 'standard', 4, '9781563899218', null, null), -- Resident Evil Code:Veronica 4
  ('5daeebc9-5cd0-4fd9-87fb-7cd962929ccf', 'standard', 1, '9781569701447', null, null), -- Reversible (Anthology) 1
  ('2dd26064-6611-46df-92df-fd07670c649b', 'standard', 1, '9781593070557', null, null), -- Ringu 2 1
  ('11dc9e46-b656-43a2-9caa-ee6145f62467', 'standard', 1, '9781427881328', null, null), -- Ryouen to Akujiki 1
  ('18fd4ec8-6307-4106-be95-d6c06709b02f', 'standard', 1, '9781569702017', null, null), -- Sabaku no Ouji-sama 1
  ('0ec6e11e-5b49-4b70-8d88-171b33d333dd', 'standard', 1, '9781974762767', null, null), -- Samezoku e no Sasagemono 1
  ('c3fc3698-563c-431f-a698-27e8a26a05dd', 'standard', 1, '9781974762774', null, null), -- Samezoku e no Sasagemono after marriage 1
  ('b4307053-6502-408f-beee-3f68e6c4ad37', 'standard', 1, '9781770468979', null, null), -- Sassy Cats 1
  ('4b44e673-3c05-4c44-a23d-fddb2ff3bda5', 'standard', 1, '9781953629371', null, null), -- Seaside Beta 1
  ('81401ef5-98d5-4348-a29d-c2bcab9a4dee', 'standard', 1, '9781926778334', null, null), -- Sengoku Basara 2 1
  ('81401ef5-98d5-4348-a29d-c2bcab9a4dee', 'standard', 2, '9781926778594', null, null), -- Sengoku Basara 2 2
  ('5c7c7272-2157-4257-9e0e-ecaaeedca92d', 'standard', 1, '9781787749382', null, null), -- Shiitagerareta Tsuihou Oujo wa, Tensei Shita Densetsu no Majo deshita: 1
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 1, '9781646090402', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 1
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 2, '9781646090419', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 2
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 3, '9781646090457', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 3
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 4, '9781646090464', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 4
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 5, '9781646090471', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 5
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 6, '9781646090488', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 6
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 7, '9781646090495', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 7
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 8, '9781646090501', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 8
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 9, '9781646090952', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 9
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 10, '9781646090969', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 10
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 11, '9781646091188', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 11
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 12, '9781646091270', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 12
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 13, '9781646091522', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 13
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 14, '9781646091539', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 14
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 15, '9781646091706', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 15
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 16, '9781646091713', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 16
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 17, '9781646092314', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 17
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 18, '9781646092321', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 18
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 19, '9781646092338', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 19
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 20, '9781646092505', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 20
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 21, '9781646092550', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 21
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 22, '9781646092635', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 22
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 23, '9781646093175', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 23
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 24, '9781646093182', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 24
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 25, '9781646093199', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 25
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 26, '9781646093717', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 26
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 27, '9781646093946', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 27
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 28, '9781646094370', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 28
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 29, '9781646094523', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 29
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 30, '9781646094936', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 30
  ('9b075e0c-7360-4f60-a936-6a3c5a0620de', 'standard', 31, '9781646094943', null, null), -- Shikkakumon no Saikyou Kenja: Sekai Saikyou no Kenja ga Sarani Tsuyoku 31
  ('9f283df9-d5eb-47ed-9862-666b5a513363', 'standard', 1, '9781569316429', null, null), -- Shin Kidou Senki Gundam W - Blind Target 1
  ('924f6aa9-2b4c-4d1b-ba44-661b036d79b3', 'standard', 1, '9781427887573', null, null), -- Shishi no Odoriko 1
  ('5ceb3a6d-d38d-4566-ac0b-d82078994abd', 'standard', 1, '9781586648657', null, null), -- Slayers Special 1
  ('5ceb3a6d-d38d-4566-ac0b-d82078994abd', 'standard', 2, '9781586649029', null, null), -- Slayers Special 2
  ('5ceb3a6d-d38d-4566-ac0b-d82078994abd', 'standard', 3, '9781586649036', null, null), -- Slayers Special 3
  ('5ceb3a6d-d38d-4566-ac0b-d82078994abd', 'standard', 4, '9781586649043', null, null), -- Slayers Special 4
  ('df7c1b78-18c5-4fb0-b2f9-a4c988671860', 'standard', 1, '9781966523017', null, null), -- Smile! 1
  ('df7c1b78-18c5-4fb0-b2f9-a4c988671860', 'standard', 2, '9781966523048', null, null), -- Smile! 2
  ('df7c1b78-18c5-4fb0-b2f9-a4c988671860', 'standard', 3, '9781966523239', null, null), -- Smile! 3
  ('df7c1b78-18c5-4fb0-b2f9-a4c988671860', 'standard', 4, '9781966523291', null, null), -- Smile! 4
  ('86effaad-de80-4927-8ed3-a490253cb414', 'standard', 1, '9781787747432', null, null), -- Sono Mono. Nochi ni... (NARIIE Shinichirou) 1
  ('30fcb3ab-2964-4ee7-9055-9aec65a04003', 'standard', 1, '9781642750744', null, null), -- Sorcerous Stabber Orphen: Heed My Call, Beast! 1
  ('30fcb3ab-2964-4ee7-9055-9aec65a04003', 'standard', 2, '9781642750751', null, null), -- Sorcerous Stabber Orphen: Heed My Call, Beast! 2
  ('999c2193-0729-4ad1-9300-41b804a9e2e2', 'standard', 1, '9781506712208', null, null), -- Space Battleship Yamato 2199 1
  ('999c2193-0729-4ad1-9300-41b804a9e2e2', 'standard', 2, '9781506712215', null, null), -- Space Battleship Yamato 2199 2
  ('999c2193-0729-4ad1-9300-41b804a9e2e2', 'standard', 3, '9781506712222', null, null), -- Space Battleship Yamato 2199 3
  ('999c2193-0729-4ad1-9300-41b804a9e2e2', 'standard', 4, '9781506712239', null, null), -- Space Battleship Yamato 2199 4
  ('e6f808b7-c117-4bd5-a4cc-592550a10608', 'standard', 1, '9781427887436', null, null), -- Spicy Milk Candy 1
  ('6969f4eb-d64c-4038-bf1d-c9a6f8ad753d', 'standard', 1, '9780785132127', null, null), -- Spider-Man J 1
  ('6969f4eb-d64c-4038-bf1d-c9a6f8ad753d', 'standard', 2, '9780785137184', null, null), -- Spider-Man J 2
  ('34070686-372f-40c4-a856-0c263968792e', 'standard', 1, '9781546148470', null, null), -- Spider-Man: Shadow Warrior 1
  ('3422dd43-d34f-42be-854d-218afb988631', 'standard', 1, '9781772941036', null, null), -- Stravaganza, The Queen in the Iron Mask 1
  ('3422dd43-d34f-42be-854d-218afb988631', 'standard', 2, '9781772941043', null, null), -- Stravaganza, The Queen in the Iron Mask 2
  ('3422dd43-d34f-42be-854d-218afb988631', 'standard', 3, '9781772941050', null, null), -- Stravaganza, The Queen in the Iron Mask 3
  ('e13a1728-c780-4fe1-bf2c-71f440e6f2eb', 'standard', 1, '9781427885029', null, null), -- Strobe in the Dark 1
  ('dd5604fe-052a-49f1-80a5-78bc66514703', 'standard', 1, '9789383260720', null, null), -- Stupid Guy Goes Back to India 1
  ('7e81cb19-64f8-4764-a004-2f69fe4b3886', 'standard', 1, '9789381626399', null, null), -- Stupid Guy Goes to India 1
  ('0375069b-0753-4c5d-98ba-a9e75aa13a71', 'standard', 1, '9781966523208', null, null), -- Sun-Ken Rock 1
  ('6b98d9d3-e632-48f2-b25d-2ab91f82bfd8', 'standard', 1, '9781974716692', null, null), -- Sunshine in Hades 1
  ('58c70586-402e-4693-b609-2a4a7f7d29e6', 'standard', 1, '9781421558448', null, null), -- Tableau Numero 20 1
  ('6eaa2f21-0174-4a2f-811e-def2ea9c2086', 'standard', 1, '9781632362834', null, null), -- Tale of Fairy Tail: Ice Trail 1
  ('6eaa2f21-0174-4a2f-811e-def2ea9c2086', 'standard', 2, '9781632362858', null, null), -- Tale of Fairy Tail: Ice Trail 2
  ('f16d1341-9815-476b-a8d5-341c4987b159', 'standard', 1, '9784903090245', null, null), -- Tank Tankuro: Prewar Works 1
  ('354140bc-3da0-46dd-9f0b-f95a051f433e', 'standard', 1, '9798989570355', null, null), -- Tashiro-kun, Why're You Like This? 1
  ('b6e5023f-fdd6-44b0-8718-35424e3a4525', 'standard', 1, '9781427877130', null, null), -- Tensei Dansou Oujo wa Kekkon Aite o Sagasanai 1
  ('58a7a526-4ab3-473d-8cb2-20b86aa292d0', 'standard', 1, '9781634423953', null, null), -- Terano-kun to Kumazaki-kun 1
  ('fa79f25f-7bfa-4778-a20a-015411cf9e0b', 'standard', 1, '9781634423571', null, null), -- The (Pet) Detective Agency 1
  ('9c5b4581-90d8-413d-94cb-8066f5b7c794', 'standard', 1, '9781974768714', null, null), -- The Apothecary Diaries: Maomao's Notes from the Inner Palace 1
  ('9c5b4581-90d8-413d-94cb-8066f5b7c794', 'standard', 2, '9781974768721', null, null), -- The Apothecary Diaries: Maomao's Notes from the Inner Palace 2
  ('c444692a-c45a-4807-9d8d-c83abd5e77be', 'standard', 1, '9788198763617', null, null), -- The Archduke's Adopted Saint 1
  ('949323f7-da47-4ff0-a715-95cc7b9d0ae6', 'standard', 1, '9781642735017', null, null), -- The B-Rank Adventurer with a Scary Face Becomes a Father for the Hero  1
  ('949323f7-da47-4ff0-a715-95cc7b9d0ae6', 'standard', 2, '9781642735468', null, null), -- The B-Rank Adventurer with a Scary Face Becomes a Father for the Hero  2
  ('9b7e5586-07a9-4e95-9468-42c50f91b9f1', 'standard', 1, '9781401218713', null, null), -- The Battle of Genyru: Origin 1
  ('9b7e5586-07a9-4e95-9468-42c50f91b9f1', 'standard', 2, '9781401218720', null, null), -- The Battle of Genyru: Origin 2
  ('deda4aae-45fe-4e21-b2e3-a24ef1f4a43f', 'standard', 1, '9781684973934', null, null), -- THE BREAKER - NEW WAVES 1
  ('deda4aae-45fe-4e21-b2e3-a24ef1f4a43f', 'standard', 2, '9781684974504', null, null), -- THE BREAKER - NEW WAVES 2
  ('c1b902cb-cf0f-48b6-a506-5fce86e60f75', 'standard', 1, '9781545831281', null, null), -- The Country of Ming-Yi 1
  ('6f80231e-4e56-4971-8ef0-52ea0407eb72', 'standard', 1, '9781569703557', null, null), -- The Crater 1
  ('929e04a0-5109-47eb-82bf-1ae73594cf34', 'standard', 1, '9781642735734', null, null), -- The Delinquent Girl Beside Me Suddenly Dyed Her Hair Black 1
  ('ee5252f9-9d66-4f63-ae32-196e145f5e82', 'standard', 1, '9781401211219', null, null), -- The Empty Empire 1
  ('ee5252f9-9d66-4f63-ae32-196e145f5e82', 'standard', 2, '9781401211226', null, null), -- The Empty Empire 2
  ('ee5252f9-9d66-4f63-ae32-196e145f5e82', 'standard', 3, '9781401211233', null, null), -- The Empty Empire 3
  ('ee5252f9-9d66-4f63-ae32-196e145f5e82', 'standard', 4, '9781401211240', null, null), -- The Empty Empire 4
  ('ee5252f9-9d66-4f63-ae32-196e145f5e82', 'standard', 5, '9781401211257', null, null), -- The Empty Empire 5
  ('ee5252f9-9d66-4f63-ae32-196e145f5e82', 'standard', 6, '9781401214371', null, null), -- The Empty Empire 6
  ('ee5252f9-9d66-4f63-ae32-196e145f5e82', 'standard', 7, '9781401217440', null, null), -- The Empty Empire 7
  ('da7b1869-279c-443b-9e0f-e173e221f9a9', 'standard', 1, '9781427875525', null, null), -- The Gardener's Favorite Poisonous Flower 1
  ('ef8b77f3-d795-47fe-b867-462e684e5952', 'standard', 1, '9784770026972', null, null), -- The Genius Bakabon 1
  ('ef8b77f3-d795-47fe-b867-462e684e5952', 'standard', 2, '9784770026989', null, null), -- The Genius Bakabon 2
  ('ef8b77f3-d795-47fe-b867-462e684e5952', 'standard', 3, '9784770026996', null, null), -- The Genius Bakabon 3
  ('c6ba1028-b99e-4879-908a-87d39a381d51', 'standard', 1, '9781961581135', null, null), -- The Girl Who Raised the Dead 1
  ('8bdf99ad-5cc5-4bb5-97bd-662364ea3d2a', 'standard', 1, '9781646090761', null, null), -- The Great Jahy Will Not Be Defeated! 1
  ('8bdf99ad-5cc5-4bb5-97bd-662364ea3d2a', 'standard', 2, '9781646090778', null, null), -- The Great Jahy Will Not Be Defeated! 2
  ('8bdf99ad-5cc5-4bb5-97bd-662364ea3d2a', 'standard', 3, '9781646090785', null, null), -- The Great Jahy Will Not Be Defeated! 3
  ('8bdf99ad-5cc5-4bb5-97bd-662364ea3d2a', 'standard', 4, '9781646090792', null, null), -- The Great Jahy Will Not Be Defeated! 4
  ('8bdf99ad-5cc5-4bb5-97bd-662364ea3d2a', 'standard', 5, '9781646090853', null, null), -- The Great Jahy Will Not Be Defeated! 5
  ('8bdf99ad-5cc5-4bb5-97bd-662364ea3d2a', 'standard', 6, '9781646091119', null, null), -- The Great Jahy Will Not Be Defeated! 6
  ('8bdf99ad-5cc5-4bb5-97bd-662364ea3d2a', 'standard', 7, '9781646091614', null, null), -- The Great Jahy Will Not Be Defeated! 7
  ('8bdf99ad-5cc5-4bb5-97bd-662364ea3d2a', 'standard', 8, '9781646091942', null, null), -- The Great Jahy Will Not Be Defeated! 8
  ('8bdf99ad-5cc5-4bb5-97bd-662364ea3d2a', 'standard', 9, '9781646092451', null, null), -- The Great Jahy Will Not Be Defeated! 9
  ('8bdf99ad-5cc5-4bb5-97bd-662364ea3d2a', 'standard', 10, '9781646093021', null, null), -- The Great Jahy Will Not Be Defeated! 10
  ('8bdf99ad-5cc5-4bb5-97bd-662364ea3d2a', 'standard', 11, '9781646094592', null, null), -- The Great Jahy Will Not Be Defeated! 11
  ('c8497d82-0cb6-49af-b111-8881259e9f55', 'standard', 1, '9780593976029', null, null), -- The Knight and Her Emperor 1
  ('c8497d82-0cb6-49af-b111-8881259e9f55', 'standard', 2, '9780593976043', null, null), -- The Knight and Her Emperor 2
  ('c8497d82-0cb6-49af-b111-8881259e9f55', 'standard', 3, '9780593976067', null, null), -- The Knight and Her Emperor 3
  ('ce8c2183-4eb3-44d0-a254-98f29a9243e7', 'standard', 1, '9781427815743', null, null), -- The Loudest Whisper: Uwasa no Futari 1
  ('ce8c2183-4eb3-44d0-a254-98f29a9243e7', 'standard', 2, '9781427815750', null, null), -- The Loudest Whisper: Uwasa no Futari 2
  ('9d3544ba-7189-40b0-9144-e30d3c1e9d54', 'standard', 1, '9781427882752', null, null), -- The Love We Share 1
  ('5d570f78-bea4-49a4-b524-b440ace19975', 'standard', 1, '9781647295004', null, null), -- The Magnificent Bastard: The Legend of Keiji 1
  ('5d570f78-bea4-49a4-b524-b440ace19975', 'standard', 2, '9781647295202', null, null), -- The Magnificent Bastard: The Legend of Keiji 2
  ('5d570f78-bea4-49a4-b524-b440ace19975', 'standard', 3, '9781647295219', null, null), -- The Magnificent Bastard: The Legend of Keiji 3
  ('5d570f78-bea4-49a4-b524-b440ace19975', 'standard', 4, '9781647295226', null, null), -- The Magnificent Bastard: The Legend of Keiji 4
  ('5d570f78-bea4-49a4-b524-b440ace19975', 'standard', 5, '9781647295233', null, null), -- The Magnificent Bastard: The Legend of Keiji 5
  ('c5d7d8b8-839b-4ce5-b141-7d1d5bccf0d8', 'standard', 1, '9781634429740', null, null), -- The Men Who Created Gundam 1
  ('3bddeea0-0273-450e-8e4f-2c48bdf09e87', 'standard', 1, '9781646094837', null, null), -- The Prince's Keeper: The Cursed Prince is Too Fluffy to Resist! 1
  ('3bddeea0-0273-450e-8e4f-2c48bdf09e87', 'standard', 2, '9781646094844', null, null), -- The Prince's Keeper: The Cursed Prince is Too Fluffy to Resist! 2
  ('f1c21ef4-6f6f-4ecb-96ef-e9784f3bcd74', 'standard', 1, '9781401211103', null, null), -- The Recipe for Gertrude 1
  ('f1c21ef4-6f6f-4ecb-96ef-e9784f3bcd74', 'standard', 2, '9781401211110', null, null), -- The Recipe for Gertrude 2
  ('f1c21ef4-6f6f-4ecb-96ef-e9784f3bcd74', 'standard', 3, '9781401211127', null, null), -- The Recipe for Gertrude 3
  ('f1c21ef4-6f6f-4ecb-96ef-e9784f3bcd74', 'standard', 4, '9781401211134', null, null), -- The Recipe for Gertrude 4
  ('f1c21ef4-6f6f-4ecb-96ef-e9784f3bcd74', 'standard', 5, '9781401211141', null, null), -- The Recipe for Gertrude 5
  ('19636481-4fbc-4909-902e-83baf2fd0636', 'standard', 1, '9781642733815', null, null), -- The Revenge of My Youth: Re Life with an Angelic Girl 1
  ('19636481-4fbc-4909-902e-83baf2fd0636', 'standard', 2, '9781642734478', null, null), -- The Revenge of My Youth: Re Life with an Angelic Girl 2
  ('19636481-4fbc-4909-902e-83baf2fd0636', 'standard', 3, '9781642734928', null, null), -- The Revenge of My Youth: Re Life with an Angelic Girl 3
  ('19636481-4fbc-4909-902e-83baf2fd0636', 'standard', 4, '9781642735437', null, null), -- The Revenge of My Youth: Re Life with an Angelic Girl 4
  ('b35b1d8d-cc2a-4756-a399-c90aa41bd727', 'standard', 1, '9781427888471', null, null), -- The Shadow and the Flower 1
  ('6f5810ca-5092-4b70-86a4-3d01b5f4b30a', 'standard', 1, '9781427882646', null, null), -- The Stranger in the Hoarding House 1
  ('45cf1e73-064d-42e7-8aa9-2c0148ef59df', 'standard', 1, '9788496427877', null, null), -- The Summit of the Gods 1
  ('45cf1e73-064d-42e7-8aa9-2c0148ef59df', 'standard', 2, '9788492444328', null, null), -- The Summit of the Gods 2
  ('45cf1e73-064d-42e7-8aa9-2c0148ef59df', 'standard', 3, '9788492444335', null, null), -- The Summit of the Gods 3
  ('45cf1e73-064d-42e7-8aa9-2c0148ef59df', 'standard', 4, '9788492444632', null, null), -- The Summit of the Gods 4
  ('45cf1e73-064d-42e7-8aa9-2c0148ef59df', 'standard', 5, '9788492444403', null, null), -- The Summit of the Gods 5
  ('a2bca4ae-c27c-4dc1-a65e-31413d6a5092', 'standard', 1, '9788496427013', null, null), -- The Times of Botchan 1
  ('a2bca4ae-c27c-4dc1-a65e-31413d6a5092', 'standard', 2, '9788496427099', null, null), -- The Times of Botchan 2
  ('a2bca4ae-c27c-4dc1-a65e-31413d6a5092', 'standard', 3, '9788496427129', null, null), -- The Times of Botchan 3
  ('a2bca4ae-c27c-4dc1-a65e-31413d6a5092', 'standard', 4, '9788496427136', null, null), -- The Times of Botchan 4
  ('c7a69c61-2c7f-4fe6-b395-9b145563516c', 'standard', 1, '9798985182323', null, null), -- The Town of Pigs 1
  ('0ab42bc7-ba24-4f2a-a459-d5bdccf52db0', 'standard', 1, '9781593075637', null, null), -- The Two Faces of Tomorrow 1
  ('594b2cab-35fb-45b9-8779-11f12aced45b', 'standard', 1, '9784770020758', null, null), -- The Wonderful World of Sazae-San 1
  ('594b2cab-35fb-45b9-8779-11f12aced45b', 'standard', 2, '9784770020932', null, null), -- The Wonderful World of Sazae-San 2
  ('594b2cab-35fb-45b9-8779-11f12aced45b', 'standard', 3, '9784770020949', null, null), -- The Wonderful World of Sazae-San 3
  ('594b2cab-35fb-45b9-8779-11f12aced45b', 'standard', 4, '9784770021496', null, null), -- The Wonderful World of Sazae-San 4
  ('594b2cab-35fb-45b9-8779-11f12aced45b', 'standard', 5, '9784770021502', null, null), -- The Wonderful World of Sazae-San 5
  ('594b2cab-35fb-45b9-8779-11f12aced45b', 'standard', 6, '9784770021519', null, null), -- The Wonderful World of Sazae-San 6
  ('594b2cab-35fb-45b9-8779-11f12aced45b', 'standard', 7, '9784770021526', null, null), -- The Wonderful World of Sazae-San 7
  ('594b2cab-35fb-45b9-8779-11f12aced45b', 'standard', 8, '9784770021533', null, null), -- The Wonderful World of Sazae-San 8
  ('594b2cab-35fb-45b9-8779-11f12aced45b', 'standard', 9, '9784770021540', null, null), -- The Wonderful World of Sazae-San 9
  ('594b2cab-35fb-45b9-8779-11f12aced45b', 'standard', 10, '9784770021557', null, null), -- The Wonderful World of Sazae-San 10
  ('594b2cab-35fb-45b9-8779-11f12aced45b', 'standard', 11, '9784770021564', null, null), -- The Wonderful World of Sazae-San 11
  ('594b2cab-35fb-45b9-8779-11f12aced45b', 'standard', 12, '9784770021571', null, null), -- The Wonderful World of Sazae-San 12
  ('508f1877-d17e-4b53-9290-c3d3ab6574a7', 'standard', 1, '9781953629357', null, null), -- To the Sea (AOI Mukoubi) 1
  ('57f9cc61-8047-47b4-8818-ccc511111015', 'standard', 1, '9788496427075', null, null), -- Tokyo Is my Garden 1
  ('3116044a-4e8a-4f14-b99a-d54e5ecaa054', 'standard', 1, '9781588994035', null, null), -- Top Speed Underground 1
  ('a2fb111d-df5b-4137-921c-89253085fb60', 'standard', 1, '9781600093265', null, null), -- Totally Captivated: Side Stories 1
  ('487f66f7-a2ae-49d8-a5aa-9f75e707aeec', 'standard', 1, '9781953629494', null, null), -- True Blue Never Fades 1
  ('a40fb217-623a-40e9-9677-0bf5207a7eaa', 'standard', 1, '9781427877123', null, null), -- Tsuki wa Michikake Kemono no Koi 1
  ('77053533-f6d1-4d2a-8e76-0f88fdc79772', 'standard', 1, '9781952241079', null, null), -- Uchi no Maid ga Uzasugiru! 1
  ('fc21d650-e68a-4a35-b798-86350808c186', 'standard', 1, '9781787742673', null, null), -- Ura Kyouto 1
  ('97e7fca7-2874-4c21-bd2b-a8a3b560823c', 'standard', 1, '9781998854721', null, null), -- Viral Hit 1
  ('97e7fca7-2874-4c21-bd2b-a8a3b560823c', 'standard', 2, '9781998341351', null, null), -- Viral Hit 2
  ('555930ec-276c-45e7-8219-2dff0df31be4', 'standard', 1, '9781421594194', null, null), -- Volcanion to Karakuri no Magiana 1
  ('2836c72f-af02-4566-be3f-a20d6c62849f', 'standard', 1, '9781427884770', null, null), -- Walking in Your Tracks 1
  ('2836c72f-af02-4566-be3f-a20d6c62849f', 'standard', 2, '9781427885760', null, null), -- Walking in Your Tracks 2
  ('2836c72f-af02-4566-be3f-a20d6c62849f', 'standard', 3, '9781427885814', null, null), -- Walking in Your Tracks 3
  ('34871325-2a02-4eb6-9a80-ff563d0f9caa', 'standard', 1, '9798875002397', null, null), -- Wandering Cat's Cage 1
  ('d49fadc3-e688-4da9-b2ab-b1b0ec2f4513', 'standard', 1, '9781427884954', null, null), -- Wasureru Kimi to no 300-nichi 1
  ('00acdd5c-f2f6-4f1f-8dc1-fa4568cb1ac8', 'standard', 1, '9781427888440', null, null), -- What is Normal Love? 1
  ('9f59395d-742e-4c88-8466-95cc971a9aff', 'standard', 1, '9781787749504', null, null), -- When I Was Reincarnated in Another World, I Was a Heroine and He Was a 1
  ('82b1f20f-5648-417c-aa97-1bb00aa877b9', 'standard', 1, '9781427882981', null, null), -- Yaou no Inu 1
  ('c17e26c8-c337-4234-9f89-cf6dd350c67b', 'standard', 1, '9781634423397', null, null), -- Yoru to Asa no Uta EC 1
  ('c012e606-ddee-41a9-9c4a-600ae616f50a', 'standard', 1, '9781998854790', null, null), -- Your Throne 1
  ('c012e606-ddee-41a9-9c4a-600ae616f50a', 'standard', 2, '9781990778131', null, null), -- Your Throne 2
  ('c012e606-ddee-41a9-9c4a-600ae616f50a', 'standard', 3, '9781998341252', null, null), -- Your Throne 3
  ('d58692b0-f5d1-4878-be1e-07dcae2fedfe', 'standard', 1, '9781545821749', null, null); -- Yī Bù de Jùlí 1
-- Only series that are here (an empty database gets nothing).
delete from mi_books b where not exists (select 1 from public.series s where s.id = b.series_id);

insert into admin.missing_isbns_20270101 (id, volumes, isbn_checks)
select s.id,
  (select jsonb_agg(to_jsonb(v)) from public.volumes v where v.series_id = s.id),
  (select jsonb_agg(to_jsonb(c)) from public.isbn_checks c where c.series_id = s.id)
from public.series s where s.id in (select series_id from mi_books)
on conflict (id) do nothing;

-- A book saved meanwhile (here or under another series) stays where it is, and so does a volume that has got an ISBN.
delete from mi_books b where exists (select 1 from public.volumes o where o.isbn = b.isbn);
update public.volumes v set isbn = b.isbn, covers_from = coalesce(v.covers_from, b.covers_from),
  covers_to = coalesce(v.covers_to, b.covers_to), source = case when v.source = 'manual' then 'manual' else 'imported' end,
  cover_url = null, cover_checked_at = null
from mi_books b where v.series_id = b.series_id and v.edition = b.edition and v.number = b.number and v.isbn is null;
insert into public.volumes (series_id, edition, number, isbn, covers_from, covers_to, source)
select series_id, edition, number, isbn, covers_from, covers_to, 'imported' from mi_books
on conflict (series_id, number, edition) do nothing;
-- Looked at by a person, so a later search can't swap it.
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, checked_by, rules)
select b.series_id, b.isbn, b.edition, b.number, 'confirmed', 'person', 2 from mi_books b
join public.volumes v on v.series_id = b.series_id and v.isbn = b.isbn
on conflict (series_id, isbn) do update set verdict = 'confirmed', why = null, checked_by = 'person', checked_at = now();

drop table mi_books;
