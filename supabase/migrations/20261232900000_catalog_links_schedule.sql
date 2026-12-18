-- Cover links and copies for series nobody follows get their own run every 10 minutes (at :09,
-- :19, ...), mode "catalog-links". In the catalog lane's run they came last, and adding series
-- often used up its time first, so links and copies were skipped. Safe to run again.
do $$
declare cmd text;
begin
  if exists (select 1 from pg_namespace where nspname = 'cron') then
    execute 'select command from cron.job where jobname = $1' into cmd using 'volume-alerts-refresh';
    if cmd is not null and position('"mode": "refresh"' in cmd) > 0 then
      perform cron.schedule('volume-alerts-catalog-links', '9-59/10 * * * *',
        replace(cmd, '"mode": "refresh"', '"mode": "catalog-links"'));
    end if;
  end if;
end $$;
