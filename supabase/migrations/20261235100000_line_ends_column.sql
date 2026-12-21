-- Collected lines that ended, per series, as "edition:last book" ("omnibus:3"). Needs attention
-- otherwise expects a regular line to run until it holds the last single volume, and lists every
-- book past the end as missing. Entered by hand, from a source. Safe to run again.
alter table public.series add column if not exists line_ends text[] not null default '{}';
