-- Beck: only Tokyopop's 12 printed volumes were published in English as books. Kodansha's
-- vols. 13-34 were digital only, and the app lists printed English books only, so the
-- digital ISBNs entered earlier are removed (and with them any marks on those volumes).
-- Safe to run again.
delete from public.volumes v
using public.series s
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) ~ '^beck($|[^a-z])'
  and v.edition = 'standard'
  and v.number > 12;
