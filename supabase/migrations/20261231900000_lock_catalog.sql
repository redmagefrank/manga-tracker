-- Role-based access stage 4 (see docs/rbac/README.md): lock the shared catalog.
-- Everyone keeps reading series, titles, volumes and chapters. Only admins may write them
-- directly. Regular users change the catalog only through the checked functions from stage 3.
-- The server jobs (service role) and the SQL editor bypass these rules as before.
-- Older apps (before the stage 2-3 phone update) can no longer add series or sync volumes.
do $$
declare t text;
begin
  foreach t in array array['series', 'series_titles', 'volumes', 'chapters'] loop
    execute format('drop policy if exists catalog_insert on public.%I', t);
    execute format('drop policy if exists catalog_update on public.%I', t);
    execute format('drop policy if exists admin_insert on public.%I', t);
    execute format('drop policy if exists admin_update on public.%I', t);
    execute format('drop policy if exists admin_delete on public.%I', t);
    execute format('create policy admin_insert on public.%I for insert to authenticated
                      with check (public.is_admin())', t);
    execute format('create policy admin_update on public.%I for update to authenticated
                      using (public.is_admin()) with check (public.is_admin())', t);
    execute format('create policy admin_delete on public.%I for delete to authenticated
                      using (public.is_admin())', t);
  end loop;
end $$;

-- Undo (puts back today's open rules), if something breaks after this runs:
--   do $$ declare t text; begin
--     foreach t in array array['series','series_titles','volumes','chapters'] loop
--       execute format('drop policy if exists admin_insert on public.%I', t);
--       execute format('drop policy if exists admin_update on public.%I', t);
--       execute format('drop policy if exists admin_delete on public.%I', t);
--       execute format('create policy catalog_insert on public.%I for insert to authenticated with check (true)', t);
--       if t <> 'series_titles' then
--         execute format('create policy catalog_update on public.%I for update to authenticated using (true)', t);
--       end if;
--     end loop; end $$;
