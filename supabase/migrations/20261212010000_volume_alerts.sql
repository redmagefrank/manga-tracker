-- New-volume alerts. The alert job (supabase/functions/volume-alerts) records every
-- announcement and release it has seen for each person, so nothing is sent twice.
-- notify = false marks volumes that were already listed when alerts started (or old
-- releases found late): recorded, never sent.

create table if not exists public.volume_alerts (
  user_id    uuid not null references auth.users(id) on delete cascade,
  volume_id  uuid not null references public.volumes(id) on delete cascade,
  kind       text not null check (kind in ('announced', 'released')),
  notify     boolean not null default true,
  created_at timestamptz not null default now(),
  sent_at    timestamptz,
  primary key (user_id, volume_id, kind)
);
create index if not exists volume_alerts_pending_idx on public.volume_alerts (user_id) where notify and sent_at is null;

alter table public.volume_alerts enable row level security;
-- People can read their own alert history; only the alert job (service role) writes.
drop policy if exists own_alerts on public.volume_alerts;
create policy own_alerts on public.volume_alerts for select to authenticated using (user_id = auth.uid());

-- When alerts started for a followed series (null = not yet: the next check records what exists).
alter table public.user_series add column if not exists alerts_baselined_at timestamptz;
