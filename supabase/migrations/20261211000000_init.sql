-- Manga tracker, Phase 1 schema.
-- Catalog tables (series, series_titles, volumes, chapters) are shared.
-- Per-person tables (user_series, user_volumes, user_chapters) are private to their owner.

create extension if not exists pg_trgm;

-- ---------------------------------------------------------------------------
-- Catalog
-- ---------------------------------------------------------------------------

create table public.series (
  id               uuid primary key default gen_random_uuid(),
  anilist_id       integer unique,
  mangadex_id      text unique,
  mangaupdates_id  bigint unique,
  title_display    text not null,
  title_romaji     text,
  title_english    text,
  title_native     text,
  cover_url        text,
  cover_color      text,
  status           text,          -- RELEASING, FINISHED, HIATUS, ...
  format           text,          -- MANGA, ONE_SHOT, NOVEL, ...
  country          text,          -- JP, KR, CN, ...
  publisher_en     text,
  publisher_jp     text,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);

-- Every known name of a series, normalized for duplicate detection.
create table public.series_titles (
  series_id   uuid not null references public.series(id) on delete cascade,
  title       text not null,
  normalized  text not null,
  lang        text,               -- romaji, en, ja, ja-romanized, synonym
  primary key (series_id, normalized)
);
create index series_titles_normalized_idx on public.series_titles (normalized);
create index series_titles_trgm_idx on public.series_titles using gin (normalized gin_trgm_ops);

create table public.volumes (
  id            uuid primary key default gen_random_uuid(),
  series_id     uuid not null references public.series(id) on delete cascade,
  number        integer not null check (number >= 0),
  edition       text not null default 'standard',   -- standard, special, box-set, omnibus ...
  isbn          text,
  release_date  date,             -- null = released, date unknown
  cover_url     text,
  first_chapter numeric,
  last_chapter  numeric,
  created_at    timestamptz not null default now(),
  unique (series_id, number, edition)
);
create index volumes_series_idx on public.volumes (series_id);

create table public.chapters (
  id             uuid primary key default gen_random_uuid(),
  series_id      uuid not null references public.series(id) on delete cascade,
  number         numeric not null,
  title          text,
  volume_number  integer,          -- filled once the collecting volume is known
  source         text,             -- manual, mangaupdates, mangadex, official
  url            text,
  released_at    timestamptz,
  created_at     timestamptz not null default now(),
  unique (series_id, number)
);
create index chapters_series_idx on public.chapters (series_id);

-- ---------------------------------------------------------------------------
-- Per-person state
-- ---------------------------------------------------------------------------

create table public.user_series (
  user_id          uuid not null references auth.users(id) on delete cascade default auth.uid(),
  series_id        uuid not null references public.series(id) on delete cascade,
  reading_status   text not null default 'reading'
                   check (reading_status in ('planning', 'reading', 'caught_up', 'paused', 'dropped', 'completed')),
  read_source      text,           -- MANGA Plus, VIZ, K Manga, Physical, Other
  read_url         text,
  current_chapter  numeric,
  collects_physical boolean not null default true,
  alerts_enabled   boolean not null default true,
  notes            text,
  added_at         timestamptz not null default now(),
  updated_at       timestamptz not null default now(),
  primary key (user_id, series_id)
);

create table public.user_volumes (
  user_id     uuid not null references auth.users(id) on delete cascade default auth.uid(),
  volume_id   uuid not null references public.volumes(id) on delete cascade,
  owned       boolean not null default false,
  read        boolean not null default false,
  wishlist    boolean not null default false,
  preordered  boolean not null default false,
  updated_at  timestamptz not null default now(),
  primary key (user_id, volume_id)
);

create table public.user_chapters (
  user_id     uuid not null references auth.users(id) on delete cascade default auth.uid(),
  chapter_id  uuid not null references public.chapters(id) on delete cascade,
  read_at     timestamptz not null default now(),
  primary key (user_id, chapter_id)
);

-- ---------------------------------------------------------------------------
-- Row-level security
-- ---------------------------------------------------------------------------

alter table public.series        enable row level security;
alter table public.series_titles enable row level security;
alter table public.volumes       enable row level security;
alter table public.chapters      enable row level security;
alter table public.user_series   enable row level security;
alter table public.user_volumes  enable row level security;
alter table public.user_chapters enable row level security;

-- Catalog: any signed-in person can read and add; edits are allowed so a person
-- can correct volume dates or chapter ranges. Deletes are left to the service role.
create policy catalog_read   on public.series        for select to authenticated using (true);
create policy catalog_insert on public.series        for insert to authenticated with check (true);
create policy catalog_update on public.series        for update to authenticated using (true);
create policy catalog_read   on public.series_titles for select to authenticated using (true);
create policy catalog_insert on public.series_titles for insert to authenticated with check (true);
create policy catalog_read   on public.volumes       for select to authenticated using (true);
create policy catalog_insert on public.volumes       for insert to authenticated with check (true);
create policy catalog_update on public.volumes       for update to authenticated using (true);
create policy catalog_read   on public.chapters      for select to authenticated using (true);
create policy catalog_insert on public.chapters      for insert to authenticated with check (true);
create policy catalog_update on public.chapters      for update to authenticated using (true);

create policy own_rows on public.user_series   for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy own_rows on public.user_volumes  for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy own_rows on public.user_chapters for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- ---------------------------------------------------------------------------
-- Duplicate lookup: returns the series whose stored names match any candidate.
-- ---------------------------------------------------------------------------

create or replace function public.find_series_by_titles(candidates text[])
returns setof public.series
language sql stable security invoker as $$
  select distinct s.*
  from public.series s
  join public.series_titles t on t.series_id = s.id
  where t.normalized = any(candidates);
$$;

-- ---------------------------------------------------------------------------
-- Per-series collection totals for the signed-in person.
-- A volume counts as released when it has no date or its date has passed.
-- ---------------------------------------------------------------------------

create or replace view public.my_series_totals
with (security_invoker = true) as
with vols as (
  select v.series_id, v.number,
         (v.release_date is null or v.release_date <= current_date) as released,
         coalesce(uv.owned, false) as owned,
         coalesce(uv.read, false)  as read
  from public.volumes v
  left join public.user_volumes uv on uv.volume_id = v.id and uv.user_id = auth.uid()
  where v.edition = 'standard'
)
select us.series_id,
       count(*) filter (where vols.released)                         as released_count,
       count(*) filter (where vols.owned)                            as owned_count,
       count(*) filter (where vols.released and not vols.owned)      as missing_count,
       count(*) filter (where vols.read)                             as read_count,
       max(vols.number) filter (where vols.released)                 as latest_released,
       min(vols.number) filter (where not vols.released)             as next_volume
from public.user_series us
left join vols on vols.series_id = us.series_id
where us.user_id = auth.uid()
group by us.series_id;
