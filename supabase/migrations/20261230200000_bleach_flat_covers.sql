-- Bleach 48, 49 and 56: Amazon's large picture for these three is a photo of the book at an
-- angle with its spine showing, unlike the rest of the series. Penguin Random House has the
-- flat publisher cover, so it's set as the cover link (used first, ahead of Amazon).
-- Safe to run again.
with fix(number, url) as (
  values
    (48, 'https://images.penguinrandomhouse.com/cover/9781421543017'),
    (49, 'https://images.penguinrandomhouse.com/cover/9781421543024'),
    (56, 'https://images.penguinrandomhouse.com/cover/9781421554761')
)
update public.volumes v
set cover_url = f.url, source = 'manual', cover_path = null, cover_checked_at = null
from public.series s, fix f
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) = 'bleach'
  and v.edition = 'standard'
  and v.number = f.number
  and v.cover_url is distinct from f.url;
