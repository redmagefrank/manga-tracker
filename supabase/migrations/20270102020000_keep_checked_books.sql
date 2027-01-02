-- Puts back what the app's own lookup made worse (found in the count of 2 Jan 2027). The lookup itself is
-- fixed in the same change (betterDate and mayReplace in _shared/isbn-gate.ts). Safe to run again.

-- 1. Exact release dates replaced by a source that knew only the year (15 Dec 2026 became 1 Jan 2026).
-- The exact one comes back from the change log where the year agrees, or is the one after (sources often
-- give the copyright year), and the book is still the same one.
with blurred as (
  select distinct on (c.row_key) c.row_key, c.changed_at, (c.old_row->>'release_date')::date as exact,
    c.old_row->>'isbn' is not null and c.changes->>'isbn' is not null as other_book
  from admin.catalog_changes c
  where c.table_name = 'volumes' and c.op = 'UPDATE' and c.source = 'server'
    and c.changes ? 'release_date' and c.changes->>'date_approximate' = 'true'
    and c.old_row->>'release_date' is not null and c.old_row->>'date_approximate' = 'false'
  order by c.row_key, c.changed_at desc
)
update public.volumes v
set release_date = b.exact, date_approximate = false
from blurred b
where v.id::text = b.row_key and v.date_approximate and not b.other_book
  and extract(year from b.exact) - extract(year from v.release_date) in (0, 1)
  and not exists (
    select 1 from admin.catalog_changes l
    where l.table_name = 'volumes' and l.row_key = b.row_key and l.changed_at > b.changed_at
      and l.changes ? 'isbn' and l.old_row->>'isbn' is not null);

-- 2. Four checked ISBNs replaced by another printing: an ebook, a boxed set, a Spanish edition and a reissue.
drop table if exists put_back;
create temp table put_back (title text, number int, isbn text, wrong text, released date, refuse boolean);
insert into put_back values
  ('The Apothecary and the Wounded Elf', 1, '9798902093459', '9798905689147', '2027-03-09', true),
  ('The King of Fighters 2003', 1, '9781588990303', '9781597961707', '2005-06-29', true),
  ('Rave Master', 4, '9781591822110', '9781594971785', null, true),
  ('Rave Master', 5, '9781591822127', '9781595327932', null, false);
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, why, checked_by, rules)
select v.series_id, b.wrong, v.edition, v.number, 'refused', null, 'person', 2
from put_back b join public.volumes v on v.isbn = b.wrong and v.number = b.number and v.edition = 'standard'
  join public.series s on s.id = v.series_id and s.title_display = b.title
where b.refuse
on conflict (series_id, isbn) do update set verdict = 'refused', why = null, checked_by = 'person', checked_at = now();
update public.volumes v
set isbn = b.isbn, release_date = coalesce(b.released, v.release_date),
    date_approximate = case when b.released is null then v.date_approximate else false end,
    cover_url = null, cover_path = null, cover_link = null, cover_copy = null, cover_copy_bytes = null, cover_checked_at = null
from put_back b, public.series s
where s.id = v.series_id and s.title_display = b.title and v.edition = 'standard' and v.number = b.number and v.isbn = b.wrong
  and not exists (select 1 from public.volumes o where o.isbn = b.isbn);
drop table put_back;
