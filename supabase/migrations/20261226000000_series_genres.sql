-- Each series' genres (from AniList), for the genre filter on My Manga and the Wishlist.
-- Filled when a series is added and by the daily status check for existing ones.
alter table public.series add column if not exists genres text[];
-- Re-read every series' status (and now genres) on the next runs, so genres fill in quickly.
update public.series set status_checked_at = null where genres is null and anilist_id is not null;
