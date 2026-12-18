-- Initial D singles 34-48 came out in English only as comiXology ebooks (Kodansha, 2019);
-- Tokyopop's print run stopped at 33, and the volumes are printed only in Kodansha's 2-in-1
-- omnibus. Wikipedia names the store only in each date's footnote, which the print-only check
-- didn't read, so they were saved as singles (48 with the ebook's ISBN). The check now reads
-- those footnotes; this clears the rows already saved. Nobody has marked any of them.
delete from public.volumes v
using public.series s
where s.id = v.series_id
  and s.anilist_id = 30375
  and v.edition = 'standard'
  and v.number between 34 and 48
  and v.source <> 'manual'
  and not exists (select 1 from public.user_volumes uv where uv.volume_id = v.id);
