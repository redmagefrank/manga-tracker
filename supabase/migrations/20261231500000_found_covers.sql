-- English covers that phones find in search for series outside the title index (each looked up
-- by its title on Open Library), saved so every later search shows that cover straight away.
-- Phones can only add a cover that isn't known yet, never change one, through save_found_cover.
create table if not exists public.found_covers (
  anilist_id integer primary key,
  english_isbn text not null check (english_isbn ~ '^97[89][0-9]{10}$'),
  found_at timestamptz not null default now()
);
alter table public.found_covers enable row level security;
drop policy if exists "Signed-in people can read found covers" on public.found_covers;
create policy "Signed-in people can read found covers" on public.found_covers
  for select to authenticated using (true);
grant select on public.found_covers to authenticated;

create or replace function public.save_found_cover(p_anilist_id integer, p_isbn text)
returns void
language sql
security definer
set search_path = public
as $$
  insert into public.found_covers (anilist_id, english_isbn)
  select p_anilist_id, p_isbn
  where p_isbn ~ '^97[89][0-9]{10}$'
    -- The server's own lookup for the title index comes first.
    and not exists (
      select 1 from public.title_index t where t.anilist_id = p_anilist_id and t.english_isbn is not null
    )
  on conflict (anilist_id) do nothing;
$$;
revoke all on function public.save_found_cover(integer, text) from public, anon;
grant execute on function public.save_found_cover(integer, text) to authenticated;
