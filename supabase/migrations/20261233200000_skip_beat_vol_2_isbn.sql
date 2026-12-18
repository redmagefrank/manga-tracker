-- Skip Beat! vol. 2 (VIZ, 2006) carried 978-1-59116-915-4, which is Ouran High School Host
-- Club vol. 1 (Ouran's own vol. 1 has it too). Its real ISBN is 978-1-4215-0586-2 (Open
-- Library: "Skip Beat!, Vol 2", Viz Media 2006; vols. 1, 3 and 4 are 978-1-4215-0585-5,
-- -0587-9 and -0588-6). Changed in place, so owned and read marks on it stay, and entered as
-- by hand so a refresh can't put the wrong one back; its cover is looked up again. Safe to
-- run again.
update public.volumes v
set isbn = '9781421505862', source = 'manual',
    cover_url = null, cover_path = null, cover_link = null, cover_checked_at = null
from public.series s
where s.id = v.series_id
  and s.anilist_id = 30610
  and v.number = 2
  and v.edition = 'standard'
  and v.isbn = '9781591169154';
