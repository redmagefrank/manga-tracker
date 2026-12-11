-- Phone notifications. The Android app saves its Expo push token here after you allow
-- notifications; the alert job (supabase/functions/volume-alerts) sends to every token of
-- the person it is emailing. Safe to run more than once.

create table if not exists public.push_tokens (
  token      text primary key,
  user_id    uuid not null references auth.users(id) on delete cascade,
  platform   text not null default 'android',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists push_tokens_user_idx on public.push_tokens (user_id);

alter table public.push_tokens enable row level security;
drop policy if exists own_push_tokens on public.push_tokens;
create policy own_push_tokens on public.push_tokens for select to authenticated using (user_id = auth.uid());
drop policy if exists remove_own_push_tokens on public.push_tokens;
create policy remove_own_push_tokens on public.push_tokens for delete to authenticated using (user_id = auth.uid());

-- Saves this phone's token for the signed-in person. A phone that changes hands (someone
-- else signs in on it) moves to the new person, which a plain insert policy couldn't do.
create or replace function public.register_push_token(p_token text, p_platform text default 'android')
returns void
language sql
security definer
set search_path = public
as $$
  insert into public.push_tokens (token, user_id, platform)
  values (p_token, auth.uid(), p_platform)
  on conflict (token) do update set user_id = excluded.user_id, platform = excluded.platform, updated_at = now();
$$;
revoke all on function public.register_push_token(text, text) from public, anon;
grant execute on function public.register_push_token(text, text) to authenticated;
