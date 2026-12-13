-- When each series' publication status (ongoing, finished, on hiatus) was last read from
-- AniList. The hourly job refreshes the oldest ones, so a series going on or off hiatus shows.
alter table public.series add column if not exists status_checked_at timestamptz;
