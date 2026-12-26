# Role-based access for the shared catalog

Fixes finding 1 of the 17 Dec 2026 security review: any signed-in account can rewrite the shared
catalog (`series`, `series_titles`, `volumes`, `chapters`) for everyone.

**Goal:** regular users read the shared catalog and edit only their own library. Only admins
or the server change series, volumes and covers. What phones still need to write goes through
database functions that check the values.

**Why it can't be one change:** the app writes the catalog itself in many places. Most of it is
the English-volume lookup, which runs on the phone each time a series page opens
(`src/lib/volumes.ts` runs `supabase/functions/_shared/volume-lookup.ts` with the person's
sign-in). Taking away the rules first would break adding series and volume refreshes.

**Merging to `main` applies migrations to production** (`.github/workflows/ship.yml`). That's
why stage 4 shipped separately, after the stage 2 and 3 phone update was out.

## Stages, most urgent first

| # | What | Breaks anything? | Who |
|---|------|------------------|-----|
| 0 | Turn off public sign-ups in Supabase | New people can't sign themselves up | Frank, in the dashboard |
| 1 | Admin role + history of catalog edits | No | Built (draft PR) |
| 2 | Run the volume lookup on the server | No | Built (draft PR) |
| 3 | Checked functions for the other phone writes | No | Built (draft PR) |
| 4 | Lock direct catalog writes to admins | Older apps that skipped 2 and 3 | Merge, after phones update |
| 5 | Optional: "suggest a fix" queue for admins | No | Later |

### 0. Turn off public sign-ups (today, no code)
Supabase dashboard: Authentication > Sign In / Providers > turn off **Allow new users to sign
up**. Invite people from Authentication > Users > **Invite user**. Existing accounts keep working.
This closes most of the risk immediately, since an attacker first needs an account. The app's
**Sign up** button would then show an error until a small app change hides it.

### 1. Roles and history (`20261231600000_roles_and_catalog_history.sql`)
- `public.user_roles`: one row per admin. Only the SQL editor, dashboard or server can add one.
- `public.is_admin()`: true for a signed-in admin.
- `admin.catalog_changes` (+ `admin.recent_catalog_changes` view): every catalog insert, update
  or delete made by a signed-in person, with who, when, the old row and the changed columns.
  The hourly server job isn't logged.
- After it's deployed, make yourself admin once in the SQL editor:
  `insert into public.user_roles (user_id, role) select id, 'admin' from auth.users where email = 'YOUR EMAIL';`
- Tested by `scripts/ci/rbac-check.sh` (runs in CI).

### 2. Volume lookup on the server (built)
- `supabase/functions/sync-series` (needs sign-in): checks the caller follows the series (or is
  an admin), skips a series synced in the last minute, and runs `syncEnglishVolumes` with the
  server's `GOOGLE_BOOKS_API_KEY` secret (already set by `scripts/setup-alerts.ps1`).
- `src/lib/volumes.ts` calls it; the series page no longer runs the lookup on the phone.
- The Google Books key is no longer used by the app, so it drops out of new app builds. Copies
  of older builds still hold it: make a new key in Google Cloud once everyone has updated.
- Deployed by the ship workflow with the other functions, before the phone update.

### 3. Checked functions for the other phone writes (built, `20261231700000_checked_catalog_writes.sql`)
| Today (`src/lib/data.ts`) | Now |
|---|---|
| `addSeriesFromAniList` | `add_series_from_anilist`: creates only new series, links an AniList id only where empty, adds names only, cover only from AniList's image host |
| `addSeriesByName` | `add_series_by_name`: length limits, cover host allow-list; on a reused series only tidies a lowercase name and fills a missing picture |
| `saveLookupSettings`, `setVolumeIsbns` | `set_lookup_settings`, `set_volume_isbns`: admins, or the person who added the series while nobody else follows it; ISBN check digits checked |
| `addKnownEdition` | `set_known_edition`: same rule; does nothing (no error) on a series someone else added |
| `fillGenres` | `fill_series_genres`: only where tags are empty |
| `withCurrentProblems` (Needs attention) | `set_health_problems`: may drop, reword (same words before " for ") or add "No English volumes found"; nothing else |
| `reportSeriesProblem` | `request_series_check`: only sets the timestamp, at most every 10 minutes per series |
| `fixVolumeCover`, `updateVolume`, `addVolumes`, `markChaptersRead` | Were unused: deleted |

- New series per account per day: `admin.settings` row `new_series_per_day` (25). Change it in
  the SQL editor: `update admin.settings set value = '40' where key = 'new_series_per_day';`
  Reusing a series already in the catalog never counts; admins have no limit.
- `series.created_by`: who added each series. Older series: whoever has followed it longest.
- The Lookup settings button shows to admins only.
- Not done: an allow-list for hand-set volume cover links in the cover job. After stage 4 only
  admins and the server can set them.
- Known gap: a brand-new AniList series is created from what the phone sends. It can't change an
  existing series' details or names (names only on one it ties to AniList, which counts towards
  the daily limit since 26 Dec 2026), but a made-up title for an AniList id nobody added would stand until fixed.

### 4. Lock the catalog (`supabase/migrations/20261231900000_lock_catalog.sql`)
Replaces the open insert/update rules with admin-only insert, update and delete rules. Tested in
CI by `rbac-check.sh`. The file has the undo.

### 5. Suggested fixes (optional)
Regular users' corrections (cover, date, ISBN) go into a queue; an admin approves them.

## Risks
1. **Older apps break at stage 4.** A phone that never got the stage 2–3 update can't add series
   or refresh volumes. Closing and reopening the app twice picks up the update; the undo is in the
   stage 4 migration.
2. **Edge function limits.** Supabase gives a function about 2 seconds of CPU and 150 s (free) /
   400 s (paid) of wall time. Huge series could hit them; the phone then shows what's saved.
3. **New functions are a new attack surface.** `security definer` functions need a fixed
   `search_path` and their own tests, like `rbac-check.sh`.
4. **History grows** with every phone edit until stage 4; after that, almost nothing is logged.
