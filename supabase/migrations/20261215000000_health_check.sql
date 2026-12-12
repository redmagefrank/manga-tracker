-- Health check. The alert job looks over every followed series about once a week (and soon
-- after "Report a problem"), retries anything wrong, and records here what it couldn't fix,
-- which the app lists under "Needs attention". Safe to run more than once.

alter table public.series
  add column if not exists health_problems text[] not null default '{}',
  add column if not exists health_checked_at timestamptz,
  add column if not exists health_requested_at timestamptz;
