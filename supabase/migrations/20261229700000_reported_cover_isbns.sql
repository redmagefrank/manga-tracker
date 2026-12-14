-- Volumes reported with a white page, a contents page, a grey box or another book's cover:
-- each is set to its English print ISBN (from Wikipedia's volume lists and the publisher),
-- saved as entered by hand so a refresh keeps it, and its cover is fetched afresh.
-- +Anima, Othello and Tokyo Mew Mew (Tokyopop/Del Rey singles), Guru Guru Pon-chan, and
-- Goong 26 (Yen Press). Safe to run again.
with books(series_like, series_not, number, isbn) as (
  values
    ('+anima%', '', 1, '9781598163476'), ('+anima%', '', 2, '9781427804426'),
    ('+anima%', '', 3, '9781598163490'), ('+anima%', '', 4, '9781598163506'),
    ('+anima%', '', 5, '9781598163513'), ('+anima%', '', 6, '9781598163520'),
    ('+anima%', '', 7, '9781598163537'), ('+anima%', '', 8, '9781598163544'),
    ('+anima%', '', 9, '9781598163551'), ('+anima%', '', 10, '9781598163568'),
    ('othello%', '', 1, '9780345479136'), ('othello%', '', 2, '9780345479488'),
    ('othello%', '', 3, '9780345479983'), ('othello%', '', 4, '9780345480002'),
    ('othello%', '', 5, '9780345477965'), ('othello%', '', 6, '9780345484383'),
    ('othello%', '', 7, '9780345484390'),
    ('tokyo mew mew%', '%la mode%', 1, '9781591822363'), ('tokyo mew mew%', '%la mode%', 2, '9781591822370'),
    ('tokyo mew mew%', '%la mode%', 3, '9781591822387'), ('tokyo mew mew%', '%la mode%', 4, '9781591822394'),
    ('tokyo mew mew%', '%la mode%', 5, '9781591825487'), ('tokyo mew mew%', '%la mode%', 6, '9781591825494'),
    ('tokyo mew mew%', '%la mode%', 7, '9781591825500'),
    ('guru guru pon%', '', 1, '9780345480958'), ('guru guru pon%', '', 2, '9780345480965'),
    ('guru guru pon%', '', 3, '9780345481412'), ('guru guru pon%', '', 4, '9780345480972'),
    ('guru guru pon%', '', 5, '9780345481429'), ('guru guru pon%', '', 6, '9780345481436'),
    ('guru guru pon%', '', 7, '9780345481443'), ('guru guru pon%', '', 8, '9780345481450'),
    ('guru guru pon%', '', 9, '9780345481467'),
    ('goong%', '', 26, '9780316282550')
)
update public.volumes v
set isbn = b.isbn,
    source = 'manual',
    cover_url = null,
    cover_path = null,
    cover_checked_at = null
from public.series s, books b
where v.series_id = s.id
  and lower(coalesce(s.title_english, s.title_display)) like b.series_like
  and (b.series_not = '' or lower(coalesce(s.title_english, s.title_display)) not like b.series_not)
  and lower(coalesce(s.title_english, s.title_display)) not like '%2020%'
  and v.edition = 'standard'
  and v.number = b.number
  and v.isbn is distinct from b.isbn;
