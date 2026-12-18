-- Fairy Tail Side Stories (Dec 18): Kodansha's three side-story books are one series numbered
-- 1-3, each with a name of its own: 1 Twin Dragons of Saber Tooth, 2 Rhodonite, 3 Lightning
-- Gods (kodansha.us lists Rhodonite as 2 and Lightning Gods as 3; ISBNs from Open Library,
-- Penguin Random House and Penguin Australia). AniList has a separate entry per story, so the
-- app had "Fairy Tail: Rhodonite" (followed by two readers, with vol. 1 already holding Twin
-- Dragons' book) and "Fairy Tail: Twin Dragons of Saber Tooth" (no book, followed by nobody).
-- The followed entry becomes Fairy Tail Side Stories with all three books; the empty one goes.

update public.series
set title_display = 'Fairy Tail Side Stories', title_english = 'Fairy Tail Side Stories'
where anilist_id = 86649;

insert into public.series_titles (series_id, title, normalized, lang)
select s.id, 'Fairy Tail Side Stories', 'fairy tail side stories', 'en'
from public.series s
where s.anilist_id = 86649
  and not exists (
    select 1 from public.series_titles t where t.series_id = s.id and t.normalized = 'fairy tail side stories'
  );

with fix (number, isbn) as (
  values (1, '9781632363596'), (2, '9781632365248'), (3, '9781632366924')
)
insert into public.volumes as v (series_id, edition, number, isbn, source)
select s.id, 'standard', f.number, f.isbn, 'manual'
from fix f join public.series s on s.anilist_id = 86649
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn,
    source = 'manual',
    cover_url = case when v.isbn is distinct from excluded.isbn then null else v.cover_url end,
    cover_path = case when v.isbn is distinct from excluded.isbn then null else v.cover_path end,
    cover_link = case when v.isbn is distinct from excluded.isbn then null else v.cover_link end,
    cover_checked_at = case when v.isbn is distinct from excluded.isbn then null else v.cover_checked_at end;

-- The separate Twin Dragons entry, only while nobody follows it or has marked a book of it.
delete from public.series s
where s.anilist_id = 86437
  and not exists (select 1 from public.user_series us where us.series_id = s.id)
  and not exists (
    select 1 from public.user_volumes uv join public.volumes v on v.id = uv.volume_id where v.series_id = s.id
  );
