-- The volumes the catalog-links run looks at next: series nobody follows only, picked in the
-- database. The run used to take the 120 oldest-checked volumes and drop followed ones itself,
-- and with thousands of followed volumes waiting for the cover copy job, only a handful of
-- unfollowed ones were left each run. Safe to run more than once.
create or replace function public.catalog_link_candidates(p_limit integer, p_recheck_before timestamptz, p_copy_backlog boolean)
returns setof uuid
language sql stable security definer set search_path = public as $$
  select v.id
  from public.volumes v
  where v.isbn is not null
    and v.cover_path is null
    and v.source <> 'manual'
    and (v.cover_checked_at is null
         or v.cover_checked_at < p_recheck_before
         or (p_copy_backlog and v.cover_copy is null and v.cover_link is not null))
    and not exists (select 1 from public.user_series u where u.series_id = v.series_id)
  order by v.cover_checked_at nulls first
  limit least(greatest(p_limit, 0), 200)
$$;
revoke all on function public.catalog_link_candidates(integer, timestamptz, boolean) from public, anon, authenticated;
grant execute on function public.catalog_link_candidates(integer, timestamptz, boolean) to service_role;
