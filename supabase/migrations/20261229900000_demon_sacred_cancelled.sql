-- Demon Sacred (Tokyopop): only volumes 1-4 came out in English. Volume 5 was announced for
-- June 2011 and then cancelled when Tokyopop's US arm closed, so no cover exists for it anywhere
-- (Anime News Network lists it as cancelled). Volumes past 4 not entered by hand are removed.
-- Safe to run again.
delete from public.volumes v
using public.series s
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) like 'demon sacred%'
  and v.edition = 'standard'
  and v.number > 4
  and v.source is distinct from 'manual';
