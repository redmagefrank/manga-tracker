-- Two MangaUpdates series matched to the one-chapter original on AniList instead of the full
-- series (Dec 26). The matching no longer does this (see pickAniListMatch). Nothing is removed.
-- Safe to run again, and does nothing on a database without these rows.

-- You and I Are Polar Opposites: the catalogue entry holds the full series' 8 books, so the
-- entry itself becomes the full series. Its id, books and readers' marks stay.
update public.series s
set anilist_id = 147997,
    title_display = 'You and I Are Polar Opposites',
    title_english = 'You and I Are Polar Opposites',
    format = 'MANGA',
    cover_url = 'https://s4.anilist.co/file/anilistcdn/media/manga/cover/large/bx147997-QSf3nuWPkYcE.jpg',
    cover_color = '#f15dbb',
    genres = array['Comedy', 'Drama', 'Romance', 'Slice of Life']
where s.id = '148a9c16-62e9-4660-9fa5-e34c1c3cf1bc'
  and s.anilist_id = 128194
  and not exists (select 1 from public.series o where o.anilist_id = 147997);

-- The list points at the full series: Komi Can't Communicate and You and I Are Polar Opposites.
update public.english_index set anilist_id = 97852 where mu_id = 76377197465 and anilist_id = 86813;
update public.english_index set anilist_id = 147997 where mu_id = 73921502966 and anilist_id = 128194;
update public.title_index set english_print = true where anilist_id in (97852, 147997);
update public.title_index set english_print = false where anilist_id in (86813, 128194);
