-- In 2010 TOKYOPOP gave its back catalogue a second set of numbers, two per book, for ebooks and later
-- reissues: 9781427819000 to 9781427825199. Open Library lists about 200 of them as ebooks, and the
-- paperbacks they belong to have older numbers. ISBNdb gave three of them as the paperback's
-- (Faeries' Landing 3, 9 and 10), so none is taken for a volume any more. Two series first printed then
-- (Skyblue Shore, The Secret Notes of Lady Kanoko) have paperbacks at 9781427820051 to 9781427820199.
-- Dark Metro, Gothic Sports and ShutterBox have theirs at 97814278285 to 89 and 978142783011 to 14.
-- Safe to run more than once.
create or replace function public.is_ebook_isbn(p_isbn text) returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce(p_isbn ~ '^978(168233|164212|164659)', false)
      or coalesce(p_isbn ~ '^97814278(19|2[0-4]|25[01]|28[5-9]|301[1-4])' and p_isbn !~ '^9781427820(0[5-9]|1)', false)
      or exists (select 1 from public.ebook_isbns e where e.isbn = p_isbn)
      or exists (select 1 from public.yen_titles y where y.isbn = p_isbn and y.kind = 'novel');
$$;
revoke all on function public.is_ebook_isbn(text) from public, anon, authenticated;

-- Faeries' Landing's first printings, from Open Library's records of the paperbacks.
drop table if exists faeries;
create temp table faeries (number int, isbn text, released date);
insert into faeries values
  (1, '9781591826095', '2004-01-06'), (2, '9781591826101', '2004-03-09'), (3, '9781591826118', '2004-05-04'),
  (4, '9781591826125', '2004-07-06'), (5, '9781591826132', '2004-09-07'), (6, '9781591826149', '2004-11-02'),
  (7, '9781595323958', '2005-01-11'), (8, '9781595323965', '2005-03-08'), (9, '9781595323972', '2005-06-07'),
  (10, '9781595323989', '2005-09-13'), (11, '9781595323996', '2005-12-13'), (12, '9781595324009', '2006-03-07'),
  (13, '9781595324016', '2006-06-13'), (14, '9781595326553', '2006-08-29'), (17, '9781598168853', '2007-09-04');
delete from faeries f where exists (select 1 from public.volumes v where v.isbn = f.isbn);
update public.volumes v
set isbn = f.isbn, release_date = f.released, date_approximate = false, source = 'imported',
    cover_url = null, cover_path = null, cover_link = null, cover_copy = null, cover_copy_bytes = null, cover_checked_at = null
from faeries f
where v.series_id = 'c3360941-13ef-4d88-afcf-68b0a563c7d0' and v.edition = 'standard' and v.number = f.number
  and v.source is distinct from 'manual' and (v.isbn is null or public.is_ebook_isbn(v.isbn));
drop table faeries;
