-- Print publishers' series lists (scripts/ci/rbac-check.sh): new series wait for a check, ones
-- found not printed are checked again after a week, and nobody but the server job can write.
\set ON_ERROR_STOP on
reset role;
begin;
insert into public.english_index (mu_id, title, type, print, checked_at) values
  (910001, 'Printed', 'Manga', true, now() - interval '30 days'),
  (910002, 'Old no', 'Manga', false, now() - interval '30 days'),
  (910003, 'New no', 'Manga', false, now()),
  (910004, 'Old novel', 'Novel', false, now() - interval '30 days');
do $$
declare p bigint := (select min(mu_publisher_id) from public.english_publishers);
begin
  if public.english_list_from_publisher(p, '[{"mu_id":910001,"title":"Printed","year":2001},
    {"mu_id":910002,"title":"Old no","year":null},{"mu_id":910003,"title":"New no","year":2001},
    {"mu_id":910004,"title":"Old novel","year":2001},{"mu_id":910005,"title":"New","year":2001},
    {"mu_id":910005,"title":"New","year":2001}]') <> 2 then
    raise exception 'wrong number of series waiting for a check';
  end if;
  if (select array_agg(mu_id order by mu_id) from public.english_index
      where mu_id between 910001 and 910005 and print is null) <> array[910002, 910005]::bigint[] then
    raise exception 'wrong series waiting for a check';
  end if;
  if (select listed_at is null from public.english_publishers where mu_publisher_id = p) then
    raise exception 'publisher not marked as read';
  end if;
end $$;
set local role authenticated;
do $$ begin
  perform public.english_list_from_publisher(1, '[]');
  raise exception 'a user can add to the English list';
exception when insufficient_privilege then null;
end $$;
rollback;
\echo English publisher list checks passed
