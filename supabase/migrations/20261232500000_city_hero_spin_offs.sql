-- Fairy Tail: City Hero picked up all 63 Fairy Tail volumes, and Tail of the Moon: The Other
-- Hanzo(u) all 15 of Tail of the Moon's. Their English names are the parent's name plus a
-- subtitle, and the Wikipedia lookup took "List of Fairy Tail chapters" as theirs (the rule
-- that lets "List of Frieren chapters" stand for "Frieren: Beyond Journey's End"). That rule now
-- applies only when the subtitle was added for the English edition (nameHeads). This removes
-- the books they share with another series (books entered by hand stay; nobody had marked any)
-- and has both looked up again soon. Safe to run again.
with spin_offs as (
  select id from public.series where anilist_id in (104972, 31815)
),
gone as (
  delete from public.volumes v
  where v.series_id in (select id from spin_offs)
    and v.isbn is not null
    and v.source is distinct from 'manual'
    and exists (
      select 1 from public.volumes o
      where o.isbn = v.isbn and o.series_id <> v.series_id
    )
  returning v.series_id
)
update public.series s
set volumes_synced_at = '2000-01-01', health_requested_at = now()
where s.id in (select series_id from gone);
