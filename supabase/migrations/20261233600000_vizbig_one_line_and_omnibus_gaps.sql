-- Collected books whose volumes weren't known.
--
-- 1. VIZ's VIZBIG Edition was saved under several spellings ("Vizbig Edition", "VizBig
--    Edition", "Kenshin Vizbig Edition", "Vagabond Vizbig Edition"), each its own line, so the
--    same books were split across up to three rows (Dragon Ball, Fushigi Yûgi, InuYasha,
--    Rurouni Kenshin, Vagabond). They become one "VIZBIG Edition" line: for each book number
--    the row with an ISBN is kept (no number had two different ISBNs), the empty placeholders
--    beside it go. Every VIZBIG book is a 3-in-1, so book N holds volumes 3N-2 to 3N.
-- 2. One collected book missing between two known ones, the gap the same size as a neighbour,
--    holds the volumes in between (Shaman King's omnibus 9: 25-27).
--
-- Rows entered by hand, and rows anyone has marked, are never removed. Safe to run again.

with family as (
  select v.id, v.series_id, v.number, v.edition, v.source,
         row_number() over (
           partition by v.series_id, v.number
           order by (v.isbn is not null) desc, (v.source = 'manual') desc, (v.source = 'imported') desc,
                    (v.edition = 'named:VIZBIG Edition') desc, v.id
         ) as rank
  from public.volumes v
  where v.edition ilike 'named:%vizbig edition'
)
delete from public.volumes v
using family f
where v.id = f.id
  and f.rank > 1
  and f.source <> 'manual'
  and not exists (select 1 from public.user_volumes uv where uv.volume_id = v.id);

update public.volumes v
set edition = 'named:VIZBIG Edition'
where v.edition ilike 'named:%vizbig edition'
  and v.edition <> 'named:VIZBIG Edition'
  and not exists (
    select 1 from public.volumes o
    where o.series_id = v.series_id and o.number = v.number and o.edition = 'named:VIZBIG Edition'
  );

update public.volumes v
set covers_from = 3 * v.number - 2, covers_to = 3 * v.number
where v.edition = 'named:VIZBIG Edition'
  and v.source <> 'manual'
  and (v.covers_from is distinct from 3 * v.number - 2 or v.covers_to is distinct from 3 * v.number);

update public.volumes v
set covers_from = b.covers_to + 1, covers_to = a.covers_from - 1
from public.volumes b, public.volumes a
where v.edition not in ('standard', 'special')
  and v.covers_from is null
  and v.source <> 'manual'
  and b.series_id = v.series_id and b.edition = v.edition and b.number = v.number - 1
  and a.series_id = v.series_id and a.edition = v.edition and a.number = v.number + 1
  and b.covers_to is not null and a.covers_from is not null
  and a.covers_from - b.covers_to - 1 > 0
  and a.covers_from - b.covers_to - 1 in (b.covers_to - b.covers_from + 1, a.covers_to - a.covers_from + 1);

-- Look at the series flagged for unknown volumes again soon, so Needs attention catches up.
update public.series s
set health_requested_at = now()
where exists (
  select 1 from unnest(coalesce(s.health_problems, '{}')) p
  where p like 'Not known which volumes are inside the collected books%'
);
