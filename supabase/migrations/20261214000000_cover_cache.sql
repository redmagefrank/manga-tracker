-- Cover cache. The alert job finds a real cover for each volume (skipping "no cover"
-- stand-ins), copies it into the public "covers" storage bucket and records its path here,
-- so the web and phone apps load the same verified image from one fast place.
-- Safe to run more than once.

alter table public.volumes
  add column if not exists cover_path text,
  add column if not exists cover_checked_at timestamptz;

insert into storage.buckets (id, name, public)
values ('covers', 'covers', true)
on conflict (id) do update set public = true;

-- When a volume's ISBN or cover link changes, its saved cover may be wrong: look again.
create or replace function public.volumes_recheck_cover() returns trigger
language plpgsql as $$
begin
  if new.isbn is distinct from old.isbn or new.cover_url is distinct from old.cover_url then
    new.cover_path := null;
    new.cover_checked_at := null;
  end if;
  return new;
end;
$$;
drop trigger if exists volumes_recheck_cover on public.volumes;
create trigger volumes_recheck_cover before update of isbn, cover_url on public.volumes
  for each row execute function public.volumes_recheck_cover();
