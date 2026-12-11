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

### One-time setup (Windows, about 10 minutes)

You need: the app already working with your Supabase project (your `.env.local` file), and a web browser.

**1. Get a Resend key (the service that sends the email).**

1. Go to [resend.com](https://resend.com) and sign up, free. Use the email address you want alerts at, because Resend's test sender only delivers to the address you signed up with.
2. In Resend, click **API Keys** on the left, then **Create API Key**. Any name works (for example `manga tracker`); leave the permission as **Full access**. Click **Add**.
3. Click the copy button next to the key (it starts with `re_`). Keep the page open; Resend shows the full key only once.

**2. Run the setup script.**

1. Open PowerShell (Start menu, type `PowerShell`, press Enter).
2. Paste these two lines and press Enter:
   ```powershell
   cd C:\Users\Frank\manga-tracker
   powershell -ExecutionPolicy Bypass -File scripts\setup-alerts.ps1
   ```
3. Answer what it asks. It works through six numbered steps and prints a green `OK:` line after each:
   - **Signing in to Supabase:** the first time, it downloads the Supabase tool (up to a minute). When it says `Press Enter to open browser`, press Enter, sign in to Supabase there and click to approve. Back in PowerShell you see `You are now logged in` and `OK: signed in`.
   - **Linking:** if it asks for a database password, just press Enter.
   - **Email address:** type your Resend sign-up address, press Enter.
   - **Resend API key:** paste the key (right-click pastes in PowerShell). Nothing appears while you paste; that's on purpose. Press Enter.
   - **Uploading the alert job:** this takes up to a minute and ends with `Deployed Functions` and `OK: volume-alerts is live`.
4. At step 6 the script copies some SQL to your clipboard and opens the Supabase **SQL editor** in your browser. There, click in the editor, press **Ctrl+V**, then click **Run** (bottom right). Success is a small results table, or `Success. No rows returned`. If Supabase warns about a "destructive operation", click **Run this query**: it only replaces the rule that lets you read your own alerts.
5. Back in PowerShell, press Enter. The script does a test run that looks but sends nothing. Success looks like this (the numbers depend on your collection), followed by `All set.`:
   ```
   {
     "mode": "all",
     "dry_run": true,
     "followed": 12,
     ...
   }
   ```

That's it. The project ref (the code that identifies your Supabase project) is read from `.env.local`, and the alert secret (a long random password that only Supabase's scheduler uses, so nobody else can start the job) is made for you. Neither needs to be typed.

**3. Send yourself a test email.** In the same PowerShell window:
```powershell
powershell -ExecutionPolicy Bypass -File scripts\test-alert.ps1
```
It emails you a sample digest marked `[Test]`, listing the newest volume of a few series you follow, and records nothing, so real alerts are unaffected. Success is a green `Sent to ...` line, then the email in your inbox within a minute (check spam the first time). It also shows how far the real job has got: how many followed series it has checked so far, and how much news is waiting for the next daily email.

**What happens next:** in the first day, the job notes the volumes your followed series already have, without emailing. After that you get at most one email a day, at 13:00 UTC (8 AM Eastern), only when a new English volume is announced or comes out. Each series is re-checked about every three days; release-day emails don't depend on that, since release dates are already known.

**If something goes wrong:** the script stops with a red `Stopped:` line saying what failed. Fix that and run the same two lines again; it's safe to repeat, keeps the same secret, and pressing Enter at the Resend key keeps the saved one. If the problem is unclear, copy the red text and send it to Claude.

**Changing things later:**

- *Email time:* in the SQL editor, run `select cron.alter_job((select jobid from cron.job where jobname = 'volume-alerts-send'), schedule := '0 12 * * *');` (hours are in UTC).
- *Email address or Resend key:* run the script again.
- *Sending from your own address:* verify a domain in Resend, then in Supabase go to **Edge Functions > Secrets** and add `ALERTS_FROM` (for example `Manga Tracker <alerts@yourdomain.com>`).
- *Turn alerts off for one series:* use the **New volume alerts** switch on its page.

The script's SQL is also saved as `alerts-setup.local.sql` in the project folder. It contains your alert secret, so it's kept out of git.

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
| `scripts/setup-alerts.ps1`, `scripts/test-alert.ps1` | Email alert setup, and a test email (Windows PowerShell) |
| `supabase/migrations/` | Database schema, row-level security and the totals view |
| `tests/` | Unit tests (Node test runner) |
