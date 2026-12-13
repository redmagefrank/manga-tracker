-- Each series' genres and main tags (from AniList), for the genre filter on My Manga and the
-- Wishlist: genres like Action or Romance, audiences like Shounen or Seinen, and themes like
-- Isekai. Filled when a series is added and by the daily status check for existing ones.
alter table public.series add column if not exists genres text[];
alter table public.series add column if not exists tags text[];
-- Re-read every series' status (and now genres and tags) on the next runs, so they fill in.
update public.series set status_checked_at = null where tags is null and anilist_id is not null;
