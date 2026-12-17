-- The English list: every series MangaUpdates marks as licensed in English (manga, manhwa,
-- manhua; adult titles left out), so the catalog lane adds every series printed in English,
-- not only AniList's most popular. The server job (mode "catalog") lists them, checks each for
-- a printed English edition, and matches it to its AniList entry; matched ones go into the
-- search index marked english_print, and the lane adds those first. Ones no AniList entry fits
-- are added straight from MangaUpdates (series.mangaupdates_id), if English books are found. Safe to run more than once.

create table if not exists public.english_index (
  mu_id bigint primary key,
  title text not null,
  type text not null,
  year smallint,
  -- Other names (from the series' page), for matching to AniList.
  names text[],
  -- A printed English edition (null: not checked yet; false: digital only).
  print boolean,
  -- Its AniList entry (null: not matched yet, or no entry fit; see match_note).
  anilist_id integer,
  match_note text,
  listed_at timestamptz not null default now(),
  checked_at timestamptz,
  matched_at timestamptz,
  -- No AniList entry fit: the series added straight from MangaUpdates (or the one already in
  -- the catalogue under one of its names), and when that was tried.
  series_id uuid references public.series (id) on delete set null,
  added_at timestamptz,
  add_note text
);
create index if not exists english_index_to_check on public.english_index (listed_at) where print is null;
create index if not exists english_index_to_match on public.english_index (checked_at) where print and matched_at is null;
create index if not exists english_index_to_add on public.english_index (matched_at)
  where print and anilist_id is null and added_at is null;

-- Only the server job writes it; admins can read it (titles that matched no AniList entry
-- show on Needs attention for them, added or not).
alter table public.english_index enable row level security;
drop policy if exists english_index_admin_read on public.english_index;
create policy english_index_admin_read on public.english_index
  for select to authenticated using (public.is_admin());
grant select on public.english_index to authenticated;

-- Where the listing is: one MangaUpdates type and year at a time, page by page.
create table if not exists public.english_index_state (
  id integer primary key default 1 check (id = 1),
  type text not null default 'Manga',
  year smallint not null default 1950,
  page integer not null default 1,
  pass_started_at timestamptz not null default now()
);
alter table public.english_index_state enable row level security;
insert into public.english_index_state (id) values (1) on conflict do nothing;

-- Search-index titles with a printed English edition: the lane adds these first.
alter table public.title_index add column if not exists english_print boolean;
create index if not exists title_index_english_due
  on public.title_index (catalog_checked_at nulls first, english_print desc nulls last, popularity desc);

-- Possible duplicates, for admins (Needs attention > Whole catalogue): two series that list the
-- same book (ISBN). One book belongs to one series, so this finds a series added twice under
-- different names, and a spin-off that took its parent's books, whatever the names say.
create index if not exists volumes_isbn on public.volumes (isbn) where isbn is not null;

create or replace function public.possible_duplicates()
returns table (series_a uuid, title_a text, series_b uuid, title_b text, shared integer)
language sql stable security definer set search_path = public as $$
  select a.series_id, sa.title_display, b.series_id, sb.title_display, count(distinct a.isbn)::integer
  from volumes a
  join volumes b on b.isbn = a.isbn and a.series_id < b.series_id
  join series sa on sa.id = a.series_id
  join series sb on sb.id = b.series_id
  where a.isbn is not null and public.is_admin()
  group by 1, 2, 3, 4
  order by 5 desc, 2
  limit 200
$$;
revoke all on function public.possible_duplicates() from public, anon;
grant execute on function public.possible_duplicates() to authenticated;
