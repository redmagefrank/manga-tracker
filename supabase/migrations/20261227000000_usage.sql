-- Usage: the app notes when someone opens it, adds a series to their collection and marks
-- volumes owned. People can only add their own rows and can't read any back; the owner reads
-- the per-person summary in admin.usage_summary (Supabase Table Editor, schema "admin").
create table if not exists public.usage_events (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  kind text not null check (kind in ('open', 'series_added', 'volumes_marked')),
  count integer not null default 1 check (count between 1 and 10000),
  created_at timestamptz not null default now()
);
create index if not exists usage_events_user_time on public.usage_events (user_id, created_at desc);
alter table public.usage_events enable row level security;
drop policy if exists log_own_usage on public.usage_events;
create policy log_own_usage on public.usage_events for insert to authenticated
  with check (user_id = auth.uid());
grant insert on public.usage_events to authenticated;

-- Not exposed through the API: only the dashboard and SQL editor see this schema.
create schema if not exists admin;
revoke all on schema admin from public, anon, authenticated;

create or replace view admin.usage_summary as
select
  u.email,
  u.created_at::date as joined,
  max(e.created_at) filter (where e.kind = 'open') as last_opened,
  count(*) filter (where e.kind = 'open' and e.created_at > now() - interval '7 days') as opens_7d,
  count(*) filter (where e.kind = 'open' and e.created_at > now() - interval '30 days') as opens_30d,
  coalesce(sum(e.count) filter (where e.kind = 'series_added' and e.created_at > now() - interval '30 days'), 0)
    as series_added_30d,
  coalesce(sum(e.count) filter (where e.kind = 'volumes_marked' and e.created_at > now() - interval '30 days'), 0)
    as volumes_marked_30d,
  (select count(*) from public.user_series s where s.user_id = u.id and not s.wishlist) as series_now,
  (select count(*) from public.user_volumes v where v.user_id = u.id and v.owned) as volumes_owned_now
from auth.users u
left join public.usage_events e on e.user_id = u.id
group by u.id, u.email, u.created_at
order by last_opened desc nulls last;
revoke all on admin.usage_summary from public, anon, authenticated;
