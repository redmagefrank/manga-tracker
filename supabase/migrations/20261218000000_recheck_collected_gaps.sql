-- The health check counted singles printed only inside a collected book (Air Gear 15-17,
-- one 3-in-1) as "No book found". That's fixed; re-check the series it flagged that way.
update public.series s
set health_requested_at = now()
where exists (select 1 from unnest(s.health_problems) p where p like 'No book found%')
  and exists (select 1 from public.volumes v where v.series_id = s.id and v.edition <> 'standard');
