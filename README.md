# Manga Tracker

Track the manga you read and the volumes on your shelf, on iPhone, Android and the web.

**Phase 1 (this version)** covers the tracker core:

- Type-ahead search: suggestions appear as you type in English, romaji or Japanese, closest match first, with series already in your library at the top. Every known name is stored and normalized, so the same series is never added twice.
- English volumes released to date are filled in automatically from Wikipedia's volume lists, Google Books and Open Library, with release dates, ISBNs, covers and announced upcoming volumes.
- Omnibus editions (2-in-1, 3-in-1, ...) are tracked too. Owning one counts the volumes inside it as owned, and series published in English only as omnibuses are tracked by omnibus. The list refreshes weekly or on demand; volumes entered by hand are never overwritten.
- Cover thumbnails for every series.
- Volume covers are found automatically (Penguin Random House, Open Library, Amazon, Google Books), checked so "no cover" stand-ins are skipped, and saved to your Supabase storage by the alert job, so every device shows the same image. Run `scripts\cache-covers.ps1` after setting up alerts, and again whenever covers are missing: it re-reads every followed series, looks for every missing cover and lists what is still missing and why.
- Covers look after themselves: the hourly alert job re-reads every followed series every few days (looking up any missing ISBN volume by volume), saves up to 40 covers an hour, re-checks old saved covers, skips grey "no image" pictures, and retries volumes with no cover every 3 days. The library screen shows how many released volumes have a saved cover and which are still missing.
- A volume with no cover shows "Why no cover?", and a long press on any cover shows what it loaded: from there, type the ISBN from the back of the book or paste an image link.
- Only English editions are listed. Japanese-only volumes that aren't licensed in English yet are left out.
- A reading status per series (reading, completed, paused and so on).
- A cover grid per series: click a cover to add it to or remove it from your collection, and use the Read button under it to mark it read. Upcoming volumes toggle Preordered. Volumes can be owned in any order.
- Missing volumes are highlighted. A gap below your highest owned volume is shown in red, and newer unowned volumes in amber.
- Series totals, for example `Owned 12 of 15 · 3 missing · latest vol. 15 (next: vol. 16, Mar 3, 2027)`.
- Your library, wishlist, missing volumes and stats open without signal, to look at but not change.
- A release calendar (More > Release calendar): every English book the catalogue has a date for, by month and day, with the ones from your library and wishlist marked.
- A Missing volumes view across the whole collection, to use as a shopping list.
- Books only: chapters aren't tracked.

New volume alerts arrive by email and, with the Android app, as phone notifications (see below). See the [plan](https://claude.ai/artifact/ERENgb51pib7CoEVLDFf86).

## Stack

- [Expo](https://expo.dev) (React Native, Expo Router, TypeScript) for iOS, Android and web from one codebase.
- [Supabase](https://supabase.com) for Postgres, sign-in and row-level security.
- [AniList GraphQL API](https://anilist.gitbook.io/anilist-apiv2-docs) for series metadata and covers.
- [MangaUpdates API](https://api.mangaupdates.com/) (alert job only; it's meant for servers) for other names a series was released under and the English volume count, so missing volumes get looked up.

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
   Optionally, add a free Google Books API key for extra volume data and covers (Wikipedia and Open Library work without one): in the [Google Cloud console](https://console.cloud.google.com/apis/credentials) enable the **Books API**, create an API key, and set `EXPO_PUBLIC_GOOGLE_BOOKS_API_KEY`. `scripts/setup-alerts.ps1` copies it to the server, the only place that uses it. Restrict it to the Books API.
4. Install and run:
   ```bash
   npm install
   npx expo start          # press w for web, or scan the QR code with Expo Go
   ```
5. Create an account on the sign-in screen. If email confirmation is on in Supabase (Authentication > Providers > Email), confirm it from your inbox first.
6. **Forgot password emails** (one time): the sign-in screen's *Forgot password?* emails a code that you type into the app, which works the same on the web and the phone. Supabase's standard email sends a link instead, so change it once. Easiest: run `powershell -ExecutionPolicy Bypass -File scripts\setup-reset-email.ps1`, which sets it through the Supabase API (it asks for an access token from your Supabase account page). Or by hand: in the Supabase dashboard go to **Authentication > Emails** (called **Email Templates** in some versions), open **Reset password**, and replace the subject and body with:
   - Subject: `Your Manga Tracker password code`
   - Body: `<h2>Reset your Manga Tracker password</h2><p>Your code is <strong>{{ .Token }}</strong></p><p>Enter it in the app with your new password. It expires in an hour. If you didn't ask for this, ignore this email.</p>`

   Click **Save**. Supabase's built-in email service is meant for testing: it sends only a few emails an hour, and only to people on your Supabase team (fine for yourself). To send to anyone, set up custom SMTP under **Authentication > Emails > SMTP Settings**; Resend's SMTP details are on its site.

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

1. Go to [resend.com](https://resend.com) and sign up, free. Until you add your own domain (see *Sending from your own address* below), Resend's test sender only delivers to the address you signed up with, so use the email you sign in to the app with.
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
   - **Email address:** type your own address, press Enter. Bug reports from the app come here. New-volume alerts always go to each person's own sign-in email.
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
- *Bug report address or Resend key:* run the script again.
- *Sending from your own address (needed before anyone else gets emails):* run `powershell -ExecutionPolicy Bypass -File scripts\setup-email-domain.ps1 -Domain yourdomain.com`. It verifies the domain in Resend, sends sign-in emails and alerts from it, sets where bug reports go, and removes the old `ALERTS_TO` setting.
- *Turn alerts off for one series:* use the **New volume alerts** switch on its page.

The script's SQL is also saved as `alerts-setup.local.sql` in the project folder. It contains your alert secret, so it's kept out of git.

Once the Android app is installed and signed in, the same daily alert also arrives as a phone notification.

## Automatic updates and health check

Every push to `main` runs the checks (types, lint, unit tests and the saved series test cases in
`tests/series-cases.test.ts`) on GitHub. With the secrets added, the same run then applies new
database changes and deploys the alert job to Supabase, and sends the app update to the phone
(`.github/workflows/ship.yml`). Add the secrets once with:

```
powershell -ExecutionPolicy Bypass -File scripts\setup-auto-updates.ps1
```

The hourly alert job also runs a health check: it looks over a couple of followed series per
run, so each one about once a week, sooner after **Report a problem** on a series page. Series nobody
follows are checked the same way by the 10-minute catalog lane, one per run; they show only to
admins, under **Needs attention > Whole catalogue**, and nobody is alerted about them.
The catalog lane also walks MangaUpdates' list of series licensed in English, keeps the ones
with a printed English edition and adds them to the catalogue (see `_shared/english-index.ts`). It looks
each series up again (with MangaUpdates), and whatever still looks wrong (no volumes, numbering
gaps, fewer volumes than MangaUpdates lists, missing covers) shows under **Needs attention** on
the library screen.

## Backups

What readers entered is copied once a day to a private bucket and kept for 30 days. How to restore, and how to add a second copy in Cloudflare: [docs/backups.md](docs/backups.md).

## On the computer (web)

The same app runs in a web browser, so you can use it on the computer too (Needs attention
included, signed in with the same account). Each change that ships the phone update also
publishes the web version to Expo's hosting (EAS Hosting, free plan).

One time, to pick its address: in the project folder run `npx eas-cli@latest deploy --prod`,
sign in to Expo if asked, and accept or type the name it suggests (for example
`manga-tracker`). It prints the address, like `https://manga-tracker.expo.app`; bookmark it.
After that the "Web version" step of *Check and ship* keeps it up to date.

## Phone app (Android)

There are two ways to use the app on your phone. **A** is a quick preview through the Expo Go app while your computer runs it. **B** is the real app, installed on the phone, that works on its own and gets notifications. You can skip straight to B.

### A. Quick preview with Expo Go (5 minutes)

1. On the phone, install **Expo Go** from the Play Store.
2. Make sure the phone and the computer are on the same Wi-Fi.
3. In PowerShell:
   ```powershell
   cd C:\Users\Frank\manga-tracker
   npm install
   npx expo start
   ```
   If Windows asks whether Node.js may use the network, tick **Private networks** and click **Allow**.
4. A QR code appears. Open Expo Go on the phone, tap **Scan QR code**, and point it at the screen. The app loads (the first time takes a minute) and you sign in as usual.
5. Press **Ctrl+C** in PowerShell to stop.

Phone notifications don't work in Expo Go (Google's rule, not the app's), and Expo Go may show a yellow note saying so; that's expected. If the phone can't connect, stop and run `npx expo start --tunnel` instead (say yes if it offers to install something).

### B. Install the real app, with notifications (one time, about 40 minutes)

You need two free accounts: **Expo** (builds the app in the cloud and delivers notifications) and **Firebase** (Google's notification service for Android, using any Google account). Do the alert email setup above first.

**1. Expo account.** Sign up at [expo.dev/signup](https://expo.dev/signup) and confirm your email.

**2. Firebase.**

1. Go to [console.firebase.google.com](https://console.firebase.google.com) and sign in with a Google account.
2. Click **Create a project** (or **Get started**). Name it `Manga Tracker`, click **Continue**. Turn **Google Analytics** off (not needed), then **Create project**, then **Continue**.
3. On the project page, click the **Android** icon (or **Add app**, then Android). For **Android package name** type exactly `com.redmagefrank.mangatracker`. Leave the rest empty and click **Register app**.
4. Click **Download google-services.json**. Move that file into `C:\Users\Frank\manga-tracker` (next to `package.json`). Click **Next**, **Next**, then **Continue to console**.
5. Click the gear icon next to **Project Overview**, then **Project settings**, then the **Service accounts** tab. Click **Generate new private key**, then **Generate key**. A file with `firebase-adminsdk` in its name downloads. Leave it in Downloads; the build script asks for it. It's a private key, so don't share it.
6. Give that key permission to send notifications: go to [console.cloud.google.com/iam-admin/iam](https://console.cloud.google.com/iam-admin/iam), pick the same project at the top, click the pencil next to the account starting with `firebase-adminsdk-`, then **Add another role**, choose **Firebase Cloud Messaging API Admin** and **Save**. Without it, Google refuses every phone notification (Expo reports `DeveloperError`).

If phone notifications ever stop arriving, run `node scripts/diagnose-push.mjs`: it sends a test straight through Google and prints Google's exact answer.

**3. Run the build script.** In PowerShell:
```powershell
cd C:\Users\Frank\manga-tracker
powershell -ExecutionPolicy Bypass -File scripts\build-android.ps1
```
It works through seven steps with a green `OK:` after each:

- **Database:** it copies a bit of SQL and opens the Supabase SQL editor. Press **Ctrl+V**, click **Run**, come back and press Enter.
- **Alert job:** it updates the alert job so it also notifies phones.
- **Expo sign-in:** type your Expo username or email, then your password.
- **Expo project:** if it asks to create a project, press Enter.
- **Build:** if it asks to generate a new Android Keystore, press Enter (that's the app's signing key; Expo keeps it). The build runs on Expo's computers (10 to 20 minutes; the free plan can queue a little first). It ends with a QR code and a link.
- **Firebase key:** it opens your Expo project's **Credentials** page. Under **Android**, click `com.redmagefrank.mangatracker` (the build just created it). Under **FCM V1 service account key**, click **Add a service account key**, upload the `firebase-adminsdk` file from Downloads, and click **Save**. Don't use **Add application identifier**: that opens a keystore form you don't need. Back in PowerShell, press Enter.

**4. Install it.** Point the phone's camera at the QR code (or open the link on the phone), tap **Download**, then open the file and tap **Install**. If Android asks, allow your browser to install apps; if Play Protect warns about an unknown app, tap **Install anyway** (it's your own build). Open **Manga Tracker**, sign in, and tap **Allow** for notifications. The bottom of the home screen then says *Phone notifications are on for new volumes*.

**5. Test a notification.** On the computer, run the test from the alert setup:
```powershell
powershell -ExecutionPolicy Bypass -File scripts\test-alert.ps1
```
Success is `Phone notification sent to 1 phone(s)`, and a **[Test]** notification on the phone within a minute. Tapping a real alert opens the series it's about.

**Updating the app later:**

- *Most changes (screens, fixes):* run `powershell -ExecutionPolicy Bypass -File scripts\update-phone.ps1`. It sends the change over the air in a minute or two; close the app fully and open it again to get it. No reinstall.
- *Changes to `app.json`, icons or new libraries:* run `powershell -ExecutionPolicy Bypass -File scripts\build-android.ps1 -BuildOnly` and install the new build the same way. Your collection lives in Supabase, so nothing is lost.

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
| `scripts/setup-alerts.ps1`, `scripts/test-alert.ps1` | Email alert setup, and a test alert (Windows PowerShell) |
| `scripts/build-android.ps1`, `eas.json`, `.easignore` | Android build with Expo's cloud service. The script uploads the folder without Git (`EAS_NO_VCS`), and `.easignore` lets `.env.local` and `google-services.json` into the build |
| `scripts/cache-covers.ps1` | Fixes missing covers library-wide: re-reads every followed series, saves a verified cover of every volume to Supabase Storage (the hourly alert job keeps it up to date), lists the remaining gaps by reason, and updates the phone app |
| `scripts/setup-reset-email.ps1` | Makes *Forgot password?* email a code instead of a link (sets the Reset password email through the Supabase API) |
| `scripts/inspect-cover.ps1` | Shows everything about one volume's cover (ISBN, cover link, saved file, and what each cover site sends back) and copies the report for Claude: `scripts\inspect-cover.ps1 "Yu Yu Hakusho" 19` |
| `scripts/update-phone.ps1` | Sends code changes to the Android app over the air (no rebuild) |
| `src/lib/push.native.ts` | Phone notifications: permission, saving the phone's token, opening a tapped alert |
| `supabase/migrations/` | Database schema, row-level security and the totals view |
| `tests/` | Unit tests (Node test runner) |
