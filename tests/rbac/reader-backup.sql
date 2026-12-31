-- A copy of readers' marks holds everything, restores what was lost without touching what is
-- there, finds people and books again under new ids, and is out of reach for the app's users.
begin;
insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-00000000b001', 'one@backup.test'), ('00000000-0000-0000-0000-00000000b002', 'two@backup.test');
insert into public.series (id, title_display, anilist_id) values
  ('00000000-0000-0000-0000-00000000b0a1', 'Kept', 990001), ('00000000-0000-0000-0000-00000000b0a2', 'Lost', 990002);
insert into public.volumes (id, series_id, number, isbn, source) values
  ('00000000-0000-0000-0000-00000000b0c1', '00000000-0000-0000-0000-00000000b0a1', 1, '9781787749016', 'imported'),
  ('00000000-0000-0000-0000-00000000b0c2', '00000000-0000-0000-0000-00000000b0a1', 2, null, 'imported'),
  ('00000000-0000-0000-0000-00000000b0c3', '00000000-0000-0000-0000-00000000b0a2', 1, '9781787749030', 'imported');
insert into public.user_series (user_id, series_id, notes) values
  ('00000000-0000-0000-0000-00000000b001', '00000000-0000-0000-0000-00000000b0a1', 'signed'),
  ('00000000-0000-0000-0000-00000000b001', '00000000-0000-0000-0000-00000000b0a2', null),
  ('00000000-0000-0000-0000-00000000b002', '00000000-0000-0000-0000-00000000b0a1', null);
insert into public.user_volumes (user_id, volume_id, owned, read) values
  ('00000000-0000-0000-0000-00000000b001', '00000000-0000-0000-0000-00000000b0c1', true, true),
  ('00000000-0000-0000-0000-00000000b001', '00000000-0000-0000-0000-00000000b0c2', true, false),
  ('00000000-0000-0000-0000-00000000b001', '00000000-0000-0000-0000-00000000b0c3', true, false),
  ('00000000-0000-0000-0000-00000000b002', '00000000-0000-0000-0000-00000000b0c1', true, false);
insert into public.user_settings (user_id, email_alerts) values ('00000000-0000-0000-0000-00000000b001', false);
insert into public.volume_alerts (user_id, volume_id, kind) values
  ('00000000-0000-0000-0000-00000000b001', '00000000-0000-0000-0000-00000000b0c1', 'released');
create temp table saved as select public.reader_backup() as copy;
do $$
declare c jsonb := (select copy from saved); r jsonb;
begin
  -- Nothing lost: nothing to add.
  r := public.reader_restore(c, null, true, true);
  if (r ->> 'marks')::int + (r ->> 'follows')::int + (r ->> 'alerts')::int + (r ->> 'settings')::int <> 0 then raise exception 'restore added to a whole database: %', r; end if;

  -- One person's marks lost, and one changed since: counted first, then put back; the change stays.
  delete from public.user_volumes where volume_id = '00000000-0000-0000-0000-00000000b0c2';
  update public.user_volumes set read = false where user_id = '00000000-0000-0000-0000-00000000b001' and volume_id = '00000000-0000-0000-0000-00000000b0c1';
  delete from public.user_volumes where user_id = '00000000-0000-0000-0000-00000000b002';
  r := public.reader_restore(c, 'ONE@backup.test');
  if r ->> 'marks' <> '1' or exists (select 1 from public.user_volumes where volume_id = '00000000-0000-0000-0000-00000000b0c2') then raise exception 'the trial count is wrong or wrote: %', r; end if;
  r := public.reader_restore(c, 'one@backup.test', false, true);
  if not exists (select 1 from public.user_volumes where volume_id = '00000000-0000-0000-0000-00000000b0c2' and owned) then raise exception 'a lost mark did not come back: %', r; end if;
  if exists (select 1 from public.user_volumes where user_id = '00000000-0000-0000-0000-00000000b002') then raise exception 'someone else was restored too'; end if;
  if (select read from public.user_volumes where user_id = '00000000-0000-0000-0000-00000000b001' and volume_id = '00000000-0000-0000-0000-00000000b0c1') then raise exception 'a mark that was there was changed'; end if;

  -- A new project: new account ids, one series looked up again under new ids, one never.
  delete from auth.users where email like '%@backup.test';
  delete from public.series where anilist_id in (990001, 990002);
  insert into auth.users (id, email) values
    ('00000000-0000-0000-0000-00000000b011', 'One@backup.test'), ('00000000-0000-0000-0000-00000000b012', 'two@backup.test');
  insert into public.series (id, title_display, anilist_id) values ('00000000-0000-0000-0000-00000000b0b1', 'Kept', 990001);
  insert into public.volumes (series_id, number, isbn, source) values
    ('00000000-0000-0000-0000-00000000b0b1', 1, '9781787749016', 'imported'), ('00000000-0000-0000-0000-00000000b0b1', 2, '9781787749023', 'imported');
  r := public.reader_restore(c, null, false, true);
  if r ->> 'people_missing' <> (select count(*)::text from jsonb_array_elements(c -> 'users') u
    where not exists (select 1 from auth.users a where a.id::text = u ->> 'id' or lower(a.email) = lower(u ->> 'email')))
    then raise exception 'people were miscounted: %', r; end if;
  if (select count(*) from public.user_volumes where user_id = '00000000-0000-0000-0000-00000000b011') <> 2 then raise exception 'marks did not find the new books: %', r; end if;
  if r ->> 'marks_without_book' <> '1' or r ->> 'follows_without_series' <> '1' then raise exception 'what is gone was not counted: %', r; end if;
  if not exists (select 1 from public.user_series where user_id = '00000000-0000-0000-0000-00000000b011' and notes = 'signed') then raise exception 'notes did not come back'; end if;
  if not exists (select 1 from public.user_settings where user_id = '00000000-0000-0000-0000-00000000b011' and not email_alerts) then raise exception 'settings did not come back'; end if;
  if not exists (select 1 from public.volume_alerts where user_id = '00000000-0000-0000-0000-00000000b011') then raise exception 'alert history did not come back'; end if;
  -- With the books too.
  r := public.reader_restore(c, null, true, true);
  if (select count(*) from public.user_volumes where user_id = '00000000-0000-0000-0000-00000000b011' and owned) <> 3 then raise exception 'the lost series'' marks did not come back: %', r; end if;
  if not exists (select 1 from public.volumes v join public.series s on s.id = v.series_id where s.anilist_id = 990002 and v.isbn = '9781787749030') then raise exception 'the lost book did not come back'; end if;
end $$;
do $$
declare who text; f text;
begin
  foreach who in array array['anon', 'authenticated'] loop
    foreach f in array array['public.reader_backup()', 'public.reader_restore(jsonb,text,boolean,boolean)', 'public.reader_restore_rows(text,jsonb)'] loop
      if has_function_privilege(who, f, 'execute') then raise exception '% can run %', who, f; end if;
    end loop;
    if has_table_privilege(who, 'public.backup_log', 'select') then raise exception '% can read the backup log', who; end if;
  end loop;
  if (select public from storage.buckets where id = 'reader-backups') is distinct from false then raise exception 'the backups are public'; end if;
end $$;
rollback;
