-- Series stuck at vol. 1 (Dec 18): when no listing named its volume, the lookup took the
-- oldest listing titled with the series' name for vol. 1. Each of those books was checked by
-- hand against its catalogue record and store listings (Open Library, Simon & Schuster, Anime
-- News Network, Midtown Comics, fictiondb). The lookup no longer guesses this way.
--
-- Each series is found by the book saved as its vol. 1 (`anchor`).

-- 1. Books that are another volume of the series move to the number their listing states, and
--    books those listings name are added (all hand-checked, so kept as entered).
with fix (anchor, number, isbn) as (
  values
    ('9781569719664', 2, '9781569719664'),  -- Cannon God Exaxxion "Stage 2" (Dark Horse)
    ('9781569313381', 2, '9781569313381'),  -- Eat-Man "Second Course" (VIZ)
    ('9781569311622', 5, '9781569311622'),  -- Message to Adolf: "Adolf, Volume 5" (VIZ)
    ('9781421511047', 19, '9781421511047'), -- Ultimate Muscle, Vol. 19 (VIZ)
    ('9781421559452', 1, '9781421559445'),  -- Midnight Secretary, Vol. 1 (Simon & Schuster)
    ('9781421559452', 2, '9781421559452'),  -- Midnight Secretary, Vol. 2
    ('9781421559452', 5, '9781421559483'),  -- Midnight Secretary, Vol. 5
    ('9781897376690', 2, '9781897376690'),  -- Mega Man Megamix, Volume 2 (Udon; ANN GN 2 of 3)
    ('9781591167006', 2, '9781591166849'),  -- My Neighbor Totoro Film Comic, Vol. 2
    ('9781591167006', 4, '9781591167006'),  -- My Neighbor Totoro Film Comic, Vol. 4
    ('9781421559315', 2, '9781421559322'),  -- Sweet Rein, Vol. 2 (Simon & Schuster)
    ('9781421559315', 3, '9781421559339')   -- Sweet Rein, Vol. 3
),
target as (
  select distinct v.series_id, f.number, f.isbn
  from fix f
  join public.volumes v on v.isbn = f.anchor and v.edition = 'standard' and v.number = 1
)
insert into public.volumes as v (series_id, edition, number, isbn, source)
select t.series_id, 'standard', t.number, t.isbn, 'manual' from target t
on conflict (series_id, number, edition) do update
set isbn = excluded.isbn,
    source = 'manual',
    cover_url = case when v.isbn is distinct from excluded.isbn then null else v.cover_url end,
    cover_path = case when v.isbn is distinct from excluded.isbn then null else v.cover_path end,
    cover_link = case when v.isbn is distinct from excluded.isbn then null else v.cover_link end,
    cover_checked_at = case when v.isbn is distinct from excluded.isbn then null else v.cover_checked_at end,
    release_date = case when v.isbn is distinct from excluded.isbn then null else v.release_date end;

-- 2. Vol. 1 is cleared where the saved book is another volume (moved above) or another book:
--    Crimson Empire (a 1999 Titan book; the manga began in 2008), Endo Hiroki Tanpenshuu
--    ("Boys Don't Cry", an education text), GIRL FRIENDS (Crescent, 1986), High School
--    Exciting ("Tough", a fitness book), JIN (McGraw-Hill), Mononoke Hime (the film's art book),
--    Oishinbo ("The Gourmet", Pinnacle, 1981), Electric Tale of Pikachu ("Surf's Up", 1966),
--    The Five Star Stories (a Prentice Hall reader), The Summit of the Gods (another publisher's
--    book of that name), You're Under Arrest! (a 1988 memoir), and Pineapple Army (VIZ, 1990,
--    but no source says which volume it is). The sweep looks for each by its number again.
update public.volumes v
set isbn = null, release_date = null, date_approximate = false, source = 'inferred',
    cover_url = null, cover_path = null, cover_link = null, cover_checked_at = null
where v.edition = 'standard' and v.number = 1 and v.source <> 'manual'
  and v.isbn in (
    '9781569719664', '9781569313381', '9781569311622', '9781421511047', '9781897376690', '9781591167006',
    '9781840230062', '9780335102969', '9780517446089', '9781970123005', '9780021930289', '9780786866090',
    '9780523415239', '9780672505225', '9780138134525', '9798889633860', '9780962007309', '9780929279398'
  );

-- 3. Vol. 1 books confirmed as vol. 1 (or as the one English book) are kept as entered:
--    Alabaster ("Vol. 1"), Alien Nine ("Book One"), Devilman (series "-- 1"), Inukami! (Vol. 1),
--    Kieli ("Vol. 1"), Kurozakuro (Volume 1), Le Chevalier d'Eon ("1"), MPD-Psycho ("Volume 1"),
--    Sweet Rein (Vol. 1), Midnight Secretary (Vol. 1, added above), Ode to Kirihito and
--    Orochi: Blood (each a single English book).
update public.volumes v
set source = 'manual'
where v.edition = 'standard' and v.number = 1
  and v.isbn in (
    '9781569703465', '9781586648916', '9781626927575', '9780765321466', '9780759528512', '9781421536590',
    '9780345496225', '9781593077709', '9781421559315', '9781932234640', '9781569317877'
  );
