-- English covers in search from the first moment: each title in the search index (the 10,000
-- most popular manga) gets its English volume 1 ISBN, looked up ahead of time by the server
-- job ("cover-index" mode), so search shows the English cover without asking Open Library.
alter table public.title_index add column if not exists english_isbn text;
-- When the lookup ran; with no ISBN it means no English volume 1 was found (checked again later).
alter table public.title_index add column if not exists cover_checked_at timestamptz;
create index if not exists title_index_cover_due on public.title_index (cover_checked_at nulls first, popularity desc);

-- Run the lookup every 10 minutes, a batch at a time: the same call as the hourly job, with
-- mode "cover-index". Only where the hourly job is scheduled (skipped in a test database).
do $$
declare cmd text;
begin
  if exists (select 1 from pg_namespace where nspname = 'cron') then
    execute 'select command from cron.job where jobname = $1' into cmd using 'volume-alerts-refresh';
    if cmd is not null and position('"mode": "refresh"' in cmd) > 0 then
      perform cron.schedule('volume-alerts-cover-index', '*/10 * * * *',
        replace(cmd, '"mode": "refresh"', '"mode": "cover-index"'));
    end if;
  end if;
end $$;
