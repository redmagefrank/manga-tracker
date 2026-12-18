-- Fruits Basket's Collector's Edition books belong inside Fruits Basket, as its Collector's
-- line, not as a series of their own (20261233300000 kept the wrong one). The 12 books of the
-- "Fruits Basket Collector's Edition" series move into Fruits Basket (AniList 30102) as its
-- "collector" line, changed in place so everyone's owned and read marks stay, including the
-- hand-set newer printings of vols. 2 and 9. Its names are kept as other names of Fruits
-- Basket, so search still finds it; then the separate entry (and its follows) is removed.
-- Only runs while both exist and Fruits Basket has no Collector's line. Safe to run again.
do $$
declare fb uuid; ce uuid;
begin
  select id into fb from public.series where anilist_id = 30102;
  select id into ce from public.series
  where anilist_id is null and title_display = 'Fruits Basket Collector''s Edition'
  order by created_at limit 1;
  if fb is null or ce is null or fb = ce then
    return;
  end if;
  if exists (select 1 from public.volumes where series_id = fb and edition = 'collector') then
    return;
  end if;

  update public.volumes
  set series_id = fb, edition = 'collector'
  where series_id = ce and edition = 'standard';

  insert into public.series_titles (series_id, title, normalized, lang)
  select fb, title, normalized, 'synonym' from public.series_titles where series_id = ce
  on conflict (series_id, normalized) do nothing;

  delete from public.series where id = ce;
end $$;
