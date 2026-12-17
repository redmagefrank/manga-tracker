-- Cover copies every 10 minutes (at :08, :18, ...), a few volumes at a time: the hourly run of
-- 25 hit the edge function's CPU limit after 3 covers. :08 falls between the search-index cover
-- lookup (:02) and the catalog lane (:05), and after the hourly refresh. Safe to run again.
do $$
declare cmd text;
begin
  if exists (select 1 from pg_namespace where nspname = 'cron') then
    execute 'select command from cron.job where jobname = $1' into cmd using 'volume-alerts-refresh';
    if cmd is not null and position('"mode": "refresh"' in cmd) > 0 then
      perform cron.schedule('volume-alerts-covers', '8-59/10 * * * *',
        replace(cmd, '"mode": "refresh"', '"mode": "covers"'));
    end if;
  end if;
end $$;
