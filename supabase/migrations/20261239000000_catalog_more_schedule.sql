-- Series known only from MangaUpdates, and looking up again series nobody follows, get their own
-- run every 10 minutes (at :01, :11, ...), mode "catalog-more". In the run that adds series they
-- came last, and adding used up its time first, so they were skipped. Safe to run again.
do $$
declare cmd text;
begin
  if exists (select 1 from pg_namespace where nspname = 'cron') then
    execute 'select command from cron.job where jobname = $1' into cmd using 'volume-alerts-refresh';
    if cmd is not null and position('"mode": "refresh"' in cmd) > 0 then
      perform cron.schedule('volume-alerts-catalog-more', '1-59/10 * * * *',
        replace(cmd, '"mode": "refresh"', '"mode": "catalog-more"'));
    end if;
  end if;
end $$;
