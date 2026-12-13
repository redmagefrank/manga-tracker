-- Covers are now chosen by trust and sharpness (publisher scans first, the largest copy among
-- them) instead of the first source that answered. Every volume is looked at again by the
-- hourly job; its current saved cover keeps showing until a better one replaces it.
update public.volumes
set cover_checked_at = null
where isbn is not null or cover_url is not null;
