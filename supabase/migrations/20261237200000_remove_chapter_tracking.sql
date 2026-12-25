-- Chapters are no longer tracked: the app is about printed books only (Frank, 2026-12-25).
-- Drops the two chapter tables, which were never used (both empty on 2026-12-25), and takes
-- read chapters out of the clean-up that runs when a series is removed. Read marks on books
-- (public.user_volumes) and new-volume alerts are not touched.
--
-- The empty chapter columns on public.volumes (first_chapter, last_chapter) and
-- public.user_series (current_chapter, read_source, read_url) stay for now: phones that haven't
-- taken this app update yet still ask for them, and would fail to load the library without them.
-- Safe to run again.

-- Stops instead of deleting anything if a chapter was saved after all.
do $$
declare
  t text;
  found boolean;
begin
  foreach t in array array['public.user_chapters', 'public.chapters'] loop
    if to_regclass(t) is not null then
      execute format('select exists (select 1 from %s)', t) into found;
      if found then
        raise exception '% has rows: look at them before dropping it', t;
      end if;
    end if;
  end loop;
end $$;

-- As in 20261234800000_library_removal_clears_marks.sql, without the read chapters.
create or replace function public.clear_marks_on_unfollow()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  -- The series is gone (cascade from its delete): leave marks alone.
  if not exists (select 1 from public.series where id = old.series_id) then
    return old;
  end if;

  delete from public.user_volumes uv
  using public.volumes v
  where uv.user_id = old.user_id
    and v.id = uv.volume_id
    and v.series_id = old.series_id;

  delete from public.volume_alerts va
  using public.volumes v
  where va.user_id = old.user_id
    and va.sent_at is null
    and v.id = va.volume_id
    and v.series_id = old.series_id;

  return old;
end;
$$;

revoke all on function public.clear_marks_on_unfollow() from public;

drop table if exists public.user_chapters;
drop table if exists public.chapters;
