-- The Legend of Zelda manga (Akira Himekawa, VIZ): some books had a video game guide's ISBN,
-- so their covers showed the guide. Each book is set to VIZ's own ISBN, saved as entered by
-- hand so a lookup keeps it; covers are fetched afresh. The two-in-one Legendary Editions
-- are left alone. Safe to run again.
with books(game, not_game, number, isbn) as (
  values
    ('%ocarina of time%', '%legendary%', 1, '9781421523279'),
    ('%ocarina of time%', '%legendary%', 2, '9781421523286'),
    ('%majora%mask%', '%link to the past%', 1, '9781421523293'),
    ('%oracle of seasons%', '%oracle of ages%', 1, '9781421523309'),
    ('%oracle of ages%', '%oracle of seasons%', 1, '9781421523316'),
    ('%four swords%', '%legendary%', 1, '9781421523323'),
    ('%four swords%', '%legendary%', 2, '9781421523330'),
    ('%minish cap%', '%phantom hourglass%', 1, '9781421523347'),
    ('%link to the past%', '%majora%', 1, '9781421523354'),
    ('%phantom hourglass%', '%minish cap%', 1, '9781421537245')
)
update public.volumes v
set isbn = b.isbn,
    source = 'manual',
    cover_url = null,
    cover_path = null,
    cover_checked_at = null
from public.series s, books b
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) like '%zelda%'
  and lower(coalesce(s.title_english, s.title_display)) like b.game
  and lower(coalesce(s.title_english, s.title_display)) not like b.not_game
  and lower(coalesce(s.title_english, s.title_display)) not like '%legendary%'
  and v.edition = 'standard'
  and v.number = b.number
  and v.isbn is distinct from b.isbn;
