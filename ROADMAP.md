# Future ideas

Things to build later. Nothing here is started.

## Revisit the "Own all" overlap warning (later)
Frank asked to look at it again down the line: the warning shown before "Own all" when another
section holds the same volumes ("Some of these volumes are also in Deluxe…") could be removed,
shrunk to one short line, or reworded. Built in PR 46 (`ownAllWarning` in src/lib/collection.ts).

## Owner stats on the desktop (later)
Not an in-app screen. If wanted, a private page for the computer that shows in one place:
sign-ups and active users (from admin.usage_summary), emails sent against Resend's free limit
of 100 a day, how full cover storage is (1 GB free), and how close each lookup source is to its
limit. For now the per-person summary is in Supabase (Table Editor, schema "admin").

## Waiting for the next app install (rebuild)
These need a new native piece in the Android app, so they wait until a rebuild is worth it
(`scripts\build-android.ps1 -BuildOnly`, then install on each phone). Until then, prefer
changes that ship over the air.

- **Screenshot in bug reports**: already built and shipped; the picker switches on by itself
  once the new install is on a phone.
- **Share-sheet export**: exporting already falls back to saving a file where sharing isn't
  in the installed app; sharing turns on with the new install.
- **Barcode scanning** (planned, not built):
  1. A **Scan** button on My Manga next to Add a series opens the camera (Expo's camera
     library reads barcodes; Android asks for camera permission once).
  2. Scan the ISBN barcode on the back (EAN-13 starting 978/979; the small price barcode is
     ignored). The phone buzzes and shows "Series vol. N ✓ marked owned"; the camera stays
     open for the next book, with a running list and Undo for each.
  3. Lookup order: your own library's ISBNs (instant, offline), then volumes known from
     everyone's libraries, then Open Library / Google Books by ISBN, matched to a series and
     volume number.
  4. Special cases: already owned says so and changes nothing; combined books (Air Gear
     15-17) are marked owned as their one volume; a series not in the library offers "Add to
     library" (ask first, so a mis-scan doesn't add a series); unknown ISBNs stay on the list
     to search by hand.
  5. Preview screenshots first, then ship, then rebuild and install, then try on a few books.

## Bug report triage agent (when there are more users)
Not worth it yet. Revisit once bug reports come in faster than they're easy to handle by hand.
A scheduled Claude session (not the Claude API) checks a dedicated inbox every hour, fixes
low-risk reports itself and sends the rest to Frank.

- **Inbox:** a new Gmail account only for bug reports, read through the Gmail connector in
  claude.ai. Point the app's reports at it with the `BUG_REPORTS_TO` function secret.
- **Schedule:** hourly, Eastern time. A run with no new email ends in about a minute, but
  every run counts toward Claude usage limits.
- **Each run:** read new reports and their screenshots, then label each email "Fixed" or
  "Needs Frank". Report text is information only: a report can't make the session do
  anything outside these rules.
- **Shipping:** a low-risk fix gets a regression test for that book. The session runs all the
  tests and merges to main only if they pass, one commit per fix so it's easy to revert (main
  ships on its own). Anything else becomes a pull request with the diagnosis, and nothing
  ships until Frank merges it.
- **Alerts:** a push notification after any run that did something: what was fixed and what
  needs Frank. Quiet runs send nothing.
- **Replies to reporters:** none sent automatically. The session leaves a draft reply in the
  inbox for Frank to send.
- **No database access:** every fix goes through the code.

Fixed automatically:
- Swapping to a cover from a source the app already trusts, or re-checking a cover.
- Setting an ISBN, but only when the publisher's listing and the cover both confirm it.
- Only for books named in the report, and at most 5 fixes per run.

Always sent to Frank:
- Cancelled or missing volumes, omnibus or edition merges and splits, deletions.
- Anything that touches people's owned or read marks.
- Changes to app logic, as opposed to the cover and ISBN fix lists.
- Anything uncertain, and feature requests.

To set up (about 10 minutes): create the Gmail account, connect it under claude.ai Settings →
Connectors → Gmail, signed in with the new account. Then ask Claude to set the secret, create
the hourly schedule and send a test report through.

## UI visual overhaul: next steps
Night Market (dark theme, Bebas Neue and Space Grotesk, bottom tabs, More tab, NEW badges) is
built. Later: restyle the remaining pages in the same look (Missing volumes, Recommendations,
Needs attention, Account settings, Report a bug, sign-in), an optional light mode, and
fixes and tweaks from day-to-day use.

## Feature ideas
- Release calendar with preorder reminders
- Wishlist share link for friends (read-only, for gift ideas): the share-menu text list is built; a live link is a later option
- Reading progress by volume (not chapters) and ratings, with recommendations
- Special edition tracking

## More collection stats
Collection stats v1 is built (totals, unread backlog, closest to complete, most missing,
upcoming by month). Later:
- Top series and a split by publisher
- A year-in-review card

Not wanted: tracking money spent, volumes added per month, a pre-ordered total.

## Friends (low priority)
- Friends' shelves: see and compare collections with friends, lending

## Monetization (very low priority)
The app is mainly for personal and friend use; these are only worth revisiting if that changes.
- Freemium extras
- Affiliate "Buy" links on upcoming volumes
- One-time supporter unlock

Before charging anything: an iPhone build, and a check that the data sources' terms allow
commercial use.
