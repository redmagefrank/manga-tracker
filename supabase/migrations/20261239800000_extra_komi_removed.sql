-- The one-chapter original of Komi Can't Communicate ("Komi-san wa Komyushou desu.", AniList
-- 86813) was added with the full series' 37 volume numbers and no books (Dec 26). Removed on
-- Frank's word; the real Komi Can't Communicate isn't touched. A full copy is kept first.
-- Left alone if anyone follows or marked it, or it has a real book by then. Safe to run again.
create table if not exists admin.removed_series_20261226 (
  id uuid primary key,
  series_row jsonb not null,
  volumes jsonb,
  titles jsonb,
  saved_at timestamptz not null default now()
);
alter table admin.removed_series_20261226 enable row level security;

insert into admin.removed_series_20261226 (id, series_row, volumes, titles)
select s.id, to_jsonb(s),
       (select jsonb_agg(to_jsonb(v)) from public.volumes v where v.series_id = s.id),
       (select jsonb_agg(to_jsonb(t)) from public.series_titles t where t.series_id = s.id)
from public.series s
where s.id = '882f515e-3b0f-4b8c-a575-a18fe813f97e'
  and s.anilist_id = 86813
  and not exists (select 1 from public.user_series u where u.series_id = s.id)
  and not exists (
    select 1 from public.user_volumes u join public.volumes v on v.id = u.volume_id where v.series_id = s.id)
  and not exists (
    select 1 from public.volumes v where v.series_id = s.id and (v.isbn is not null or v.source <> 'inferred'))
  and not exists (select 1 from public.bug_reports b where b.series_id = s.id)
on conflict (id) do nothing;

delete from public.series s
using admin.removed_series_20261226 c
where s.id = c.id
  and s.id = '882f515e-3b0f-4b8c-a575-a18fe813f97e'
  and not exists (select 1 from public.user_series u where u.series_id = s.id)
  and not exists (
    select 1 from public.user_volumes u join public.volumes v on v.id = u.volume_id where v.series_id = s.id)
  and not exists (
    select 1 from public.volumes v where v.series_id = s.id and (v.isbn is not null or v.source <> 'inferred'));
