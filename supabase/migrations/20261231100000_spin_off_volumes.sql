-- Bleach Short Story Edition (a one-shot) picked up every Bleach volume: its Japanese title on
-- AniList is "BLEACH", and that name was searched too. The lookup no longer searches a
-- spin-off by its parent's name (ownNames). This removes what was already saved, for every
-- series: a book that also belongs to a series whose name starts this one's ("Bleach" for
-- "Bleach Short Story Edition"), and the extra volumes of any one-shot. Books entered by hand
-- stay. The series are then read again by the hourly job. Safe to run again.
with keyed as (
  select id, format, lower(regexp_replace(coalesce(title_english, title_display), '[^a-zA-Z0-9]', '', 'g')) as k
  from public.series
),
parents_books as (
  select v.id
  from public.volumes v
  join keyed s on s.id = v.series_id
  where v.isbn is not null
    and v.source is distinct from 'manual'
    and exists (
      select 1
      from public.volumes pv
      join keyed p on p.id = pv.series_id
      where pv.isbn = v.isbn
        and p.id <> s.id
        and length(p.k) >= 3
        and s.k like p.k || '_%'
    )
),
one_shot_extras as (
  select v.id
  from public.volumes v
  join keyed s on s.id = v.series_id and s.format = 'ONE_SHOT'
  where v.source is distinct from 'manual'
    and (select count(*) from public.volumes o where o.series_id = s.id) > 1
),
gone as (
  delete from public.volumes v
  where v.id in (select id from parents_books union select id from one_shot_extras)
  returning v.series_id
)
update public.series s
set volumes_synced_at = null
where s.id in (select series_id from gone);

-- Bleach Short Story Edition itself: in English it was only ever digital (the app lists
-- printed books only), so the series is removed, with anyone's library or wishlist entry for
-- it. It no longer passes the search filter either (no English book of its own).
delete from public.series
where anilist_id = 41330
   or lower(title_display) = 'bleach short story edition';
