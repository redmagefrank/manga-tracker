-- Series that were in the catalog twice, on Frank's word (Dec 31, 2026): 17 go into the entry that
-- stays, with their readers' marks; 6 that are not a book in English of their own go; and 8 pairs
-- that held each other's books are put right. Each was found by a shared ISBN or name and read by
-- hand. A copy is kept first (admin.merged_series_20261231). Safe to run again.

create temp table dup_merge (n integer, gone uuid, kept uuid, kept_name text);
insert into dup_merge values
  (1, '7d93d605-29aa-48ef-b2fc-e41c9a5e7eb0'::uuid, '2ea7e342-330b-44d4-b1ea-392f302773ab'::uuid, 'Fairy Tail'),
  (2, '528d3145-cd73-479e-a4a4-5659995c3e98'::uuid, '62afe082-74d3-4c4c-bb9d-ac563e9d1ccc'::uuid, 'Shaman King'),
  (3, '669979fb-d803-49a1-a29f-a21e350cbf09'::uuid, 'fde1d43f-5174-420b-82d3-0d74d4e38fc5'::uuid, 'D.Gray-man'),
  (4, '15d11157-9ffd-47e9-b0e0-24cbad366b6a'::uuid, '326fceb5-e6df-479c-9a40-822dedb02533'::uuid, 'Wolf''s Rain'),
  (5, '04671a07-8ec5-45d1-bdeb-cdc67687edba'::uuid, 'b6db08f6-fa5f-49fc-8b35-4a96d1564f8b'::uuid, 'Wind Breaker'),
  (6, '05f12dc3-e12b-42db-aaff-65de05eececa'::uuid, 'f43b485a-fb1f-4f98-94ba-b1997c2a2a8c'::uuid, 'Rozen Maiden'),
  (7, '7894164f-d905-4729-ba03-c6a77b368458'::uuid, 'cca39f05-ed15-41f8-a0a3-7fd283d51c84'::uuid, 'Negima!'),
  (8, 'debb7cc4-805f-49d8-bcae-a5bbaffabffc'::uuid, '7285446d-35ab-496b-8b06-c1bf4f7140e7'::uuid, 'Perfect World'),
  (9, '79a4eb26-d5fb-4210-800a-baeceae7498f'::uuid, 'dee17914-6869-464c-82a8-ef615069ac85'::uuid, 'Adachi to Shimamura'),
  (10, 'f39617d8-3699-40a5-bb87-c0df0c6a70a9'::uuid, 'ca303bc4-89c7-4719-a3a1-5bc0db68768e'::uuid, 'Ai Ore!'),
  (11, 'ab4d15a8-d22d-447f-a62f-a1f2badafff1'::uuid, '61c4fe1b-d581-44a0-ad24-3759256ec839'::uuid, 'Stay By My Side After the Rain'),
  (12, 'c432fdb8-8220-4529-8e06-c4194430e64b'::uuid, '61c4fe1b-d581-44a0-ad24-3759256ec839'::uuid, 'Stay By My Side After the Rain'),
  (13, '491413d4-c784-4791-853a-a14545605d5c'::uuid, 'e41465c7-1a16-402a-b3f7-ef6f620e1055'::uuid, 'Comic Party Wonder Love'),
  (14, 'fadb7d3f-0b9a-4f32-be13-357146bf6a91'::uuid, '62f0641f-23fe-4c75-a3d7-77ebfd6fb9e6'::uuid, 'Selfish Love'),
  (15, 'c1bd6007-aa08-4862-8357-ab0dd1c96cd3'::uuid, 'f28ccdf6-cede-4a07-9182-a80c1b51ab37'::uuid, 'Moan: Junji Ito Story Collection'),
  (16, '503e7b79-5625-4c64-9ebb-c60779825f32'::uuid, '323e83c1-300c-44b4-b45e-7683a5b142f8'::uuid, 'Polar Bear Café'),
  (17, '390653e7-3adf-4ce9-bae2-851ea1dcbd9b'::uuid, 'dff71f02-227a-4326-9765-a24dcf77b012'::uuid, 'The Legend of Kamui');
create temp table dup_removed (gone uuid, instead text);
insert into dup_removed values
  ('26ca91f3-6220-422a-a871-1f8bb71cd301'::uuid, 'Tomie, which has both books'),
  ('55c77bd1-c696-4493-86f5-62a2befe0665'::uuid, 'the Idol Dreams with its 7 books'),
  ('23d42ee7-4b11-4ab1-be9b-8d7584eb0bd0'::uuid, 'the Othello with its 7 books'),
  ('7c31bfa5-a2dd-4d78-8e16-5a6bef6b9bac'::uuid, 'Anti-Magic Academy: The 35th Test Platoon'),
  ('af9b8c51-07b6-42c4-b176-b1651160a714'::uuid, 'APOSIMZ'),
  ('c11084c9-995b-4680-acb2-67e80d20264d'::uuid, 'the Sakuran with its book');
create temp table dup_fixed (id uuid);
insert into dup_fixed values
  ('fc0b01f3-e358-43ce-bd2b-d672bf0d2cc9'::uuid),
  ('e3f284df-370f-46c1-9b72-d3853007e4c2'::uuid),
  ('287bfcd8-7323-4d73-a041-11d89149b59b'::uuid),
  ('5a12d60e-867d-4544-ae36-87ac869e69dc'::uuid),
  ('f017d0f9-2356-4d16-a202-bb7313c0836d'::uuid),
  ('5469d2f7-0f83-4a57-8ae7-199cb3de8d1a'::uuid),
  ('d3800da5-fbaa-4f24-aacd-33de75619ab5'::uuid),
  ('99740938-de33-4427-8168-5b4a0fa8a251'::uuid),
  ('99ce4514-e038-4c41-b865-aea31b71d898'::uuid),
  ('abb7241d-ae9b-4cf2-b655-162fbc77b6ef'::uuid),
  ('e01bf4c5-251b-4307-9c35-ffb3f1eb2274'::uuid);
-- Only where both entries are (an empty database gets nothing).
delete from dup_merge m where not exists (select 1 from public.series s where s.id = m.gone)
  or not exists (select 1 from public.series s where s.id = m.kept);
-- One a reader follows, or marked a book of, since the list was made stays.
delete from dup_removed r where not exists (select 1 from public.series s where s.id = r.gone)
  or exists (select 1 from public.user_series u where u.series_id = r.gone)
  or exists (select 1 from public.user_volumes u join public.volumes v on v.id = u.volume_id where v.series_id = r.gone);

insert into admin.merged_series_20261231 (id, kept_id, series_row, volumes, titles, isbn_checks)
select s.id, (select m.kept from dup_merge m where m.gone = s.id), to_jsonb(s),
  (select jsonb_agg(to_jsonb(v)) from public.volumes v where v.series_id = s.id),
  (select jsonb_agg(to_jsonb(t)) from public.series_titles t where t.series_id = s.id),
  (select jsonb_agg(to_jsonb(c)) from public.isbn_checks c where c.series_id = s.id)
from public.series s
where s.id in (select gone from dup_merge union select kept from dup_merge union select gone from dup_removed union select id from dup_fixed)
on conflict (id) do nothing;

-- 1. The Kamui books move out of the way first: Viz's two are the "Perfect Collection", and
--    volume 1 is Drawn & Quarterly's.
update public.volumes v set edition = 'named:Perfect Collection', source = 'manual', covers_from = null, covers_to = null
where v.series_id in ('dff71f02-227a-4326-9765-a24dcf77b012', '390653e7-3adf-4ce9-bae2-851ea1dcbd9b') and v.edition = 'standard'
  and v.isbn in ('9781569313183', '9781569313237')
  and not exists (select 1 from public.volumes o where o.series_id = v.series_id and o.edition = 'named:Perfect Collection' and o.number = v.number);
update public.isbn_checks set edition = 'named:Perfect Collection', verdict = 'confirmed', checked_by = 'person', checked_at = now()
where series_id = 'dff71f02-227a-4326-9765-a24dcf77b012' and isbn in ('9781569313183', '9781569313237');
-- Ai Ore! 7 and 8 were saved as 4 and 5, in both entries.
update public.volumes v set number = v.number + 3
where v.series_id in ('ca303bc4-89c7-4719-a3a1-5bc0db68768e', 'f39617d8-3699-40a5-bb87-c0df0c6a70a9') and v.edition = 'standard'
  and ((v.number = 4 and v.isbn = '9781421538761') or (v.number = 5 and v.isbn = '9781421541990'))
  and not exists (select 1 from public.volumes o where o.series_id = v.series_id and o.edition = 'standard' and o.number = v.number + 3);

-- 2. The merges: follows, then marks, book by book, then the entry goes.
create temp table dup_name (gone uuid, normalized text);
insert into dup_name values
  ('528d3145-cd73-479e-a4a4-5659995c3e98'::uuid, 'shaman king kanzenban'),
  ('7894164f-d905-4729-ba03-c6a77b368458'::uuid, 'negima'),
  ('f39617d8-3699-40a5-bb87-c0df0c6a70a9'::uuid, 'ai ore'),
  ('f39617d8-3699-40a5-bb87-c0df0c6a70a9'::uuid, 'ai ore danshikou no hime to joshikou no ouji'),
  ('f39617d8-3699-40a5-bb87-c0df0c6a70a9'::uuid, '愛俺 男子校no姫to女子校no王子'),
  ('ab4d15a8-d22d-447f-a62f-a1f2badafff1'::uuid, 'ameagari no bokura ni tsuite'),
  ('ab4d15a8-d22d-447f-a62f-a1f2badafff1'::uuid, '雨上garino僕ranitsuite'),
  ('c432fdb8-8220-4529-8e06-c4194430e64b'::uuid, 'ameagari no bokura ni tsuite sono saki'),
  ('c432fdb8-8220-4529-8e06-c4194430e64b'::uuid, '雨上garino僕ranitsuite sonosaki'),
  ('491413d4-c784-4791-853a-a14545605d5c'::uuid, 'comic party wonder love love'),
  ('491413d4-c784-4791-853a-a14545605d5c'::uuid, 'komikkupaati wandaaraburabu'),
  ('fadb7d3f-0b9a-4f32-be13-357146bf6a91'::uuid, 'kunshusama no koi wa katte'),
  ('c1bd6007-aa08-4862-8357-ab0dd1c96cd3'::uuid, 'moan junji ito story collection'),
  ('c1bd6007-aa08-4862-8357-ab0dd1c96cd3'::uuid, 'the groaning drain'),
  ('503e7b79-5625-4c64-9ebb-c60779825f32'::uuid, 'shirokuma cafe bis'),
  ('503e7b79-5625-4c64-9ebb-c60779825f32'::uuid, 'polar bear cafe bis'),
  ('390653e7-3adf-4ce9-bae2-851ea1dcbd9b'::uuid, 'kamui gaiden'),
  ('390653e7-3adf-4ce9-bae2-851ea1dcbd9b'::uuid, 'kamui外伝');
do $$
declare
  m record;
  src record;
  to_id uuid;
begin
  for m in select * from dup_merge order by n loop
    insert into public.user_series (user_id, series_id, reading_status, read_source, read_url, current_chapter, collects_physical,
      alerts_enabled, notes, added_at, alerts_baselined_at, wishlist, alerts_chosen)
    select user_id, m.kept, reading_status, read_source, read_url, current_chapter, collects_physical,
      alerts_enabled, notes, added_at, alerts_baselined_at, wishlist, alerts_chosen
    from public.user_series where series_id = m.gone
    on conflict (user_id, series_id) do nothing;

    for src in select v.* from public.volumes v where v.series_id = m.gone order by v.edition, v.number loop
      -- The same book: by its ISBN, else by its number.
      select v.id into to_id from public.volumes v
      where v.series_id = m.kept and (v.isbn = src.isbn or (v.edition = src.edition and v.number = src.number))
      order by (v.isbn = src.isbn) desc nulls last limit 1;
      if to_id is null then
        -- A book the kept entry lacks moves as it is. An empty number only if a reader marked it.
        if src.isbn is not null or exists (select 1 from public.user_volumes u where u.volume_id = src.id) then
          update public.volumes set series_id = m.kept where id = src.id;
        end if;
        continue;
      end if;
      insert into public.user_volumes (user_id, volume_id, owned, read, wishlist, preordered)
      select user_id, to_id, owned, read, wishlist, preordered from public.user_volumes where volume_id = src.id
      on conflict (user_id, volume_id) do update
      set owned = public.user_volumes.owned or excluded.owned, read = public.user_volumes.read or excluded.read,
          wishlist = public.user_volumes.wishlist or excluded.wishlist, preordered = public.user_volumes.preordered or excluded.preordered;
      update public.volume_printings set volume_id = to_id where volume_id = src.id;
      -- Negima!'s other ISBNs are earlier and later printings of the same volumes (Tanoshimi in the
      -- UK, Kodansha's reprints), kept as such.
      if m.kept = 'cca39f05-ed15-41f8-a0a3-7fd283d51c84' and src.isbn is not null
        and not exists (select 1 from public.volumes v where v.series_id = m.kept and v.isbn = src.isbn) then
        insert into public.volume_printings (volume_id, isbn, release_date, date_approximate)
        values (to_id, src.isbn, src.release_date, coalesce(src.date_approximate, false))
        on conflict (isbn) do nothing;
      end if;
    end loop;

    insert into public.series_titles (series_id, title, normalized, lang)
    select m.kept, t.title, t.normalized, 'synonym' from public.series_titles t join dup_name d on d.gone = t.series_id and d.normalized = t.normalized
    where t.series_id = m.gone
    on conflict (series_id, normalized) do nothing;
    update public.bug_reports set series_id = m.kept where series_id = m.gone;
  end loop;
end;
$$;

-- 3. So the catalog fill doesn't add them again: neither their AniList entry nor their
--    MangaUpdates one is waiting to be added any more.
create temp table dup_gone as
select m.gone, m.kept, 'in the catalogue as ' || m.kept_name as note, s.anilist_id
from dup_merge m join public.series s on s.id = m.gone
union all
select r.gone, null, 'removed: in the catalogue as ' || r.instead, s.anilist_id
from dup_removed r join public.series s on s.id = r.gone;
update public.title_index t set english_print = false from dup_gone g where t.anilist_id = g.anilist_id;
update public.english_index e set print = false, anilist_id = null, series_id = g.kept, added_at = coalesce(e.added_at, now()), add_note = g.note
from dup_gone g where e.anilist_id = g.anilist_id;
update public.english_index e set series_id = g.kept, add_note = g.note
from dup_gone g where e.series_id = g.gone;

delete from public.series s using dup_gone g where s.id = g.gone;

-- 4. Books that were in the wrong entry. Barefoot Waltz is Takumi-kun 2; the other wrong ones are
--    in the right entry already.
delete from public.volumes v
where v.series_id = '99ce4514-e038-4c41-b865-aea31b71d898' and v.edition = 'standard' and v.number = 2 and v.isbn is null
  and exists (select 1 from public.volumes b where b.series_id = '99740938-de33-4427-8168-5b4a0fa8a251' and b.isbn = '9781427804334')
  and not exists (select 1 from public.user_volumes u where u.volume_id = v.id);
update public.volumes v set series_id = '99ce4514-e038-4c41-b865-aea31b71d898', number = 2, source = 'manual'
where v.series_id = '99740938-de33-4427-8168-5b4a0fa8a251' and v.isbn = '9781427804334'
  and exists (select 1 from public.series s where s.id = '99ce4514-e038-4c41-b865-aea31b71d898')
  and not exists (select 1 from public.volumes o where o.series_id = '99ce4514-e038-4c41-b865-aea31b71d898' and o.edition = 'standard' and o.number = 2);

create temp table dup_wrong (series_id uuid, isbn text);
insert into dup_wrong values
  ('287bfcd8-7323-4d73-a041-11d89149b59b'::uuid, '9781638380801'),
  ('e3f284df-370f-46c1-9b72-d3853007e4c2'::uuid, '9781427877284'),
  ('e3f284df-370f-46c1-9b72-d3853007e4c2'::uuid, '9781427878212'),
  ('e3f284df-370f-46c1-9b72-d3853007e4c2'::uuid, '9781427878274'),
  ('5469d2f7-0f83-4a57-8ae7-199cb3de8d1a'::uuid, '9781632360861'),
  ('d3800da5-fbaa-4f24-aacd-33de75619ab5'::uuid, '9781975393489'),
  ('99740938-de33-4427-8168-5b4a0fa8a251'::uuid, '9781427804334');
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, checked_by, rules)
select w.series_id, w.isbn, 'standard', coalesce((select v.number from public.volumes v where v.series_id = w.series_id and v.isbn = w.isbn limit 1), 1), 'refused', 'person', 2
from dup_wrong w join public.series s on s.id = w.series_id
on conflict (series_id, isbn) do update set verdict = 'refused', why = null, checked_by = 'person', checked_at = now();
update public.volumes v set isbn = null, cover_url = null, cover_path = null
from dup_wrong w where v.series_id = w.series_id and v.isbn = w.isbn;

-- The Curtain Rises is one collected book; its singles are Kageki Shojo!!'s. Kept as a list of
-- ISBNs, so nothing is looked up for it.
delete from public.volumes v
where v.series_id = 'fc0b01f3-e358-43ce-bd2b-d672bf0d2cc9' and v.edition = 'standard'
  and not exists (select 1 from public.user_volumes u where u.volume_id = v.id);
update public.series set format = 'ISBN_LIST', volumes_synced_at = now() where id = 'fc0b01f3-e358-43ce-bd2b-d672bf0d2cc9';

-- 5. The books each entry has in English, under the number on the US cover.
create temp table dup_book (series_id uuid, number integer, isbn text, release_date date);
insert into dup_book values
  ('ca303bc4-89c7-4719-a3a1-5bc0db68768e'::uuid, 1, '9781421538389', '2011-05-03'::date),
  ('ca303bc4-89c7-4719-a3a1-5bc0db68768e'::uuid, 2, '9781421538396', '2011-08-02'::date),
  ('ca303bc4-89c7-4719-a3a1-5bc0db68768e'::uuid, 3, '9781421538402', '2011-11-01'::date),
  ('ca303bc4-89c7-4719-a3a1-5bc0db68768e'::uuid, 4, '9781421538730', '2012-02-07'::date),
  ('ca303bc4-89c7-4719-a3a1-5bc0db68768e'::uuid, 5, '9781421538747', '2012-05-01'::date),
  ('ca303bc4-89c7-4719-a3a1-5bc0db68768e'::uuid, 6, '9781421538754', '2012-08-07'::date),
  ('ca303bc4-89c7-4719-a3a1-5bc0db68768e'::uuid, 7, '9781421538761', '2012-11-06'::date),
  ('ca303bc4-89c7-4719-a3a1-5bc0db68768e'::uuid, 8, '9781421541990', '2013-02-05'::date),
  ('e41465c7-1a16-402a-b3f7-ef6f620e1055'::uuid, 2, '9781427880697', '2025-03-18'::date),
  ('dff71f02-227a-4326-9765-a24dcf77b012'::uuid, 1, '9781770467293', null::date),
  ('e3f284df-370f-46c1-9b72-d3853007e4c2'::uuid, 1, '9781427881373', null::date),
  ('f017d0f9-2356-4d16-a202-bb7313c0836d'::uuid, 1, '9780974596167', null::date),
  ('5469d2f7-0f83-4a57-8ae7-199cb3de8d1a'::uuid, 1, '9781941220931', '2015-10-20'::date),
  ('d3800da5-fbaa-4f24-aacd-33de75619ab5'::uuid, 1, '9781975384272', '2019-07-30'::date),
  ('abb7241d-ae9b-4cf2-b655-162fbc77b6ef'::uuid, 1, '9781569708002', null::date);
insert into public.volumes (series_id, number, edition, isbn, release_date, source)
select b.series_id, b.number, 'standard', b.isbn, b.release_date, 'manual'
from dup_book b join public.series s on s.id = b.series_id
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn, release_date = coalesce(excluded.release_date, case when public.volumes.isbn = excluded.isbn then public.volumes.release_date end),
    date_approximate = case when excluded.release_date is not null then false else public.volumes.date_approximate end, source = 'manual';
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, checked_by, rules)
select v.series_id, v.isbn, v.edition, v.number, 'confirmed', 'person', 2
from public.volumes v
where v.isbn in (select isbn from dup_book) and v.series_id in (select series_id from dup_book)
   or (v.series_id = '99ce4514-e038-4c41-b865-aea31b71d898' and v.isbn = '9781427804334')
   or (v.series_id = '5a12d60e-867d-4544-ae36-87ac869e69dc' and v.isbn = '9781638380801')
   or (v.series_id = 'f28ccdf6-cede-4a07-9182-a80c1b51ab37' and v.isbn = '9781974754663')
on conflict (series_id, isbn) do update
set verdict = 'confirmed', why = null, checked_by = 'person', edition = excluded.edition, number = excluded.number, checked_at = now();

-- 6. Where each line ends, and the empty numbers past it. Ever After lost its only book.
create temp table dup_end (series_id uuid, last integer);
insert into dup_end values
  ('ca303bc4-89c7-4719-a3a1-5bc0db68768e'::uuid, 8),
  ('e3f284df-370f-46c1-9b72-d3853007e4c2'::uuid, 1),
  ('f017d0f9-2356-4d16-a202-bb7313c0836d'::uuid, 1),
  ('d3800da5-fbaa-4f24-aacd-33de75619ab5'::uuid, 2);
update public.series s set line_ends = array_append(s.line_ends, 'standard:' || e.last)
from dup_end e where s.id = e.series_id and not ('standard:' || e.last) = any (s.line_ends);
delete from public.volumes v
where v.edition = 'standard' and v.isbn is null
  and (exists (select 1 from dup_end e where e.series_id = v.series_id and v.number > e.last) or v.series_id = '287bfcd8-7323-4d73-a041-11d89149b59b')
  and not exists (select 1 from public.user_volumes u where u.volume_id = v.id);

-- 7. The names on the US covers.
create temp table dup_rename (id uuid, title text, normalized text);
insert into dup_rename values
  ('ca303bc4-89c7-4719-a3a1-5bc0db68768e'::uuid, 'Ai Ore!', 'ai ore'),
  ('f28ccdf6-cede-4a07-9182-a80c1b51ab37'::uuid, 'Moan: Junji Ito Story Collection', 'moan junji ito story collection'),
  ('5a12d60e-867d-4544-ae36-87ac869e69dc'::uuid, 'Ever After', 'ever after'),
  ('abb7241d-ae9b-4cf2-b655-162fbc77b6ef'::uuid, 'Today''s Ulterior Motives', 'todays ulterior motives'),
  ('e01bf4c5-251b-4307-9c35-ffb3f1eb2274'::uuid, 'Tomorrow''s Ulterior Motives', 'tomorrows ulterior motives');
update public.series s set title_display = r.title, title_english = r.title from dup_rename r
where s.id = r.id and (s.title_display, s.title_english) is distinct from (r.title, r.title);
insert into public.series_titles (series_id, title, normalized, lang)
select r.id, r.title, r.normalized, 'en' from dup_rename r join public.series s on s.id = r.id
on conflict (series_id, normalized) do nothing;
-- Today's no longer answers to Tomorrow's name, which is the other entry's.
delete from public.series_titles where series_id = 'abb7241d-ae9b-4cf2-b655-162fbc77b6ef'
  and (normalized = 'tomorrows ulterior motives' or normalized like 'todays ulterior motives tomorrows%' or normalized like 'ashita mo dokokade%');

drop table dup_merge, dup_removed, dup_fixed, dup_name, dup_gone, dup_wrong, dup_book, dup_end, dup_rename;
