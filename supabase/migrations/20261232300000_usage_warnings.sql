-- Usage warnings: the server job emails the owner when cover storage nears its cap or the
-- database nears the free plan's 500 MB. This remembers the step last warned about, so each
-- step is emailed once. Server only (no policies: the app can't read or change it).
-- Safe to run more than once.
create table if not exists public.usage_warnings (
  key        text primary key,
  step       smallint not null default 0,
  updated_at timestamptz not null default now()
);
alter table public.usage_warnings enable row level security;

-- The database's size, for the warning (the job can't run SQL directly).
create or replace function public.database_size_bytes() returns bigint
language sql security definer set search_path = public as $$
  select pg_database_size(current_database());
$$;
revoke all on function public.database_size_bytes() from public, anon, authenticated;
grant execute on function public.database_size_bytes() to service_role;
