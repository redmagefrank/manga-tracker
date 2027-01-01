-- A Man and His Cat 1, 3, 6 and 8 were saved with the ebook's ISBN. They get the paperback's
-- (same covers on the publisher's site), and the ebooks' are kept out from now on.
drop table if exists cat_fix;
create temp table cat_fix (series_id uuid, number int, wrong text, isbn text);
insert into cat_fix values
  ('2b4cf93f-2fff-4579-aaa7-2ae9da862601', 1, '9781646095117', '9781646090266'),
  ('2b4cf93f-2fff-4579-aaa7-2ae9da862601', 3, '9781646095131', '9781646090280'),
  ('2b4cf93f-2fff-4579-aaa7-2ae9da862601', 6, '9781646096176', '9781646091386'),
  ('2b4cf93f-2fff-4579-aaa7-2ae9da862601', 8, '9781646096428', '9781646091638');
insert into public.ebook_isbns (isbn) select wrong from cat_fix on conflict do nothing;
update public.volumes v
set isbn = f.isbn,
    -- The cover job finds the print book's cover by its ISBN.
    cover_url = null, cover_path = null, cover_link = null, cover_copy = null, cover_copy_bytes = null,
    cover_checked_at = null
from cat_fix f
where v.series_id = f.series_id and v.edition = 'standard' and v.number = f.number and v.isbn = f.wrong
  and v.source is distinct from 'manual'
  and not exists (select 1 from public.volumes o where o.isbn = f.isbn);
update public.isbn_checks c set verdict = 'refused', why = 'ebook', checked_by = 'person', checked_at = now()
from cat_fix f where c.series_id = f.series_id and c.isbn = f.wrong;
-- Looked at by a person, so a later search can't swap it.
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, checked_by, rules)
select f.series_id, f.isbn, 'standard', f.number, 'confirmed', 'person', 2 from cat_fix f
join public.volumes v on v.series_id = f.series_id and v.isbn = f.isbn
on conflict (series_id, isbn) do update set verdict = 'confirmed', why = null, checked_by = 'person', checked_at = now();
drop table cat_fix;
