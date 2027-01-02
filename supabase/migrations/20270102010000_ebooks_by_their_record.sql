-- Ebooks saved as the printed book, found on Jan 2, 2027 by asking Open Library about all 28,824 saved ISBNs.
-- Their records say "eBook"; from now on the check before saving reads that. Safe to run more than once.

-- 1. The ebooks Open Library lists for Denpa and ComicsOne. 9781588990198 (Mourning of Autumn Rain) has no record,
-- but every 2001-02 book numbered around it is an ebook.
insert into public.ebook_isbns (isbn) values
  ('9781588990013'), ('9781588990037'), ('9781588990051'), ('9781588990075'), ('9781588990099'), ('9781588990112'),
  ('9781588990136'), ('9781588990167'), ('9781588990198'), ('9781588990211'), ('9781588990266'), ('9781588990280'),
  ('9781588990310'), ('9781588990365'), ('9781588990488'), ('9781588990556'), ('9781588990563'), ('9781588990594'),
  ('9781634421225'), ('9781634428132'), ('9781634428149'), ('9781634428378'), ('9781634428736'), ('9781634429016'),
  ('9781634429030'), ('9781634429054'), ('9781634429078'), ('9781634429092'), ('9781634429115'), ('9781634429139'),
  ('9781634429153'), ('9781634429177'), ('9781634429375'), ('9781634429399'), ('9781634429511'), ('9781634429559'),
  ('9781634429733'), ('9781634429917')
on conflict do nothing;

-- 2. Denpa's paperbacks in place of the ebooks, on the same rows, so marks stay.
drop table if exists paperbacks;
create temp table paperbacks (series_id uuid, number int, wrong text, isbn text, released date);
insert into paperbacks values
  ('cd5a1cc9-01e3-4286-810a-5fd02d6d41cd', 8, '9781634429153', '9781634429146', '2021-12-21'),
  ('cd5a1cc9-01e3-4286-810a-5fd02d6d41cd', 9, '9781634429177', '9781634429160', '2023-03-02'),
  ('d10b3b23-470c-40cc-94a7-9627a7399ae9', 2, '9781634429399', '9781634429382', '2019-07-02'),
  ('d10b3b23-470c-40cc-94a7-9627a7399ae9', 4, '9781634429559', '9781634429542', '2022-08-02'),
  ('fa6a82eb-4d6f-489b-8373-8507bbaf8d64', 1, '9781634429733', '9781634429726', '2023-08-01'); -- Inside Mari 8, Inside Mari 9, Today's Menu for the Emiya Family 2, Today's Menu for the Emiya Family 4, Fate/Grand Order: Chaldea Scrapbook
update public.volumes v
set isbn = p.isbn, release_date = p.released, date_approximate = false,
    cover_url = null, cover_path = null, cover_link = null, cover_copy = null, cover_copy_bytes = null, cover_checked_at = null
from paperbacks p
where v.series_id = p.series_id and v.edition = 'standard' and v.number = p.number and v.isbn = p.wrong
  and not exists (select 1 from public.volumes o where o.isbn = p.isbn);
drop table paperbacks;

-- 3. The ISBN of an ebook on a volume that has no known paperback.
update public.volumes set isbn = null, source = 'inferred',
    cover_url = null, cover_path = null, cover_link = null, cover_copy = null, cover_copy_bytes = null, cover_checked_at = null
where isbn = '9781588990198' and source is distinct from 'manual';

-- 4. ComicsOne's series sold only as ebooks: out, and kept from being added again. One somebody follows or has marked stays.
drop table if exists ebook_only;
create temp table ebook_only as
select s.id, s.anilist_id, coalesce(s.mangaupdates_id, e.mu_id) as mu_id
from public.series s left join public.english_index e on e.anilist_id = s.anilist_id
where s.id in ( -- Loan Wolf, Electric Man Arrow, Yancha Boogie, Pachinker Atsushi, Devil in the Water, Hamster Club, Lucky Star (KOOHARA Shiomi), Nurse Call, Standard Blue, Jesus, Genwaku no Matenrou (Urban Mirage)
  '76d110e6-7eca-429a-a196-9ad729549ff1',
  '50c72a6e-1516-4ff2-9d15-e9174d8bf3c1',
  '076dc3ae-8a42-4f5c-b548-7c437f418d1e',
  '6550efa3-3f4e-44d7-969f-5664738fd01c',
  '28ee076f-b159-4c79-87c6-b079f2d0e9eb',
  'e578ccdd-a129-4ec8-af10-345e9e1baf9e',
  '7e90779a-f2ce-468b-8ce7-f6bece8c2664',
  '10671d0b-c2a4-4494-87cd-c54f064b4806',
  '27505fc5-d91f-48ba-a6bc-a0c7b0d7ad34',
  'f3bb8df2-fe7e-492f-a743-284fb613dd5f',
  '7b96093a-c6d7-4253-a95f-abf4eba8073f' )
  and not exists (select 1 from public.user_series u where u.series_id = s.id)
  and not exists (select 1 from public.user_volumes u join public.volumes v on v.id = u.volume_id where v.series_id = s.id);
update public.title_index t set english_print = false from ebook_only g where t.anilist_id = g.anilist_id;
update public.english_index e set print = false, print_proof = null, anilist_id = null, series_id = null, held = 'only sold as an ebook',
  matched_at = coalesce(e.matched_at, now()), added_at = coalesce(e.added_at, now()), add_note = 'removed: only sold as an ebook'
from ebook_only g where e.anilist_id = g.anilist_id or e.mu_id = g.mu_id or e.series_id = g.id;
delete from public.series s using ebook_only g where s.id = g.id;
drop table ebook_only;

-- 5. Yen Press's own page says Dimension W 8 is the paperback; its Open Library record calls it an ebook.
update public.isbn_checks set verdict = 'confirmed', why = null, checked_by = 'person', checked_at = now()
where isbn = '9780316397841' and number = 8;
