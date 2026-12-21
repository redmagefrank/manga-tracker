-- Fairy Tail: Kodansha's 3-in-1 omnibus has printed 3 books (vols. 1-9) and the 5-in-1 Master's
-- Edition stopped at 5 (vols. 1-25), as Frank confirmed. Needs attention stops listing Omnibus 4
-- and later and Master's Edition 6 and later as missing. Safe to run again.
update public.series s
set line_ends = array['omnibus:3', 'named:Master''s Edition:5']
where s.title_display = 'Fairy Tail'
  and s.line_ends is distinct from array['omnibus:3', 'named:Master''s Edition:5'];
