-- 1. Yen Press's list also names its light novels, and J-Novel Club's, which it sells: their ISBNs stay
-- off every book too. 2. A page that fails on Yen Press's side goes to the back of the reading instead
-- of stopping it. 3. Seven books found on Dec 30 that aren't the manga's are taken off, six light
-- novels and a reprint of Dumas' own novel. Safe to run more than once.
alter table public.yen_titles add column if not exists failed_at timestamptz;
alter table public.yen_titles drop constraint if exists yen_titles_kind_check;
alter table public.yen_titles add constraint yen_titles_kind_check check (kind in ('print', 'ebook', 'novel'));
-- The list is read again, now with the novels.
update public.yen_titles set listed_at = '2000-01-01' where path is not null
  and not exists (select 1 from public.yen_titles where kind = 'novel');

-- Kodansha's ebook-only blocks (see DIGITAL_ISBN in volume-parse.ts), a known ebook, or a novel Yen Press sells.
create or replace function public.is_ebook_isbn(p_isbn text) returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce(p_isbn ~ '^978(168233|164212|164659)', false)
      or exists (select 1 from public.ebook_isbns e where e.isbn = p_isbn)
      or exists (select 1 from public.yen_titles y where y.isbn = p_isbn and y.kind = 'novel');
$$;
revoke all on function public.is_ebook_isbn(text) from public, anon, authenticated;

-- The next pages to read: the catalogue's own books first, then the newest numbers. Failed ones wait a week.
create or replace function public.yen_titles_next(p_limit integer) returns table (isbn text, path text)
language sql stable security definer set search_path = public as $$
  select y.isbn, y.path from public.yen_titles y
  where y.read_at is null and y.path is not null and (y.failed_at is null or y.failed_at < now() - interval '7 days')
  order by exists (select 1 from public.volumes v where v.isbn = y.isbn) desc, y.isbn desc
  limit p_limit
$$;
revoke all on function public.yen_titles_next(integer) from public, anon, authenticated;
grant execute on function public.yen_titles_next(integer) to service_role;

drop table if exists wrong_book;
create temp table wrong_book (id uuid, isbn text);
insert into wrong_book values
  ('8f66ea44-83f2-4b4d-8a84-40d957fd53f3', '9781718332522'), -- Campfire Cooking in Another World (omnibus) 3
  ('6d8c64b9-2eba-436e-ad49-bbb3d76f293d', '9781718345232'), -- My Quiet Blacksmith Life in Another World 8
  ('08c957b2-5e65-4aa0-babe-bd382493eb62', '9781718345256'), -- My Quiet Blacksmith Life in Another World 9
  ('b43b49ef-beb9-4b9f-bdbc-dbf2b83349a0', '9781718345270'), -- My Quiet Blacksmith Life in Another World 10
  ('a6694e21-3299-49d5-a730-afc2435713b4', '9781718345294'), -- My Quiet Blacksmith Life in Another World 11
  ('84b6d0d7-577a-4e6b-8036-333f917b12c0', '9781397729323'), -- The Count of Monte Cristo 1 (Forgotten Books' reprint)
  ('7345130a-1ada-4547-9f61-ba4967607506', '9781975315733'); -- The World's Strongest Rearguard 5
insert into public.isbn_checks (series_id, isbn, edition, number, verdict, why, checked_by, rules)
select v.series_id, v.isbn, v.edition, v.number, 'refused', null, 'person', 2
from wrong_book b join public.volumes v on v.id = b.id and v.isbn = b.isbn
on conflict (series_id, isbn) do update
set verdict = excluded.verdict, why = excluded.why, checked_by = 'person', checked_at = now();
update public.series s set volumes_synced_at = '2000-01-01', health_retry_after = null
where exists (select 1 from public.volumes v join wrong_book b on v.id = b.id and v.isbn = b.isbn where v.series_id = s.id);
-- The volume goes with its ISBN; the lookup adds back the ones that are real. A marked or hand-entered one stays without it.
delete from public.volumes v using wrong_book b
where v.id = b.id and v.isbn = b.isbn and v.source is distinct from 'manual'
  and not exists (select 1 from public.user_volumes u where u.volume_id = v.id);
update public.volumes v
set isbn = null, source = case when v.source = 'manual' then 'manual' else 'inferred' end, release_date = null,
    cover_url = null, cover_path = null, cover_link = null, cover_copy = null, cover_copy_bytes = null, cover_checked_at = null
from wrong_book b where v.id = b.id and v.isbn = b.isbn;
drop table wrong_book;
