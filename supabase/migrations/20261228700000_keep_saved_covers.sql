-- Saved covers were being thrown away whenever a refresh filled in a missing cover link from a
-- catalogue (the link changed from empty to something), and the cover search then picked an
-- Open Library photo, which is sometimes a reader's snapshot of their own copy. From now on a
-- saved cover is looked at again only when the ISBN changes or you set a cover link by hand.
-- Safe to run again.
create or replace function public.volumes_recheck_cover() returns trigger
language plpgsql as $$
begin
  if new.isbn is distinct from old.isbn
     or (new.source = 'manual' and new.cover_url is distinct from old.cover_url) then
    new.cover_path := null;
    new.cover_checked_at := null;
  end if;
  return new;
end;
$$;

-- Put back the covers that were fine before today: for each volume whose saved cover was
-- dropped or replaced today, the newest copy saved before today, still in storage. Volumes set
-- by hand (given fresh covers on purpose) and volumes left without an ISBN are skipped, as
-- are tiny files ("no image" boxes).
with files as (
  select left(name, 36) as volume_id, name, created_at
  from storage.objects
  where bucket_id = 'covers'
    and name ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}(-[0-9a-z]+)?\.[a-z]+$'
    and coalesce((metadata ->> 'size')::bigint, 0) >= 12000
),
before_today as (
  select distinct on (volume_id) volume_id, name
  from files
  where created_at < timestamptz '2026-12-13 00:00:00+00'
  order by volume_id, created_at desc
),
current_file as (
  select name, created_at from files
)
update public.volumes v
set cover_path = b.name,
    cover_checked_at = now()
from before_today b
where v.id::text = b.volume_id
  and v.source = 'imported'
  and v.isbn is not null
  and v.cover_path is distinct from b.name
  and (
    v.cover_path is null
    or exists (
      select 1 from current_file c
      where c.name = v.cover_path and c.created_at >= timestamptz '2026-12-13 00:00:00+00'
    )
  );

-- Covers first saved today with no earlier copy: look again, now with the publishers'
-- pictures (Penguin Random House, Amazon, Google Books) ahead of Open Library.
update public.volumes v
set cover_path = null,
    cover_checked_at = null
from storage.objects o
where o.bucket_id = 'covers'
  and o.name = v.cover_path
  and o.created_at >= timestamptz '2026-12-13 00:00:00+00'
  and v.source <> 'manual';
