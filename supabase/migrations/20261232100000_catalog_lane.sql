-- Catalog sweep, slow lane. The server job (mode "catalog", every 10 minutes) adds the most
-- popular manga nobody follows yet, with their English volumes, and keeps a checked cover link
-- for each volume of a series nobody follows (no cover file is copied for those, so storage
-- stays for followed series). Safe to run more than once.

-- When the lane last looked at a search-index title (added it, or found no English books).
alter table public.title_index add column if not exists catalog_checked_at timestamptz;
create index if not exists title_index_catalog_due on public.title_index (catalog_checked_at nulls first, popularity desc);

-- A cover link the server checked works; the app shows it when there's no saved copy.
alter table public.volumes add column if not exists cover_link text;

-- A new ISBN means a different book: its checked link no longer applies either.
create or replace function public.volumes_recheck_cover() returns trigger
language plpgsql as $$
begin
  if new.isbn is distinct from old.isbn
     or (new.source = 'manual' and new.cover_url is distinct from old.cover_url) then
    new.cover_path := null;
    new.cover_checked_at := null;
    new.cover_link := null;
  end if;
  return new;
end;
$$;

-- Run the lane every 10 minutes, five minutes after the cover index: the same call as the
-- hourly job, with mode "catalog". Only where the hourly job is scheduled.
do $$
declare cmd text;
begin
  if exists (select 1 from pg_namespace where nspname = 'cron') then
    execute 'select command from cron.job where jobname = $1' into cmd using 'volume-alerts-refresh';
    if cmd is not null and position('"mode": "refresh"' in cmd) > 0 then
      perform cron.schedule('volume-alerts-catalog', '5-59/10 * * * *',
        replace(cmd, '"mode": "refresh"', '"mode": "catalog"'));
    end if;
  end if;
end $$;
