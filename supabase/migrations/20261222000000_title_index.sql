-- A list of the most popular manga titles on AniList (English and romaji), so the Add a
-- series search can suggest "Naruto" as soon as "Naru" is typed. AniList's own search only
-- matches whole words. The hourly job fills it a few pages at a time and refreshes it weekly.
create table if not exists public.title_index (
  anilist_id integer primary key,
  title_english text,
  title_romaji text,
  popularity integer not null default 0,
  is_adult boolean not null default false,
  updated_at timestamptz not null default now()
);
create index if not exists title_index_popularity on public.title_index (popularity desc);

alter table public.title_index enable row level security;
drop policy if exists "Signed-in people can read the title index" on public.title_index;
create policy "Signed-in people can read the title index" on public.title_index
  for select to authenticated using (true);
grant select on public.title_index to authenticated;

-- Where the hourly job is in its pass through AniList's popularity pages.
create table if not exists public.title_index_state (
  id integer primary key default 1 check (id = 1),
  next_page integer not null default 1,
  pass_started_at timestamptz not null default now()
);
alter table public.title_index_state enable row level security;
insert into public.title_index_state (id) values (1) on conflict do nothing;
