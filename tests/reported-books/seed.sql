-- Every book a reader reported, as it was when they reported it (wrong ISBN, wrong cover,
-- extra volumes...). scripts/ci/reported-books.sh loads this into an empty copy of the
-- database, runs every database change again, then checks.sql checks each fix still holds.
-- To add a report: add its broken rows here and its check in checks.sql.

create or replace function pg_temp.series(title text) returns uuid language sql as $$
  insert into public.series (title_display, title_english) values (title, title) returning id
$$;

create or replace function pg_temp.vol(sid uuid, n int, isbn text, edition text = 'standard',
  source text = 'catalog', cover text = null) returns void language sql as $$
  insert into public.volumes (series_id, number, edition, isbn, source, cover_url)
  values (sid, n, edition, isbn, source, cover)
$$;

do $$
declare s uuid;
begin
  -- Bleach 48, 49, 56: another printing's ISBN, then Amazon's angled photos (Dec 15-16).
  s := pg_temp.series('Bleach');
  perform pg_temp.vol(s, 1, '9781591164418');
  perform pg_temp.vol(s, 48, '9781421599999');
  perform pg_temp.vol(s, 49, '9781421599998');
  perform pg_temp.vol(s, 56, '9781421599997');
  perform pg_temp.vol(s, 7, null, 'omnibus');

  -- Naruto: 3-in-1s with no ranges ("not known which volumes are inside", Dec 15).
  s := pg_temp.series('Naruto');
  perform pg_temp.vol(s, 1, '9781421539898', 'omnibus');

  -- +Anima 2: a printed title page, then the wrong book record (Dec 14 and 16).
  s := pg_temp.series('+Anima');
  perform pg_temp.vol(s, 1, null);
  perform pg_temp.vol(s, 2, '9781427804426', 'standard', 'manual');
  perform pg_temp.vol(s, 3, null);

  -- Demon Slayer 5: Amazon's scan is cut off into grey (Dec 16).
  s := pg_temp.series('Demon Slayer: Kimetsu no Yaiba');
  perform pg_temp.vol(s, 4, '9781974700554');
  perform pg_temp.vol(s, 5, '9781974700561');

  -- Sgt. Frog 14 (faded Amazon scan) and 21 (Amazon's "ART NOT FINAL" mock-up).
  s := pg_temp.series('Sgt. Frog');
  perform pg_temp.vol(s, 14, '9781427804600');
  perform pg_temp.vol(s, 21, '9781427833358');

  -- Zelda: a video game guide's ISBN (Majora's Mask, Minish Cap), another Zelda book's
  -- (Oracle of Ages), and Majora's Mask's small cover (Dec 13-16). The Legendary Edition
  -- that shares its name must be left alone.
  s := pg_temp.series('The Legend of Zelda: Majora''s Mask');
  perform pg_temp.vol(s, 1, '9780761530817');
  s := pg_temp.series('The Legend of Zelda: Majora''s Mask / A Link to the Past Legendary Edition');
  perform pg_temp.vol(s, 1, '9781421589640');
  s := pg_temp.series('The Legend of Zelda: The Minish Cap');
  perform pg_temp.vol(s, 1, '9780744005899');
  s := pg_temp.series('The Legend of Zelda: Oracle of Ages');
  perform pg_temp.vol(s, 1, '9781421523309');
  s := pg_temp.series('The Legend of Zelda: Four Swords');
  perform pg_temp.vol(s, 1, null);

  -- Karneval: 28 Japanese volumes listed; English has 14 two-in-ones (Dec 14).
  s := pg_temp.series('Karneval');
  for n in 1..28 loop perform pg_temp.vol(s, n, null); end loop;

  -- Othello 4, 6, 7 (grey boxes) and Tokyo Mew Mew 4 (a contents page), Dec 14.
  s := pg_temp.series('Othello');
  for n in 1..7 loop perform pg_temp.vol(s, n, null); end loop;
  s := pg_temp.series('Tokyo Mew Mew');
  for n in 1..7 loop perform pg_temp.vol(s, n, null); end loop;
  perform pg_temp.vol(s, 1, null, 'omnibus');
  perform pg_temp.vol(s, 3, null, 'omnibus');
  s := pg_temp.series('Tokyo Mew Mew a la Mode');
  perform pg_temp.vol(s, 1, '9781591828983');

  -- Guru Guru Pon-chan 6 and 9 (library-rebind ISBNs, then the wrong picture).
  s := pg_temp.series('Guru Guru Pon-chan');
  perform pg_temp.vol(s, 6, '9781435249399');
  perform pg_temp.vol(s, 9, '9781435249400');

  -- Goong 26: no cover.
  s := pg_temp.series('Goong');
  perform pg_temp.vol(s, 26, null);

  -- Demon Sacred: cancelled after vol. 4; 5 and 6 were listed (Dec 15).
  s := pg_temp.series('Demon Sacred');
  for n in 1..6 loop perform pg_temp.vol(s, n, null); end loop;

  -- You Were Experienced, I Was Not: Panini's 9 books, not the light novels (Dec 15).
  s := pg_temp.series('You Were Experienced, I Was Not: Our Dating Story');
  perform pg_temp.vol(s, 1, '9781638585749');
  perform pg_temp.vol(s, 10, '9781638585800');

  -- All You Need Is Kill: listed as its two Japanese volumes; VIZ printed one 2-in-1 (Dec 16).
  s := pg_temp.series('All You Need Is Kill');
  perform pg_temp.vol(s, 1, null);
  perform pg_temp.vol(s, 2, null);

  -- Beck: covers only for vols. 1-12 (Tokyopop's print run); 13-34 are Kodansha digital (Dec 16).
  s := pg_temp.series('Beck: Mongolian Chop Squad');
  for n in 1..34 loop perform pg_temp.vol(s, n, case when n <= 12 then '97815953' || lpad(n::text, 5, '0') end); end loop;

  -- Barrage: one volume with no ISBN; vol. 2 missing (Dec 16).
  s := pg_temp.series('Barrage');
  perform pg_temp.vol(s, 1, null);

  -- Older reports: another book with the same name (Perfect World 1, Roses and Champagne 1),
  -- the main series' volumes on a one-shot (Death Note Short Stories), a sequel's volume
  -- (The Cain Saga 6).
  s := pg_temp.series('Perfect World');
  perform pg_temp.vol(s, 1, '9781642121902');
  s := pg_temp.series('Roses and Champagne');
  perform pg_temp.vol(s, 1, '9781299296862');
  s := pg_temp.series('Death Note Short Stories');
  perform pg_temp.vol(s, 1, '9781421501680');
  perform pg_temp.vol(s, 2, '9781421501697');
  -- Bleach Short Story Edition: a one-shot holding Bleach's volumes, found under its Japanese
  -- title "BLEACH" (Dec 16).
  s := pg_temp.series('Bleach Short Story Edition');
  update public.series set title_english = null, format = 'ONE_SHOT' where id = s;
  perform pg_temp.vol(s, 1, '9781591164418');
  perform pg_temp.vol(s, 2, '9781591164425');
  perform pg_temp.vol(s, 3, null);
  -- Death Note: Black Edition, All-in-One and 20th Anniversary vol. 1 missing (Dec 16).
  s := pg_temp.series('Death Note');
  perform pg_temp.vol(s, 1, '9781421501680');
  perform pg_temp.vol(s, 12, '9781421513270');
  s := pg_temp.series('The Cain Saga');
  for n in 1..6 loop perform pg_temp.vol(s, n, null); end loop;
  -- Fairy Tail: City Hero with Fairy Tail's volumes; both Higurashi arcs with the same six books
  -- from the series-wide Wikipedia list (Dec 17).
  s := pg_temp.series('Fairy Tail');
  perform pg_temp.vol(s, 1, '9780345501332');
  s := pg_temp.series('Fairy Tail: City Hero');
  update public.series set anilist_id = 104972 where id = s;
  perform pg_temp.vol(s, 1, '9780345501332');
  s := pg_temp.series('Tail of the Moon: The Other Hanzo(u)');
  update public.series set anilist_id = 31815 where id = s;
  s := pg_temp.series('Higurashi WHEN THEY CRY: Abducted by Demons Arc');
  perform pg_temp.vol(s, 1, '9780759529830');
  perform pg_temp.vol(s, 2, '9780759529847');
  perform pg_temp.vol(s, 3, '9780316123792');
  perform pg_temp.vol(s, 4, '9780316123839');
  perform pg_temp.vol(s, 1, '9780316229449', 'omnibus');
  s := pg_temp.series('Higurashi WHEN THEY CRY: Cotton Drifting Arc');
  perform pg_temp.vol(s, 1, '9780759529830');
  perform pg_temp.vol(s, 2, '9780759529847');
  perform pg_temp.vol(s, 3, '9780316123792');
  perform pg_temp.vol(s, 1, '9780316229449', 'omnibus');
  -- Don't Be Cruel: a second, hand-added "2-In-1 Edition" entry with the same books (Dec 17).
  s := pg_temp.series('Don''t Be Cruel');
  update public.series set anilist_id = 31964 where id = s;
  perform pg_temp.vol(s, 1, '9781421586977', 'omnibus');
  s := pg_temp.series('Don''t Be Cruel : 2-In-1 Edition');
  perform pg_temp.vol(s, 1, '9781421586977', 'omnibus');
  -- Digital only (Dec 21): Kodansha's digital-only runs saved under the ebooks' ISBNs.
  s := pg_temp.series('DAYS');
  perform pg_temp.vol(s, 1, '9781682336847');
  perform pg_temp.vol(s, 23, '9781636990613');
  s := pg_temp.series('Yozakura Quartet');
  perform pg_temp.vol(s, 5, '9780345516343');
  perform pg_temp.vol(s, 6, '9781682334690');
  perform pg_temp.vol(s, 27, '9781636990491');
  s := pg_temp.series('ALIVE: The Final Evolution');
  perform pg_temp.vol(s, 8, '9780345500830');
  perform pg_temp.vol(s, 9, '9781682334393');
  s := pg_temp.series('The Slime Diaries: That Time I Got Reincarnated as a Slime');
  perform pg_temp.vol(s, 1, '9781642129687');
  perform pg_temp.vol(s, 5, '9781636992457');
  -- Perfect World 12 under its ebook ISBN (the print one is entered by hand).
  perform pg_temp.vol((select id from public.series where title_display = 'Perfect World'), 12, '9781684913114');
  s := pg_temp.series('The Drops of God');
  perform pg_temp.vol(s, 1, '9781646590001');
  -- Negima! (Dec 21): the second omnibus line the sweep added back after it was removed.
  insert into public.series (id, title_display, title_english)
  values ('cca39f05-ed15-41f8-a0a3-7fd283d51c84', 'Negima! Magister Negi Magi', 'Negima! Magister Negi Magi')
  on conflict (id) do nothing;
  s := 'cca39f05-ed15-41f8-a0a3-7fd283d51c84';
  perform pg_temp.vol(s, 1, '9780307291103', 'omnibus', 'manual');
  perform pg_temp.vol(s, 1, '9780307291103', 'named:Negima Magister Negi Magi Omnibus', 'imported');
  perform pg_temp.vol(s, 3, null, 'named:Negima Magister Negi Magi Omnibus', 'inferred');
  -- Classmates (Dec 21): Wikipedia's Japanese count saved Seven Seas' Vol. 5 and 6 as "omnibus
  -- 1 and 2" and Vol. 7 as single 7 and 9; vol. 1 had Ten Count's ISBN.
  insert into public.series (id, title_display, title_english)
  values ('36cf3e59-2efe-466f-944d-0526cbc75e8f', 'Classmates', 'Classmates')
  on conflict (id) do nothing;
  s := '36cf3e59-2efe-466f-944d-0526cbc75e8f';
  perform pg_temp.vol(s, 1, '9781421588025');
  perform pg_temp.vol(s, 5, '9781648276545');
  perform pg_temp.vol(s, 6, null, 'standard', 'inferred');
  perform pg_temp.vol(s, 7, '9798893739732');
  perform pg_temp.vol(s, 8, null, 'standard', 'inferred');
  perform pg_temp.vol(s, 9, '9798893739732');
  perform pg_temp.vol(s, 1, '9781648276545', 'omnibus');
  perform pg_temp.vol(s, 2, '9781685793234', 'omnibus');
  -- Needs attention, series someone follows (Dec 25): ebooks past Goong 18, Loki Ragnarok
  -- volumes that never came out, the omnibus's ISBN on Cardcaptor Sakura's singles, library
  -- rebinds, a novel called I'm No Angel, and 3-in-1s saved as holding 8 volumes.
  insert into public.series (id, title_display, title_english)
  select id::uuid, title, title from (values
    ('6c498af6-2f1d-4bfe-a1b4-34a8095199d3', 'Goong - The Royal Palace'),
    ('8b922583-8084-4d10-86cd-77e6cafc319b', 'The Mythical Detective Loki Ragnarok'),
    ('6076ffb4-ebfe-4cbf-a864-8deb5686a867', 'Cardcaptor Sakura'),
    ('82b38531-af20-4890-a0aa-ce777e3e2d0d', 'Vampire Knight'),
    ('17fab46e-6485-48aa-b1a9-3c0cda1664d7', 'I''m No Angel'),
    ('8d09ea8f-421a-4349-931a-016c45c47a86', 'Josee, the Tiger and the Fish'),
    ('d2461a57-ad01-4b72-9bbf-b49e4565d2c6', 'Vinland Saga')
  ) as t(id, title)
  on conflict (id) do nothing;
  s := '6c498af6-2f1d-4bfe-a1b4-34a8095199d3';
  perform pg_temp.vol(s, 18, '9780316322263', 'standard', 'imported');
  perform pg_temp.vol(s, 19, '9780316282437', 'standard', 'imported');
  perform pg_temp.vol(s, 28, null, 'standard', 'inferred');
  s := '8b922583-8084-4d10-86cd-77e6cafc319b';
  perform pg_temp.vol(s, 3, null, 'standard', 'inferred');
  perform pg_temp.vol(s, 4, '9781413903249', 'standard', 'imported');
  perform pg_temp.vol(s, 5, null, 'standard', 'inferred');
  perform pg_temp.vol(s, 6, null, 'standard', 'imported');
  s := '6076ffb4-ebfe-4cbf-a864-8deb5686a867';
  perform pg_temp.vol(s, 1, '9781595825223', 'standard', 'imported');
  perform pg_temp.vol(s, 1, '9781451713114', 'omnibus', 'manual');
  perform pg_temp.vol('82b38531-af20-4890-a0aa-ce777e3e2d0d', 1, '9781428713949', 'standard', 'imported');
  perform pg_temp.vol('17fab46e-6485-48aa-b1a9-3c0cda1664d7', 1, '9780340559581', 'standard', 'imported');
  s := 'd2461a57-ad01-4b72-9bbf-b49e4565d2c6';
  perform pg_temp.vol(s, 1, '9781646519781', 'deluxe', 'imported');
  perform pg_temp.vol(s, 9, '9781646519866', 'deluxe', 'imported');

  -- Dec 26: books saved with another series' ISBN.
  insert into public.series (id, title_display, title_english)
  select id::uuid, title, title from (values
    ('b62f6d35-64cb-4497-a427-a3ab87a9cc66', 'Sleepy Princess in the Demon Castle'),
    ('7fee83f4-e9e8-4b03-8427-6846683d5276', 'Haruka: Beyond the Stream of Time'),
    ('eb7d832c-cbfb-4c85-9b29-3d0477fb5c52', 'Arifureta: From Commonplace to World''s Strongest')
  ) as t(id, title)
  on conflict (id) do nothing;
  perform pg_temp.vol('b62f6d35-64cb-4497-a427-a3ab87a9cc66', 2, '9781974707133', 'standard', 'imported');
  perform pg_temp.vol('7fee83f4-e9e8-4b03-8427-6846683d5276', 5, '9781421524337', 'standard', 'imported');
  perform pg_temp.vol('7fee83f4-e9e8-4b03-8427-6846683d5276', 6, '9781421527970', 'standard', 'imported');
  perform pg_temp.vol('eb7d832c-cbfb-4c85-9b29-3d0477fb5c52', 11, '9781648273803', 'standard', 'imported');

  -- Dec 29: series people follow that needed attention.
  insert into public.series (id, title_display, title_english)
  select id::uuid, title, title from (values
    ('c80559e2-9b14-4d32-9df4-d2f9384588ce', 'Alice in the Country of Hearts: The Mad Hatter''s Late Night Tea Party'),
    ('ea7a0835-fcbd-4588-b77a-804c602baf64', 'Kenka Bancho Otome: Love''s Battle Royale'),
    ('ebf1dfac-8363-4df1-9489-08f392d7ba26', 'Detective Conan'),
    ('bb483faf-2185-4c1b-b4b6-f74500da635e', 'Cipher'),
    ('4594e308-40f7-4e91-bc8a-ed44609fd98a', 'Roses and Champagne'),
    ('ea0bda92-9e02-4b46-8910-922b2217351d', 'Soul Eater'),
    ('931febed-aa87-4ad8-a5ca-005110edde50', 'You Should Be The One To Come Kiss Me')
  ) as t(id, title)
  on conflict (id) do nothing;
  perform pg_temp.vol('c80559e2-9b14-4d32-9df4-d2f9384588ce', 1, '9781626920026', 'standard', 'imported');
  perform pg_temp.vol('ea7a0835-fcbd-4588-b77a-804c602baf64', 1, '9781421599113', 'standard', 'imported');
  perform pg_temp.vol('ebf1dfac-8363-4df1-9489-08f392d7ba26', 1, '9780575077393', 'standard', 'imported');
  perform pg_temp.vol('ebf1dfac-8363-4df1-9489-08f392d7ba26', 32, null, 'standard', 'imported');
  perform pg_temp.vol('bb483faf-2185-4c1b-b4b6-f74500da635e', 11, '9781401208127', 'standard', 'inferred');
  perform pg_temp.vol('bb483faf-2185-4c1b-b4b6-f74500da635e', 12, '9781401208134', 'standard', 'imported');
  perform pg_temp.vol('4594e308-40f7-4e91-bc8a-ed44609fd98a', 5, null, 'standard', 'imported');
  perform pg_temp.vol('ea0bda92-9e02-4b46-8910-922b2217351d', 1, '9798897221011', 'perfect', 'imported');

  insert into public.series (id, title_display, title_english)
  values ('f023f3a8-b53b-49ab-973f-b86e6f4837af', 'Samurai Deeper Kyo', 'Samurai Deeper Kyo') on conflict (id) do nothing;
  perform pg_temp.vol('f023f3a8-b53b-49ab-973f-b86e6f4837af', 35, '9780345520265', 'standard', 'imported');
end $$;
