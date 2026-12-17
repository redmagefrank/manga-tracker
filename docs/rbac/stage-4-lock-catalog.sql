-- DRAFT, not a migration: role-based access stage 4 (see docs/rbac/README.md).
-- Only regular users' direct writes are taken away; everyone keeps reading the catalog.
-- Do NOT move this into supabase/migrations until stages 2 and 3 are on every phone:
-- an older app that still writes the catalog itself would then fail to add series or sync volumes.
-- Admins keep direct access (from the app, if admin tools are ever added). The server job
-- (service role) and the SQL editor bypass these rules as before.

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
