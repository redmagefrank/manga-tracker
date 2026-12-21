-- 1. Negima! had a second copy of its omnibus line, "Negima Magister Negi Magi Omnibus" (books
--    1, 2 and 6 with the same ISBNs as Omnibus 1, 2 and 6; 3-5 empty). It was removed on Dec 19
--    and the sweep added it back two hours later, because listings that spell the name out in
--    full were read as a second line. The sweep no longer adds a line whose books another line
--    of the series already holds (repeatedLines in volume-lookup.ts). Nobody has marked these
--    rows; any that someone did mark stay.
delete from public.volumes v
where v.series_id = 'cca39f05-ed15-41f8-a0a3-7fd283d51c84'
  and v.edition = 'named:Negima Magister Negi Magi Omnibus'
  and v.source <> 'manual'
  and not exists (select 1 from public.user_volumes uv where uv.volume_id = v.id);

-- 2. Classmates (Seven Seas): the English edition has 7 volumes. Wikipedia lists the 9 Japanese
--    ones, and Seven Seas put Japanese 5-6 (O.B.) in its Vol. 5 and 7-8 (blanc) in its Vol. 6,
--    so the sync saved Vol. 5 as "omnibus 1" and also as single 5, Vol. 6 as "omnibus 2", and
--    Vol. 7 (home) as both single 7 and single 9. Wikipedia's vol. 1 ISBN (9781421588025) is
--    Ten Count, another book. Each ISBN below was checked against its book's own title at
--    Google Books (all print, none the ebook):
--      9781642750669  Classmates Vol. 1: Dou kyu sei
--      9781642750676  Classmates Vol. 2: Sotsu gyo sei (Winter)
--      9781642750683  Classmates Vol. 3: Sotsu gyo sei (Spring)
--      9781648276538  Classmates Vol. 4: Sora and Hara
--      9781648276545  Classmates Vol. 5: O.B.
--      9781685793234  Classmates Vol. 6: blanc
--      9798893739732  Classmates Vol. 7: Home
--    Rows are updated in place, so marks stay on them. Marks on the rows that go are moved to the
--    volume they really were first (nobody had marked any of them).
with fix (number, isbn, release_date) as (
  values
    (1, '9781642750669', date '2019-06-04'),
    (2, '9781642750676', date '2019-08-13'),
    (3, '9781642750683', date '2019-11-12'),
    (4, '9781648276538', date '2021-11-16'),
    (5, '9781648276545', date '2022-06-28'),
    (6, '9781685793234', date '2022-11-29'),
    (7, '9798893739732', date '2025-10-14')
)
insert into public.volumes as v (series_id, edition, number, isbn, release_date, date_approximate, source)
select '36cf3e59-2efe-466f-944d-0526cbc75e8f'::uuid, 'standard', f.number, f.isbn, f.release_date, false, 'manual'
from fix f
where exists (select 1 from public.series s where s.id = '36cf3e59-2efe-466f-944d-0526cbc75e8f')
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn,
    release_date = excluded.release_date,
    date_approximate = false,
    source = 'manual',
    cover_url = case when v.isbn is distinct from excluded.isbn then null else v.cover_url end,
    cover_path = case when v.isbn is distinct from excluded.isbn then null else v.cover_path end,
    cover_link = case when v.isbn is distinct from excluded.isbn then null else v.cover_link end,
    cover_checked_at = case when v.isbn is distinct from excluded.isbn then null else v.cover_checked_at end;

with moves (from_edition, from_number, to_number) as (
  values ('omnibus', 1, 5), ('omnibus', 2, 6), ('standard', 9, 7)
),
pairs as (
  select src.id as src_id, dst.id as dst_id
  from moves m
  join public.volumes src
    on src.series_id = '36cf3e59-2efe-466f-944d-0526cbc75e8f' and src.edition = m.from_edition and src.number = m.from_number
  join public.volumes dst
    on dst.series_id = '36cf3e59-2efe-466f-944d-0526cbc75e8f' and dst.edition = 'standard' and dst.number = m.to_number
)
update public.user_volumes uv
set volume_id = p.dst_id
from pairs p
where uv.volume_id = p.src_id
  and not exists (select 1 from public.user_volumes o where o.user_id = uv.user_id and o.volume_id = p.dst_id);

delete from public.volumes v
where v.series_id = '36cf3e59-2efe-466f-944d-0526cbc75e8f'
  and ((v.edition = 'omnibus' and v.number in (1, 2)) or (v.edition = 'standard' and v.number > 7))
  and v.source <> 'manual'
  and not exists (select 1 from public.user_volumes uv where uv.volume_id = v.id);

-- The English edition stops at Vol. 7 for now: the sync no longer adds a volume past the end
-- of a line that ended, so Wikipedia's Japanese count can't bring back a vol. 8 or 9. When
-- Seven Seas announces Vol. 8, raise this.
update public.series
set line_ends = array(select distinct e from unnest(coalesce(line_ends, '{}') || array['standard:7']) e),
    health_requested_at = now()
where id = '36cf3e59-2efe-466f-944d-0526cbc75e8f';

update public.series set health_requested_at = now() where id = 'cca39f05-ed15-41f8-a0a3-7fd283d51c84';
