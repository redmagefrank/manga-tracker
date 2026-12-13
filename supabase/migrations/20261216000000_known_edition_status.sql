-- Built-in English editions added before they carried a status: mark the finished ones, so
-- they show "Complete" rather than "Caught up". Safe to run more than once.
update public.series
set status = 'FINISHED'
where anilist_id is null
  and format = 'ISBN_LIST'
  and title_display = 'Pretty Guardian Sailor Moon'
  and status is distinct from 'FINISHED';
