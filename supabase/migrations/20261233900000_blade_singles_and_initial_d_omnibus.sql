-- Blade of the Immortal (AniList 30658): Dark Horse's English singles 1-9, 12, 19 and 21-25 were
-- empty placeholders, and vol. 31 was missing. The sweep never looks these up: it skips any
-- single a collected book covers (the Deluxe line covers 1-31), and Dark Horse's listings give
-- each book a subtitle ("Cry of the Worm") rather than the number. Each ISBN below was checked
-- against Open Library, a bookseller listing or Anime News Network.
--
-- Initial D (AniList 30375): omnibus 11 (Vol. 21-22) had no ISBN, and omnibus 13 (Vol. 25-26,
-- out March 2, 2027) wasn't listed yet. Kodansha/Penguin Random House list both.
--
-- Entered as by hand, so a refresh can't change them. Nobody's marks are touched. Safe to run
-- again.
with fix (anilist_id, edition, number, isbn, covers_from, covers_to, release_date) as (
  values
    (30658, 'standard', 1, '9781569712399', null::int, null::int, null::date),
    (30658, 'standard', 2, '9781569713006', null, null, null),
    (30658, 'standard', 3, '9781569713570', null, null, null),
    (30658, 'standard', 4, '9781569714126', null, null, null),
    (30658, 'standard', 5, '9781569714447', null, null, null),
    (30658, 'standard', 6, '9781569714690', null, null, null),
    (30658, 'standard', 7, '9781569715314', null, null, null),
    (30658, 'standard', 8, '9781569715468', null, null, null),
    (30658, 'standard', 9, '9781569715604', null, null, null),
    (30658, 'standard', 12, '9781569719916', null, null, null),
    (30658, 'standard', 19, '9781593079697', null, null, null),
    (30658, 'standard', 21, '9781595823236', null, null, null),
    (30658, 'standard', 22, '9781595824431', null, null, null),
    (30658, 'standard', 23, '9781595826718', null, null, null),
    (30658, 'standard', 24, '9781595827517', null, null, null),
    (30658, 'standard', 25, '9781595828835', null, null, null),
    (30658, 'standard', 31, '9781616556266', null, null, null),
    (30375, 'omnibus', 11, '9798888776032', 21, 22, null),
    (30375, 'omnibus', 13, '9798888776056', 25, 26, '2027-03-02')
)
insert into public.volumes as v (series_id, edition, number, isbn, covers_from, covers_to, release_date, source)
select s.id, f.edition, f.number, f.isbn, f.covers_from, f.covers_to, f.release_date, 'manual'
from fix f
join public.series s on s.anilist_id = f.anilist_id
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn,
    covers_from = coalesce(excluded.covers_from, v.covers_from),
    covers_to = coalesce(excluded.covers_to, v.covers_to),
    release_date = coalesce(v.release_date, excluded.release_date),
    source = 'manual',
    cover_url = case when v.isbn is distinct from excluded.isbn then null else v.cover_url end,
    cover_path = case when v.isbn is distinct from excluded.isbn then null else v.cover_path end,
    cover_link = case when v.isbn is distinct from excluded.isbn then null else v.cover_link end,
    cover_checked_at = case when v.isbn is distinct from excluded.isbn then null else v.cover_checked_at end;
