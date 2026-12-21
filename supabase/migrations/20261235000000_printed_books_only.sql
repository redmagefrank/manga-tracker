-- The app tracks printed manga only: digital-only releases come out of it. The lookup no
-- longer takes an ebook's ISBN from any source (see isDigitalIsbn in volume-parse.ts) and reads
-- Wikipedia's digital-only notes; this clears what was saved before. Every row here was checked
-- against the series' Wikipedia list (and MangaUpdates). Nothing anyone marked is touched, and
-- nothing entered by hand. The list, with sources, is in the PR. Safe to run again.

-- 1. Books saved under an ISBN of Kodansha USA's digital imprint (978-1-68233, 978-1-64212,
--    978-1-64659): ALIVE 9-21, Nodame Cantabile 17-25, Princess Resurrection 8-20, Suzuka
--    16-18 and Yozakura Quartet 6-26 (Kodansha's digital-only continuations of Del Rey's print
--    runs), DAYS 1-22 and Fairy Tail: City Hero 1-4. Left for a person to decide: Perfect World
--    2-9 (marked; printed later under other ISBNs), The Drops of God 1-44 (Vertical printed some
--    of it, numbered its own way) and The Slime Diaries 1-4 (not known whether printed).
delete from public.volumes v
using public.series s
where s.id = v.series_id
  and v.isbn ~ '^978(168233|164212|164659)'
  and v.source <> 'manual'
  and not (coalesce(s.anilist_id, 0) in (33964, 104822) or lower(s.title_display) in (
    'the drops of god', 'the slime diaries: that time i got reincarnated as a slime'))
  and not exists (select 1 from public.user_volumes uv where uv.volume_id = v.id);

-- 2. Yozakura Quartet 27-34: the rest of Kodansha's digital-only run ("Kodansha revived
--    publication of the manga in English as a digital-only series"), under ISBNs Kodansha also
--    uses for print books, so only this series' are cleared. Del Rey printed 1-5.
delete from public.volumes v
using public.series s
where s.id = v.series_id
  and (s.anilist_id = 32060 or lower(s.title_display) = 'yozakura quartet')
  and v.edition = 'standard'
  and v.number between 6 and 34
  and v.source <> 'manual'
  and not exists (select 1 from public.user_volumes uv where uv.volume_id = v.id);

-- 3. Series that were never printed in English: DAYS ("Kodansha USA publishes the manga in a
--    digital-only format") and Fairy Tail: City Hero (MangaUpdates: "4 Vols - Complete;
--    digital"). Removed with their books, unless someone follows or marked one.
delete from public.series s
where (s.anilist_id in (86600, 104972) or lower(s.title_display) in ('days', 'fairy tail: city hero'))
  and not exists (select 1 from public.user_series us where us.series_id = s.id)
  and not exists (
    select 1 from public.user_volumes uv join public.volumes v on v.id = uv.volume_id where v.series_id = s.id
  );

-- 4. Negima! Omnibus 10-12 came out only as ebooks (Kodansha's print omnibuses stopped at 9):
--    no longer listed as missing in Needs attention.
update public.series s
set digital_only_books = array['omnibus:10', 'omnibus:11', 'omnibus:12']
where (s.anilist_id = 30015 or s.title_display = 'Negima! Magister Negi Magi')
  and s.digital_only_books is distinct from array['omnibus:10', 'omnibus:11', 'omnibus:12'];

-- Looked up again on the next run, with the new rules.
update public.series s
set volumes_synced_at = null
where s.anilist_id in (32060, 30219, 30419, 30424, 30430)
  and s.volumes_synced_at is not null;
