-- The hourly job ("refresh") had been stopped by the edge function's CPU-time limit every hour,
-- after the health check and before the cover copies, title index and cleanup ran, so no cover
-- was copied since early on December 17. The cover copies now run on their own (mode "covers",
-- hourly at :38), and the search-index cover lookup moves off the top of the hour (it shared a
-- worker with the refresh and was stopped with it). Safe to run more than once.
do $$
declare cmd text;
begin
  if exists (select 1 from pg_namespace where nspname = 'cron') then
    execute 'select command from cron.job where jobname = $1' into cmd using 'volume-alerts-refresh';
    if cmd is not null and position('"mode": "refresh"' in cmd) > 0 then
      perform cron.schedule('volume-alerts-covers', '38 * * * *',
        replace(cmd, '"mode": "refresh"', '"mode": "covers"'));
      perform cron.schedule('volume-alerts-cover-index', '2-59/10 * * * *',
        replace(cmd, '"mode": "refresh"', '"mode": "cover-index"'));
    end if;
  end if;
end $$;
