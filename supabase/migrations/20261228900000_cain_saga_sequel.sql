-- The Cain Saga has five English volumes; a "Godchild" (its sequel) vol. 6 had been listed as
-- its sixth. Volumes past 5 are removed (none were entered by hand). Finished series now stop
-- at their volume count, so a sequel can't come back on a refresh. Safe to run again.
delete from public.volumes v
using public.series s
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) like '%cain saga%'
  and v.edition = 'standard'
  and v.number > 5
  and v.source is distinct from 'manual';
