-- Collected books that came out in English only as ebooks, per series, as "edition:number"
-- ("omnibus:10"). The app tracks printed books only, so Needs attention never lists one of
-- these as a missing book and the sweep never searches for it. Entered by hand, from a source.
-- Safe to run again.
alter table public.series add column if not exists digital_only_books text[] not null default '{}';
