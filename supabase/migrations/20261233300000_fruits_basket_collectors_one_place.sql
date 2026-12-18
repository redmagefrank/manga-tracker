-- Fruits Basket's Collector's Edition books were listed twice: as a "collector" line inside
-- Fruits Basket (AniList 30102) and as the series "Fruits Basket Collector's Edition", which
-- people follow. Totals only count each series' main books, so nothing was counted twice, but
-- the same books showed, and were marked, in both places. They now live only in the
-- Collector's Edition series, which keeps its 12 books and everyone's marks on them:
--   1. Vols. 2 and 9 of the line inside Fruits Basket had been set by hand to newer Yen Press
--      printings (978-1-9753-5829-7 and 978-1-9753-5843-3); those choices move to the
--      Collector's Edition series' vols. 2 and 9 (in place, so marks there stay).
--   2. The line inside Fruits Basket is removed (its marks duplicated the series' own).
-- The lookup no longer saves a collected line whose books another series holds
-- (linesHeldElsewhere), so it doesn't come back. Only runs while the Collector's Edition
-- series exists. Safe to run again.
do $$
declare fb uuid; ce uuid;
begin
  select id into fb from public.series where anilist_id = 30102;
  select id into ce from public.series
  where anilist_id is null and title_display = 'Fruits Basket Collector''s Edition'
  order by created_at limit 1;
  if fb is null or ce is null then
    return;
  end if;

  update public.volumes c
  set isbn = f.isbn, source = 'manual',
      cover_url = null, cover_path = null, cover_link = null, cover_checked_at = null
  from public.volumes f
  where f.series_id = fb and f.edition = 'collector' and f.source = 'manual' and f.isbn is not null
    and c.series_id = ce and c.edition = 'standard' and c.number = f.number
    and c.isbn is distinct from f.isbn
    and not exists (select 1 from public.volumes o where o.isbn = f.isbn and o.series_id = ce);

  delete from public.volumes where series_id = fb and edition = 'collector';
end $$;
