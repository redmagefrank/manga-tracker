-- +Anima 2: the ISBN entered on Dec 14 (9781427804426) was the wrong book record, and Google's
-- only picture for it is a printed title page. The Tokyopop edition is 9781598163483 (it sits
-- between vol. 1's 9781598163476 and vol. 3's 9781598163490), and Amazon and Google both have
-- its real cover. Its cover is fetched afresh. Safe to run again.
update public.volumes v
set isbn = '9781598163483', source = 'manual', cover_url = null, cover_path = null, cover_checked_at = null
from public.series s
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) like '+anima%'
  and lower(coalesce(s.title_english, s.title_display)) not like '%2020%'
  and v.edition = 'standard'
  and v.number = 2
  and v.isbn is distinct from '9781598163483';
