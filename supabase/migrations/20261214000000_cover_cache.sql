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
