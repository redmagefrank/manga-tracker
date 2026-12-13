-- Bug reports sent from the app's ☰ menu: what went wrong in the person's words, an optional
-- screenshot, and the app version and phone they were using. Each is emailed to the app's
-- owner right away (the bug-report function) and kept here so none get lost.
create table if not exists public.bug_reports (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  message text not null check (length(message) between 1 and 5000),
  screenshot_path text,
  app_version text,
  device text,
  platform text,
  created_at timestamptz not null default now(),
  emailed_at timestamptz
);
alter table public.bug_reports enable row level security;
drop policy if exists send_own_bug_reports on public.bug_reports;
create policy send_own_bug_reports on public.bug_reports for insert to authenticated
  with check (user_id = auth.uid());
drop policy if exists read_own_bug_reports on public.bug_reports;
create policy read_own_bug_reports on public.bug_reports for select to authenticated
  using (user_id = auth.uid());
grant select, insert on public.bug_reports to authenticated;

-- Screenshots: private; each person can only add files under their own folder.
insert into storage.buckets (id, name, public)
values ('bug-screenshots', 'bug-screenshots', false)
on conflict (id) do nothing;
drop policy if exists upload_own_bug_screenshots on storage.objects;
create policy upload_own_bug_screenshots on storage.objects for insert to authenticated
  with check (bucket_id = 'bug-screenshots' and (storage.foldername(name))[1] = auth.uid()::text);
