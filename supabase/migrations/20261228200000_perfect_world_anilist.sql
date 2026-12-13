-- Perfect World (Rie Aruga, Kodansha) was linked to a different AniList entry with the same
-- name (32485), so its picture, genres and status came from that manga. Relinked to Rie
-- Aruga's entry; the hourly job then fills in its picture, genres, tags and status from
-- AniList. Until then My Manga shows the volume 1 cover. Skipped if another series already
-- has that entry. Safe to run again.
update public.series s
set anilist_id = 93433,
    cover_url = null,
    genres = null,
    tags = null,
    status_checked_at = null
where s.anilist_id = 32485
  and lower(coalesce(s.title_english, s.title_display)) = 'perfect world'
  and not exists (select 1 from public.series o where o.anilist_id = 93433);
