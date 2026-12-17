-- "Report a problem" on a series page sends the app's owner a report (through the bug report
-- email), saying which series and what's wrong. Saved as a bug report with these two filled in.
-- Safe to run again.
alter table public.bug_reports
  add column if not exists series_id uuid references public.series (id) on delete set null,
  add column if not exists problem text;
alter table public.bug_reports drop constraint if exists bug_reports_problem_check;
alter table public.bug_reports add constraint bug_reports_problem_check
  check (problem is null or problem in ('missing_volumes', 'wrong_cover', 'wrong_details', 'other'));
