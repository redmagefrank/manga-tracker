-- Catalog sweep. The health check now looks at series as often as they need: daily while
-- something is missing (for three checks in a row, then weekly, and the app says a person
-- should look), weekly while still coming out, monthly once finished and complete. It records
-- how complete each series is (books and covers found, 0-100). Safe to run more than once.

alter table public.series
  add column if not exists completeness smallint,
  add column if not exists health_misses smallint not null default 0;
