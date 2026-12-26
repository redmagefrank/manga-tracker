-- Fixes from rechecking the 17 Dec 2026 security review (26 Dec 2026).
-- Safe to run again. Doesn't touch the catalogue jobs: they use the service role, which keeps
-- every right it had.

-- ---------------------------------------------------------------------------
-- Covers found by phones (finding 3)
-- ---------------------------------------------------------------------------

-- Any account could claim the cover of any AniList title, for everyone and for good. The server
-- now looks every listed title's cover up itself, so only an admin's phone still shares one, and
-- never a book the catalogue lists under another series. Other phones use what they find
-- themselves, without sharing it (the app ignores the answer).
create or replace function public.save_found_cover(p_anilist_id integer, p_isbn text) returns void
language sql security definer set search_path = public as $$
  insert into public.found_covers (anilist_id, english_isbn)
  select p_anilist_id, p_isbn
  where public.is_admin()
    and p_isbn ~ '^97[89][0-9]{10}$'
    -- The server's own lookup for the title index comes first.
    and not exists (
      select 1 from public.title_index t where t.anilist_id = p_anilist_id and t.english_isbn is not null
    )
    and not exists (
      select 1 from public.volumes v join public.series s on s.id = v.series_id
      where v.isbn = p_isbn and s.anilist_id is distinct from p_anilist_id
    )
  on conflict (anilist_id) do nothing;
$$;

-- The ones already shared that are another series' book (a spin-off showing the main series' cover).
delete from public.found_covers f
where exists (
  select 1 from public.volumes v join public.series s on s.id = v.series_id
  where v.isbn = f.english_isbn and s.anilist_id is distinct from f.anilist_id
);

-- ---------------------------------------------------------------------------
-- Adding series: what it may do to a series that's already there
-- ---------------------------------------------------------------------------

-- Tying a series added by name to an AniList id now counts towards the daily limit as well as
-- creating one: a wrong id sticks, and the names come from the phone.
create or replace function public.check_new_series_allowed() returns void
language plpgsql security definer set search_path = public, admin as $$
declare
  cap int := coalesce((select value::int from admin.settings where key = 'new_series_per_day'), 25);
begin
  if auth.uid() is null then raise exception 'not signed in' using errcode = '42501'; end if;
  if public.is_admin() then return; end if;
  if (select count(*) from public.series where created_by = auth.uid() and created_at > now() - interval '1 day')
     + (select count(*) from admin.catalog_changes
        where changed_by = auth.uid() and changed_at > now() - interval '1 day'
          and table_name = 'series' and op = 'UPDATE' and changes ? 'anilist_id') >= cap then
    raise exception 'You''ve added a lot of new series today. Try again tomorrow.' using errcode = '54000';
  end if;
end;
$$;

-- As in 20261231700000_checked_catalog_writes.sql, except: names are added only to a series this
-- call creates or ties to AniList (or by an admin). Before, anyone could add any names to any
-- series, and the server looks books up by those names.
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
      perform public.check_new_series_allowed();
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

  if matched is distinct from 'anilist' or public.is_admin() then
    perform public.add_series_names(sid, p_titles);
  end if;
  return jsonb_build_object('seriesId', sid, 'matchedExisting', matched);
end;
$$;

-- The Needs attention list: as before, but only for someone who follows the series (or an
-- admin), so an account can't clear the warnings of the whole catalogue. For anyone else it does
-- nothing, without an error.
create or replace function public.set_health_problems(p_series_id uuid, p_problems text[]) returns void
language plpgsql security definer set search_path = public as $$
declare
  stored text[];
begin
  if auth.uid() is null then raise exception 'not signed in' using errcode = '42501'; end if;
  if cardinality(p_problems) > 30 then raise exception 'too many problems' using errcode = '22023'; end if;
  if not public.is_admin() and not exists (
    select 1 from public.user_series where series_id = p_series_id and user_id = auth.uid()
  ) then return; end if;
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

-- ---------------------------------------------------------------------------
-- Size and rate limits (finding 6)
-- ---------------------------------------------------------------------------

-- Bug reports email the owner: at most 20 a day per person.
create or replace function public.limit_bug_reports() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is not null and (
    select count(*) from public.bug_reports where user_id = auth.uid() and created_at > now() - interval '1 day'
  ) >= 20 then
    raise exception 'You''ve sent a lot of reports today. Try again tomorrow.' using errcode = '54000';
  end if;
  new.created_at := now();  -- not the phone's to set: the limit counts by it
  return new;
end;
$$;
drop trigger if exists limit_bug_reports on public.bug_reports;
create trigger limit_bug_reports before insert on public.bug_reports
  for each row execute function public.limit_bug_reports();

alter table public.bug_reports drop constraint if exists bug_reports_details_length;
alter table public.bug_reports add constraint bug_reports_details_length check (
  length(app_version) <= 200 and length(device) <= 200 and length(platform) <= 50 and length(screenshot_path) <= 200);

-- A report's screenshot must be the sender's own, and only the server marks a report as emailed.
drop policy if exists send_own_bug_reports on public.bug_reports;
create policy send_own_bug_reports on public.bug_reports for insert to authenticated
  with check (user_id = auth.uid() and emailed_at is null
              and (screenshot_path is null or (storage.foldername(screenshot_path))[1] = auth.uid()::text));

-- Screenshots: pictures only, up to 10 MB, and at most 20 a day per person.
update storage.buckets
set file_size_limit = 10485760, allowed_mime_types = array['image/jpeg', 'image/png', 'image/webp', 'image/heic', 'image/heif']
where id = 'bug-screenshots';

create or replace function public.may_add_screenshot() returns boolean
language sql stable security definer set search_path = public as $$
  select auth.uid() is not null and (
    select count(*) from storage.objects
    where bucket_id = 'bug-screenshots' and (storage.foldername(name))[1] = auth.uid()::text
      and created_at > now() - interval '1 day'
  ) < 20
$$;
drop policy if exists upload_own_bug_screenshots on storage.objects;
create policy upload_own_bug_screenshots on storage.objects for insert to authenticated
  with check (bucket_id = 'bug-screenshots' and (storage.foldername(name))[1] = auth.uid()::text
              and public.may_add_screenshot());

-- Usage notes: past 500 a day per person, the rest are dropped without an error.
create or replace function public.limit_usage_events() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is not null and (
    select count(*) from public.usage_events where user_id = auth.uid() and created_at > now() - interval '1 day'
  ) >= 500 then
    return null;
  end if;
  new.created_at := now();
  return new;
end;
$$;
create index if not exists usage_events_user_day_idx on public.usage_events (user_id, created_at);
drop trigger if exists limit_usage_events on public.usage_events;
create trigger limit_usage_events before insert on public.usage_events
  for each row execute function public.limit_usage_events();

-- Free text on a library entry.
alter table public.user_series drop constraint if exists user_series_text_length;
alter table public.user_series add constraint user_series_text_length check (
  length(notes) <= 10000 and length(read_source) <= 200 and length(read_url) <= 2000);

-- ---------------------------------------------------------------------------
-- Rights nobody needs
-- ---------------------------------------------------------------------------

-- Row rules already keep signed-out callers from every table, as no rule names them. Without
-- the rights themselves, a rule written wrongly later can't open a table to them either.
revoke all on all tables in schema public from anon;
alter default privileges in schema public revoke all on tables from anon;
-- Row rules don't cover these three.
revoke truncate, references, trigger on all tables in schema public from authenticated;
alter default privileges in schema public revoke truncate, references, trigger on tables from authenticated;

revoke all on function public.clear_marks_on_unfollow() from public, anon, authenticated;
revoke all on function public.limit_bug_reports() from public, anon, authenticated;
revoke all on function public.limit_usage_events() from public, anon, authenticated;
revoke all on function public.may_add_screenshot() from public, anon;
grant execute on function public.may_add_screenshot() to authenticated;

alter function public.find_series_by_titles(text[]) set search_path = public;
alter function public.volumes_recheck_cover() set search_path = public;
alter function public.volumes_trash_cover_copy() set search_path = public;
