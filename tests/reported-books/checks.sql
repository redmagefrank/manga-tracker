-- Checks that every reported book's fix still holds after all database changes have run
-- (twice: so a later change can't undo an earlier fix, and each change is safe to run again).
-- Lists every book that went backwards, then fails.

create temp table failures (book text, problem text);

-- The volume's ISBN and, when given, its cover link, entered by hand.
create or replace function pg_temp.expect(title text, n int, isbn text, cover text = null,
  edition text = 'standard') returns void language plpgsql as $$
declare v record;
begin
  select v2.* into v from public.volumes v2 join public.series s on s.id = v2.series_id
  where s.title_display = title and v2.number = n and v2.edition = expect.edition;
  if not found then
    insert into failures values (format('%s %s %s', title, edition, n), 'missing');
    return;
  end if;
  if v.isbn is distinct from expect.isbn then
    insert into failures values (format('%s %s %s', title, edition, n), format('ISBN %s, should be %s', coalesce(v.isbn, 'none'), expect.isbn));
  end if;
  if cover is not null and v.cover_url is distinct from cover then
    insert into failures values (format('%s %s %s', title, edition, n), format('cover link %s, should be %s', coalesce(v.cover_url, 'none'), cover));
  end if;
  if v.source <> 'manual' then
    insert into failures values (format('%s %s %s', title, edition, n), 'not marked as entered by hand, so a refresh could change it');
  end if;
end $$;

-- Which volume numbers an edition of a series has, and (for collected books) their ranges.
create or replace function pg_temp.expect_numbers(title text, edition text, want int[]) returns void
language plpgsql as $$
declare got int[];
begin
  select coalesce(array_agg(v.number order by v.number), '{}') into got
  from public.volumes v join public.series s on s.id = v.series_id
  where s.title_display = title and v.edition = expect_numbers.edition;
  if got is distinct from want then
    insert into failures values (format('%s (%s)', title, edition), format('volumes %s, should be %s', got, want));
  end if;
end $$;

create or replace function pg_temp.expect_ranges(title text, edition text) returns void
language plpgsql as $$
declare bad text;
begin
  select string_agg(format('%s: %s-%s', v.number, v.covers_from, v.covers_to), ', ') into bad
  from public.volumes v join public.series s on s.id = v.series_id
  where s.title_display = title and v.edition = expect_ranges.edition
    and (v.covers_from is null or v.covers_to is null or v.covers_to < v.covers_from);
  if bad is not null then
    insert into failures values (format('%s (%s)', title, edition), 'books without the volumes they hold: ' || bad);
  end if;
end $$;

create or replace function pg_temp.expect_range(title text, edition text, n int, first int, last int)
returns void language plpgsql as $$
begin
  if not exists (select 1 from public.volumes v join public.series s on s.id = v.series_id
    where s.title_display = title and v.edition = expect_range.edition and v.number = n
      and v.covers_from = first and v.covers_to = last) then
    insert into failures values (format('%s %s %s', title, edition, n), format('should hold vols. %s-%s', first, last));
  end if;
end $$;

select pg_temp.expect('Bleach', 48, '9781421543017', 'https://images.penguinrandomhouse.com/cover/9781421543017');
select pg_temp.expect('Bleach', 49, '9781421543024', 'https://images.penguinrandomhouse.com/cover/9781421543024');
select pg_temp.expect('Bleach', 56, '9781421554761', 'https://images.penguinrandomhouse.com/cover/9781421554761');
select pg_temp.expect_numbers('Bleach', 'omnibus', array(select generate_series(1, 25)));
select pg_temp.expect_ranges('Bleach', 'omnibus');
select pg_temp.expect_range('Bleach', 'omnibus', 25, 73, 74);
select pg_temp.expect('Bleach', 1, '9781974735983', null, 'special');
select pg_temp.expect_range('Bleach', 'special', 1, 1, 1);

select pg_temp.expect('Bleach', 1, '9781421525761', null, 'collector');
select pg_temp.expect_range('Bleach', 'collector', 1, 1, 1);

select pg_temp.expect_numbers('All You Need Is Kill', 'standard', '{}');
select pg_temp.expect('All You Need Is Kill', 1, '9781421576015', null, 'omnibus');
select pg_temp.expect_range('All You Need Is Kill', 'omnibus', 1, 1, 2);
do $$ begin
  if not exists (select 1 from public.series where title_display = 'All You Need Is Kill' and format = 'ISBN_LIST') then
    insert into failures values ('All You Need Is Kill', 'not kept as entered, so a refresh would list the two Japanese volumes again');
  end if;
end $$;

-- Beck: Kodansha's 2-in-1 omnibuses only, no singles (Dec 16).
select pg_temp.expect_numbers('Beck: Mongolian Chop Squad', 'standard', '{}');
select pg_temp.expect_numbers('Beck: Mongolian Chop Squad', 'omnibus', '{1,2,3,4}');
select pg_temp.expect('Beck: Mongolian Chop Squad', 1, '9798888778470', edition => 'omnibus');
select pg_temp.expect('Beck: Mongolian Chop Squad', 4, '9798888778777', edition => 'omnibus');

select pg_temp.expect('Barrage', 1, '9781421552750');
select pg_temp.expect('Barrage', 2, '9781421555713');

select pg_temp.expect_numbers('Naruto', 'omnibus', array(select generate_series(1, 24)));
select pg_temp.expect_ranges('Naruto', 'omnibus');
select pg_temp.expect_range('Naruto', 'omnibus', 24, 70, 72);

select pg_temp.expect('+Anima', 1, '9781598163476');
select pg_temp.expect('+Anima', 2, '9781598163483');
select pg_temp.expect('+Anima', 3, '9781598163490');

select pg_temp.expect('Demon Slayer: Kimetsu no Yaiba', 5, '9781974700561', 'https://images.penguinrandomhouse.com/cover/9781974700561');

select pg_temp.expect('Sgt. Frog', 14, '9781427804600', 'https://books.google.com/books/content?vid=ISBN9781427804600&printsec=frontcover&img=1&zoom=1&fife=w800');
select pg_temp.expect('Sgt. Frog', 21, '9781427833358', 'https://books.google.com/books/content?vid=ISBN9781427833358&printsec=frontcover&img=1&zoom=1&fife=w800');

select pg_temp.expect('The Legend of Zelda: Majora''s Mask', 1, '9781421523293', 'https://m.media-amazon.com/images/P/1421523299.01._SCRMZZZZZZ_SX900_.jpg');
select pg_temp.expect('The Legend of Zelda: The Minish Cap', 1, '9781421523347');
select pg_temp.expect('The Legend of Zelda: Oracle of Ages', 1, '9781421523316');
select pg_temp.expect('The Legend of Zelda: Four Swords', 2, '9781421523330');
do $$ begin
  if not exists (select 1 from public.volumes v join public.series s on s.id = v.series_id
    where s.title_display like '%Legendary Edition' and v.isbn = '9781421589640' and v.source = 'catalog') then
    insert into failures values ('Majora''s Mask / A Link to the Past Legendary Edition', 'changed by a fix meant for another book');
  end if;
end $$;

select pg_temp.expect_numbers('Karneval', 'standard', '{}');
select pg_temp.expect_numbers('Karneval', 'omnibus', array(select generate_series(1, 14)));
select pg_temp.expect_range('Karneval', 'omnibus', 14, 27, 28);

select pg_temp.expect('Othello', 4, '9780345480002');
select pg_temp.expect('Othello', 6, '9780345484383');
select pg_temp.expect('Othello', 7, '9780345484390');
select pg_temp.expect('Tokyo Mew Mew', 4, '9781591822394');
select pg_temp.expect_range('Tokyo Mew Mew', 'omnibus', 3, 5, 7);
do $$ begin
  if not exists (select 1 from public.volumes v join public.series s on s.id = v.series_id
    where s.title_display = 'Tokyo Mew Mew a la Mode' and v.isbn = '9781591828983' and v.source = 'catalog') then
    insert into failures values ('Tokyo Mew Mew a la Mode', 'changed by a fix meant for Tokyo Mew Mew');
  end if;
end $$;

select pg_temp.expect('Guru Guru Pon-chan', 6, '9780345481436');
select pg_temp.expect('Guru Guru Pon-chan', 9, '9780345481467');
select pg_temp.expect('Goong', 26, '9780316282550');

select pg_temp.expect_numbers('Demon Sacred', 'standard', '{1,2,3,4}');

select pg_temp.expect_numbers('You Were Experienced, I Was Not: Our Dating Story', 'standard', array(select generate_series(1, 9)));
select pg_temp.expect('You Were Experienced, I Was Not: Our Dating Story', 1, '9781804912591');
select pg_temp.expect('You Were Experienced, I Was Not: Our Dating Story', 9, '9781804914755');

select pg_temp.expect('Perfect World', 1, '9781632368119');
select pg_temp.expect('Perfect World', 12, '9781646514045');
select pg_temp.expect('Roses and Champagne', 1, '9798893738162');
select pg_temp.expect('Death Note Short Stories', 1, '9781974730735');
select pg_temp.expect_numbers('Death Note Short Stories', 'standard', '{1}');
select pg_temp.expect_numbers('The Cain Saga', 'standard', '{1,2,3,4,5}');
select pg_temp.expect_numbers('Death Note', 'black', '{1,2,3,4,5,6}');
select pg_temp.expect_ranges('Death Note', 'black');
select pg_temp.expect('Death Note', 6, '9781421539690', edition => 'black');
select pg_temp.expect('Death Note', 1, '9781421597713', edition => 'allinone');
select pg_temp.expect('Death Note', 1, '9781974742790', edition => 'special');
select pg_temp.expect_numbers('Death Note', 'standard', '{1,12}');
do $$ begin
  if exists (select 1 from public.series where title_display = 'Bleach Short Story Edition') then
    insert into failures values ('Bleach Short Story Edition', 'still in the app (digital only in English)');
  end if;
end $$;
do $$
begin
  if not exists (select 1 from public.volumes v join public.series s on s.id = v.series_id
    where s.title_display = 'Bleach' and v.number = 1 and v.isbn = '9781591164418') then
    insert into failures values ('Bleach 1', 'removed by the Short Story Edition fix');
  end if;
end $$;

select pg_temp.expect_numbers('Fairy Tail: City Hero', 'standard', '{}');
-- Digital only (Dec 21): printed books only.
do $$ begin
  if exists (select 1 from public.series where title_display in
      ('DAYS', 'Fairy Tail: City Hero', 'The Slime Diaries: That Time I Got Reincarnated as a Slime')) then
    insert into failures values ('DAYS / City Hero / Slime Diaries', 'still in the app (digital only in English)');
  end if;
end $$;
select pg_temp.expect_numbers('Yozakura Quartet', 'standard', '{5}');
select pg_temp.expect_numbers('ALIVE: The Final Evolution', 'standard', '{8}');
select pg_temp.expect_numbers('The Drops of God', 'standard', '{}');
do $$ begin
  if not exists (select 1 from public.series where title_display = 'Fairy Tail'
                 and line_ends = array['omnibus:3', 'named:Master''s Edition:5']) then
    insert into failures values ('Fairy Tail', 'omnibus and Master''s Edition lines not marked as ended');
  end if;
end $$;
do $$ begin
  if not exists (select 1 from public.series where title_display = 'Demon Sacred'
                 and 'standard:4' = any(line_ends)) then
    insert into failures values ('Demon Sacred', 'line not marked as ended at vol. 4, so the sync adds 5 and 6 back');
  end if;
end $$;
select pg_temp.expect('Tail of the Moon: The Other Hanzo(u)', 1, '9781421530536');
select pg_temp.expect_numbers('Fairy Tail', 'standard', '{1}');
select pg_temp.expect('Higurashi WHEN THEY CRY: Abducted by Demons Arc', 1, '9780759529830');
select pg_temp.expect('Higurashi WHEN THEY CRY: Abducted by Demons Arc', 2, '9780759529847');
select pg_temp.expect_numbers('Higurashi WHEN THEY CRY: Abducted by Demons Arc', 'standard', '{1,2}');
select pg_temp.expect_numbers('Higurashi WHEN THEY CRY: Abducted by Demons Arc', 'omnibus', '{}');
select pg_temp.expect('Higurashi WHEN THEY CRY: Cotton Drifting Arc', 1, '9780759529854');
select pg_temp.expect('Higurashi WHEN THEY CRY: Cotton Drifting Arc', 2, '9780759529861');
select pg_temp.expect_numbers('Higurashi WHEN THEY CRY: Cotton Drifting Arc', 'standard', '{1,2}');
select pg_temp.expect_numbers('Higurashi WHEN THEY CRY: Cotton Drifting Arc', 'omnibus', '{}');

do $$
begin
  if exists (select 1 from public.series where title_display = 'Don''t Be Cruel : 2-In-1 Edition') then
    insert into failures values ('Don''t Be Cruel : 2-In-1 Edition', 'still a separate entry');
  end if;
  if not exists (select 1 from public.series where title_display = 'Don''t Be Cruel') then
    insert into failures values ('Don''t Be Cruel', 'main entry removed');
  end if;
end $$;

select pg_temp.expect_numbers('Negima! Magister Negi Magi', 'named:Negima Magister Negi Magi Omnibus', '{}');
select pg_temp.expect('Negima! Magister Negi Magi', 1, '9780307291103', null, 'omnibus');
select pg_temp.expect('Classmates', 1, '9781642750669');
select pg_temp.expect('Classmates', 5, '9781648276545');
select pg_temp.expect('Classmates', 6, '9781685793234');
select pg_temp.expect('Classmates', 7, '9798893739732');
select pg_temp.expect_numbers('Classmates', 'standard', '{1,2,3,4,5,6,7}');
select pg_temp.expect_numbers('Classmates', 'omnibus', '{}');

select pg_temp.expect_numbers('Goong - The Royal Palace', 'standard', '{1,3,4,5,7,8,18}');
select pg_temp.expect_numbers('The Mythical Detective Loki Ragnarok', 'standard', '{3,4}');
select pg_temp.expect('The Mythical Detective Loki Ragnarok', 3, '9781413903201');
do $$ begin
  if exists (select 1 from public.series where title_display = 'Goong - The Royal Palace' and not 'standard:18' = any(line_ends))
     or exists (select 1 from public.series where title_display = 'The Mythical Detective Loki Ragnarok' and not 'standard:4' = any(line_ends)) then
    insert into failures values ('Goong / Loki Ragnarok', 'line not marked as ended, so the sync adds the later volumes back');
  end if;
end $$;
select pg_temp.expect('Cardcaptor Sakura', 1, '9781892213365');
select pg_temp.expect('Cardcaptor Sakura', 1, '9781595825223', null, 'omnibus');
select pg_temp.expect('Vampire Knight', 1, '9781421508221');
select pg_temp.expect('I''m No Angel', 1, '9781974757855');
select pg_temp.expect('Josee, the Tiger and the Fish', 1, '9781975341732', null, 'omnibus');
select pg_temp.expect_range('Vinland Saga', 'deluxe', 1, 1, 3);
select pg_temp.expect_range('Vinland Saga', 'deluxe', 9, 25, 27);

select pg_temp.expect('Sleepy Princess in the Demon Castle', 2, '9781974700196');
select pg_temp.expect('Haruka: Beyond the Stream of Time', 5, '9781421524863');
select pg_temp.expect('Haruka: Beyond the Stream of Time', 6, '9781421524870');
select pg_temp.expect('Arifureta: From Commonplace to World''s Strongest', 11, '9798888430286');

select pg_temp.expect('Alice in the Country of Hearts: The Mad Hatter''s Late Night Tea Party', 1, '9781937867782');
select pg_temp.expect('Alice in the Country of Hearts: The Mad Hatter''s Late Night Tea Party', 2, '9781626920026');
select pg_temp.expect('Kenka Bancho Otome: Love''s Battle Royale', 1, '9781421599106');
select pg_temp.expect('Kenka Bancho Otome: Love''s Battle Royale', 2, '9781421599113');
select pg_temp.expect('Detective Conan', 1, '9781591163275');
select pg_temp.expect('Detective Conan', 32, '9781421522005');
select pg_temp.expect_numbers('Cipher', 'standard', '{11}');
select pg_temp.expect('Roses and Champagne', 3, '9798893738186');
do $$ begin
  if exists (select 1 from public.volumes v join public.series s on s.id = v.series_id
             where s.title_display = 'Roses and Champagne' and v.number = 5 and v.isbn is null) then
    insert into failures values ('Roses and Champagne 5', 'out only as an ebook, but listed again');
  end if;
end $$;
select pg_temp.expect('Soul Eater', 1, '9781646090013', null, 'perfect');
select pg_temp.expect_numbers('Soul Eater', 'perfect', '{1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17}');
select pg_temp.expect('Can You Kiss Me First?', 1, '9798898630652');

select pg_temp.expect('Samurai Deeper Kyo', 1, '9780345520265', null, 'omnibus');
select pg_temp.expect_range('Samurai Deeper Kyo', 'omnibus', 1, 35, 36);
select pg_temp.expect_range('Samurai Deeper Kyo', 'omnibus', 2, 37, 38);

do $$
declare n int; msg text;
begin
  select count(*), string_agg(format('  %s: %s', book, problem), E'\n' order by book) into n, msg from failures;
  if n > 0 then
    raise exception E'% reported book fix(es) went backwards:\n%', n, msg;
  end if;
  raise notice 'All reported book fixes hold.';
end $$;
