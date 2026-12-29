-- Which book each saved ISBN is, and whether it is the volume it is saved for: found by title alone,
-- about 500 of 21,640 weren't (Dec 29, 2026). Written by every lookup before it saves an ISBN (see
-- _shared/isbn-gate.ts) and by the job below for the ones already saved. Nothing here changes a
-- book: what to do about a wrong one is decided separately. Safe to run more than once.
create table if not exists public.isbn_checks (
  series_id   uuid not null references public.series (id) on delete cascade,
  isbn        text not null,
  edition     text not null,
  number      integer not null,
  -- confirmed: it is this volume. refused: another book. unconfirmed: nothing proves it either way.
  verdict     text not null check (verdict in ('confirmed', 'unconfirmed', 'refused')),
  why         text,
  source      text, -- where the ISBN came from: wikipedia, open library, ...
  checked_by  text, -- whose description of the book settled it; 'person' is never changed
  book        text, -- what the ISBN is: title | author | publisher
  rules       integer not null,
  checked_at  timestamptz not null default now(),
  isbndb_at   timestamptz, -- when ISBNdb was asked for a second opinion
  primary key (series_id, isbn)
);
create index if not exists isbn_checks_doubtful on public.isbn_checks (verdict) where verdict <> 'confirmed';
alter table public.isbn_checks enable row level security;
revoke all on public.isbn_checks from public, anon, authenticated;
grant select, insert, update, delete on public.isbn_checks to service_role;

create or replace function public.isbn_checks_person_wins() returns trigger
language plpgsql set search_path = public as $$
begin
  if old.checked_by = 'person' and new.checked_by is distinct from 'person' then return null; end if;
  return new;
end;
$$;
revoke all on function public.isbn_checks_person_wins() from public, anon, authenticated;
drop trigger if exists isbn_checks_person_wins on public.isbn_checks;
create trigger isbn_checks_person_wins before update on public.isbn_checks
  for each row execute function public.isbn_checks_person_wins();

/* The next series with saved ISBNs to check, followed ones first, each with what tells whose book
   one is. p_isbndb false: saved ISBNs not checked under the current rules. true: ISBNs nothing has
   confirmed, saved or held back, that ISBNdb hasn't been asked about (none once ISBNdb is removed). */
create or replace function public.isbn_checks_next(p_rules integer, p_limit integer, p_isbndb boolean default false)
returns jsonb language sql stable security definer set search_path = public, admin as $$
  with books as (
    select v.series_id, v.isbn, v.edition, v.number
    from public.volumes v
    join public.series s on s.id = v.series_id and s.format is distinct from 'ISBN_LIST'
    where not p_isbndb and v.isbn is not null and not exists (
      select 1 from public.isbn_checks c where c.series_id = v.series_id and c.isbn = v.isbn
        and (c.checked_by = 'person' or (c.rules = p_rules and (exists (
          -- One ISBN on two volumes: checked as one of them.
          select 1 from public.volumes w where w.series_id = c.series_id and w.isbn = c.isbn
            and w.edition = c.edition and w.number = c.number)))))
    union all
    select c.series_id, c.isbn, c.edition, c.number
    from public.isbn_checks c
    where p_isbndb and c.verdict = 'unconfirmed' and c.checked_by is distinct from 'person' and c.isbndb_at is null
      and (select value from admin.settings where key = 'isbndb') is distinct from 'removed'
  ),
  due as (
    select series_id, jsonb_agg(jsonb_build_object('isbn', isbn, 'edition', edition, 'number', number)
      order by number) as books
    from books b
    group by series_id
    order by exists (select 1 from public.user_series u where u.series_id = b.series_id) desc,
      -- Another order each hour, so one that can't be checked doesn't hold up the rest.
      md5(series_id::text || date_trunc('hour', now())::text)
    limit p_limit
  )
  select coalesce(jsonb_agg(jsonb_build_object(
    'id', s.id, 'anilist_id', s.anilist_id, 'mu_id', coalesce(s.mangaupdates_id, e.mu_id),
    'titles', jsonb_build_array(s.title_english, s.title_display, s.title_romaji),
    'names', (select jsonb_agg(t.title) from public.series_titles t where t.series_id = s.id),
    'publisher', s.publisher_en, 'publishers', e.publishers, 'books', d.books)), '[]')
  from due d join public.series s on s.id = d.series_id
  left join lateral (
    select publishers, mu_id from public.english_index e
    where e.anilist_id = s.anilist_id or e.mu_id = s.mangaupdates_id or e.series_id = s.id
    order by e.print desc nulls last limit 1
  ) e on true
$$;
revoke all on function public.isbn_checks_next(integer, integer, boolean) from public, anon, authenticated;
grant execute on function public.isbn_checks_next(integer, integer, boolean) to service_role;

-- Its own run every 10 minutes (at :05, :15, ...), mode "isbn-check".
do $$
declare cmd text;
begin
  if exists (select 1 from pg_namespace where nspname = 'cron') then
    execute 'select command from cron.job where jobname = $1' into cmd using 'volume-alerts-refresh';
    if cmd is not null and position('"mode": "refresh"' in cmd) > 0 then
      perform cron.schedule('volume-alerts-isbn-check', '5-59/10 * * * *',
        replace(cmd, '"mode": "refresh"', '"mode": "isbn-check"'));
    end if;
  end if;
end $$;
