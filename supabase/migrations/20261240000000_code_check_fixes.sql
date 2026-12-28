-- Fixes from the check of the whole code on December 28. Safe to run more than once.

-- 1. The hourly run did too much for its 150 seconds and was often cut off. Statuses, the health
--    check, the title index and unsent bug reports now have a run of their own at :30.
do $$
declare cmd text;
begin
  if exists (select 1 from pg_namespace where nspname = 'cron') then
    execute 'select command from cron.job where jobname = $1' into cmd using 'volume-alerts-refresh';
    if cmd is not null and position('"mode": "refresh"' in cmd) > 0 then
      perform cron.schedule('volume-alerts-health', '30 * * * *',
        replace(cmd, '"mode": "refresh"', '"mode": "health"'));
    end if;
  end if;
end $$;

-- 2. Whether a person switched this series' alerts themselves. The wishlist setting leaves those be.
do $$
begin
  if not exists (select 1 from information_schema.columns
                 where table_schema = 'public' and table_name = 'user_series' and column_name = 'alerts_chosen') then
    alter table public.user_series add column alerts_chosen boolean not null default false;
    -- Off, on a wishlist whose setting is on: switched off on the series' page.
    update public.user_series u set alerts_chosen = true
    where u.wishlist and not u.alerts_enabled
      and not exists (select 1 from public.user_settings s where s.user_id = u.user_id and not s.wishlist_alerts);
  end if;
end $$;

-- 3. One ISBN saved on two volumes. Each ISBN was looked up: the volumes named here are the ones
--    it doesn't belong to. Their marks stay; the job looks up their own ISBN and cover.
with wrong(isbn, edition, numbers) as (values
  ('9798891602151', 'standard', array[3]),          -- 25ji, Akasaka de
  ('9798891606234', 'standard', array[1]),          -- 7th Time Loop
  ('9781975328894', 'standard', array[5]),          -- A Polar Bear in Love
  ('9780345500830', 'standard', array[1]),          -- ALIVE
  ('9780316376822', 'standard', array[4]),          -- High School DxD
  ('9781975309039', 'standard', array[2]),          -- Restaurant to Another World
  ('9781421504919', 'standard', array[7]),          -- MÄR
  ('9781591164654', 'standard', array[2, 4]),       -- MegaMan NT Warrior
  ('9781421508559', 'standard', array[3]),          -- O-Parts Hunter
  ('9781593074807', 'standard', array[3]),          -- Octopus Girl
  ('9781401210205', 'standard', array[11]),         -- The Devil Does Exist
  ('9781648272806', 'standard', array[1]),          -- The King of Fighters
  ('9781626922747', 'standard', array[3]),          -- The Testament of Sister New Devil
  ('9781935934790', 'standard', array[4]),          -- Toradora!
  ('9781421508481', 'standard', array[3]),          -- Train_Man
  ('9781632365163', 'standard', array[5]),          -- Waiting for Spring
  ('9781427872548', 'standard', array[4]),          -- Yuri Espoir
  ('9781648272318', 'standard', array[1, 3, 4]),    -- Made in Abyss Official Anthology
  -- Collected books' ISBNs, listed under the singles too.
  ('9781935429364', 'standard', array[1, 2, 3]),    -- Genshiken
  ('9781935429371', 'standard', array[4, 5, 6]),
  ('9781612620626', 'standard', array[7, 8, 9]),
  ('9781975320058', 'standard', array[1]),          -- Cirque Du Freak
  ('9781975321543', 'standard', array[2]),
  ('9781975321550', 'standard', array[3]),
  ('9781975321598', 'standard', array[6]),
  ('9780316360234', 'standard', array[1]),          -- Twinkle Stars
  ('9780316360241', 'standard', array[2]),
  ('9780316360951', 'standard', array[3]),
  ('9780316360968', 'standard', array[4]),
  ('9780316360982', 'standard', array[5]),
  ('9781569701522', 'standard', array[1])           -- Yellow
)
update public.volumes v set isbn = null, cover_url = null
from wrong w
where v.isbn = w.isbn and v.edition = w.edition and v.number = any (w.numbers) and v.source <> 'manual'
  -- Only while another book of the series has it.
  and exists (select 1 from public.volumes o where o.series_id = v.series_id and o.isbn = v.isbn and o.id <> v.id);

-- The ones in series people follow get their own ISBN now, checked against each book's cover.
with fixed(wrong_isbn, number, isbn) as (values
  ('9781974702671', 4,  '9781974702688'),           -- Ao Haru Ride
  ('9781975383619', 28, '9781975358556'),           -- Black Butler
  ('9781421506234', 4,  '9781421510521'),           -- D.Gray-man
  ('9781421543178', 10, '9781421543321'),           -- RIN-NE
  ('9781598163476', 10, '9781598163568')            -- +Anima
)
update public.volumes v set isbn = f.isbn, cover_url = null
from fixed f
where v.isbn = f.wrong_isbn and v.number = f.number and v.edition = 'standard' and v.source <> 'manual'
  and not exists (select 1 from public.volumes o where o.series_id = v.series_id and o.isbn = f.isbn);
