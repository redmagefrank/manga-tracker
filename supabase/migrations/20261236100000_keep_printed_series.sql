-- Printed series whose books weren't found used to be removed again and retried after 60 days.
-- The catalogue lane now keeps them (they show as "No English volumes found" and the sweep looks
-- them up again), so the ones dropped so far go back in its queue. Nothing is added while the
-- lane is on hold (admin.settings catalog_backfill), and titles found to be ebooks only by then
-- are passed over.
update public.title_index t set catalog_checked_at = null
where t.english_print and t.catalog_checked_at is not null
  and not exists (select 1 from public.series s where s.anilist_id = t.anilist_id);

update public.english_index set added_at = null, add_note = null
where add_note = 'no printed English books found' and series_id is null;
