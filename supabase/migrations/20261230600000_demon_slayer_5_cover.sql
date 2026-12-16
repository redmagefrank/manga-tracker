-- Demon Slayer 5: Amazon's scan of this cover is broken (the top third of the cover, then flat
-- grey) at every size. Penguin Random House has the whole cover, so it's set as the cover link,
-- used first. Safe to run again.
update public.volumes v
set cover_url = 'https://images.penguinrandomhouse.com/cover/9781974700561',
    source = 'manual', cover_path = null, cover_checked_at = null
from public.series s
where v.series_id = s.id
  and (v.isbn = '9781974700561'
    or lower(coalesce(s.title_english, s.title_display)) in ('demon slayer: kimetsu no yaiba', 'demon slayer'))
  and v.edition = 'standard'
  and v.number = 5
  and v.cover_url is distinct from 'https://images.penguinrandomhouse.com/cover/9781974700561';

-- The server now skips Amazon's broken scans everywhere. Every saved cover is checked again
-- under this rule, a batch an hour; the saved copy keeps showing until then.
update public.volumes set cover_checked_at = null where cover_path is not null;
