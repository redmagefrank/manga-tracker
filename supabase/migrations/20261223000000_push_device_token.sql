-- The phone's own Firebase token, next to its Expo push token, so a notification problem can
-- be tested straight against Google (scripts/diagnose-push.mjs) to see Google's exact answer.
alter table public.push_tokens add column if not exists device_token text;

drop function if exists public.register_push_token(text, text);
create or replace function public.register_push_token(
  p_token text,
  p_platform text default 'android',
  p_device_token text default null
)
returns void
language sql
security definer
set search_path = public
as $$
  insert into public.push_tokens (token, user_id, platform, device_token)
  values (p_token, auth.uid(), p_platform, p_device_token)
  on conflict (token) do update
    set user_id = excluded.user_id,
        platform = excluded.platform,
        device_token = coalesce(excluded.device_token, public.push_tokens.device_token),
        updated_at = now();
$$;
revoke all on function public.register_push_token(text, text, text) from public, anon;
grant execute on function public.register_push_token(text, text, text) to authenticated;
