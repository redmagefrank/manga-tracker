-- A Man and His Cat 2, 4, 5, 7 and 9 to 14 had no ISBN. These are the paperbacks', each checked
-- against its cover on the publisher's site.
drop table if exists cat_add;
create temp table cat_add (series_id uuid, number int, isbn text);
insert into cat_add
select '2b4cf93f-2fff-4579-aaa7-2ae9da862601', n, i from (values
  (2, '9781646090273'), (4, '9781646090938'), (5, '9781646091157'), (7, '9781646091393'), (9, '9781646092147'),
  (10, '9781646092468'), (11, '9781646092680'), (12, '9781646093137'), (13, '9781646093885'), (14, '9781646094462')) x(n, i);
update public.volumes v
set isbn = a.isbn, source = case when v.source = 'manual' then 'manual' else 'imported' end, cover_checked_at = null
from cat_add a
where v.series_id = a.series_id and v.edition = 'standard' and v.number = a.number and v.isbn is null
  and not exists (select 1 from public.volumes o where o.isbn = a.isbn);
-- Looked at by a person, so a later search can't swap it.
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, checked_by, rules)
select a.series_id, a.isbn, 'standard', a.number, 'confirmed', 'person', 2 from cat_add a
join public.volumes v on v.series_id = a.series_id and v.isbn = a.isbn
on conflict (series_id, isbn) do update set verdict = 'confirmed', why = null, checked_by = 'person', checked_at = now();
drop table cat_add;
