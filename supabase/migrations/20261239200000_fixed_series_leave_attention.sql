-- Needs attention: a series leaves the list once it's fixed (Dec 26).

-- 1. Flagged series whose books changed since their warnings were worked out (by a data fix, a
--    cover found, an admin's edit). The hourly job and the Needs attention page work those
--    warnings out again from the saved books, without waiting for the next full lookup, which
--    for a series nobody follows can be a week or more away.
alter table public.series add column if not exists health_stale boolean not null default false;
create index if not exists series_health_stale_idx on public.series (id) where health_stale;

create or replace function public.mark_health_stale() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'INSERT' then
    update series s set health_stale = true
    where s.health_problems <> '{}' and not s.health_stale
      and s.id in (select series_id from new_rows);
  elsif tg_op = 'DELETE' then
    update series s set health_stale = true
    where s.health_problems <> '{}' and not s.health_stale
      and s.id in (select series_id from old_rows);
  else
    -- Only what the warnings are worked out from: not, say, the date a cover was last looked for.
    update series s set health_stale = true
    where s.health_problems <> '{}' and not s.health_stale
      and s.id in (
        select unnest(array[n.series_id, o.series_id])
        from new_rows n join old_rows o on o.id = n.id
        where (n.series_id, n.number, n.edition, n.isbn, n.source, n.release_date, n.covers_from, n.covers_to,
               n.cover_path, n.cover_link)
          is distinct from
              (o.series_id, o.number, o.edition, o.isbn, o.source, o.release_date, o.covers_from, o.covers_to,
               o.cover_path, o.cover_link));
  end if;
  return null;
end;
$$;
revoke all on function public.mark_health_stale() from public, anon, authenticated;

drop trigger if exists volumes_health_stale_insert on public.volumes;
create trigger volumes_health_stale_insert after insert on public.volumes
  referencing new table as new_rows for each statement execute function public.mark_health_stale();
drop trigger if exists volumes_health_stale_update on public.volumes;
create trigger volumes_health_stale_update after update on public.volumes
  referencing old table as old_rows new table as new_rows for each statement execute function public.mark_health_stale();
drop trigger if exists volumes_health_stale_delete on public.volumes;
create trigger volumes_health_stale_delete after delete on public.volumes
  referencing old table as old_rows for each statement execute function public.mark_health_stale();

-- A line marked as ended, or a book as ebook-only, clears warnings too.
create or replace function public.mark_line_health_stale() returns trigger
language plpgsql set search_path = public as $$
begin
  if new.health_problems <> '{}'
     and (new.line_ends is distinct from old.line_ends
          or new.digital_only_books is distinct from old.digital_only_books) then
    new.health_stale := true;
  end if;
  return new;
end;
$$;
revoke all on function public.mark_line_health_stale() from public, anon, authenticated;
drop trigger if exists series_line_health_stale on public.series;
create trigger series_line_health_stale before update of line_ends, digital_only_books on public.series
  for each row execute function public.mark_line_health_stale();

-- Warnings still in the wording from before Dec 21, which also counted books past a line's last
-- known one: worked out again.
update public.series set health_stale = true
where not health_stale and exists (select 1 from unnest(health_problems) p where p ~ '^Missing .* books for vol\. ');

-- 2. Possible duplicates also say which books both series list, so one wrong ISBN doesn't read
--    as "this series has one book" (Komi Can't Communicate).
drop function if exists public.possible_duplicates();
create function public.possible_duplicates()
returns table (series_a uuid, title_a text, series_b uuid, title_b text, shared integer, books_a jsonb, books_b jsonb)
language sql stable security definer set search_path = public as $$
  select a.series_id, sa.title_display, b.series_id, sb.title_display, count(distinct a.isbn)::integer,
         jsonb_agg(distinct jsonb_build_object('edition', a.edition, 'number', a.number)),
         jsonb_agg(distinct jsonb_build_object('edition', b.edition, 'number', b.number))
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
