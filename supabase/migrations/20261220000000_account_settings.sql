-- Account settings: email alerts on or off and how often, and hiding adult (18+) titles.
-- One row per person, created when they first change a setting (no row = the defaults).
create table if not exists public.user_settings (
  user_id         uuid primary key references auth.users(id) on delete cascade default auth.uid(),
  email_alerts    boolean not null default true,
  alert_frequency text not null default 'instant' check (alert_frequency in ('instant', 'weekly')),
  hide_adult      boolean not null default false,
  last_digest_at  timestamptz,
  updated_at      timestamptz not null default now()
);

alter table public.user_settings enable row level security;
grant select, insert, update, delete on public.user_settings to authenticated;

drop policy if exists "own settings" on public.user_settings;
create policy "own settings" on public.user_settings
  for all to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

-- "Delete my account": removes the signed-in person and, through the cascades, everything
-- of theirs (library, volumes, alerts, phones, settings). The shared catalogue stays.
create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'Not signed in';
  end if;
  delete from auth.users where id = auth.uid();
end;
$$;

revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;
