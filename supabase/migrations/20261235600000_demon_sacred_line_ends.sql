-- Demon Sacred (Tokyopop) stopped at vol. 4 in English: 5 was announced for June 2011 and
-- cancelled. An earlier migration (demon_sacred_cancelled) removed 5 and 6, but the sync put
-- them back three hours later (Dec 17, 18:00 UTC) because Wikipedia still lists their planned
-- ISBNs and nothing marked the line as ended. series.line_ends now stops the sync from adding
-- singles past 4 (Classmates works the same way). Neither book has any marks.
-- Safe to run again.
update public.series s
set line_ends = array(select distinct e from unnest(coalesce(s.line_ends, '{}') || array['standard:4']) e)
where lower(coalesce(s.title_english, s.title_display)) like 'demon sacred%';

delete from public.volumes v
using public.series s
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) like 'demon sacred%'
  and v.edition = 'standard'
  and v.number > 4
  and v.source is distinct from 'manual';
