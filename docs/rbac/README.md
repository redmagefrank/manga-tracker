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
why stages 2 to 4 are drafts outside `supabase/migrations`.

## Stages, most urgent first

| # | What | Breaks anything? | Who |
|---|------|------------------|-----|
| 0 | Turn off public sign-ups in Supabase | New people can't sign themselves up | Frank, in the dashboard |
| 1 | Admin role + history of catalog edits | No | This PR |
| 2 | Run the volume lookup on the server | No, if shipped as an app update | Code + app update |
| 3 | Checked functions for the other phone writes | No, if shipped as an app update | Code + app update |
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

### 2. Volume lookup on the server
- New edge function `sync-series` (needs sign-in): checks the caller follows the series, runs
  `syncEnglishVolumes` with the server's key, and skips a series synced in the last few minutes.
- `src/app/series/[id].tsx` calls it in place of `syncEnglishVolumes` on the phone.
- Bonus: the Google Books key leaves the app (finding 5).
- The hourly alert job already runs this same code on the server, so it's proven there.

### 3. Checked functions for the other phone writes
| Today (`src/lib/data.ts`) | Becomes |
|---|---|
| `addSeriesFromAniList`: insert series + names, link AniList id | `add_series_from_anilist`: creates only new series, links an id only where empty, adds names only, cover only from AniList's image host |
| `addSeriesByName`, `addKnownEdition` | `add_series_by_name`: length limits, cover host allow-list, a daily cap of new series per person |
| `saveLookupSettings`, `setVolumeIsbns` (publisher, ISBN list) | `set_lookup_settings`, `set_volume_isbns`: only for a series the caller added (new `series.created_by`) that nobody else follows, or an admin; ISBN checksums checked |
| `fillGenres` | `fill_series_genres`: only where genres are empty (or left to the server) |
| `withCurrentProblems` (Needs attention list) | `set_health_problems`: known problem codes only |
| `reportSeriesProblem` | `request_series_check`: only sets the timestamp, rate-limited |
| `fixVolumeCover`, `updateVolume`, `addVolumes`, `markChaptersRead` | Unused today: deleted |

Also on the server: the cover job only fetches hand-set cover links from allowed hosts.

### 4. Lock the catalog (`docs/rbac/stage-4-lock-catalog.sql`, draft)
Replaces the open insert/update rules with admin-only ones. Tested in CI with `rbac-check.sh
--stage4`. Move it into `supabase/migrations` only once every phone runs the stage 2 and 3
update. The file has the undo.

### 5. Suggested fixes (optional)
Regular users' corrections (cover, date, ISBN) go into a queue; an admin approves them.

## Risks
1. **Older apps break at stage 4.** A phone that never got the stage 2–3 update can't add series
   or refresh volumes. Wait until everyone has updated; the undo is in the draft.
2. **Edge function limits.** Supabase gives a function about 2 seconds of CPU and 150 s (free) /
   400 s (paid) of wall time. Huge series could hit them; the phone then shows what's saved.
3. **New functions are a new attack surface.** `security definer` functions need a fixed
   `search_path` and their own tests, like `rbac-check.sh`.
4. **History grows** with every phone edit until stage 4; after that, almost nothing is logged.
