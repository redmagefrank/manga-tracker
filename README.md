# Manga Tracker

Track the manga you read and the volumes on your shelf, on iPhone, Android and the web.

**Phase 1 (this version)** covers the tracker core:

- Type-ahead search: suggestions appear as you type in English, romaji or Japanese, closest match first, with series already in your library at the top. Every known name is stored and normalized, so the same series is never added twice.
- English volumes released to date are filled in automatically from Wikipedia's volume lists, Google Books and Open Library, with release dates, ISBNs, covers and announced upcoming volumes.
- Omnibus editions (2-in-1, 3-in-1, ...) are tracked too. Owning one counts the volumes inside it as owned, and series published in English only as omnibuses are tracked by omnibus. The list refreshes weekly or on demand; volumes entered by hand are never overwritten.
- Cover thumbnails for every series.
- A reading status per series (reading, completed, paused and so on).
- A cover grid per series: click a cover to add it to or remove it from your collection, and use the Read button under it to mark it read. Upcoming volumes toggle Preordered. Volumes can be owned in any order.
- Missing volumes are highlighted. A gap below your highest owned volume is shown in red, and newer unowned volumes in amber.
- Series totals, for example `Owned 12 of 15 · 3 missing · latest vol. 15 (next: vol. 16, Mar 3, 2027)`.
- A Missing volumes view across the whole collection, to use as a shopping list.
- Chapter tracking is switched off for now to keep the focus on the physical collection. The database tables for it are still there, so it can come back later.

Chapter and volume release alerts by push and email come in Phase 2 and 3. See the [plan](https://claude.ai/artifact/ERENgb51pib7CoEVLDFf86).

## Stack

- [Expo](https://expo.dev) (React Native, Expo Router, TypeScript) for iOS, Android and web from one codebase.
- [Supabase](https://supabase.com) for Postgres, sign-in and row-level security.
- [AniList GraphQL API](https://anilist.gitbook.io/anilist-apiv2-docs) for series metadata and covers.

## Setup

1. Create a free project at [supabase.com](https://supabase.com).
2. Apply the schema. Either paste each file in `supabase/migrations/` into the Supabase SQL editor and run them in order (oldest first), or use the CLI:
   ```bash
   npx supabase link --project-ref YOUR-PROJECT-REF
   npx supabase db push
   ```
3. Copy the environment file and fill in **Project Settings > API** values:
   ```bash
   cp .env.example .env.local
   ```
   Optionally, add a free Google Books API key for extra volume data and covers (Wikipedia and Open Library work without one): in the [Google Cloud console](https://console.cloud.google.com/apis/credentials) enable the **Books API**, create an API key, and set `EXPO_PUBLIC_GOOGLE_BOOKS_API_KEY`. The key ships inside the app, so restrict it to the Books API (and to your site's address once it is hosted).
4. Install and run:
   ```bash
   npm install
   npx expo start          # press w for web, or scan the QR code with Expo Go
   ```
5. Create an account on the sign-in screen. If email confirmation is on in Supabase (Authentication > Providers > Email), confirm it from your inbox first.

## Checks

```bash
npm test            # title matching and collection logic
npm run typecheck
npx expo lint
```


## New volume alerts (email)

A small server job emails you when a series you follow gets a newly announced English volume, or when one comes out. It runs on Supabase on a schedule, so nothing needs to be hosted and your computer can be off. Each series has a **New volume alerts** switch on its page (on by default). When alerts start for a series, the volumes already listed are noted quietly, so you only hear about news.

One-time setup:

1. **Database:** run `supabase/migrations/20261212010000_volume_alerts.sql` in the Supabase SQL editor (and `20261212000000_omnibus.sql` if you haven't yet).
2. **Email:** create a free account at [resend.com](https://resend.com) and make an API key. Its test sender (`onboarding@resend.dev`) delivers only to the address you signed up with, which is all you need for yourself. To send from your own address, verify a domain in Resend and set `ALERTS_FROM`.
3. **Supabase CLI**, from this folder:
   ```bash
   npx supabase login
   npx supabase link --project-ref YOUR-PROJECT-REF
   npx supabase secrets set ALERTS_SECRET=pick-a-long-random-string RESEND_API_KEY=re_xxx ALERTS_TO=you@example.com
   npx supabase functions deploy volume-alerts --no-verify-jwt
   ```
   `ALERTS_TO` is optional (otherwise the account's sign-in email is used). You can also set `GOOGLE_BOOKS_API_KEY` there for the extra volume source. If the deploy asks for Docker, add `--use-api`.
4. **Try it** (shows what it would send, changes nothing). In PowerShell:
   ```powershell
   Invoke-RestMethod -Method Post -Uri https://YOUR-PROJECT-REF.supabase.co/functions/v1/volume-alerts `
     -Headers @{ 'x-alerts-secret' = 'pick-a-long-random-string' } -ContentType 'application/json' -Body '{"dry_run": true}'
   ```
   The first real run (without `dry_run`) notes what's already listed and sends nothing.
5. **Schedule it:** in the SQL editor, with your project ref and secret filled in:
   ```sql
   create extension if not exists pg_cron;
   create extension if not exists pg_net;

   -- Every hour: re-check a few followed series and note what's new.
   select cron.schedule('volume-alerts-refresh', '0 * * * *', $$
     select net.http_post(
       url := 'https://YOUR-PROJECT-REF.supabase.co/functions/v1/volume-alerts',
       headers := jsonb_build_object('Content-Type', 'application/json', 'x-alerts-secret', 'pick-a-long-random-string'),
       body := '{"mode": "refresh"}'::jsonb,
       timeout_milliseconds := 300000);
   $$);

   -- Once a day at 13:00 UTC (8 AM Eastern): email one digest of everything new.
   select cron.schedule('volume-alerts-send', '0 13 * * *', $$
     select net.http_post(
       url := 'https://YOUR-PROJECT-REF.supabase.co/functions/v1/volume-alerts',
       headers := jsonb_build_object('Content-Type', 'application/json', 'x-alerts-secret', 'pick-a-long-random-string'),
       body := '{"mode": "send"}'::jsonb,
       timeout_milliseconds := 300000);
   $$);
   ```
   Change `0 13 * * *` to move the email time (it's in UTC). Each series is re-checked about every three days; release-day emails don't depend on that, since release dates are already known.

Phone notifications will use the same alert records once the Android app exists.

## Layout

| Path | What it is |
| --- | --- |
| `src/app/` | Screens (Expo Router): library, search, series detail, missing volumes, sign-in |
| `src/lib/titles.ts` | Title normalization and kana romanization for duplicate detection |
| `src/lib/collection.ts` | Owned, Read, Missing and gap logic and the series totals line |
| `src/lib/data.ts` | Supabase reads and writes |
| `src/lib/anilist.ts` | AniList search |
| `src/lib/volumes.ts`, `src/lib/volume-parse.ts`, `src/lib/wikipedia.ts` | English volume and omnibus import (Wikipedia, Google Books, Open Library) |
| `src/components/typeahead.tsx` | Search box with suggestions dropdown |
| `supabase/functions/` | The new-volume alert job and the volume lookup code it shares with the app |
| `supabase/migrations/` | Database schema, row-level security and the totals view |
| `tests/` | Unit tests (Node test runner) |
