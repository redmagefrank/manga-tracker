-- Needs attention (scripts/ci/rbac-check.sh): a flagged series is marked for a new look when its
-- books change, and possible duplicates name the shared books, for admins only. Rolled back.
\set ON_ERROR_STOP on
reset role;
begin;
insert into public.series (id, title_display, health_problems) values
  ('88888888-0000-0000-0000-000000000001', 'Flagged One', array['No book found for vol. 1']),
  ('88888888-0000-0000-0000-000000000002', 'Fine Two', '{}');
create function pg_temp.stale(want boolean, what text) returns void language plpgsql as $$
begin
  if (select health_stale from public.series where id = '88888888-0000-0000-0000-000000000001') <> want then
    raise exception 'health_stale should be % after: %', want, what;
  end if;
  update public.series set health_stale = false where health_stale;
end $$;
insert into public.volumes (series_id, number, isbn) values
  ('88888888-0000-0000-0000-000000000001', 1, null),
  ('88888888-0000-0000-0000-000000000002', 7, '9780000000035');
do $$ begin
  if (select health_stale from public.series where id = '88888888-0000-0000-0000-000000000002') then
    raise exception 'a series with no warnings was marked';
  end if;
end $$;
select pg_temp.stale(true, 'a book added');
update public.volumes set cover_checked_at = now() where series_id = '88888888-0000-0000-0000-000000000001';
select pg_temp.stale(false, 'only a cover search');
update public.volumes set isbn = '9780000000035' where series_id = '88888888-0000-0000-0000-000000000001';
select pg_temp.stale(true, 'an ISBN filled in');
update public.volumes set cover_link = 'https://example.test/c.jpg' where series_id = '88888888-0000-0000-0000-000000000001';
select pg_temp.stale(true, 'a cover found');
update public.series set line_ends = array['standard:1'] where id = '88888888-0000-0000-0000-000000000001';
select pg_temp.stale(true, 'a line marked as ended');

insert into auth.users (id, email) values
  ('88888888-0000-0000-0000-0000000000a1', 'attention-admin@example.test'),
  ('88888888-0000-0000-0000-0000000000a2', 'attention-reader@example.test');
insert into public.user_roles (user_id, role) values ('88888888-0000-0000-0000-0000000000a1', 'admin');
set local role authenticated;
select set_config('request.jwt.claim.sub', '88888888-0000-0000-0000-0000000000a1', true);
do $$
declare d record;
begin
  select * into d from public.possible_duplicates() where series_a = '88888888-0000-0000-0000-000000000001';
  if d.shared is distinct from 1 or d.books_a -> 0 ->> 'number' <> '1' or d.books_b -> 0 ->> 'number' <> '7' then
    raise exception 'possible duplicates are wrong: %', d;
  end if;
end $$;
select set_config('request.jwt.claim.sub', '88888888-0000-0000-0000-0000000000a2', true);
do $$ begin
  if exists (select 1 from public.possible_duplicates()) then raise exception 'a regular user sees possible duplicates'; end if;
end $$;
reset role;
delete from public.volumes where series_id = '88888888-0000-0000-0000-000000000001';
select pg_temp.stale(true, 'a book removed');
rollback;
\echo Needs attention checks passed
