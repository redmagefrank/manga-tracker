-- 20261233400000 moved the Fruits Basket Collector's Edition books into Fruits Basket and
-- removed the separate entry, with its follows. A reader who followed only that entry kept
-- their marks (now on Fruits Basket's Collector's line) but no longer saw the books in their
-- library. Anyone with marks on that line who doesn't follow Fruits Basket now follows it,
-- as "planning" (how the removed entry was followed), so the books show again. Safe to run
-- again.
insert into public.user_series (user_id, series_id, reading_status)
select distinct uv.user_id, v.series_id, 'planning'
from public.user_volumes uv
join public.volumes v on v.id = uv.volume_id
join public.series s on s.id = v.series_id
where s.anilist_id = 30102
  and v.edition = 'collector'
  and (uv.owned or uv.read or uv.wishlist)
on conflict (user_id, series_id) do nothing;
