-- A test of ISBNdb (a paid ISBN catalogue) before any wider use: does it have the books of series
-- the free sources found no ISBN for? The job (mode "isbndb", every 10 minutes at :03) does
-- nothing until the server has ISBNDB_API_KEY. Then it looks up 100 series with no ISBN, and 25
-- whose ISBNs are known, to see how often it agrees. It writes only to isbndb_test, never to the
-- catalogue, and stops by itself when all are done. admin.settings isbndb = 'off' stops it sooner.
-- Safe to run more than once.
insert into admin.settings (key, value) values ('isbndb', 'test') on conflict (key) do nothing;

-- Only volume numbers and ISBNs are kept from ISBNdb: its terms allow keeping bare ISBNs.
create table if not exists public.isbndb_test (
  series_id  uuid primary key references public.series (id) on delete cascade,
  kind       text not null check (kind in ('empty', 'known')),
  -- [{edition, number, isbn, print}], print: 'print', 'ebook' or 'unsure' (see printVerdict).
  found      jsonb not null default '[]',
  books      integer not null default 0,
  requests   integer not null default 0,
  error      text,
  checked_at timestamptz not null default now()
);
alter table public.isbndb_test enable row level security;
revoke all on public.isbndb_test from public, anon, authenticated;
grant select, insert, update, delete on public.isbndb_test to service_role;

-- The next series to test, in a fixed random order: 100 with no ISBN and 25 with at least three.
create or replace function public.isbndb_test_next(p_limit integer) returns jsonb
language sql stable security definer set search_path = public, admin as $$
  with setting as (select value from admin.settings where key = 'isbndb'),
  counted as (
    select s.id, count(v.isbn) as isbns
    from public.series s left join public.volumes v on v.series_id = s.id
    where s.format is distinct from 'ISBN_LIST'
      and not exists (select 1 from public.isbndb_test t where t.series_id = s.id)
    group by s.id
  ),
  ranked as (
    select id, case when isbns = 0 then 'empty' else 'known' end as kind,
      row_number() over (partition by isbns = 0 order by md5(id::text)) as place
    from counted where isbns = 0 or isbns >= 3
  ),
  picked as (
    select r.id, r.kind from ranked r
    where (select value from setting) = 'test'
      and r.place <= (case r.kind when 'empty' then 100 else 25 end)
        - (select count(*) from public.isbndb_test t where t.kind = r.kind)
    order by r.kind, r.place
    limit p_limit
  )
  select coalesce(jsonb_agg(jsonb_build_object(
    'id', s.id, 'kind', p.kind,
    'titles', jsonb_build_array(s.title_english, s.title_display, s.title_romaji),
    'names', (select jsonb_agg(t.title) from public.series_titles t where t.series_id = s.id),
    'publishers', e.publishers, 'year', e.year)), '[]')
  from picked p join public.series s on s.id = p.id
  left join lateral (
    select publishers, year from public.english_index e
    where e.anilist_id = s.anilist_id or e.mu_id = s.mangaupdates_id or e.series_id = s.id
    order by e.print desc nulls last limit 1
  ) e on true
$$;
revoke all on function public.isbndb_test_next(integer) from public, anon, authenticated;
grant execute on function public.isbndb_test_next(integer) to service_role;

do $$
declare cmd text;
begin
  if exists (select 1 from pg_namespace where nspname = 'cron') then
    execute 'select command from cron.job where jobname = $1' into cmd using 'volume-alerts-refresh';
    if cmd is not null and position('"mode": "refresh"' in cmd) > 0 then
      perform cron.schedule('volume-alerts-isbndb', '3-59/10 * * * *',
        replace(cmd, '"mode": "refresh"', '"mode": "isbndb"'));
    end if;
  end if;
end $$;
