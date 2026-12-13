-- Wishlist: series someone wants but hasn't started collecting. They're followed like any
-- other series (volume lists kept up to date, new-volume alerts) but kept out of My Manga,
-- Missing volumes and the stats until "Start collecting" moves them over.
alter table public.user_series add column if not exists wishlist boolean not null default false;

-- Whether wishlisted series send new-volume alerts (on unless switched off).
alter table public.user_settings add column if not exists wishlist_alerts boolean not null default true;
