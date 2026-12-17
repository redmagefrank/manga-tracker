-- Role-based access, stage 3 (see docs/rbac/README.md): the catalog changes the app still makes
-- go through these functions, which check the values and who is asking. Until stage 4 the old
-- open rules stay, so older apps keep working; from stage 4 these are the only way in for
-- regular users. Every change is still logged in admin.catalog_changes (stage 1).
-- Safe to run again.

-- ---------------------------------------------------------------------------
-- Settings and helpers
-- ---------------------------------------------------------------------------

-- Values you can change in the SQL editor without an app update.
create table if not exists admin.settings (
  key   text primary key,
  value text not null
);
revoke all on admin.settings from public, anon, authenticated;
-- New series (catalog entries nobody had added yet) one account may create per 24 hours.
-- Adding a series that's already in the catalog to a library never counts. Admins: no limit.
insert into admin.settings (key, value) values ('new_series_per_day', '25') on conflict (key) do nothing;

-- Who first added each series, so they (and only they, while nobody else follows it) can fix
-- its lookup settings. Older series: whoever has followed it longest.
alter table public.series add column if not exists created_by uuid references auth.users (id) on delete set null;
update public.series s
set created_by = f.user_id
from (
  select distinct on (series_id) series_id, user_id from public.user_series order by series_id, added_at
) f
where f.series_id = s.id and s.created_by is null;

-- Cover links a phone may give a series: the image hosts the app's own sources use.
create or replace function public.cover_url_allowed(url text) returns boolean
language sql immutable set search_path = public as $$
  select url is null or url ~* '^https?://(s4\.anilist\.co|covers\.openlibrary\.org|images\.penguinrandomhouse\.com|m\.media-amazon\.com|books\.google\.com|books\.googleusercontent\.com)/'
$$;

-- An ISBN-13 with a correct check digit.
create or replace function public.isbn13_ok(isbn text) returns boolean
language sql immutable set search_path = public as $$
  select isbn ~ '^97[89][0-9]{10}$' and (
    10 - (select sum(substr(isbn, i, 1)::int * case when i % 2 = 0 then 3 else 1 end)
          from generate_series(1, 12) i) % 10
  ) % 10 = substr(isbn, 13, 1)::int
$$;

-- Raises when the signed-in person has created too many new series today.
create or replace function public.check_new_series_allowed() returns void
language plpgsql security definer set search_path = public, admin as $$
declare
  cap int := coalesce((select value::int from admin.settings where key = 'new_series_per_day'), 25);
begin
  if auth.uid() is null then raise exception 'not signed in' using errcode = '42501'; end if;
  if public.is_admin() then return; end if;
  if (select count(*) from public.series where created_by = auth.uid() and created_at > now() - interval '1 day') >= cap then
    raise exception 'You''ve added a lot of new series today. Try again tomorrow.' using errcode = '54000';
  end if;
end;
$$;

-- An admin, or the person who added the series while nobody else follows it.
create or replace function public.can_edit_series_setup(p_series_id uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select public.is_admin() or exists (
    select 1 from public.series s
    where s.id = p_series_id and s.created_by = auth.uid()
      and not exists (select 1 from public.user_series f where f.series_id = s.id and f.user_id <> auth.uid())
  )
$$;

-- Adds names to a series (never removes or changes one). [{title, normalized, lang}], from the
-- app's buildTitleEntries.
create or replace function public.add_series_names(p_series_id uuid, p_titles jsonb) returns void
language plpgsql security definer set search_path = public as $$
begin
  if jsonb_typeof(coalesce(p_titles, '[]')) <> 'array' or jsonb_array_length(coalesce(p_titles, '[]')) > 40 then
    raise exception 'too many names' using errcode = '22023';
  end if;
  insert into public.series_titles (series_id, title, normalized, lang)
  select p_series_id, left(t ->> 'title', 300), left(t ->> 'normalized', 300), left(t ->> 'lang', 20)
  from jsonb_array_elements(coalesce(p_titles, '[]')) t
  where coalesce(t ->> 'title', '') <> '' and coalesce(t ->> 'normalized', '') <> ''
  on conflict (series_id, normalized) do nothing;
end;
$$;

-- ---------------------------------------------------------------------------
-- Adding series
-- ---------------------------------------------------------------------------

-- Adding a series found on AniList. Reuses the series with that AniList id, or one with a
-- matching name not yet tied to AniList (then ties it); otherwise creates it. Never changes
-- an existing series' details. Returns {seriesId, matchedExisting: 'anilist'|'title'|null}.
create or replace function public.add_series_from_anilist(
  p_anilist_id integer,
  p_title_display text,
  p_title_romaji text,
  p_title_english text,
  p_title_native text,
  p_cover_url text,
  p_cover_color text,
  p_status text,
  p_format text,
  p_country text,
  p_genres text[],
  p_titles jsonb
) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  sid uuid;
  matched text;
begin
  if auth.uid() is null then raise exception 'not signed in' using errcode = '42501'; end if;
  if p_anilist_id is null or p_anilist_id <= 0 then raise exception 'no AniList id' using errcode = '22023'; end if;

  select id into sid from public.series where anilist_id = p_anilist_id;
  if sid is not null then
    matched := 'anilist';
  else
    select s.id into sid
    from public.series s
    join public.series_titles t on t.series_id = s.id
    where s.anilist_id is null
      and t.normalized in (select x ->> 'normalized' from jsonb_array_elements(coalesce(p_titles, '[]')) x)
    limit 1;
    if sid is not null then
      matched := 'title';
      update public.series set anilist_id = p_anilist_id where id = sid and anilist_id is null;
    end if;
  end if;

  if sid is null then
    if coalesce(btrim(p_title_display), '') = '' or length(p_title_display) > 300
       or length(coalesce(p_title_romaji, '')) > 300 or length(coalesce(p_title_english, '')) > 300
       or length(coalesce(p_title_native, '')) > 300 then
      raise exception 'title missing or too long' using errcode = '22023';
    end if;
    if p_cover_url is not null and (p_cover_url !~* '^https://s4\.anilist\.co/' or length(p_cover_url) > 500) then
      raise exception 'cover must come from AniList' using errcode = '22023';
    end if;
    if p_cover_color is not null and p_cover_color !~ '^#[0-9a-fA-F]{6}$' then p_cover_color := null; end if;
    if p_status is not null and p_status not in ('FINISHED', 'RELEASING', 'NOT_YET_RELEASED', 'CANCELLED', 'HIATUS') then
      p_status := null;
    end if;
    if p_format is not null and p_format not in ('MANGA', 'NOVEL', 'ONE_SHOT') then p_format := null; end if;
    if p_country is not null and p_country !~ '^[A-Z]{2}$' then p_country := null; end if;
    if cardinality(p_genres) > 20 or exists (select 1 from unnest(p_genres) g where length(g) > 40) then
      p_genres := null;
    end if;
    perform public.check_new_series_allowed();
    insert into public.series (anilist_id, title_display, title_romaji, title_english, title_native,
                               cover_url, cover_color, status, format, country, genres, created_by)
    values (p_anilist_id, btrim(p_title_display), p_title_romaji, p_title_english, p_title_native,
            p_cover_url, p_cover_color, p_status, p_format, p_country, p_genres, auth.uid())
    returning id into sid;
  end if;

  perform public.add_series_names(sid, p_titles);
  return jsonb_build_object('seriesId', sid, 'matchedExisting', matched);
end;
$$;

-- Adding a series by its name alone (one AniList doesn't have). Reuses a series added by name
-- with a matching name; otherwise creates it. On a reused series, only tidies a lowercase name
-- (to the same words) and fills a missing picture. Returns {seriesId, matchedExisting}.
create or replace function public.add_series_by_name(p_title text, p_cover_url text, p_titles jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  sid uuid;
  old public.series;
begin
  if auth.uid() is null then raise exception 'not signed in' using errcode = '42501'; end if;
  p_title := btrim(coalesce(p_title, ''));
  if p_title = '' or length(p_title) > 200 then raise exception 'name missing or too long' using errcode = '22023'; end if;
  if not public.cover_url_allowed(p_cover_url) or length(coalesce(p_cover_url, '')) > 500 then p_cover_url := null; end if;

  select s.* into old
  from public.series s
  join public.series_titles t on t.series_id = s.id
  where s.anilist_id is null
    and t.normalized in (select x ->> 'normalized' from jsonb_array_elements(coalesce(p_titles, '[]')) x)
  limit 1;

  if old.id is not null then
    update public.series
    set title_display = case when old.title_display = lower(old.title_display) and lower(p_title) = old.title_display
                             then p_title else title_display end,
        cover_url = coalesce(cover_url, p_cover_url)
    where id = old.id;
    return jsonb_build_object('seriesId', old.id, 'matchedExisting', 'title');
  end if;

  perform public.check_new_series_allowed();
  insert into public.series (title_display, title_english, format, cover_url, created_by)
  values (p_title, p_title, 'MANGA', p_cover_url, auth.uid())
  returning id into sid;
  perform public.add_series_names(sid, p_titles);
  return jsonb_build_object('seriesId', sid, 'matchedExisting', null);
end;
$$;

-- ---------------------------------------------------------------------------
-- Lookup settings (series added by name)
-- ---------------------------------------------------------------------------

-- The English publisher to keep to, and the title printed on the books.
create or replace function public.set_lookup_settings(p_series_id uuid, p_publisher text, p_titles jsonb) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.can_edit_series_setup(p_series_id) then
    raise exception 'Only the person who added this series can change how it''s looked up. Use Report a problem instead.'
      using errcode = '42501';
  end if;
  update public.series set publisher_en = nullif(left(btrim(coalesce(p_publisher, '')), 100), '') where id = p_series_id;
  perform public.add_series_names(p_series_id, p_titles);
end;
$$;

-- Replaces a series' single volumes with a list of ISBNs, numbered in order from 1. Volumes past
-- the end of the list become empty placeholders (the app hides them).
create or replace function public.set_volume_isbns(p_series_id uuid, p_isbns text[]) returns void
language plpgsql security definer set search_path = public as $$
declare n int := coalesce(cardinality(p_isbns), 0);
begin
  if not public.can_edit_series_setup(p_series_id) then
    raise exception 'Only the person who added this series can change how it''s looked up. Use Report a problem instead.'
      using errcode = '42501';
  end if;
  if n = 0 or n > 300 then raise exception 'give between 1 and 300 ISBNs' using errcode = '22023'; end if;
  if exists (select 1 from unnest(p_isbns) i where not public.isbn13_ok(i)) then
    raise exception 'These don''t look like ISBNs: %',
      (select string_agg(i, ', ') from unnest(p_isbns) i where not public.isbn13_ok(i)) using errcode = '22023';
  end if;
  update public.series set format = 'ISBN_LIST' where id = p_series_id;
  update public.volumes
  set isbn = null, cover_url = null, release_date = null, source = 'inferred'
  where series_id = p_series_id and edition = 'standard' and number > n;
  insert into public.volumes (series_id, number, edition, isbn, cover_url, source)
  select p_series_id, i::int, 'standard', p_isbns[i], null, 'manual' from generate_series(1, n) i
  on conflict (series_id, number, edition)
  do update set isbn = excluded.isbn, cover_url = null, source = 'manual';
end;
$$;

-- A built-in English edition (src/lib/catalog-search.ts), just added by name: its publisher,
-- status and volume ISBNs. Same rule as the lookup settings, except that when the series was
-- already in the catalog (someone else added it) nothing is changed and adding still works.
create or replace function public.set_known_edition(p_series_id uuid, p_publisher text, p_status text, p_isbns text[])
returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.can_edit_series_setup(p_series_id) then return; end if;
  update public.series
  set publisher_en = nullif(left(btrim(coalesce(p_publisher, '')), 100), ''),
      status = case when p_status in ('FINISHED', 'RELEASING', 'NOT_YET_RELEASED', 'CANCELLED', 'HIATUS')
                    then p_status else status end
  where id = p_series_id;
  perform public.set_volume_isbns(p_series_id, p_isbns);
end;
$$;

-- ---------------------------------------------------------------------------
-- Small fill-ins the app makes while showing a series
-- ---------------------------------------------------------------------------

-- Genres and tags from AniList, only for a series that has none yet.
create or replace function public.fill_series_genres(p_series_id uuid, p_genres text[], p_tags text[]) returns void
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then raise exception 'not signed in' using errcode = '42501'; end if;
  if cardinality(p_genres) > 20 or cardinality(p_tags) > 60
     or exists (select 1 from unnest(p_genres || p_tags) g where length(g) > 60) then
    raise exception 'too many genres or tags' using errcode = '22023';
  end if;
  update public.series set genres = coalesce(p_genres, '{}'), tags = coalesce(p_tags, '{}')
  where id = p_series_id and tags is null and anilist_id is not null;
end;
$$;

-- The Needs attention list, as the app works it out from the volumes. It may drop warnings
-- (their cause was fixed), reword one (same words before " for ", as in stillProblems in
-- supabase/functions/_shared/health.ts) and add
-- "No English volumes found"; nothing else.
create or replace function public.set_health_problems(p_series_id uuid, p_problems text[]) returns void
language plpgsql security definer set search_path = public as $$
declare
  stored text[];
begin
  if auth.uid() is null then raise exception 'not signed in' using errcode = '42501'; end if;
  if cardinality(p_problems) > 30 then raise exception 'too many problems' using errcode = '22023'; end if;
  select health_problems into stored from public.series where id = p_series_id;
  if stored is null then return; end if;
  if exists (
    select 1 from unnest(coalesce(p_problems, '{}')) p
    where length(p) > 200
       or not (p = any(stored)
               or p = 'No English volumes found'
               or exists (select 1 from unnest(stored) s
                          where regexp_replace(s, ' for .*$', '') = regexp_replace(p, ' for .*$', '')))
  ) then
    raise exception 'unknown problem' using errcode = '22023';
  end if;
  update public.series set health_problems = coalesce(p_problems, '{}') where id = p_series_id;
end;
$$;

-- "Report a problem": the server's health check looks the series over on its next run. At most
-- once every 10 minutes per series.
create or replace function public.request_series_check(p_series_id uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then raise exception 'not signed in' using errcode = '42501'; end if;
  update public.series set health_requested_at = now()
  where id = p_series_id
    and (health_requested_at is null or health_requested_at < now() - interval '10 minutes');
end;
$$;

-- ---------------------------------------------------------------------------
-- Who may call what
-- ---------------------------------------------------------------------------

do $$
declare f text;
begin
  foreach f in array array[
    'public.check_new_series_allowed()',
    'public.add_series_names(uuid, jsonb)'
  ] loop
    execute format('revoke all on function %s from public, anon, authenticated', f);
  end loop;
  foreach f in array array[
    'public.cover_url_allowed(text)',
    'public.isbn13_ok(text)',
    'public.can_edit_series_setup(uuid)',
    'public.add_series_from_anilist(integer, text, text, text, text, text, text, text, text, text, text[], jsonb)',
    'public.add_series_by_name(text, text, jsonb)',
    'public.set_lookup_settings(uuid, text, jsonb)',
    'public.set_volume_isbns(uuid, text[])',
    'public.set_known_edition(uuid, text, text, text[])',
    'public.fill_series_genres(uuid, text[], text[])',
    'public.set_health_problems(uuid, text[])',
    'public.request_series_check(uuid)'
  ] loop
    execute format('revoke all on function %s from public, anon', f);
    execute format('grant execute on function %s to authenticated', f);
  end loop;
end $$;
