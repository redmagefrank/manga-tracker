-- Which saved ISBNs are due a check (isbn_checks_next), that a person's word on one stands, and
-- that the app's users can't reach any of it. Rolled back.
\set ON_ERROR_STOP on
begin;
insert into public.series (id, title_display, format) values
  ('77777777-0000-0000-0000-000000000001', 'Checked', null),
  ('77777777-0000-0000-0000-000000000002', 'By Hand', 'ISBN_LIST');
insert into public.volumes (series_id, number, isbn) values
  ('77777777-0000-0000-0000-000000000001', 1, '9781787740013'),
  ('77777777-0000-0000-0000-000000000001', 2, '9781787740020'),
  ('77777777-0000-0000-0000-000000000001', 3, null),
  ('77777777-0000-0000-0000-000000000002', 1, '9781787740037');
create function pg_temp.due(isbndb boolean) returns text language sql as $$
  select coalesce(string_agg(b ->> 'number', ',' order by b ->> 'number'), '')
  from jsonb_array_elements(public.isbn_checks_next(1, 100, isbndb)) s, jsonb_array_elements(s -> 'books') b
$$;
do $$
declare s constant uuid := '77777777-0000-0000-0000-000000000001';
begin
  if pg_temp.due(false) <> '1,2' then raise exception 'due: %', pg_temp.due(false); end if;
  if pg_temp.due(true) <> '' then raise exception 'ISBNdb asked before Open Library'; end if;
  insert into public.isbn_checks (series_id, isbn, edition, number, verdict, checked_by, rules) values
    (s, '9781787740013', 'standard', 1, 'confirmed', 'open library', 1),
    (s, '9781787740020', 'standard', 2, 'unconfirmed', null, 1);
  if pg_temp.due(false) <> '' then raise exception 'checked again: %', pg_temp.due(false); end if;
  if pg_temp.due(true) <> '2' then raise exception 'second look: %', pg_temp.due(true); end if;
  -- Older rules, or the ISBN moved to another volume: checked again.
  update public.isbn_checks set rules = 0 where number = 1;
  if pg_temp.due(false) <> '1' then raise exception 'older rules: %', pg_temp.due(false); end if;
  -- A person's word stands, whatever a lookup says later.
  update public.isbn_checks set verdict = 'confirmed', checked_by = 'person' where series_id = s;
  update public.isbn_checks set verdict = 'refused', checked_by = 'open library' where series_id = s;
  if exists (select 1 from public.isbn_checks where series_id = s and verdict <> 'confirmed') then
    raise exception 'a lookup overruled a person';
  end if;
  if pg_temp.due(false) <> '' or pg_temp.due(true) <> '' then raise exception 'a person''s word was checked again'; end if;
  -- Nothing more goes to ISBNdb once it is removed.
  delete from public.isbn_checks where series_id = s;
  insert into public.isbn_checks (series_id, isbn, edition, number, verdict, rules)
    values (s, '9781787740020', 'standard', 2, 'unconfirmed', 1);
  insert into admin.settings (key, value) values ('isbndb', 'removed') on conflict (key) do update set value = 'removed';
  if pg_temp.due(true) <> '' then raise exception 'ISBNdb asked after its removal'; end if;
  if has_table_privilege('authenticated', 'public.isbn_checks', 'select') or has_table_privilege('anon', 'public.isbn_checks', 'select')
    or has_function_privilege('authenticated', 'public.isbn_checks_next(integer, integer, boolean)', 'execute') then
    raise exception 'users can reach the ISBN checks';
  end if;
end $$;
rollback;
