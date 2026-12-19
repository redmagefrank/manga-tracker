-- Removing a series from your library (or wishlist) now also clears what you marked on its
-- books. Until now only the follow (public.user_series) was deleted: Owned / Read / Wishlist /
-- Preordered marks (public.user_volumes) and read chapters (public.user_chapters) stayed
-- behind, so adding the series again brought every old mark back, and the leftovers still
-- counted in the admin usage totals.
--
-- After this, removing a series deletes, for that person only:
--   - their marks on every book of the series (all editions),
--   - their read chapters of the series,
--   - alerts about its books that haven't been sent yet (sent ones stay as history).
-- Adding it again starts from a clean slate.
--
-- When the series itself is deleted (catalog clean-up or a merge), its follows go by cascade
-- and this does nothing: books moved to another series before the delete keep their marks.
-- Safe to run again.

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

  delete from public.user_chapters uc
  using public.chapters c
  where uc.user_id = old.user_id
    and c.id = uc.chapter_id
    and c.series_id = old.series_id;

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

drop trigger if exists clear_marks_on_unfollow on public.user_series;
create trigger clear_marks_on_unfollow
after delete on public.user_series
for each row execute function public.clear_marks_on_unfollow();

-- One-time clean-up: marks already left behind by earlier removals (books of series the person
-- no longer follows). On 2026-12-19 that was 2 owned-and-read books (The Slime Diaries) and
-- 79 rows with nothing marked.
delete from public.user_volumes uv
using public.volumes v
where v.id = uv.volume_id
  and not exists (
    select 1 from public.user_series us
    where us.user_id = uv.user_id and us.series_id = v.series_id
  );

delete from public.user_chapters uc
using public.chapters c
where c.id = uc.chapter_id
  and not exists (
    select 1 from public.user_series us
    where us.user_id = uc.user_id and us.series_id = c.series_id
  );
