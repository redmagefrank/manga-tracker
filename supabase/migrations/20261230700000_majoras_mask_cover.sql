-- The Legend of Zelda: Majora's Mask (VIZ, one book): its cover showed a small copy while the
-- other Zelda books show Amazon's 900-pixel scan. Amazon's scan of this book is whole and
-- sharp, so it's set as the cover link, used first. Safe to run again.
update public.volumes v
set isbn = '9781421523293',
    cover_url = 'https://m.media-amazon.com/images/P/1421523299.01._SCRMZZZZZZ_SX900_.jpg',
    source = 'manual', cover_path = null, cover_checked_at = null
from public.series s
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) like '%majora%'
  and lower(coalesce(s.title_english, s.title_display)) not like '%link to the past%'
  and lower(coalesce(s.title_english, s.title_display)) not like '%legendary%'
  and v.edition = 'standard'
  and v.number = 1
  and v.cover_url is distinct from 'https://m.media-amazon.com/images/P/1421523299.01._SCRMZZZZZZ_SX900_.jpg';
