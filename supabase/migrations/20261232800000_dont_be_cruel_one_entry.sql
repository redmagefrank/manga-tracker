-- Don't Be Cruel had two entries: the AniList one, and "Don't Be Cruel : 2-In-1 Edition", added
-- by hand from VIZ's first book (vols. 1-2 in one). Both held the same nine books. VIZ printed
-- vols. 1-2 and 3-4 as 2-in-1s and vols. 5 on singly, all as one series, so the app now shows
-- them in one list (src/lib/combined-books.ts). Here the 2-in-1 entry's follows move to the
-- main entry (where readers' marks already are), its name is kept as another name of the main
-- entry so search still finds it, and the duplicate is removed. Only runs when the main entry
-- exists. Safe to run again.
do $$
declare main uuid; dup uuid;
begin
  select id into main from public.series
  where anilist_id = 31964 or lower(coalesce(title_english, title_display)) = 'don''t be cruel'
  order by anilist_id is null, created_at limit 1;
  select id into dup from public.series
  where anilist_id is null and lower(coalesce(title_english, title_display)) = 'don''t be cruel : 2-in-1 edition'
  limit 1;
  if main is null or dup is null or main = dup then
    return;
  end if;

  insert into public.user_series (user_id, series_id, reading_status, read_source, read_url,
    current_chapter, collects_physical, alerts_enabled, notes, added_at, updated_at)
  select user_id, main, reading_status, read_source, read_url, current_chapter,
    collects_physical, alerts_enabled, notes, added_at, now()
  from public.user_series where series_id = dup
  on conflict (user_id, series_id) do nothing;

  insert into public.series_titles (series_id, title, normalized, lang)
  select main, title, normalized, 'synonym' from public.series_titles where series_id = dup
  on conflict (series_id, normalized) do nothing;

  delete from public.series where id = dup;
end $$;
