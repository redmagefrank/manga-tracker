-- Books saved both in a longer series' numbering and in their own series' (Dec 30, 2026; Frank:
-- only under the name and number on the cover). They go from the longer series, which remembers
-- the numbers so they aren't added back as empty volumes. Matched by id and ISBN; safe to run again.
create temp table moved_book (id uuid, isbn text);
insert into moved_book (id, isbn)
  values
    ('531ec8b0-480f-417a-a260-e87b4708b084'::uuid, '9781439576106'), -- Battle Angel Alita 11
    ('5bc663aa-62be-43c6-9be8-357b272e0bf9', '9781421529189'), -- Battle Angel Alita 12
    ('879e92a8-62ed-4d9e-a51e-a480176a12f4', '9781421537955'), -- Battle Angel Alita 14
    ('c934dae8-2d38-4012-af74-80c637f97bf9', '9781632369659'), -- Farewell, My Dear Cramer 1
    ('fbf8db01-8edf-431a-bafb-44fa14a236b2', '9781632369857'), -- Farewell, My Dear Cramer 2
    ('cd54b134-ebfd-4c0e-947d-1d24a3dc576f', '9781646510993'), -- Farewell, My Dear Cramer 3
    ('a9c9da8f-7786-4389-bbf0-1277955a3dc8', '9781646511006'), -- Farewell, My Dear Cramer 4
    ('bb2ef716-194c-42fb-8a83-9b003419586f', '9781646511013'), -- Farewell, My Dear Cramer 5
    ('dde1bee1-3e74-419e-a8d7-3f838606646c', '9781646511020'), -- Farewell, My Dear Cramer 6
    ('172ca561-5e6d-40ca-97d7-d3ac3e8e355b', '9781646511037'), -- Farewell, My Dear Cramer 7
    ('29f5e692-354f-4f3d-9abb-7f9b8d5b5fc2', '9781646511044'), -- Farewell, My Dear Cramer 8
    ('05ae3bd8-bf6d-4149-8e39-c85d8b3d918c', '9781646511051'), -- Farewell, My Dear Cramer 9
    ('96f1ad2e-a730-4711-8f3e-7b7a60394367', '9781646514298'), -- Farewell, My Dear Cramer 10
    ('edcd4261-781c-413b-ad31-a84b155e5740', '9781646515929'), -- Farewell, My Dear Cramer 11
    ('0ae77e8d-f326-445e-b6f9-f33dbe4b043f', '9781646515936'), -- Farewell, My Dear Cramer 12
    ('358ff2bf-ebed-4126-95d6-e08539c7a999', '9781646515943'), -- Farewell, My Dear Cramer 13
    ('0fde05a0-a61f-403c-9e3d-63fda29239ac', '9781646517190'), -- Farewell, My Dear Cramer 14
    ('6a2028bb-a618-4b89-96a1-12a304dea3e0', '9781421558981'), -- Pokémon Adventures 43
    ('ea042fe6-060a-44e6-b477-579efccea604', '9781421558998'), -- Pokémon Adventures 44
    ('dfe194b3-cf05-457b-b4d9-df3e845ed7fe', '9781421561783'), -- Pokémon Adventures 45
    ('672c636e-5448-4e19-8cbd-6a059f4450c0', '9781421561806'), -- Pokémon Adventures 46
    ('4ef959f9-9df1-494f-aa05-d680dfe69a47', '9781421561813'), -- Pokémon Adventures 47
    ('0821c526-29ca-49f0-a795-0ab98c93e25a', '9781421571812'), -- Pokémon Adventures 48
    ('64aa1184-e4d2-4b99-a420-766d029410d7', '9781421578361'), -- Pokémon Adventures 49
    ('b129906d-8e49-4a88-b0ff-8a2f46b3101b', '9781421578378'), -- Pokémon Adventures 50
    ('6908c650-07be-4d21-bb88-514caab60305', '9781421579610'), -- Pokémon Adventures 51
    ('79085626-3971-4709-b32e-267c1e15da75', '9781974743261'), -- Pokémon Adventures 63
    ('6490a4e7-f96d-4f89-a284-fc969b1e8278', '9780316439800'), -- Puella Magi Oriko★Magica 3
    ('a2572a58-f313-4915-9d12-e947b5a9d468', '9781975353247'), -- Puella Magi Oriko★Magica 4
    ('22ab4a80-7e0f-4daa-a9aa-2468d0bb9076', '9781975363154'), -- School-Live! 13
    ('36709b0c-9244-44c8-b8ff-7b0bc5a262ce', '9781974758425'), -- Splatoon 3
    ('8dd17061-b685-4156-869b-a776d3a2b15f', '9781975317539'), -- Sword Art Online Progressive 8
    ('00dd82ca-28b9-4230-a165-122e245537d0', '9781975317553'), -- Sword Art Online Progressive 9
    ('cdd9c95d-11c7-427a-9d40-bcbe9909a380', '9781975361099'), -- Sword Art Online Progressive 10
    ('fb0c3da8-2b56-44f7-a013-95bf0829ee06', '9781975361112'), -- Sword Art Online Progressive 11
    ('b6587e93-0aa2-4bcb-ae7f-ce0de4a749bf', '9781975361136'), -- Sword Art Online Progressive 12
    ('2991c347-c4cb-474c-9719-9a7ad223fdd1', '9781975391003'), -- Sword Art Online Progressive 13
    ('6b0c03c7-b339-4dc5-8f65-690fc62840cf', '9781975391027') -- Sword Art Online Progressive 14
;
-- One a reader has marked by the time this runs stays.
delete from moved_book b using public.volumes v
where v.id = b.id and (v.source = 'manual' or v.isbn is distinct from b.isbn
  or exists (select 1 from public.user_volumes u where u.volume_id = v.id));

with book as (select * from moved_book)
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, why, checked_by, rules)
select distinct on (v.series_id, v.isbn) v.series_id, v.isbn, v.edition, v.number, 'refused', null, 'person', 2
from book b join public.volumes v on v.id = b.id and v.isbn = b.isbn
on conflict (series_id, isbn) do update
set verdict = excluded.verdict, why = excluded.why, checked_by = 'person', checked_at = now();

update public.series s
set digital_only_books = s.digital_only_books || d.books
from (
  select v.series_id, array_agg(v.edition || ':' || v.number order by v.edition, v.number) as books
  from public.volumes v join moved_book b on b.id = v.id join public.series o on o.id = v.series_id
  where not (v.edition || ':' || v.number) = any (o.digital_only_books)
  group by v.series_id
) d
where s.id = d.series_id;
delete from public.volumes v using moved_book b where v.id = b.id;
drop table moved_book;

-- A reader owns this one, so it stays where they marked it.
with book (id, isbn) as (
  values
    ('e8216acc-4ea2-4541-a2b9-049e2acc6ada'::uuid, '9781638585732') -- Go For It, Nakamura! 2
)
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, why, checked_by, rules)
select distinct on (v.series_id, v.isbn) v.series_id, v.isbn, v.edition, v.number, 'confirmed', null, 'person', 2
from book b join public.volumes v on v.id = b.id and v.isbn = b.isbn
on conflict (series_id, isbn) do update
set verdict = excluded.verdict, why = excluded.why, checked_by = 'person', checked_at = now();
