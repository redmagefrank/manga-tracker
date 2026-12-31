-- Books the check refused although they are right, looked at one by one on Google Books on Dec 31, 2026:
-- J-Novel Club's manga (taken for its novels), Captain Harlock: Dimensional Voyage (the entry says
-- "Dimension"), and a few whose Open Library record is another book's. The verdict is a person's, so no
-- later lookup turns them down.
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, why, checked_by, rules)
select distinct on (v.series_id, v.isbn) v.series_id, v.isbn, v.edition, v.number, 'confirmed', null, 'person', 2
from public.isbn_checks c
join public.volumes v on v.series_id = c.series_id and v.isbn = c.isbn
where c.verdict = 'refused' and c.checked_by is distinct from 'person' and c.isbn in (
  -- Ascendance of a Bookworm, parts 2 and 3
  '9781718372627', '9781718372696', '9781718372702',
  -- How a Realist Hero Rebuilt the Kingdom; Infinite Dendrogram (omnibuses)
  '9781718341050', '9781718341074',
  '9781718355804', '9781718355811', '9781718355828', '9781718355835', '9781718355842',
  -- I Shall Survive Using Potions!
  '9781718372306', '9781718372313', '9781718372320', '9781718372337', '9781718372344', '9781718372351',
  '9781718340121', '9781718372375', '9781718372382',
  -- My Quiet Blacksmith Life in Another World; The Brilliant Healer's New Life in the Shadows
  '9781718320703', '9781718320710', '9781718320734', '9781718320741',
  '9781718337404', '9781718337428', '9781718337442',
  -- Seirei Gensouki: Spirit Chronicles
  '9781718353442', '9781718353459', '9781718353466', '9781718353473', '9781718353480', '9781718353497', '9781718353503',
  -- The Unwanted Undead Adventurer
  '9781718358201', '9781718358218', '9781718358225', '9781718358232', '9781718358249', '9781718358256',
  '9781718358263', '9781718358270', '9781718358287',
  -- Captain Harlock: Dimensional Voyage
  '9781626925694', '9781626925991', '9781626926943', '9781626927285', '9781626928237', '9781626929425',
  '9781626929784', '9781642751154', '9781642757125',
  -- Blue Lock: Episode Nagi 3; Bocchi the Rock! Comic Anthology 4; Éclair Blanche; Fluffy Café 1
  '9798888772409', '9798855428155', '9781975359096', '9798897651634',
  -- Jack the Ripper: Hell Blade 1; Kamui Gaiden 1-2; NOiSE; So, I Can't Play H 2
  '9781935934769', '9781569313183', '9781569313237', '9781647291396', '9780316262453',
  -- The Carp on the Chopping Block Jumps Twice; Wild Love; ZOMBIE-LOAN 12
  '9781642757606', '9798897657452', '9780316178006'
)
on conflict (series_id, isbn) do update
set verdict = 'confirmed', why = null, checked_by = 'person', edition = excluded.edition, number = excluded.number, checked_at = now();

-- Two that really are other books: a 24-page picture book of Tinker Bell, and The Day I Divorced God.
create temp table wrong_book (id uuid, isbn text);
insert into wrong_book (id, isbn)
  values
    ('c68c67ab-e22b-411b-bea5-d69a129b17da', '9781412745741'), -- Fairies - Tinker Bell and the Great Fairy Rescue 1
    ('a587171d-732c-4304-8a68-010b2004cc3c', '9781569703915'); -- The Day I Was Forced to Marry God 1
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, why, checked_by, rules)
select v.series_id, v.isbn, v.edition, v.number, 'refused', null, 'person', 2
from wrong_book b join public.volumes v on v.id = b.id and v.isbn = b.isbn
on conflict (series_id, isbn) do update
set verdict = 'refused', why = null, checked_by = 'person', checked_at = now();
update public.series s
set volumes_synced_at = '2000-01-01', health_retry_after = null
where exists (
  select 1 from public.volumes v join wrong_book b on v.id = b.id and v.isbn = b.isbn where v.series_id = s.id
);
delete from public.volumes v using wrong_book b
where v.id = b.id and v.isbn = b.isbn and v.source is distinct from 'manual'
  and not exists (select 1 from public.user_volumes u where u.volume_id = v.id);
drop table wrong_book;
