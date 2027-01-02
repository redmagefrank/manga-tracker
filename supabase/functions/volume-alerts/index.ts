// New-volume alerts, run on a schedule (see README):
//   mode "refresh": records new announcements and releases as pending alerts, and re-checks the
//                   English volume lists of the followed series that are due (hourly at :00).
//   mode "health":  publication statuses, the check behind Needs attention, the search's title
//                   index, and bug reports still to be emailed (hourly at :30).
//   mode "send":    emails each person one digest of their pending alerts.
//   mode "all":     both (the default; handy for a manual run).
//   mode "covers":  copies a verified cover of each volume into Supabase Storage (also done
//                   a few dozen at a time by every refresh). ?batch= sets how many.
//   mode "resync":  re-reads the English volume lists of followed series last synced before
//                   `before` (an ISO time), `batch` at a time; pass back the reply's `next` as
//                   `after` to continue. Used by scripts/cache-covers.ps1.
//   mode "catalog-more": adds a series known only from MangaUpdates, and looks up again a
//                   series nobody follows (every 10 minutes at :01).
//   mode "isbndb":  ISBNs from ISBNdb for the series still missing some, each asked about once
//                   (every 10 minutes at :03), and its dates, descriptions and covers. Needs ISBNDB_API_KEY. See docs/isbndb.md.
//   mode "isbn-check": checks which book each saved ISBN is, and notes it in isbn_checks (every
//                   10 minutes at :05). Changes no book.
//   mode "catalog-links": checks cover links for volumes of series nobody follows, and saves
//                   copies of them in Cloudflare R2 when switched on (every 10 minutes at :09).
//   mode "backup":  saves the day's copy of what readers entered, once a day (hourly at :24, so a
//                   failed one is tried again). See docs/backups.md.
//   mode "restore": puts back what a copy has and the database lacks (`day`, and optionally
//                   `email`, `add_books`, `from: "r2"`). Only counts unless `apply` is true.
//   mode "inspect": reports a volume's saved cover and every cover source as the server sees
//                   them (`title`, `number`). Used by scripts/inspect-cover.ps1.
//   mode "test":    emails a sample digest built from your followed series right now, and
//                   reports the job's state. Records nothing, so real alerts are unaffected.
// Add ?dry_run=1 to see what would happen without saving or sending anything.
//
// Secrets (supabase secrets set ...): ALERTS_SECRET (required, sent by the scheduler in the
// x-alerts-secret header), RESEND_API_KEY (to send email), ALERTS_FROM (sender, default
// Resend's test sender; set a verified domain's address so Resend delivers to everyone),
// BUG_REPORTS_TO (who gets bug reports; see _shared/bug-report.ts), GOOGLE_BOOKS_API_KEY
// (optional extra volume source), ISBNDB_API_KEY (optional, for mode "isbndb"), R2_ACCOUNT_ID, R2_ACCESS_KEY_ID, R2_SECRET_ACCESS_KEY and
// R2_BUCKET (cover copies in Cloudflare R2; see _shared/cover-copies.ts). Alerts always go to
// each person's own account email. BACKUP_R2_BUCKET (optional): a second, private R2 bucket for
// the readers' copies, with BACKUP_R2_ACCESS_KEY_ID and BACKUP_R2_SECRET_ACCESS_KEY if it has its own key.
// SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY are provided by Supabase.

import { createClient } from 'npm:@supabase/supabase-js@2';
import jpeg from 'npm:jpeg-js@0.4.4';
import { AwsClient } from 'npm:aws4fetch@1.0.20';

import {
  alertEvents,
  digestEmail,
  mistakenReleases,
  pushMessage,
  type AlertFollow,
  type AlertVolume,
  type DigestItem,
  type SeenAlert,
} from '../_shared/alerts.ts';
import { releaseStates } from '../_shared/release.ts';
import {
  coverShapeOk,
  amazonPreviewUrl,
  coverCandidates,
  coverStorageLimit,
  isGoogleCover,
  looksCutOff,
  looksLikePrintedPage,
  imageSize,
  isPlaceholderCover,
  looksBlank,
  pickBestCover,
  rejectCover,
  SAVED_COVER_MARK,
  unusedCoverFiles,
  type StoredFile,
} from '../_shared/cover-sources.ts';
import { coverCopyAllowance, coverCopyKey, mayUpload } from '../_shared/cover-copies.ts';
import {
  BACKUP_BUCKET,
  BACKUP_KEEP_DAYS,
  backupDay,
  backupFile,
  backupProblem,
  oldBackups,
  packCopy,
  unpackCopy,
  type BackupRow,
  type ReaderCopy,
} from '../_shared/reader-backup.ts';
import { emailOwner, emailPendingBugReports } from '../_shared/bug-report.ts';
import { usageEmail, usageWarnings, type UsageMeasure } from '../_shared/usage-warning.ts';
import { GoogleBooksLimit } from '../_shared/catalog-search.ts';
import { findFirstVolume } from '../_shared/first-volume.ts';
import { LANE_MEDIA_QUERY, laneSeries, type LaneMedia } from '../_shared/catalog-lane.ts';
import {
  ENGLISH_INDEX_EXCLUDED_GENRES,
  ENGLISH_INDEX_FIRST_YEAR,
  ENGLISH_INDEX_TYPES,
  muYear,
  muSeries,
  oneShotOfSeries,
  pickAniListMatch,
  aniListFits,
  heldBack,
  muAdult,
  printedInEnglish,
  searchNames,
  type AniListCandidate,
  type MuPublisher,
} from '../_shared/english-index.ts';
import {
  completeness,
  healthProblems,
  needsPerson,
  savedEnglishCount,
  staleHealth,
  sweepDue,
  SWEEP_RETRY_HOURS,
  type HealthVolume,
  type SweepSeries,
} from '../_shared/health.ts';
import { bookIdentity, IDENTITY_RULES, seriesIdentity } from '../_shared/book-identity.ts';
import { creatorsOf } from '../_shared/creators.ts';
import { googleKind, isbnGate, isbnRecords, type CheckedBook } from '../_shared/isbn-gate.ts';
import { doubtLeft, ISBNDB_BULK, isbndbByIsbn, looksMadeUp, wrongBook } from '../_shared/isbndb-details.ts';
import { englishComplete, englishPublishers, englishVolumes } from '../_shared/mangaupdates.ts';
import { fullTitle, isbndbPicks, IsbndbRefused, isbndbVolume, isbndbVolumes, REFUSED, settler } from '../_shared/isbndb.ts';
import { likelyEbook, LIST_RULES_UPDATED_AT, printVerdict, syncEnglishVolumes } from '../_shared/volume-lookup.ts';
import { YEN_ISBN, yenPage, yenSitemap, yenTitlePage, yenTitles, type YenKind } from '../_shared/yen-press.ts';

const env = (k: string) => Deno.env.get(k) ?? '';
// The 150 seconds a run has are counted from when its worker started, and one worker can serve
// several runs in a row (the one at :01 often follows the hourly run in the same worker), so every
// time limit below counts from here, not from the run's own start.
const WORKER_STARTED = Date.now();
const REFRESH_AFTER_HOURS = 72; // announcements come weeks ahead, so every few days is plenty
// The hourly run has 150 seconds. No list is read past the first, and no missing book is looked for
// past the second.
const LIST_START_MS = 65e3;
const LIST_SEARCH_MS = 85e3;
const DEFAULT_BATCH = 8; // series refreshed per run; each takes a dozen or so requests

type Summary = Record<string, unknown>;
// eslint-disable-next-line @typescript-eslint/no-explicit-any
type Client = ReturnType<typeof createClient<any>>;

/**
 * Every row of a query, a page at a time: Supabase returns at most 1,000 rows per request,
 * and a few people's libraries easily have more volumes (and alerts) than that.
 */
async function everyRow<T>(
  query: (from: number, to: number) => PromiseLike<{ data: unknown; error: { message: string } | null }>,
): Promise<T[]> {
  const out: T[] = [];
  for (let from = 0; ; from += 1000) {
    const { data, error } = await query(from, from + 999);
    if (error) throw new Error(error.message);
    const rows = (data ?? []) as T[];
    out.push(...rows);
    if (rows.length < 1000) return out;
  }
}

function today(): string {
  return new Date().toISOString().slice(0, 10);
}

type FollowRow = AlertFollow & {
  series: Record<string, unknown> & { id: string; volumes_synced_at: string | null };
};

/** Every follow, a page at a time: past 1,000 a single query would quietly drop the rest. */
const followRows = (db: Client) =>
  everyRow<FollowRow>((from, to) =>
    db
      .from('user_series')
      .select('user_id, series_id, alerts_enabled, alerts_baselined_at, series(*)')
      .order('user_id')
      .order('series_id')
      .range(from, to),
  );

/**
 * Re-reads the volume lists of the followed series that are due, then records what's new. No list
 * is started late in the run: one lookup can take most of a minute, and a run cut off at the
 * function's 150 seconds loses everything after it (8 of 24 were, on Dec 27).
 */
async function refresh(db: Client, batch: number, dry: boolean, summary: Summary, started: number) {
  // What's already known comes first, so nothing later in the run can hold up an alert.
  await recordAlerts(db, dry, summary);
  // Every followed series is kept up to date (ISBNs and covers too); alerts only where they're on.
  // Refresh the series whose lists are oldest, a few per run.
  const listed = new Map((await followRows(db)).map((r) => [r.series_id, r.series]));
  const due = [...listed.values()]
    .filter(
      (s) =>
        !s.volumes_synced_at ||
        Date.parse(s.volumes_synced_at) < LIST_RULES_UPDATED_AT ||
        Date.now() - Date.parse(s.volumes_synced_at) > REFRESH_AFTER_HOURS * 3600e3,
    )
    .sort((a, b) => (a.volumes_synced_at ?? '').localeCompare(b.volumes_synced_at ?? ''))
    .slice(0, batch);
  const refreshed: string[] = [];
  const failed: string[] = [];
  let leftForNextRun = 0;
  for (const [i, s] of due.entries()) {
    if (Date.now() - started > LIST_START_MS) {
      leftForNextRun = due.length - i;
      break;
    }
    const title = String(s.title_display);
    if (dry) {
      refreshed.push(title);
      continue;
    }
    try {
      const { data: titles } = await db.from('series_titles').select('title').eq('series_id', s.id);
      const res = await syncEnglishVolumes(
        db,
        s as never,
        (titles ?? []).map((t: { title: string }) => t.title),
        // No Google here: its daily limit is left for searches in the app.
        { google: false, mangaUpdates: true, searchUntil: started + LIST_SEARCH_MS },
      );
      refreshed.push(title);
      // The same lookup the health check makes: save what still looks wrong now, so Needs
      // attention follows the list just read instead of waiting for its own turn. Not when a
      // catalogue was down, which the health check retries.
      if ('health_problems' in s && !res.wikipediaFailed && !res.problems?.length)
        await saveHealth(db, s as never, res.mangaUpdates, 'health_misses' in s);
    } catch (e) {
      failed.push(`${title}: ${e instanceof Error ? e.message : e}`);
    }
  }
  summary.refreshed = refreshed;
  if (leftForNextRun) summary.leftForNextRun = leftForNextRun;
  if (failed.length) summary.failed = failed;

  // And again with the lists just read.
  if (refreshed.length && !dry) await recordAlerts(db, dry, summary);
}

/** Records what's new for each person, as pending alerts ("send" delivers them). */
async function recordAlerts(db: Client, dry: boolean, summary: Summary) {
  const allRows = await followRows(db);
  summary.followed = allRows.length;
  // A series whose list was never read yet waits: its first books would all look newly announced.
  const rows = allRows.filter((r) => r.alerts_enabled && (r.alerts_baselined_at || r.series.volumes_synced_at));
  const ids = [...new Set(rows.map((r) => r.series_id))];
  if (!ids.length) return;
  const vols = await everyRow<AlertVolume>((from, to) =>
    db
      .from('volumes')
      .select('id, series_id, number, edition, release_date, date_approximate, source')
      .in('series_id', ids)
      .order('id')
      .range(from, to),
  );
  const users = [...new Set(rows.map((r) => r.user_id))];
  const seen = await everyRow<SeenAlert>((from, to) =>
    db
      .from('volume_alerts')
      .select('user_id, volume_id, kind, notify')
      .in('user_id', users)
      .order('user_id')
      .order('volume_id')
      .order('kind')
      .range(from, to),
  );
  const mistaken = mistakenReleases(seen, vols, today());
  if (mistaken.length) summary.notOutAfterAll = mistaken.length;
  const known = new Set(seen.map((a) => `${a.user_id}|${a.volume_id}|${a.kind}`));
  const events = alertEvents(rows, vols, known, today());
  // Added up over the run, which records twice (see refresh).
  const count = (key: string, n: number) => (summary[key] = ((summary[key] as number | undefined) ?? 0) + n);
  count('newAlerts', events.filter((e) => e.notify).length);
  count('recordedQuietly', events.filter((e) => !e.notify).length);
  if (dry) return;
  for (const userId of new Set(mistaken.map((a) => a.user_id))) {
    const theirs = mistaken.filter((a) => a.user_id === userId).map((a) => a.volume_id);
    for (let i = 0; i < theirs.length; i += 100) {
      const { error: dErr } = await db
        .from('volume_alerts')
        .delete()
        .eq('user_id', userId)
        .eq('kind', 'released')
        .eq('notify', false)
        .in('volume_id', theirs.slice(i, i + 100));
      if (dErr) throw new Error(dErr.message);
    }
  }
  for (let i = 0; i < events.length; i += 500) {
    const { error: iErr } = await db
      .from('volume_alerts')
      .upsert(events.slice(i, i + 500), { onConflict: 'user_id,volume_id,kind', ignoreDuplicates: true });
    if (iErr) throw new Error(iErr.message);
  }
  for (const r of rows.filter((r) => !r.alerts_baselined_at)) {
    await db
      .from('user_series')
      .update({ alerts_baselined_at: new Date().toISOString() })
      .eq('user_id', r.user_id)
      .eq('series_id', r.series_id);
  }
}

/** Series that have English single volumes of their own (so omnibuses are an extra line). */
async function seriesWithSingles(db: Client, seriesIds: string[]): Promise<Set<string>> {
  if (!seriesIds.length) return new Set();
  const data = await everyRow<{ series_id: string }>((from, to) =>
    db
      .from('volumes')
      .select('series_id')
      .in('series_id', [...new Set(seriesIds)])
      .eq('edition', 'standard')
      .or('isbn.not.is.null,source.eq.manual')
      .order('id')
      .range(from, to),
  );
  return new Set(data.map((r) => r.series_id));
}

async function send(db: Client, dry: boolean, summary: Summary) {
  const pending = await everyRow<unknown>((from, to) =>
    db
      .from('volume_alerts')
      .select(
        'user_id, volume_id, kind, volumes(number, edition, release_date, date_approximate, covers_from, covers_to, series_id, series(title_display))',
      )
      .eq('notify', true)
      .is('sent_at', null)
      .order('user_id')
      .order('volume_id')
      .order('kind')
      .range(from, to),
  );
  type Pending = {
    user_id: string;
    volume_id: string;
    kind: 'announced' | 'released';
    volumes: {
      number: number;
      edition: string;
      release_date: string | null;
      date_approximate: boolean;
      covers_from: number | null;
      covers_to: number | null;
      series_id: string;
      series: { title_display: string };
    };
  };
  const byUser = new Map<string, Pending[]>();
  for (const p of (pending ?? []) as unknown as Pending[]) byUser.set(p.user_id, [...(byUser.get(p.user_id) ?? []), p]);
  const withSingles = await seriesWithSingles(
    db,
    ((pending ?? []) as unknown as Pending[]).map((p) => p.volumes.series_id),
  );

  // Each person's alert settings (no row: email on, sent right away).
  type Settings = { user_id: string; email_alerts: boolean; alert_frequency: string; last_digest_at: string | null };
  const settingsRes = await db
    .from('user_settings')
    .select('user_id, email_alerts, alert_frequency, last_digest_at')
    .in('user_id', [...byUser.keys()]);
  // Before the settings migration has run, everyone gets the defaults.
  const settings = new Map(((settingsRes.data ?? []) as Settings[]).map((s) => [s.user_id, s]));

  const sent: Summary[] = [];
  for (const [userId, items] of byUser) {
    const prefs = settings.get(userId);
    // Weekly digests: hold the alerts until a week has passed since the last one.
    if (
      prefs?.alert_frequency === 'weekly' &&
      prefs.last_digest_at &&
      Date.now() - Date.parse(prefs.last_digest_at) < 7 * 864e5
    ) {
      sent.push({ held: 'weekly digest', items: items.length });
      continue;
    }
    const { data: flags } = await db
      .from('user_volumes')
      .select('volume_id, owned, preordered')
      .eq('user_id', userId)
      .in(
        'volume_id',
        items.map((i) => i.volume_id),
      );
    const flag = new Map(
      (flags ?? []).map((f: { volume_id: string; owned: boolean; preordered: boolean }) => [f.volume_id, f]),
    );
    const digest: DigestItem[] = items.map((i) => ({
      kind: i.kind,
      seriesTitle: i.volumes.series.title_display,
      seriesId: i.volumes.series_id,
      omnibusIsShelf: !withSingles.has(i.volumes.series_id),
      number: i.volumes.number,
      edition: i.volumes.edition,
      releaseDate: i.volumes.release_date,
      dateApproximate: i.volumes.date_approximate,
      coversFrom: i.volumes.covers_from,
      coversTo: i.volumes.covers_to,
      owned: flag.get(i.volume_id)?.owned,
      preordered: flag.get(i.volume_id)?.preordered,
    }));
    const entry = await deliver(db, userId, digest, dry, false, prefs?.email_alerts === false);
    // Email off and no phone to notify: nothing to deliver, so don't keep retrying.
    if (prefs?.email_alerts === false && !entry.phones) entry.sent = true;
    sent.push(entry);
    if (!entry.sent || dry) continue; // left pending: retried on the next send
    const now = new Date().toISOString();
    if (prefs) await db.from('user_settings').update({ last_digest_at: now }).eq('user_id', userId);
    for (const i of items) {
      await db
        .from('volume_alerts')
        .update({ sent_at: now })
        .eq('user_id', userId)
        .eq('volume_id', i.volume_id)
        .eq('kind', i.kind);
    }
  }
  summary.emails = sent;
}

/**
 * Sends one digest to a person: by email (to their own account email) and as a
 * notification on each phone where they use the app. `sent` is true if either got through.
 */
async function deliver(
  db: Client,
  userId: string,
  digest: DigestItem[],
  dry: boolean,
  test = false,
  /** The person turned email alerts off in Account settings: phones only. */
  noEmail = false,
): Promise<Summary> {
  const email = digestEmail(digest);
  if (test) email.subject = `[Test] ${email.subject}`;
  const entry: Summary = { subject: email.subject, items: digest.length, sent: false };

  // Email
  // Always the person's own sign-in email. (An old ALERTS_TO secret used to redirect every
  // digest to one address; it's ignored now, so friends' alerts never land in the owner's inbox.)
  const { data: account } = await db.auth.admin.getUserById(userId);
  const to = account?.user?.email ?? '';
  entry.to = to ? to.replace(/^(.).*@/, '$1…@') : null;
  if (dry) entry.text = email.text;
  if (noEmail) entry.emailSkipped = 'email alerts turned off';
  else if (!to) entry.emailSkipped = 'no email address';
  else if (!env('RESEND_API_KEY')) entry.emailSkipped = 'RESEND_API_KEY is not set';
  else if (!dry) {
    const res = await fetch(env('RESEND_API_URL') || 'https://api.resend.com/emails', {
      method: 'POST',
      headers: { Authorization: `Bearer ${env('RESEND_API_KEY')}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({
        from: env('ALERTS_FROM') || 'Manga Tracker <onboarding@resend.dev>',
        to: [to],
        subject: email.subject,
        html: email.html,
        text: email.text,
      }),
    });
    if (res.ok) entry.emailed = true;
    else entry.error = `Email failed (${res.status}): ${(await res.text()).slice(0, 300)}`;
  }

  // Phone notifications
  const { data: tokens, error } = await db.from('push_tokens').select('token').eq('user_id', userId);
  if (error) entry.pushError = error.message; // e.g. the push_tokens table isn't created yet
  const list = (tokens ?? []).map((t: { token: string }) => t.token);
  entry.phones = list.length;
  if (list.length && !dry) {
    const push = pushMessage(digest);
    const res = await fetch(env('EXPO_PUSH_URL') || 'https://exp.host/--/api/v2/push/send', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Accept: 'application/json',
        ...(env('EXPO_ACCESS_TOKEN') ? { Authorization: `Bearer ${env('EXPO_ACCESS_TOKEN')}` } : {}),
      },
      body: JSON.stringify(
        list.map((token) => ({
          to: token,
          title: test ? `[Test] ${push.title}` : push.title,
          body: push.body,
          data: { url: push.url },
          channelId: 'new-volumes',
          sound: 'default',
        })),
      ),
    });
    const out = await res.json().catch(() => ({}));
    type Ticket = { status: string; id?: string; message?: string; details?: { error?: string } };
    const tickets: Ticket[] = Array.isArray(out?.data) ? out.data : [];
    if (!res.ok || !tickets.length)
      entry.pushError = `Push failed (${res.status}): ${JSON.stringify(out).slice(0, 300)}`;
    let pushed = 0;
    for (const [k, t] of tickets.entries()) {
      if (t.status === 'ok') pushed++;
      else if (t.details?.error === 'DeviceNotRegistered')
        await db.from('push_tokens').delete().eq('token', list[k]); // app removed
      else entry.pushError = `${t.details?.error ?? 'Push failed'}: ${t.message ?? ''}`.slice(0, 300);
    }
    entry.pushed = pushed;
    // A test also waits for the receipts: Expo can accept a notification and then have Google
    // turn it down (a wrong Firebase key, a phone that reinstalled the app, ...).
    const ids = tickets.filter((t) => t.status === 'ok' && t.id).map((t) => t.id!);
    if (test && ids.length) {
      entry.receipts = await pushReceipts(ids).catch((e) => [
        `could not read receipts: ${e instanceof Error ? e.message : e}`,
      ]);
      // Google refused the request itself: send the plainest possible notification (title and
      // text only) to tell a problem with our message apart from one with the Firebase setup.
      if ((entry.receipts as string[]).some((r) => r.startsWith('DeveloperError'))) {
        const plain = await fetch(env('EXPO_PUSH_URL') || 'https://exp.host/--/api/v2/push/send', {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            Accept: 'application/json',
            ...(env('EXPO_ACCESS_TOKEN') ? { Authorization: `Bearer ${env('EXPO_ACCESS_TOKEN')}` } : {}),
          },
          body: JSON.stringify(list.map((token) => ({ to: token, title: '[Test] Plain notification', body: 'Test' }))),
        })
          .then((r) => r.json())
          .catch(() => ({}));
        const plainIds = ((plain?.data ?? []) as Ticket[]).filter((t) => t.status === 'ok' && t.id).map((t) => t.id!);
        entry.plainReceipts = plainIds.length
          ? await pushReceipts(plainIds).catch((e) => [`could not read receipts: ${e}`])
          : [`not accepted: ${JSON.stringify(plain).slice(0, 300)}`];
      }
    }
  }
  entry.sent = Boolean(entry.emailed) || Boolean(entry.pushed);
  if (!dry && !entry.sent && !entry.error && !entry.pushError) {
    entry.skipped = 'nowhere to send: set up email (RESEND_API_KEY) or sign in on the phone app';
  }
  return entry;
}

/** What Google said about sent notifications: "delivered to Google" or the error, per phone. */
async function pushReceipts(ids: string[]): Promise<string[]> {
  const url = (env('EXPO_PUSH_URL') || 'https://exp.host/--/api/v2/push/send').replace(/send$/, 'getReceipts');
  for (let attempt = 0; attempt < 4; attempt++) {
    await new Promise((r) => setTimeout(r, 4000));
    const res = await fetch(url, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Accept: 'application/json',
        ...(env('EXPO_ACCESS_TOKEN') ? { Authorization: `Bearer ${env('EXPO_ACCESS_TOKEN')}` } : {}),
      },
      body: JSON.stringify({ ids }),
    }).catch(() => null);
    const out = res?.ok ? await res.json().catch(() => ({})) : {};
    const data = (out?.data ?? {}) as Record<
      string,
      { status: string; message?: string; details?: { error?: string } }
    >;
    if (!Object.keys(data).length) continue; // not ready yet
    return ids.map((id) => {
      const r = data[id];
      if (!r) return 'no receipt yet';
      if (r.status === 'ok') return 'handed to Google for delivery';
      return `${r.details?.error ?? 'error'}: ${r.message ?? ''}`.slice(0, 300);
    });
  }
  return ['no receipt yet (Expo can take up to 15 minutes)'];
}

/** Every account, for picking one by email. A small app: one page of 1,000 is plenty. */
async function allUsers(db: Client) {
  const { data, error } = await db.auth.admin.listUsers({ page: 1, perPage: 1000 });
  if (error) throw new Error(error.message);
  return data.users;
}

const maskEmail = (e: string | undefined) => (e ? e.replace(/^(.).*@/, '$1…@') : '(no email)');

/**
 * Lists the accounts (email shortened), each with how many phones get notifications and how
 * many series it follows, so the person running a test can see which one is theirs.
 */
async function accounts(db: Client, summary: Summary) {
  const users = await allUsers(db);
  const { data: tokens } = await db.from('push_tokens').select('user_id');
  const follows = await everyRow<{ user_id: string }>((from, to) =>
    db.from('user_series').select('user_id').eq('alerts_enabled', true).order('user_id').order('series_id').range(from, to),
  );
  const count = (rows: { user_id: string }[] | null, id: string) => (rows ?? []).filter((r) => r.user_id === id).length;
  summary.accounts = users.map((u) => ({
    email: maskEmail(u.email),
    phones: count(tokens, u.id),
    seriesWithAlerts: count(follows, u.id),
  }));
}

/**
 * Sends one account (picked by its email) a sample alert now, by email and to its phones:
 * the next announced volume (or else the newest) of up to three followed series, as "out now"
 * or "announced" depending on its date. Nothing is recorded, and no one else gets anything.
 */
/**
 * The phones of one account (picked by email), with their Firebase tokens, for
 * scripts/diagnose-push.mjs to send a test straight to Google and show its exact answer.
 */
async function devices(db: Client, email: string, summary: Summary) {
  const user = (await allUsers(db)).find((u) => u.email?.toLowerCase() === email.trim().toLowerCase());
  if (!email || !user) throw new Error(`No account signs in with ${maskEmail(email)}.`);
  const { data, error } = await db
    .from('push_tokens')
    .select('token, platform, device_token, created_at, updated_at')
    .eq('user_id', user.id);
  if (error) throw new Error(error.message);
  summary.account = maskEmail(user.email);
  summary.devices = data ?? [];
}

async function test(db: Client, email: string, summary: Summary) {
  // Only the one account with this email gets the sample: never everyone.
  if (!email) throw new Error('Say whose account to test: pass "email".');
  const user = (await allUsers(db)).find((u) => u.email?.toLowerCase() === email.trim().toLowerCase());
  if (!user) throw new Error(`No account signs in with ${maskEmail(email)}.`);
  summary.account = maskEmail(user.email);
  const { data: follows, error } = await db
    .from('user_series')
    .select('user_id, series_id, alerts_baselined_at, series(title_display)')
    .eq('alerts_enabled', true)
    .eq('user_id', user.id);
  if (error) throw new Error(error.message);
  type Row = {
    user_id: string;
    series_id: string;
    alerts_baselined_at: string | null;
    series: { title_display: string };
  };
  const rows = (follows ?? []) as unknown as Row[];
  summary.followed = rows.length;
  summary.alertsStarted = rows.filter((r) => r.alerts_baselined_at).length;
  const { count: pending } = await db
    .from('volume_alerts')
    .select('*', { count: 'exact', head: true })
    .eq('notify', true)
    .is('sent_at', null);
  summary.waitingForNextEmail = pending ?? 0;
  if (!rows.length) throw new Error('This account follows no series with alerts on: add a series in the app first.');

  const byUser = new Map<string, Row[]>();
  for (const r of rows) byUser.set(r.user_id, [...(byUser.get(r.user_id) ?? []), r]);
  const emails: Summary[] = [];
  for (const [userId, mine] of byUser) {
    const digest: DigestItem[] = [];
    for (const r of mine) {
      if (digest.length >= 3) break;
      // The newest English single, or the newest 2-in-1 etc. for a series published only that way.
      const shelf = (await seriesWithSingles(db, [r.series_id])).size ? 'standard' : 'omnibus';
      const { data: line } = await db
        .from('volumes')
        .select('number, edition, release_date, date_approximate, source, covers_from, covers_to')
        .eq('series_id', r.series_id)
        .eq('edition', shelf)
        .order('number', { ascending: false });
      const books = line ?? [];
      const states = releaseStates(
        books.map((b) => ({
          number: b.number,
          edition: b.edition,
          date: b.release_date,
          approximate: b.date_approximate,
          source: b.source,
        })),
        today(),
      );
      // The next volume coming out, if one is announced; otherwise the newest one that is out.
      const next = books
        .filter((b, i) => states[i] === 'upcoming' && b.release_date)
        .sort((a, b) => a.release_date.localeCompare(b.release_date))[0];
      const v = next ?? books.find((_, i) => states[i] === 'released');
      if (!v) continue;
      digest.push({
        kind: next ? 'announced' : 'released',
        seriesTitle: r.series.title_display,
        seriesId: r.series_id,
        number: v.number,
        edition: v.edition,
        releaseDate: v.release_date,
        dateApproximate: v.date_approximate,
        coversFrom: v.covers_from,
        coversTo: v.covers_to,
        omnibusIsShelf: shelf === 'omnibus',
      });
    }
    if (digest.length) emails.push(await deliver(db, userId, digest, false, true));
  }
  if (!emails.length)
    throw new Error('Your followed series have no volumes listed yet, so there is nothing to put in a sample.');
  summary.emails = emails;
}

/**
 * Re-reads the volume lists of followed series not synced since `before`, a few per call.
 * Series are taken in id order after `after`, so a series whose sync couldn't reach Wikipedia
 * (and so stays due) isn't picked again in the same run; the caller passes back `next`.
 */
async function resync(db: Client, batch: number, before: string, after: string, summary: Summary) {
  const follows = await everyRow<unknown>((from, to) =>
    db.from('user_series').select('series_id, series(*)').order('user_id').order('series_id').range(from, to),
  );
  type S = Record<string, unknown> & { id: string; title_display: string; volumes_synced_at: string | null };
  const all = [
    ...new Map(((follows ?? []) as unknown as { series: S }[]).map((f) => [f.series.id, f.series])).values(),
  ];
  const cutoff = Date.parse(before);
  const due = all
    .filter((s) => !s.volumes_synced_at || Date.parse(s.volumes_synced_at) < cutoff)
    .filter((s) => !after || s.id > after)
    .sort((a, b) => (a.id < b.id ? -1 : 1));
  const done: string[] = [];
  const failed: string[] = [];
  const noWiki: string[] = [];
  let isbnsFound = 0;
  let muOk = 0;
  let muFailed = 0;
  const picked = due.slice(0, batch);
  for (const s of picked) {
    try {
      const { data: titles } = await db.from('series_titles').select('title').eq('series_id', s.id);
      const res = await syncEnglishVolumes(
        db,
        s as never,
        (titles ?? []).map((t: { title: string }) => t.title),
        { google: false, mangaUpdates: true }, // Google's daily limit is left for searches in the app
      );
      done.push(s.title_display);
      isbnsFound += res.isbnsFound ?? 0;
      if (res.mangaUpdates === 'failed') muFailed++;
      else if (res.mangaUpdates !== undefined) muOk++;
      if (res.wikipediaFailed) noWiki.push(s.title_display);
    } catch (e) {
      failed.push(`${s.title_display}: ${e instanceof Error ? e.message : e}`);
    }
  }
  summary.resync = {
    done,
    failed,
    wikipediaUnreachable: noWiki,
    isbnsFound,
    mangaUpdates: { answered: muOk, failed: muFailed },
    remaining: Math.max(0, due.length - picked.length),
    next: picked.at(-1)?.id ?? after,
  };
}

const HEALTH_VOLUME_COLUMNS =
  'number, edition, isbn, source, release_date, cover_url, cover_path, cover_checked_at, cover_link, covers_from, covers_to';

async function healthVolumes(db: Client, seriesId: string) {
  const { data } = await db
    .from('volumes')
    .select(HEALTH_VOLUME_COLUMNS)
    .eq('series_id', seriesId);
  return (data ?? []) as HealthVolume[];
}

/**
 * Collected books that are never missing: ones the series has only as ebooks
 * (series.digital_only_books) and ones past the end of a line that ended (series.line_ends).
 */
async function unprintedBooks(db: Client, seriesId: string): Promise<{ digitalOnly: string[]; lineEnds: string[] }> {
  const { data } = await db.from('series').select('digital_only_books, line_ends').eq('id', seriesId).maybeSingle();
  const row = data as { digital_only_books?: string[] | null; line_ends?: string[] | null } | null;
  return { digitalOnly: row?.digital_only_books ?? [], lineEnds: row?.line_ends ?? [] };
}

/**
 * After a series was looked up again: works out what still looks wrong and how complete it is,
 * and saves that for Needs attention, counting checks in a row that found something wrong.
 * Returns the lines for the job's summary. Saving sends nothing to anyone.
 */
async function saveHealth(
  db: Client,
  s: SweepSeries & { id: string },
  mangaUpdates: unknown,
  swept = true,
  /** false: worked out again from the saved books, not a new lookup, so not a check in a row. */
  lookedUp = true,
): Promise<string[]> {
  const volumes = await healthVolumes(db, s.id);
  const { digitalOnly, lineEnds } = await unprintedBooks(db, s.id);
  const problems = healthProblems({
    volumes,
    englishVolumes: typeof mangaUpdates === 'number' ? mangaUpdates : null,
    today: today(),
    digitalOnly,
    lineEnds,
  });
  const score = completeness(volumes, today(), digitalOnly, lineEnds).score;
  const patch: Record<string, unknown> = {
    health_problems: problems,
    health_checked_at: new Date().toISOString(),
    health_requested_at: null,
  };
  // Before the sweep migration has run, only the health columns are written.
  if (swept) {
    patch.completeness = score;
    if (lookedUp || !problems.length) patch.health_misses = problems.length ? (s.health_misses ?? 0) + 1 : 0;
  }
  if ('health_retry_after' in s) patch.health_retry_after = null;
  if ('health_stale' in s) patch.health_stale = false;
  await db.from('series').update(patch).eq('id', s.id);
  return problems.length ? [`${score}% complete`, ...problems] : [];
}

/**
 * Flagged series, followed or not, whose books changed since their problems were worked out
 * (series.health_stale, set by the database on any fix): worked out again from the saved books,
 * so a fixed series leaves Needs attention within the hour. No lookup is made, and the time of
 * the last real check stays, so the next one isn't put off. Returns the titles that left the list.
 */
async function recheckChanged(db: Client): Promise<string[]> {
  // An error means the column isn't there yet: nothing to do.
  const { data } = await db
    .from('series')
    .select('id, title_display, health_problems, digital_only_books, line_ends')
    .eq('health_stale', true)
    .order('id')
    .limit(HEALTH_CATCH_UP);
  const cleared: string[] = [];
  for (const s of (data ?? []) as {
    id: string;
    title_display: string;
    health_problems: string[] | null;
    digital_only_books: string[] | null;
    line_ends: string[] | null;
  }[]) {
    // Unmarked before its books are read: a change made meanwhile marks it again.
    await db.from('series').update({ health_stale: false }).eq('id', s.id);
    const { data: volumes, error } = await db.from('volumes').select(HEALTH_VOLUME_COLUMNS).eq('series_id', s.id);
    if (error) {
      await db.from('series').update({ health_stale: true }).eq('id', s.id);
      continue;
    }
    const digitalOnly = s.digital_only_books ?? [];
    const lineEnds = s.line_ends ?? [];
    const problems = healthProblems({
      volumes: volumes as HealthVolume[],
      englishVolumes: savedEnglishCount(s.health_problems),
      today: today(),
      digitalOnly,
      lineEnds,
    });
    await db
      .from('series')
      .update({
        health_problems: problems,
        completeness: completeness(volumes as HealthVolume[], today(), digitalOnly, lineEnds).score,
        ...(problems.length ? {} : { health_misses: 0 }),
      })
      .eq('id', s.id);
    if (!problems.length) cleared.push(s.title_display);
  }
  return cleared;
}

/** A catalogue was down during this series' lookup: it waits a few hours before its next one. */
async function retryLater(db: Client, seriesId: string, hours = SWEEP_RETRY_HOURS) {
  await db
    .from('series')
    .update({ health_retry_after: new Date(Date.now() + hours * 3600e3).toISOString() })
    .eq('id', seriesId);
}

const HEALTH_BATCH = 4; // series looked over per hourly run (a retry is a full lookup)
const HEALTH_START_MS = 75e3; // its own run (at :30) has 150 seconds: no lookup is started past this
const HEALTH_SEARCH_MS = 95e3; // and no missing book looked for past this
// Series whose problems are worked out again from saved books per run (no lookups: cheap).
const HEALTH_CATCH_UP = 40;
// Hard cases: a series the sweep already missed once (Open Library, Wikipedia and MangaUpdates
// found nothing more) is looked up with Google Books too, one series every few hours. A lookup
// with Google is at most about 50 requests, so this is at most about 300 a day, which with the
// cover index's ~430 stays under Google's 1,000 a day.
const HEALTH_GOOGLE_EVERY_HOURS = 4;

/**
 * Catalog sweep (the health check): looks over a few followed series per run, as often as
 * each needs (sweepDue: reported ones first, then daily while something is missing, weekly
 * while coming out, monthly once finished and complete). Each is looked up again, with
 * MangaUpdates, and whatever still looks wrong is saved for the app's "Needs attention"
 * list, with how complete the series is. Missing covers are retried by the cover search
 * every few days on their own.
 */
async function health(db: Client, dry: boolean, summary: Summary, started: number) {
  const follows = await everyRow<unknown>((from, to) =>
    db.from('user_series').select('series(*)').order('user_id').order('series_id').range(from, to),
  );
  type S = Record<string, unknown> &
    SweepSeries & {
      id: string;
      title_display: string;
    };
  const all = [
    ...new Map(((follows ?? []) as unknown as { series: S }[]).map((f) => [f.series.id, f.series])).values(),
  ];
  // The health-check migration hasn't been run yet: skip quietly.
  if (all.length && !('health_problems' in all[0])) return void (summary.health = 'health migration not run yet');
  const swept = !all.length || 'health_misses' in all[0];
  const due = sweepDue(all, Date.now());
  // In a Google hour, the most overdue hard case gets Google Books as well, and a place in
  // this run's batch.
  const googleKey = env('GOOGLE_BOOKS_API_KEY');
  const withGoogle =
    googleKey && new Date().getUTCHours() % HEALTH_GOOGLE_EVERY_HOURS === 0
      ? due.find((s) => s.health_problems?.length && (s.health_misses ?? 0) >= 1)
      : undefined;
  const picked = due.filter((s) => s !== withGoogle).slice(0, withGoogle ? HEALTH_BATCH - 1 : HEALTH_BATCH);
  if (withGoogle) picked.push(withGoogle);
  const report: Record<string, string[]> = {};
  for (const s of [...picked]) {
    if (Date.now() - started > HEALTH_START_MS) {
      picked.splice(picked.indexOf(s)); // the rest keep their turn for the next run
      break;
    }
    try {
      if (dry) {
        report[s.title_display] = healthProblems({
          volumes: await healthVolumes(db, s.id),
          today: today(),
          ...(await unprintedBooks(db, s.id)),
        });
        continue;
      }
      // Look the series up again (the retry), with MangaUpdates for its English volume count,
      // then see what's still wrong.
      const { data: titles } = await db.from('series_titles').select('title').eq('series_id', s.id);
      const res = await syncEnglishVolumes(
        db,
        s as never,
        (titles ?? []).map((t: { title: string }) => t.title),
        s === withGoogle
          ? { google: true, googleKey, googlePages: 1, mangaUpdates: true, searchUntil: started + HEALTH_SEARCH_MS }
          : { google: false, mangaUpdates: true, searchUntil: started + HEALTH_SEARCH_MS },
      );
      // A catalogue was down or limiting requests: try again next hour rather than report
      // problems that are really an outage.
      // It waits a few hours (health_retry_after), so an outage that lasts doesn't take this
      // place every hour.
      if (res.wikipediaFailed || res.problems?.length) {
        report[s.title_display] = [`retry later (${(res.problems ?? []).join('; ') || 'Wikipedia unreachable'})`];
        if ('health_retry_after' in s) await retryLater(db, s.id);
        continue;
      }
      report[s.title_display] = await saveHealth(db, s, res.mangaUpdates, swept);
    } catch (e) {
      report[s.title_display] = [`check failed: ${e instanceof Error ? e.message : e}`];
    }
  }
  // Series whose list was read again after their last check (by the hourly re-read): their
  // problems are worked out again from the books now saved, without another lookup, so
  // Needs attention isn't left showing an older list. MangaUpdates' count is the one the last
  // check read.
  const caughtUp: string[] = [];
  if (!dry)
    for (const s of staleHealth(all as (S & { volumes_synced_at?: string | null })[], LIST_RULES_UPDATED_AT)
      .filter((s) => !picked.includes(s))
      .slice(0, HEALTH_CATCH_UP)) {
      try {
        await saveHealth(db, s, savedEnglishCount(s.health_problems), swept, false);
        caughtUp.push(s.title_display);
      } catch {
        // Picked up again next hour.
      }
    }
  const fixed = dry ? [] : await recheckChanged(db);
  const { count } = await db.from('series').select('id', { count: 'exact', head: true }).neq('health_problems', '{}');
  summary.health = {
    checked: report,
    fixed,
    caughtUp: caughtUp.length,
    stale: staleHealth(all as (S & { volumes_synced_at?: string | null })[], LIST_RULES_UPDATED_AT).length - caughtUp.length,
    needsAttention: count ?? 0,
    needsPerson: all.filter(needsPerson).length,
    followed: all.length,
    complete: all.filter((s) => s.health_checked_at && !s.health_problems?.length).length,
    remaining: Math.max(0, due.length - picked.length),
    withGoogle: withGoogle?.title_display ?? null,
  };
}

// Some cover services turn away requests that don't look like a browser.
const BROWSER_UA =
  'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';
const COVERS_BATCH = 6; // volumes per covers run (every 10 minutes): picture checks are CPU-heavy (2 s limit a run)
const SUSPECT_COVER_BYTES = 12000; // re-checked on a recheck run; real covers are usually 20 KB+
const COVER_RETRY_DAYS = 3; // volumes with no cover anywhere yet (often upcoming ones) are retried
// Covers saved before Dec 12 are named "<volume id>.jpg" (5 dash groups) and were saved without
// the blank check: each is checked again, a few per run, and saved under a new name.
const OLD_NAME = 'and(cover_path.not.is.null,cover_path.not.like.*-*-*-*-*-*)';

/** What the server sees for one image: answer, type, size, dimensions and first bytes. */
async function probeImage(url: string) {
  try {
    const res = await fetch(url, { headers: { 'User-Agent': BROWSER_UA }, signal: AbortSignal.timeout(12000) });
    const bytes = new Uint8Array(await res.arrayBuffer());
    const size = imageSize(bytes);
    return {
      url,
      status: res.status,
      contentType: res.headers.get('content-type'),
      bytes: bytes.length,
      dimensions: size ? `${size.width}x${size.height}` : null,
      firstBytes: [...bytes.slice(0, 12)].map((b) => b.toString(16).padStart(2, '0')).join(' '),
      placeholderSize: size ? isPlaceholderCover(url, size.width, size.height) : null,
      blank: size ? looksBlank(bytes.length, size.width, size.height) : null,
    };
  } catch (e) {
    return { url, error: e instanceof Error ? e.message : String(e) };
  }
}

/** Reports everything about one volume's cover, to track down a wrong one. */
async function inspect(db: Client, title: string, number: number, summary: Summary) {
  const { data: series, error } = await db
    .from('series')
    .select('id, title_display, anilist_id, cover_url, publisher_en')
    .ilike('title_display', `%${title.replace(/[%_]/g, '')}%`)
    .limit(5);
  if (error) throw new Error(error.message);
  if (!series?.length) throw new Error(`No series with "${title}" in its name.`);
  const out = [];
  for (const s of series) {
    // The series' own picture (shown on My Manga before any volume cover) and its AniList entry.
    out.push({
      series: s.title_display,
      anilistId: s.anilist_id,
      anilistUrl: s.anilist_id ? `https://anilist.co/manga/${s.anilist_id}` : null,
      publisher: s.publisher_en,
      seriesCover: s.cover_url ? await probeImage(s.cover_url) : null,
    });
    const { data: vols } = await db.from('volumes').select('*').eq('series_id', s.id).eq('number', number);
    for (const v of vols ?? []) {
      const storageUrl = v.cover_path ? `${env('SUPABASE_URL')}/storage/v1/object/public/covers/${v.cover_path}` : null;
      out.push({
        series: s.title_display,
        volume: { id: v.id, number: v.number, edition: v.edition, source: v.source, isbn: v.isbn },
        coverUrl: v.cover_url,
        coverPath: v.cover_path,
        coverCheckedAt: v.cover_checked_at,
        saved: storageUrl ? await probeImage(storageUrl) : null,
        sources: await Promise.all(coverCandidates(v).map(probeImage)),
      });
    }
  }
  summary.inspect = out;
}

/**
 * Downloads every source's picture for a volume and keeps the best one (see pickBestCover): a
 * link set in the database, then the sharpest publisher scan, then a checked Google Books
 * picture. Null when no source has one (the volume shows its numbered tile), or
 * "retry" when a source couldn't be
 * reached, so a network hiccup never throws away a good saved cover.
 */
/** Google's "front cover" that is really a title, contents or back page (see looksLikePrintedPage). */
function printedPage(bytes: Uint8Array, type: string): boolean {
  if (type !== 'image/jpeg') return false;
  try {
    const img = jpeg.decode(bytes, { useTArray: true, maxResolutionInMP: 4, formatAsRGBA: true });
    return looksLikePrintedPage(img.data);
  } catch {
    return false;
  }
}

/**
 * Amazon's broken scans (see looksCutOff), checked on its 100-pixel copy of the same scan. A
 * preview that can't be fetched or decoded counts as fine, so a hiccup never drops a cover.
 */
async function amazonCutOff(url: string): Promise<boolean> {
  const preview = amazonPreviewUrl(url);
  if (!preview) return false;
  try {
    const res = await fetch(preview, { headers: { 'User-Agent': BROWSER_UA }, signal: AbortSignal.timeout(8000) });
    if (!res.ok) {
      await res.body?.cancel();
      return false;
    }
    const img = jpeg.decode(new Uint8Array(await res.arrayBuffer()), {
      useTArray: true,
      maxResolutionInMP: 1,
      formatAsRGBA: true,
    });
    return looksCutOff(img.data, img.width, img.height);
  } catch {
    return false;
  }
}

async function findCover(v: { cover_url: string | null; isbn: string | null; source?: string }) {
  let unreachable = false;
  const found = await Promise.all(
    coverCandidates(v).map(async (url) => {
      try {
        const res = await fetch(url, { headers: { 'User-Agent': BROWSER_UA }, signal: AbortSignal.timeout(12000) });
        if (!res.ok) {
          if (res.status >= 500 || res.status === 429) unreachable = true;
          await res.body?.cancel();
          return null;
        }
        const bytes = new Uint8Array(await res.arrayBuffer());
        const size = imageSize(bytes);
        if (!size) return null;
        const checks = { width: size.width, height: size.height, bytes: bytes.length };
        // The cheap checks here; the pixel checks (CPU-heavy) below, only for the pick.
        if (rejectCover(url, checks)) return null;
        return { url, data: bytes, bytes: bytes.length, checks, ...size };
      } catch {
        unreachable = true; // timeout or network error
        return null;
      }
    }),
  );
  // Decoding pictures for the pixel checks costs most of the 2 s of CPU an edge function run
  // gets, so only the best picture is decoded; if it fails, the next best, and so on. Same
  // result as checking every picture first (the flat-cover yardstick, Penguin Random House,
  // never gets pixel checks).
  let options = found.filter((o) => o !== null);
  const manual = v.source === 'manual' ? v.cover_url : null;
  let best = pickBestCover(options, manual);
  while (best) {
    const pixels = {
      printedPage: isGoogleCover(best.url) && printedPage(best.data, best.type),
      cutOff: await amazonCutOff(best.url),
    };
    if (!rejectCover(best.url, { ...best.checks, ...pixels })) break;
    const rejected = best;
    options = options.filter((o) => o !== rejected);
    best = pickBestCover(options, manual);
  }
  if (!best) return unreachable ? 'retry' : null;
  return { url: best.url, bytes: best.data, type: best.type, width: best.width, height: best.height };
}

/**
 * Deletes saved cover files that no volume uses any more (see unusedCoverFiles), so the free
 * plan's 1 GB of storage holds only covers on screen. At most `limit` files a run.
 */
async function cleanupCovers(db: Client, dry: boolean, summary: Summary, limit = 2000) {
  const rows = await everyRow<{ cover_path: string }>((from, to) =>
    db.from('volumes').select('cover_path').not('cover_path', 'is', null).order('id').range(from, to),
  );
  const inUse = new Set(rows.map((r) => r.cover_path));
  const files: StoredFile[] = [];
  for (let offset = 0; ; offset += 1000) {
    const { data, error } = await db.storage.from('covers').list('', { limit: 1000, offset, sortBy: { column: 'name', order: 'asc' } });
    if (error) throw new Error(error.message);
    files.push(...((data ?? []) as StoredFile[]));
    if (!data || data.length < 1000) break;
  }
  // A failed or empty answer about which covers are in use must never empty the bucket.
  if (!inUse.size && files.length) {
    summary.cleanup = { skipped: 'no saved covers found in the database' };
    return;
  }
  const unused = unusedCoverFiles(files, inUse, Date.now()).slice(0, limit);
  const bytes = unused.reduce((n, f) => n + (f.metadata?.size ?? 0), 0);
  if (!dry)
    for (let i = 0; i < unused.length; i += 100) {
      const { error } = await db.storage.from('covers').remove(unused.slice(i, i + 100).map((f) => f.name));
      if (error) throw new Error(error.message);
    }
  const total = files.reduce((n, f) => n + (f.metadata?.size ?? 0), 0);
  summary.cleanup = {
    files: files.length,
    removed: unused.length,
    freedMB: Math.round(bytes / 1e5) / 10,
    storedMB: Math.round((total - (dry ? 0 : bytes)) / 1e5) / 10,
    dry,
  };
}

async function cacheCovers(db: Client, limit: number, dry: boolean, summary: Summary, recheck = false) {
  // Look again at volumes where no cover was found (for example after a source fix).
  if (recheck && !dry) {
    await db.from('volumes').update({ cover_checked_at: null }).is('cover_path', null);
    // Saved covers small enough to be a flat "no image" box are fetched again with today's checks.
    for (let offset = 0; ; offset += 1000) {
      const { data: files } = await db.storage.from('covers').list('', { limit: 1000, offset });
      if (!files?.length) break;
      const suspect = files
        .filter((f) => f.id && typeof f.metadata?.size === 'number' && f.metadata.size < SUSPECT_COVER_BYTES)
        .map((f) => f.name);
      for (let i = 0; i < suspect.length; i += 100) {
        const chunk = suspect.slice(i, i + 100);
        await db.from('volumes').update({ cover_path: null, cover_checked_at: null }).in('cover_path', chunk);
        await db.storage.from('covers').remove(chunk);
      }
      if (files.length < 1000) break;
      offset -= suspect.length; // removed files no longer take up places in the listing
    }
  }
  // Storage cap: what the bucket holds now, and the most it may hold (see coverStorageLimit).
  const storageLimit = coverStorageLimit(env('COVERS_STORAGE_LIMIT_MB'));
  let stored = 0;
  for (let offset = 0; ; offset += 1000) {
    const { data: files, error: listErr } = await db.storage.from('covers').list('', { limit: 1000, offset });
    // Without a size, nothing is uploaded this run: the cap can't be checked.
    if (listErr) return void (summary.covers = `skipped: couldn't measure storage (${listErr.message})`);
    stored += (files ?? []).reduce((n, f) => n + ((f.metadata?.size as number | undefined) ?? 0), 0);
    if (!files || files.length < 1000) break;
  }
  let storageFull = 0;
  // Already at the cap: don't fetch covers that can't be saved.
  if (stored >= storageLimit && !dry) {
    summary.covers = {
      storedMB: Math.round(stored / 1e5) / 10,
      limitMB: Math.round(storageLimit / 1e5) / 10,
      storageFull: 'the storage cap is reached: no covers saved this run (the app shows them by link)',
    };
    return;
  }
  const retryBefore = new Date(Date.now() - COVER_RETRY_DAYS * 864e5).toISOString();
  const { data, error } = await db
    .from('volumes')
    // Only followed series get copies (series nobody follows keep cover links: catalogLinks).
    .select(
      'id, isbn, cover_url, source, number, edition, release_date, cover_path, series!inner(title_display, user_series!inner(user_id))',
    )
    .or(`cover_checked_at.is.null,and(cover_path.is.null,cover_checked_at.lt.${retryBefore}),${OLD_NAME}`)
    .order('cover_checked_at', { ascending: true, nullsFirst: true })
    .limit(limit);
  if (error) {
    // The cover migration hasn't been run yet: skip quietly so refreshes keep working.
    if (/cover_(path|checked_at)/.test(error.message)) return void (summary.covers = 'cover migration not run yet');
    // Skipped, not thrown, so the alerts sent after this step still go out.
    return void (summary.covers = `skipped: ${error.message}`);
  }
  type Vol = {
    id: string;
    isbn: string | null;
    cover_url: string | null;
    source: string;
    number: number;
    edition: string;
    release_date: string | null;
    cover_path: string | null;
    series: { title_display: string } | null;
  };
  const vols = (data ?? []) as unknown as Vol[];
  let saved = 0;
  let none = 0;
  const missing: string[] = [];
  const failed: string[] = [];
  const queue = [...vols];
  const worker = async () => {
    for (let v = queue.shift(); v; v = queue.shift()) {
      const found = await findCover(v);
      if (found === 'retry') continue; // not marked checked: tried again next run
      const cover = found;
      // A volume with nothing to look up and no past release date is usually one that isn't out
      // in English yet (the app hides most of those), so it isn't worth listing as a gap.
      const listable = v.isbn || v.cover_url || (v.release_date && v.release_date <= today());
      if (!cover && listable) {
        const name = `${v.series?.title_display ?? '?'} ${v.edition === 'standard' ? 'vol.' : v.edition} ${v.number}`;
        missing.push(
          `${name} (${v.isbn ? `ISBN ${v.isbn}` : v.cover_url ? 'cover link only' : 'no ISBN or cover link'})`,
        );
      }
      if (dry) {
        if (cover) saved++;
        else none++;
        continue;
      }
      let path: string | null = null;
      // Storage cap reached: no upload. The volume keeps its old copy (if any) and the app shows
      // the publisher's picture by link; it's tried again in a few days, once space is freed.
      if (cover && stored + cover.bytes.length > storageLimit) {
        storageFull++;
        await db.from('volumes').update({ cover_checked_at: new Date().toISOString() }).eq('id', v.id);
        continue;
      }
      if (cover) {
        stored += cover.bytes.length; // counted before the upload, so the workers share one total
        const ext = cover.type.split('/')[1].replace('jpeg', 'jpg');
        // A new name each time, so phones and the storage CDN never show an old copy.
        path = `${v.id}-${SAVED_COVER_MARK}-${Date.now().toString(36)}.${ext}`;
        const { error: upErr } = await db.storage
          .from('covers')
          .upload(path, cover.bytes, { contentType: cover.type, upsert: true, cacheControl: '2592000' });
        if (upErr) {
          stored -= cover.bytes.length;
          failed.push(upErr.message);
          continue; // not marked checked: tried again next run
        }
        saved++;
      } else {
        none++;
      }
      if (v.cover_path && v.cover_path !== path) await db.storage.from('covers').remove([v.cover_path]);
      await db.from('volumes').update({ cover_path: path, cover_checked_at: new Date().toISOString() }).eq('id', v.id);
    }
  };
  await Promise.all(Array.from({ length: 6 }, worker));
  const { count } = await db
    .from('volumes')
    .select('id', { count: 'exact', head: true })
    .or(`cover_checked_at.is.null,${OLD_NAME}`);
  summary.covers = {
    saved,
    noCoverYet: none,
    stillToCheck: count ?? 0,
    storedMB: Math.round(stored / 1e5) / 10,
    limitMB: Math.round(storageLimit / 1e5) / 10,
    ...(storageFull ? { storageFull: `${storageFull} covers not saved: the storage cap is reached` } : {}),
    ...(failed.length ? { failed: failed.slice(0, 3) } : {}),
    ...(missing.length ? { noCover: missing.slice(0, 50) } : {}),
  };
}

const STATUS_BATCH = 50; // one AniList request
// Requests per hourly run. 300 series an hour is 7,200 a day, so all of them get their daily check;
// at one request an hour the catalogue had outgrown it, and labels ran up to four days old.
const STATUS_BATCHES = 6;
const STATUS_EVERY_HOURS = 24;
const STATUS_MS = 25e3; // and no request is started later than this into the step

type StatusRow = { id: string; anilist_id: number; status: string | null; cover_url: string | null };

/**
 * Re-reads the publication status (ongoing, finished, on hiatus, ...) of the series least
 * recently checked, from AniList, 50 to a request: the ones somebody follows first. AniList's
 * newer status field is the one that tells hiatus apart from ongoing.
 */
async function refreshStatuses(db: Client, dry: boolean, summary: Summary) {
  const started = Date.now();
  const before = new Date(started - STATUS_EVERY_HOURS * 3600e3).toISOString();
  const columns = 'id, anilist_id, status, cover_url, status_checked_at';
  const due = `status_checked_at.is.null,status_checked_at.lt.${before}`;
  const limit = STATUS_BATCH * STATUS_BATCHES;
  const oldestFirst = { ascending: true, nullsFirst: true };
  const [followed, all] = await Promise.all([
    db
      .from('series')
      .select(`${columns}, user_series!inner(series_id)`)
      .not('anilist_id', 'is', null)
      .or(due)
      .order('status_checked_at', oldestFirst)
      .limit(limit),
    db
      .from('series')
      .select(columns)
      .not('anilist_id', 'is', null)
      .or(due)
      .order('status_checked_at', oldestFirst)
      .limit(limit),
  ]);
  const error = followed.error ?? all.error;
  if (error) return void (summary.statuses = `skipped: ${error.message}`);
  const rows = [
    ...new Map(
      [...(followed.data ?? []), ...(all.data ?? [])].map((r) => [r.id as string, r as unknown as StatusRow]),
    ).values(),
  ].slice(0, limit);
  let checked = 0;
  let changed = 0;
  for (let i = 0; i < rows.length && Date.now() - started < STATUS_MS; i += STATUS_BATCH) {
    if (i) await new Promise((r) => setTimeout(r, 800)); // stay well under AniList's rate limit
    const batch = rows.slice(i, i + STATUS_BATCH);
    const res = await saveStatuses(db, batch, dry);
    if (typeof res === 'string') {
      summary.statuses = { checked, changed, stopped: res };
      return;
    }
    checked += batch.length;
    changed += res;
  }
  summary.statuses = { checked, changed };
}

/** One request's worth of statuses. Returns how many changed, or why AniList gave no answer. */
async function saveStatuses(db: Client, rows: StatusRow[], dry: boolean): Promise<number | string> {
  const res = await fetch('https://graphql.anilist.co', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
    body: JSON.stringify({
      query:
        'query ($ids: [Int]) { Page(perPage: 50) { media(id_in: $ids, type: MANGA) { id status(version: 2) genres tags { name rank isMediaSpoiler } coverImage { extraLarge large } } } }',
      variables: { ids: rows.map((r) => r.anilist_id) },
    }),
  }).catch(() => null);
  if (!res?.ok) return `AniList unavailable (${res?.status ?? 'no answer'})`;
  const json = await res.json();
  const media = (json.data?.Page?.media ?? []) as {
    id: number;
    status: string | null;
    genres?: string[];
    tags?: { name: string; rank: number; isMediaSpoiler: boolean }[];
    coverImage?: { extraLarge?: string | null; large?: string | null };
  }[];
  // A series without its own picture (for example after being relinked) gets AniList's.
  const coverOf = new Map(media.map((m) => [m.id, m.coverImage?.extraLarge ?? m.coverImage?.large ?? null]));
  const statusOf = new Map(media.map((m) => [m.id, m.status]));
  const genresOf = new Map(media.map((m) => [m.id, m.genres ?? null]));
  // The tags that describe a series well (Shounen, Isekai, ...), leaving out spoilers.
  const tagsOf = new Map(
    media.map((m) => [m.id, (m.tags ?? []).filter((t) => t.rank >= 60 && !t.isMediaSpoiler).map((t) => t.name)]),
  );
  const now = new Date().toISOString();
  let changed = 0;
  const save = async (r: StatusRow) => {
    const status = statusOf.get(r.anilist_id) ?? r.status;
    if (status !== r.status) changed++;
    const genres = genresOf.get(r.anilist_id);
    if (!dry)
      await db
        .from('series')
        .update({
          status,
          status_checked_at: now,
          ...(genres ? { genres } : {}),
          ...(statusOf.has(r.anilist_id) ? { tags: tagsOf.get(r.anilist_id) ?? [] } : {}),
          ...(!r.cover_url && coverOf.get(r.anilist_id) ? { cover_url: coverOf.get(r.anilist_id) } : {}),
        })
        .eq('id', r.id);
  };
  for (let i = 0; i < rows.length; i += 10) await Promise.all(rows.slice(i, i + 10).map(save));
  return changed;
}

// 50 titles a page: the 5,000 most popular manga. AniList refuses anything past its first 5,000
// (400), which kept the weekly pass stuck at page 101 from December 13.
const TITLE_PAGES = 100;
const TITLE_PAGES_PER_RUN = 20;
const TITLE_PASS_DAYS = 7;

const COVER_INDEX_BATCH = 60; // every 10 minutes: the 10,000 titles in about a day
const COVER_INDEX_RECHECK_DAYS = 30; // titles with no English volume 1 found are tried again
// When the lookup last got better (more names, MangaUpdates, Wikipedia, Google Books): titles it found
// nothing for before then are looked up again straight away.
const COVER_INDEX_RULES_UPDATED_AT = Date.parse('2026-12-17T16:00:00Z');
// Google Books is asked only where Open Library found nothing, and at most this many times per
// 10-minute run (about 430 a day), so its daily limit stays free for volume lookups.
const COVER_INDEX_GOOGLE_PER_RUN = 3;

/**
 * English volume 1 ISBNs for the search index, so search shows English covers at once: the
 * most popular titles not yet looked up (or not found a month ago), one Open Library search
 * at a time (see findFirstVolume: Open Library, MangaUpdates' names, Wikipedia, Google Books).
 */
async function indexCovers(db: Client, batch: number, dry: boolean, summary: Summary) {
  const before = new Date(
    Math.max(Date.now() - COVER_INDEX_RECHECK_DAYS * 864e5, COVER_INDEX_RULES_UPDATED_AT),
  ).toISOString();
  const { data, error } = await db
    .from('title_index')
    .select('anilist_id, title_english, title_romaji')
    .or(`cover_checked_at.is.null,and(english_isbn.is.null,cover_checked_at.lt.${before})`)
    .order('cover_checked_at', { ascending: true, nullsFirst: true })
    .order('popularity', { ascending: false })
    .limit(batch);
  // Before the migration that adds the columns: skip quietly.
  if (error) return void (summary.coverIndex = `skipped: ${error.message}`);
  let found = 0;
  const bySource: Record<string, number> = {};
  let googleLeft = env('GOOGLE_BOOKS_API_KEY') ? COVER_INDEX_GOOGLE_PER_RUN : 0;
  const started = WORKER_STARTED;
  for (const t of (data ?? []) as { anilist_id: number; title_english: string | null; title_romaji: string | null }[]) {
    if (Date.now() - started > 120e3) break; // stay well inside the function's time limit
    const names = [t.title_english, t.title_romaji];
    const hit = await findFirstVolume(names, {
      googleKey: googleLeft > 0 ? env('GOOGLE_BOOKS_API_KEY') : undefined,
      onGoogle: () => googleLeft--,
    }).catch((e) => {
      if (e instanceof GoogleBooksLimit) googleLeft = 0;
      return null;
    });
    // Printed books only: an ebook's ISBN has no cover to show anyway.
    const isbn = hit && !(await likelyEbook(hit.isbn, null)) ? hit.isbn : null;
    if (hit && isbn) {
      found++;
      bySource[hit.source] = (bySource[hit.source] ?? 0) + 1;
    }
    if (!dry)
      await db
        .from('title_index')
        .update({ english_isbn: isbn, cover_checked_at: new Date().toISOString() })
        .eq('anilist_id', t.anilist_id);
    await new Promise((r) => setTimeout(r, 500)); // polite to Open Library
  }
  summary.coverIndex = { checked: data?.length ?? 0, found, bySource };
}

/**
 * Fills the title index used by the search's suggestions: AniList's most popular manga,
 * a few pages per hourly run, starting a fresh pass once a week so new series join it.
 */
async function refreshTitleIndex(
  db: Client,
  dry: boolean,
  summary: Summary,
  pages = TITLE_PAGES_PER_RUN,
  /** No page is asked for after this: the rest wait for the next run. */
  until = Infinity,
) {
  const { data: state, error } = await db
    .from('title_index_state')
    .select('next_page, pass_started_at')
    .eq('id', 1)
    .maybeSingle();
  // Before the migration that adds the index: skip quietly.
  if (error || !state) return void (summary.titles = `skipped: ${error?.message ?? 'no state row'}`);
  let page = state.next_page as number;
  let passStarted = state.pass_started_at as string;
  if (page > TITLE_PAGES) {
    if (Date.now() - Date.parse(passStarted) < TITLE_PASS_DAYS * 86400e3) return void (summary.titles = { pages: 0 });
    page = 1;
    passStarted = new Date().toISOString();
  }
  let saved = 0;
  let fetched = 0;
  while (fetched < pages && page <= TITLE_PAGES && Date.now() < until) {
    const res = await fetch('https://graphql.anilist.co', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
      body: JSON.stringify({
        query: `query ($page: Int) { Page(page: $page, perPage: 50) { pageInfo { hasNextPage }
          media(type: MANGA, format_in: [MANGA, ONE_SHOT], sort: POPULARITY_DESC) {
            id popularity isAdult title { english romaji } } } }`,
        variables: { page },
      }),
    }).catch(() => null);
    if (!res?.ok) {
      summary.titles_error = `AniList unavailable (${res?.status ?? 'no answer'})`;
      break;
    }
    const json = await res.json();
    const media = (json.data?.Page?.media ?? []) as {
      id: number;
      popularity: number | null;
      isAdult: boolean | null;
      title: { english: string | null; romaji: string | null };
    }[];
    const now = new Date().toISOString();
    const rows = media.map((m) => ({
      anilist_id: m.id,
      title_english: m.title.english,
      title_romaji: m.title.romaji,
      popularity: m.popularity ?? 0,
      is_adult: Boolean(m.isAdult),
      updated_at: now,
    }));
    if (!dry && rows.length) {
      const { error: e } = await db.from('title_index').upsert(rows);
      if (e) throw new Error(`title index: ${e.message}`);
    }
    saved += rows.length;
    fetched++;
    page = json.data?.Page?.pageInfo?.hasNextPage ? page + 1 : TITLE_PAGES + 1;
    await new Promise((r) => setTimeout(r, 800)); // stay well under AniList's rate limit
  }
  if (!dry) await db.from('title_index_state').update({ next_page: page, pass_started_at: passStarted }).eq('id', 1);
  summary.titles = { pages: fetched, saved, next_page: page };
}

const LANE_NEW_PER_RUN = 4; // new series per 10-minute run: every English-printed series in a few weeks
const LANE_START_MS = 75e3; // no series is started past this: one lookup can take most of a minute
const LANE_SEARCH_MS = 90e3; // missing books are looked up one by one until then: a run ends at 150 s
const LANE_CUT_OFF_HOURS = 24; // a series whose lookup never finished waits this long
const LANE_RESYNC_DAYS = 60; // series nobody follows are looked up again this often
const LANE_RECHECK_DAYS = 60; // titles AniList gave no usable entry for are tried again
const LANE_LINKS_PER_RUN = 30; // volumes of unfollowed series given a checked cover link per run
const LANE_LINK_RECHECK_DAYS = 30; // and checked again this often, to catch links that broke

/**
 * Catalog sweep, slow lane: fills the catalogue ahead of anyone adding a series. Its steps run
 * on their own schedules, 10 minutes apart, as adding series often uses up a whole run:
 * 1. (mode "catalog") adds a few of the most popular titles from the search index that are
 *    printed in English and have no series yet, and looks up their English volumes (no Google; a title with no
 *    books found yet is kept, and step 2 looks it up again),
 * 2. (mode "catalog-more") adds one series known only from MangaUpdates, and looks up again
 *    one series that hasn't been for LANE_RESYNC_DAYS (series nobody follows;
 *    followed ones are refreshed every few days by the hourly job), or else the unfollowed
 *    series the catalog sweep most needs to check, and saves what still looks wrong for the
 *    owner's Needs attention list (new series from step 1 are scored as they're added),
 * 3. (mode "catalog-links") checks cover links for volumes of series nobody follows: a working
 *    cover is found for each from its ISBN and its link saved (volumes.cover_link, which the app shows), and looked at again every LANE_LINK_RECHECK_DAYS
 *    so links that broke are replaced. No cover files are copied for these.
 * No alerts: nobody follows these series, and alerts only go to followers.
 */
const MU_API = 'https://api.mangaupdates.com/v1';
const ENGLISH_LIST_PAGES_PER_RUN = 3; // 100 titles a page: the whole list (~25,000) in about a day
const ENGLISH_PUBLISHERS_PER_RUN = 2; // print publishers' series lists read per run (133, weekly)
const ENGLISH_CHECKS_PER_RUN = 20; // series pages read per run (printed or digital only)
const ENGLISH_CHECKS_WHILE_HELD = 60; // while no series are added, the run has time for more
const LANE_DATABASE_PAUSE = 0.8; // no series are added past this share of the database's limit

const ENGLISH_MATCHES_PER_RUN = 10; // AniList searches per run
const ENGLISH_PASS_DAYS = 7; // the list is walked again weekly, for new licenses
const ENGLISH_MATCH_QUERY = `query ($s: String) { Page(perPage: 8) { media(search: $s, type: MANGA) {
  id popularity isAdult format countryOfOrigin startDate { year } title { english romaji native } synonyms } } }`;

/**
 * The owner's switch for the catalogue (admin.settings catalog_backfill): 'on' adds series,
 * 'hold' keeps checking the English list and the series already here but adds none, 'off' stops
 * the lane. Anything else, or no answer, counts as 'hold', and so does a nearly full database.
 */
async function backfillSwitch(db: Client): Promise<{ mode: 'on' | 'hold' | 'off'; why?: string }> {
  const { data, error } = await db.rpc('catalog_backfill_state');
  if (error) return { mode: 'hold', why: `switch not read (${error.message})` };
  const s = (data ?? {}) as { setting?: string; database_bytes?: number };
  if (s.setting === 'off') return { mode: 'off', why: 'switched off' };
  if (s.setting !== 'on') return { mode: 'hold', why: 'on hold' };
  if (Number(s.database_bytes ?? 0) >= DATABASE_LIMIT_BYTES * LANE_DATABASE_PAUSE)
    return { mode: 'hold', why: 'database over 80% full' };
  return { mode: 'on' };
}

async function muFetch(path: string, body?: unknown) {
  const res = await fetch(`${MU_API}${path}`, {
    method: body ? 'POST' : 'GET',
    headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
    body: body ? JSON.stringify(body) : undefined,
    signal: AbortSignal.timeout(15000),
  });
  if (!res.ok) {
    await res.body?.cancel();
    throw new Error(`MangaUpdates ${res.status}`);
  }
  return await res.json();
}

/**
 * The English list (see _shared/english-index.ts), a few steps per catalog run:
 * 1. lists MangaUpdates' English-licensed series, one type and year at a time, and the series of
 *    each print publisher (licences that ended and closed publishers aren't on the licensed list),
 * 2. reads each one's page for its English publishers (printed, or digital only) and names,
 * 3. matches printed ones to their AniList entry and puts that in the search index marked
 *    english_print, which the lane adds first. Titles no entry fits are left for a person.
 * MangaUpdates or AniList being down just ends the step for this run.
 */
async function feedEnglishIndex(db: Client, dry: boolean, checks = ENGLISH_CHECKS_PER_RUN) {
  const out: Record<string, unknown> = {};
  const { data: state, error: stateErr } = await db.from('english_index_state').select('*').eq('id', 1).single();
  if (stateErr || !state) return `skipped: ${stateErr?.message ?? 'no state'}`;
  const types = Object.keys(ENGLISH_INDEX_TYPES);
  const thisYear = new Date().getUTCFullYear();

  // 1. Listing.
  let { type, year, page } = state as { type: string; year: number; page: number };
  let passStarted = state.pass_started_at as string;
  let listed = 0;
  const finished = !types.includes(type);
  if (finished && Date.now() - Date.parse(passStarted) >= ENGLISH_PASS_DAYS * 864e5) {
    [type, year, page, passStarted] = [types[0], ENGLISH_INDEX_FIRST_YEAR, 1, new Date().toISOString()];
  }
  try {
    for (let i = 0; i < ENGLISH_LIST_PAGES_PER_RUN && types.includes(type); i++) {
      const json = await muFetch('/series/search', {
        licensed: 'yes',
        type: [type],
        year: String(year),
        exclude_genre: ENGLISH_INDEX_EXCLUDED_GENRES,
        perpage: 100,
        page,
      });
      const hits = (json.results ?? []) as { record?: { series_id?: number; title?: string; year?: string } }[];
      const rows = hits
        .map((h) => h.record)
        .filter((r): r is { series_id: number; title: string; year?: string } => Boolean(r?.series_id && r.title))
        .map((r) => ({ mu_id: r.series_id, title: r.title.slice(0, 300), type, year: muYear(r.year) }));
      if (!dry && rows.length) {
        const { error } = await db.from('english_index').upsert(rows, { onConflict: 'mu_id', ignoreDuplicates: true });
        if (error) throw new Error(error.message);
      }
      listed += rows.length;
      if (hits.length === 100) page++;
      else if (year < thisYear) [year, page] = [year + 1, 1];
      else [type, year, page] = [types[types.indexOf(type) + 1] ?? 'done', ENGLISH_INDEX_FIRST_YEAR, 1];
    }
  } catch (e) {
    out.listError = e instanceof Error ? e.message : String(e);
  }
  if (!dry) await db.from('english_index_state').update({ type, year, page, pass_started_at: passStarted }).eq('id', 1);
  out.listed = listed;
  out.at = types.includes(type) ? `${type} ${year} p.${page}` : 'done';

  // 1b. The print publishers' own lists, each read weekly.
  const listedBefore = new Date(Date.now() - ENGLISH_PASS_DAYS * 864e5).toISOString();
  const { data: due } = await db
    .from('english_publishers')
    .select('mu_publisher_id, name')
    .or(`listed_at.is.null,listed_at.lt.${listedBefore}`)
    .order('listed_at', { nullsFirst: true })
    .limit(ENGLISH_PUBLISHERS_PER_RUN);
  const publishersRead: string[] = [];
  try {
    for (const p of (due ?? []) as { mu_publisher_id: number; name: string }[]) {
      // A publisher MangaUpdates no longer has must not hold up the others: read as empty.
      const json = (await muFetch(`/publishers/${p.mu_publisher_id}/series`).catch((e) => {
        if (e instanceof Error && e.message.endsWith(' 404')) return {};
        throw e;
      })) as { series_list?: { series_id?: number; title?: string; year?: number | string }[] };
      const series = (json.series_list ?? [])
        .filter((s) => s.series_id && s.title)
        .map((s) => ({ mu_id: s.series_id, title: s.title, year: muYear(String(s.year ?? '')) }));
      if (!dry) {
        const { data: waiting, error } = await db.rpc('english_list_from_publisher', {
          p_publisher: p.mu_publisher_id,
          p_series: series,
        });
        if (error) throw new Error(error.message);
        publishersRead.push(`${p.name}: ${waiting} to check`);
      } else publishersRead.push(`${p.name}: ${series.length} listed`);
    }
  } catch (e) {
    out.publisherError = e instanceof Error ? e.message : String(e);
  }
  if (publishersRead.length) out.publishers = publishersRead;

  // 2. Printed or digital only.
  const { data: toCheck } = await db
    .from('english_index')
    .select('mu_id, anilist_id, type, print_proof')
    .is('print', null)
    .order('listed_at')
    .limit(checks);
  const checksStarted = Date.now();
  let printed = 0;
  let digital = 0;
  try {
    for (const { mu_id, anilist_id, type: known, print_proof } of (toCheck ?? []) as {
      mu_id: number;
      anilist_id: number | null;
      type: string;
      print_proof: string | null;
    }[]) {
      if (Date.now() - checksStarted > 50e3) break;
      const d = (await muFetch(`/series/${mu_id}`)) as {
        title?: string;
        associated?: { title?: string }[];
        publishers?: MuPublisher[];
        type?: string;
        genres?: { genre?: string }[];
      };
      // A publisher's list also holds novels, art books and comics first made in English.
      const kind = d.type ?? known;
      const print = kind in ENGLISH_INDEX_TYPES && (Boolean(print_proof) || printedInEnglish(d.publishers));
      if (print) printed++;
      else digital++;
      const names = [d.title, ...(d.associated ?? []).map((a) => a.title)]
        .filter((n): n is string => Boolean(n && n.length <= 300))
        .slice(0, 40);
      if (!dry)
        await db
          .from('english_index')
          .update({ print, type: kind, mu_adult: muAdult(d.genres), names, publishers: d.publishers ?? [], checked_at: new Date().toISOString() })
          .eq('mu_id', mu_id);
      // Checked again (after a rule change): its AniList entry is marked to match.
      if (!dry && anilist_id) {
        const { count } = await db
          .from('english_index')
          .select('mu_id', { count: 'exact', head: true })
          .eq('anilist_id', anilist_id)
          .eq('print', true);
        await db.from('title_index').update({ english_print: Boolean(count) }).eq('anilist_id', anilist_id);
      }
    }
  } catch (e) {
    out.checkError = e instanceof Error ? e.message : String(e);
  }
  Object.assign(out, { printed, digitalOnly: digital });

  // 3. Matched to AniList.
  const { data: toMatch } = await db
    .from('english_index')
    .select('mu_id, title, type, year, names, publishers, mu_adult')
    .eq('print', true)
    .is('matched_at', null)
    .order('checked_at')
    .limit(ENGLISH_MATCHES_PER_RUN);
  const matched: string[] = [];
  const unmatched: string[] = [];
  for (const r of (toMatch ?? []) as { mu_id: number; title: string; type: string; year: number | null; names: string[] | null; publishers: MuPublisher[] | null; mu_adult: boolean | null }[]) {
    const names = [r.title, ...(r.names ?? [])];
    const series = { names, year: r.year, countries: ENGLISH_INDEX_TYPES[r.type], englishVolumes: englishVolumes({ publishers: r.publishers ?? [] }) };
    // Searched by its own name, then by its other names until one entry fits.
    const candidates: AniListCandidate[] = [];
    let hit: AniListCandidate | null = null;
    let down = false;
    for (const name of searchNames(r.title, r.names ?? [])) {
      const res = await fetch('https://graphql.anilist.co', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
        body: JSON.stringify({ query: ENGLISH_MATCH_QUERY, variables: { s: name } }),
      }).catch(() => null);
      if (!res?.ok) {
        out.anilist = `unavailable (${res?.status ?? 'no answer'})`;
        await res?.body?.cancel();
        down = true;
        break;
      }
      candidates.push(...(((await res.json()).data?.Page?.media ?? []) as AniListCandidate[]));
      hit = pickAniListMatch(series, [...new Map(candidates.map((c) => [c.id, c])).values()]);
      if (hit) break;
      await new Promise((ok) => setTimeout(ok, 700)); // well under AniList's rate limit
    }
    if (down) break;
    const held = heldBack(hit, aniListFits(series, candidates).some((c) => c.isAdult), Boolean(r.mu_adult));
    if (dry) {
      (hit ? matched : unmatched).push(r.title);
      continue;
    }
    const now = new Date().toISOString();
    if (hit) {
      // In the search index, marked: added if missing (with AniList's names and popularity).
      const { error } = await db.from('title_index').upsert(
        {
          anilist_id: hit.id,
          title_english: hit.title.english ?? null,
          title_romaji: hit.title.romaji ?? null,
          popularity: hit.popularity ?? 0,
          is_adult: Boolean(hit.isAdult),
          english_print: true,
          updated_at: now,
        },
        { onConflict: 'anilist_id' },
      );
      if (error) {
        out.indexError = error.message;
        break;
      }
      matched.push(r.title);
    } else unmatched.push(r.title);
    await db
      .from('english_index')
      .update({
        anilist_id: hit?.id ?? null,
        matched_at: now,
        held,
        match_note: held ? `held: ${held}` : hit ? null : candidates.length ? 'no AniList entry fits for sure' : 'not found on AniList',
      })
      .eq('mu_id', r.mu_id);
    await new Promise((ok) => setTimeout(ok, 700)); // well under AniList's rate limit
  }
  Object.assign(out, { matched, unmatched });
  return out;
}

/**
 * The catalog lane's step 1b: one series printed in English (the English list) that no AniList
 * entry fits is added from its MangaUpdates details and looked up by its names, like any other.
 * Kept only when English books are found. A series already in the catalogue under one of its
 * names (an AniList entry under another name) isn't added again: it's noted instead.
 */
async function addFromMangaUpdates(db: Client) {
  const { data: next, error } = await db
    .from('english_index')
    .select('mu_id, title, type, year, names, publishers')
    .eq('print', true)
    .not('matched_at', 'is', null)
    .is('anilist_id', null)
    .is('held', null)
    .is('added_at', null)
    .order('matched_at')
    .limit(1);
  if (error) return `skipped: ${error.message}`;
  const r = (next ?? [])[0] as
    | { mu_id: number; title: string; type: string; year: number | null; names: string[] | null; publishers: MuPublisher[] | null }
    | undefined;
  if (!r) return null;
  const done = (patch: Record<string, unknown>) =>
    db.from('english_index').update({ added_at: new Date().toISOString(), ...patch }).eq('mu_id', r.mu_id);
  const detail = (await muFetch(`/series/${r.mu_id}`).catch(() => null)) as { genres?: { genre?: string }[] } | null;
  const entry = muSeries({
    ...r,
    genres: (detail?.genres ?? []).map((g) => g.genre ?? '').filter(Boolean),
  });
  if (!entry) return void (await done({ add_note: 'no usable name' }));
  // Already in the catalogue: by MangaUpdates id, or under one of its names.
  const { data: byMu } = await db.from('series').select('id, title_display').eq('mangaupdates_id', r.mu_id).limit(1);
  const { data: byName } = await db
    .from('series_titles')
    .select('series_id, series(title_display)')
    .in('normalized', entry.titles.map((t) => t.normalized))
    .limit(1);
  const have = (byMu ?? [])[0] as { id: string; title_display: string } | undefined;
  const named = (byName ?? [])[0] as unknown as { series_id: string; series: { title_display: string } | null } | undefined;
  if (have || named) {
    await done({
      series_id: have?.id ?? named!.series_id,
      add_note: `already in the catalogue as ${have?.title_display ?? named?.series?.title_display ?? 'another series'}`,
    });
    return `${r.title}: already in the catalogue`;
  }
  const { data: row, error: insErr } = await db.from('series').insert(entry.row).select('*').single();
  if (insErr || !row) throw new Error(`${r.title}: ${insErr?.message ?? 'not saved'}`);
  await db
    .from('series_titles')
    .upsert(
      entry.titles.map((t) => ({ series_id: row.id, ...t })),
      { onConflict: 'series_id,normalized', ignoreDuplicates: true },
    );
  const res = await syncEnglishVolumes(db, row as never, entry.titles.map((t) => t.title), {
    google: false,
    libraryIfEmpty: true,
    googleIfEmpty: env('GOOGLE_BOOKS_API_KEY'),
    mangaUpdates: true,
    searchUntil: WORKER_STARTED + LANE_SEARCH_MS,
    // AniList has no entry to say when it began: a book older than the manga is what it was
    // adapted from, or another book with its name.
    startYear: r.year,
    publishers: englishPublishers({ publishers: r.publishers ?? [] }),
  });
  const { count } = await db
    .from('volumes')
    .select('id', { count: 'exact', head: true })
    .eq('series_id', row.id)
    .not('isbn', 'is', null);
  // MangaUpdates lists a printed edition, so the series is kept even with no books found yet: it
  // scores "No English volumes found" and is looked up again by the sweep. After an outage it
  // isn't scored, and is looked up again a few hours later.
  if (!res.wikipediaFailed && !res.problems?.length) await saveHealth(db, row as never, res.mangaUpdates);
  else await retryLater(db, row.id);
  if (!count) {
    await done({ series_id: row.id, add_note: 'added, no books found yet' });
    return `${r.title}: added, no books found yet`;
  }
  await done({ series_id: row.id, add_note: `added with ${count} books` });
  return `${r.title}: added (${count} books)`;
}

/**
 * MangaUpdates series of several volumes matched earlier to this one-shot (see oneShotOfSeries):
 * put back to be matched again, and the one-shot no longer counts as printed. Returns whether
 * nothing else says it was, so it isn't added.
 */
async function unmatchFromOneShot(db: Client, anilistId: number): Promise<boolean> {
  const { data, error } = await db
    .from('english_index')
    .select('mu_id, publishers')
    .eq('anilist_id', anilistId)
    .eq('print', true);
  if (error) throw new Error(error.message);
  const rows = (data ?? []) as { mu_id: number; publishers: MuPublisher[] | null }[];
  const wrong = rows.filter((r) => oneShotOfSeries('ONE_SHOT', englishVolumes({ publishers: r.publishers ?? [] })));
  if (!wrong.length) return false;
  const { error: uErr } = await db
    .from('english_index')
    .update({ anilist_id: null, matched_at: null, match_note: null })
    .in('mu_id', wrong.map((r) => r.mu_id));
  if (uErr) throw new Error(uErr.message);
  if (wrong.length < rows.length) return false;
  await db.from('title_index').update({ english_print: false }).eq('anilist_id', anilistId);
  return true;
}

async function catalogLane(db: Client, dry: boolean, summary: Summary) {
  const timeLeft = () => Date.now() - WORKER_STARTED < LANE_START_MS;
  const out: Record<string, unknown> = {};
  summary.catalog = out;
  const backfill = await backfillSwitch(db);
  out.backfill = backfill.why ? `${backfill.mode}: ${backfill.why}` : backfill.mode;
  if (backfill.mode === 'off') return;
  const adding = backfill.mode === 'on';

  // 0. The English list (MangaUpdates): a little listing, checking and matching each run.
  try {
    out.english = await feedEnglishIndex(db, dry, adding ? ENGLISH_CHECKS_PER_RUN : ENGLISH_CHECKS_WHILE_HELD);
  } catch (e) {
    out.english = `failed: ${e instanceof Error ? e.message : e}`;
  }

  // 1. New series from the search index: only ones with a printed English edition. A popular
  //    title MangaUpdates lists no English print for could only match another book by its name.
  const retryBefore = new Date(Date.now() - LANE_RECHECK_DAYS * 864e5).toISOString();
  const { data: index, error: indexErr } = await db
    .from('title_index')
    .select('anilist_id')
    .eq('is_adult', false)
    .eq('english_print', true)
    .or(`catalog_checked_at.is.null,catalog_checked_at.lt.${retryBefore}`)
    .order('catalog_checked_at', { ascending: true, nullsFirst: true })
    .order('popularity', { ascending: false })
    .limit(adding ? 20 : 0);
  // Before the migration that adds catalog_checked_at: skip quietly.
  if (indexErr) return void (summary.catalog = `skipped: ${indexErr.message}`);
  const ids = ((index ?? []) as { anilist_id: number }[]).map((r) => r.anilist_id);
  const { data: existing } = ids.length
    ? await db.from('series').select('anilist_id').in('anilist_id', ids)
    : { data: [] };
  const have = new Set(((existing ?? []) as { anilist_id: number }[]).map((r) => r.anilist_id));
  const markChecked = async (anilistIds: number[]) => {
    if (!dry && anilistIds.length)
      await db.from('title_index').update({ catalog_checked_at: new Date().toISOString() }).in('anilist_id', anilistIds);
  };
  // Titles already in the catalogue need nothing from the lane.
  await markChecked(ids.filter((id) => have.has(id)));
  const wanted = ids.filter((id) => !have.has(id)).slice(0, LANE_NEW_PER_RUN);
  const added: string[] = [];
  const noBooks: string[] = [];
  const failed: string[] = [];
  if (wanted.length) {
    const res = await fetch('https://graphql.anilist.co', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
      body: JSON.stringify({ query: LANE_MEDIA_QUERY, variables: { ids: wanted } }),
    }).catch(() => null);
    if (!res?.ok) {
      out.anilist = `unavailable (${res?.status ?? 'no answer'})`;
    } else {
      const media = ((await res.json()).data?.Page?.media ?? []) as LaneMedia[];
      const byId = new Map(media.map((m) => [m.id, m]));
      for (const id of wanted) {
        const m = byId.get(id);
        const entry = m ? laneSeries(m) : null;
        if (!entry || dry || !timeLeft()) {
          if (!entry) await markChecked([id]);
          if (dry && entry) added.push(String(entry.row.title_display));
          continue;
        }
        const name = String(entry.row.title_display);
        try {
          if (m?.format === 'ONE_SHOT' && (await unmatchFromOneShot(db, id))) {
            await markChecked([id]);
            continue;
          }
          const { data: row, error } = await db.from('series').insert(entry.row).select('*').single();
          if (error || !row) throw new Error(error?.message ?? 'not saved');
          await db
            .from('series_titles')
            .upsert(
              entry.titles.map((t) => ({ series_id: row.id, ...t })),
              { onConflict: 'series_id,normalized', ignoreDuplicates: true },
            );
          const res = await syncEnglishVolumes(db, row as never, entry.titles.map((t) => t.title), {
            google: false,
            // One search each, for titles the other sources have nothing for: some 400 a day of
            // Google's daily limit, about what the finished search-cover job used.
            libraryIfEmpty: true,
            googleIfEmpty: env('GOOGLE_BOOKS_API_KEY'),
            mangaUpdates: true,
            searchUntil: WORKER_STARTED + LANE_SEARCH_MS,
          });
          const { count } = await db
            .from('volumes')
            .select('id', { count: 'exact', head: true })
            .eq('series_id', row.id)
            .not('isbn', 'is', null);
          // Only titles MangaUpdates lists in print get here, so one with no books found yet is
          // kept too: it scores "No English volumes found" and is looked up again by the sweep.
          // After an outage it isn't scored, and is looked up again a few hours later.
          (count ? added : noBooks).push(name);
          if (!res.wikipediaFailed && !res.problems?.length) await saveHealth(db, row as never, res.mangaUpdates);
          else await retryLater(db, row.id);
          await markChecked([id]);
        } catch (e) {
          failed.push(`${name}: ${e instanceof Error ? e.message : e}`);
        }
      }
    }
  }
  Object.assign(out, { added, addedWithoutBooks: noBooks });
  if (failed.length) out.failed = failed;

  // Series known only from MangaUpdates, and looking series up again, run on their own schedule
  // (mode "catalog-more"), and so do cover links (mode "catalog-links"): adding the series above
  // often used up this run's time, so they were skipped for days.
}

/**
 * The rest of the catalog lane (mode "catalog-more", every 10 minutes at :01): one series added
 * straight from MangaUpdates, then one series looked up again. The second runs even when no
 * series are being added.
 */
async function catalogMore(db: Client, dry: boolean) {
  const timeLeft = () => Date.now() - WORKER_STARTED < LANE_START_MS;
  const out: Record<string, unknown> = {};
  const backfill = await backfillSwitch(db);
  out.backfill = backfill.why ? `${backfill.mode}: ${backfill.why}` : backfill.mode;
  if (backfill.mode === 'off') return out;
  const adding = backfill.mode === 'on';

  // 1b. One English-printed series no AniList entry fits, added straight from MangaUpdates.
  if (adding && timeLeft() && !dry) {
    try {
      out.fromMangaUpdates = await addFromMangaUpdates(db);
    } catch (e) {
      out.fromMangaUpdates = `failed: ${e instanceof Error ? e.message : e}`;
    }
  }

  // 2. One series looked up again: one not looked up for a long while, else the series nobody
  //    follows that the catalog sweep most needs to look at (same schedule as followed ones:
  //    daily while something is missing, then weekly with "needs a person"). What still looks
  //    wrong is saved for the owner's Needs attention list; nobody is alerted.
  if (timeLeft() && !dry) {
    const before = new Date(Date.now() - LANE_RESYNC_DAYS * 864e5).toISOString();
    const { data: stale } = await db
      .from('series')
      .select('*')
      .lt('volumes_synced_at', before)
      .or(`health_retry_after.is.null,health_retry_after.lte.${new Date().toISOString()}`)
      .order('volumes_synced_at', { ascending: true })
      .limit(1);
    type S = Record<string, unknown> & SweepSeries & { id: string; title_display: string };
    let s = (stale ?? [])[0] as S | undefined;
    if (!s) s = await unfollowedDue(db);
    if (s) {
      // Its next turn is set before the lookup: one cut off by the function's time limit saves
      // nothing, and would be picked again every run ("Version", with 41 books missing, held this
      // place for five hours on Dec 26). A lookup that finishes sets its own time below.
      await retryLater(db, s.id, LANE_CUT_OFF_HOURS);
      try {
        const { data: titles } = await db.from('series_titles').select('title').eq('series_id', s.id);
        const res = await syncEnglishVolumes(db, s as never, (titles ?? []).map((t: { title: string }) => t.title), {
          google: false,
          libraryIfEmpty: true,
          googleIfEmpty: env('GOOGLE_BOOKS_API_KEY'),
          mangaUpdates: true,
          searchUntil: WORKER_STARTED + LANE_SEARCH_MS,
        });
        out.resynced = s.title_display;
        // A catalogue was down: no score this time (it would report an outage as gaps).
        // Followed series are scored by the hourly sweep instead.
        const { count: follows } = await db
          .from('user_series')
          .select('series_id', { count: 'exact', head: true })
          .eq('series_id', s.id);
        // It waits a few hours, so an outage that lasts doesn't hold this place every run.
        if (res.wikipediaFailed || res.problems?.length) {
          out.retryLater = res.problems ?? [];
          await retryLater(db, s.id);
        } else if (!follows) out.health = await saveHealth(db, s, res.mangaUpdates);
        else await db.from('series').update({ health_retry_after: null }).eq('id', s.id);
      } catch (e) {
        out.resyncFailed = `${s.title_display}: ${e instanceof Error ? e.message : e}`;
      }
    }
  }
  return out;
}

const ISBNDB_PER_RUN = 30;
const ISBNDB_VOLUME_SEARCHES = 5; // missing volumes of a series searched for by number

/**
 * ISBNs from ISBNdb for the series the free sources left without some (mode "isbndb"). It moves in
 * steps, by the setting admin.settings isbndb (docs/isbndb.md): 'test' asks again about the test's
 * 125 series and saves nothing, 'batch' saves for 50 series and then waits for its covers to be
 * looked at, 'on' does the rest, followed ones first. Each series is asked about once.
 * isbndb_test notes what was found and what was held back, and why. Only isbndb_save puts an ISBN
 * in the catalogue. Does nothing without a key.
 */
async function isbndbRun(db: Client, dry: boolean) {
  const key = env('ISBNDB_API_KEY');
  if (!key) return 'no key yet';
  const { data, error } = await db.rpc('isbndb_run_next', { p_limit: ISBNDB_PER_RUN });
  if (error) return `skipped: ${error.message}`;
  const todo = (data ?? []) as {
    id: string;
    kind: string;
    stage: 'test' | 'run';
    anilist_id: number | null;
    mu_id: number | null;
    titles: (string | null)[];
    names: string[] | null;
    publishers: MuPublisher[] | null;
    year: number | null;
    volumes: { number: number; edition: string; isbn: string | null; release_date: string | null }[] | null;
  }[];
  if (!todo.length) return 'nothing left to look for';
  const out = { looked: 0, withBooks: 0, saved: 0, held: 0, refused: 0, requests: 0, failed: [] as string[], stopped: '' };
  const creators = await creatorsOf(todo);
  // Yen Press's own pages settle its ISBNs; one they don't list as a paper book is held.
  const verdict = async (isbn: string) => {
    const { data: yen } = await db.from('yen_titles').select('kind').eq('isbn', isbn).maybeSingle();
    if (yen?.kind) return yen.kind === 'print' ? 'print' : 'ebook'; // a novel is refused the same way
    const said = await printVerdict(isbn, null);
    return said === 'print' && (yen || YEN_ISBN.test(isbn)) ? 'unsure' : said;
  };
  const kind = googleKind();
  for (const s of todo) {
    if (Date.now() - WORKER_STARTED > LANE_SEARCH_MS) break;
    const detail = { publishers: s.publishers ?? [] };
    const identity = seriesIdentity(s.titles, s.names ?? [], creators.get(s.id) ?? null, englishPublishers(detail));
    const names = identity.names;
    // In the test the ISBNs we know are hidden, to see whether the rules would find the same ones.
    const saved = (s.volumes ?? []).map((v) => (s.stage === 'test' ? { ...v, isbn: null } : v));
    const count = englishVolumes(detail);
    const series = {
      publishers: englishPublishers(detail),
      creators: creators.get(s.id) ?? null,
      startYear: s.year,
      multiVolume: (count ?? 0) > 1 || saved.filter((v) => v.edition === 'standard').length > 1,
    };
    const opts = { count, complete: englishComplete(detail), settle: settler(names, series), identity, records: isbnRecords, kind };
    const row: Record<string, unknown> = {
      series_id: s.id,
      kind: s.kind,
      stage: s.stage === 'test' ? 'tested' : 'run',
      checked_at: new Date().toISOString(),
      error: null,
    };
    try {
      if ((s.anilist_id || s.mu_id) && !series.creators) throw new Error('its authors were not found');
      const r = await isbndbVolumes(names, key, series);
      let { picks, held } = await isbndbPicks(r.found, saved, verdict, opts);
      // Volumes out in English that the search for the series didn't show.
      const missing = saved
        .filter((v) => v.edition === 'standard' && !v.isbn && !(v.release_date && v.release_date > today()))
        .filter((v) => !picks.some((p) => p.edition === 'standard' && p.number === v.number))
        .slice(0, ISBNDB_VOLUME_SEARCHES);
      if (missing.length && series.multiVolume) {
        const more = [...r.found];
        for (const v of missing) {
          const one = await isbndbVolume(names, v.number, key, series);
          r.requests += one.requests;
          more.push(...one.found.filter((f) => !more.some((m) => m.isbn === f.isbn)));
        }
        if (more.length > r.found.length) ({ picks, held } = await isbndbPicks(more, saved, verdict, opts));
      }
      const kept: typeof picks = [];
      for (const p of dry ? [] : picks) {
        if (s.stage !== 'test') {
          const { data: ok, error: saveErr } = await db.rpc('isbndb_save', {
            p_series_id: s.id,
            p_number: p.number,
            p_edition: p.edition,
            p_isbn: p.isbn,
          });
          if (saveErr) throw new Error(`not saved: ${saveErr.message}`);
          if (!ok) continue;
          out.saved++;
        }
        kept.push(p);
      }
      Object.assign(row, { found: kept, held, books: r.books, requests: r.requests });
      out.requests += r.requests;
      for (const h of held) REFUSED.has(h.why) ? out.refused++ : out.held++;
      if (kept.length) out.withBooks++;
    } catch (e) {
      const message = e instanceof Error ? e.message : String(e);
      // Refused or out of requests: the series is left for the next run.
      if (e instanceof IsbndbRefused) {
        out.stopped = message;
        break;
      }
      row.error = message;
      out.failed.push(message);
    }
    out.looked++;
    if (dry) continue;
    const { error: saveErr } = await db.from('isbndb_test').upsert(row);
    if (saveErr) throw new Error(`ISBNdb run not noted: ${saveErr.message}`);
  }
  return out;
}

const ISBN_CHECK_SERIES = 100; // per run: some 450 books
const ISBN_CHECK_MS = 90e3;

/**
 * Checks which book each saved ISBN is (mode "isbn-check", see isbn-gate.ts): the ones not checked
 * yet, or checked under older rules, then a second opinion from ISBNdb on the ones Open Library
 * couldn't settle. Only the verdict is kept of what ISBNdb says. No book is changed here.
 */
async function isbnCheckRun(db: Client) {
  type Due = {
    id: string;
    anilist_id: number | null;
    mu_id: number | null;
    titles: (string | null)[];
    names: string[] | null;
    publisher: string | null;
    publishers: MuPublisher[] | null;
    books: CheckedBook[];
  };
  const out = { series: 0, books: 0, confirmed: 0, unconfirmed: 0, refused: 0, unanswered: 0, secondLook: 0, settled: 0, stopped: '' };
  const next = async (p_isbndb: boolean, p_limit: number) => {
    const { data, error } = await db.rpc('isbn_checks_next', { p_rules: IDENTITY_RULES, p_limit, p_isbndb });
    if (error) throw new Error(`ISBNs to check not read: ${error.message}`);
    return (data ?? []) as Due[];
  };
  const identities = async (todo: Due[]) => {
    const creators = await creatorsOf(todo);
    // Whoever answered for the others has nothing on this one; no answer at all is an outage.
    const answered = { al: todo.some((s) => s.anilist_id && creators.has(s.id)), mu: todo.some((s) => !s.anilist_id && creators.has(s.id)) };
    return new Map(
      todo.map((s) => [
        s.id,
        {
          known: creators.has(s.id) || (s.anilist_id ? answered.al : !s.mu_id || answered.mu),
          identity: seriesIdentity(s.titles, s.names ?? [], creators.get(s.id) ?? null, [
            ...englishPublishers({ publishers: s.publishers ?? [] }),
            ...(s.publisher ? [s.publisher] : []),
          ]),
        },
      ]),
    );
  };
  const inTime = () => Date.now() - WORKER_STARTED < ISBN_CHECK_MS;

  const todo = await next(false, ISBN_CHECK_SERIES);
  if (todo.length) {
    const who = await identities(todo);
    for (let i = 0; i < todo.length && inTime(); i += 20) {
      const part = todo.slice(i, i + 20);
      const records = await isbnRecords(part.flatMap((s) => s.books.map((b) => b.isbn)));
      for (const s of part) {
        const { identity, known } = who.get(s.id)!;
        const verdicts = await isbnGate(db, s.id, identity, { known, records }).check(s.books);
        out.series++;
        out.books += s.books.length;
        out.unanswered += s.books.length - verdicts.size;
        for (const v of verdicts.values()) out[v === 'held' ? 'unconfirmed' : v]++;
      }
    }
    return out;
  }

  const key = env('ISBNDB_API_KEY');
  if (!key) return { ...out, stopped: 'nothing left to check' };
  const doubtful = await next(true, 60);
  if (!doubtful.length) return { ...out, stopped: 'nothing left to check' };
  const who = await identities(doubtful);
  const books = doubtful.flatMap((s) => s.books.map((b) => ({ ...b, series: s.id })));
  // Why each is doubted: a record that leaves the number out doesn't answer one that gives another.
  const { data: whys, error: whyErr } = await db
    .from('isbn_checks')
    .select('series_id, isbn, why')
    .eq('verdict', 'unconfirmed')
    .in('series_id', doubtful.map((s) => s.id))
    .in('why', ['another volume number', 'another title', 'an ebook']);
  if (whyErr) throw new Error(`doubts not read: ${whyErr.message}`);
  const doubts = new Map(
    ((whys ?? []) as { series_id: string; isbn: string; why: 'another volume number' | 'another title' | 'an ebook' }[]).map((w) => [
      `${w.series_id} ${w.isbn}`,
      w.why,
    ]),
  );
  for (let i = 0; i < books.length && inTime(); i += ISBNDB_BULK) {
    const part = books.slice(i, i + ISBNDB_BULK);
    let found: Awaited<ReturnType<typeof isbndbByIsbn>>;
    try {
      found = await isbndbByIsbn([...new Set(part.map((b) => b.isbn))], key);
    } catch (e) {
      out.stopped = e instanceof Error ? e.message : String(e);
      break;
    }
    for (const b of part) {
      const said = found.get(b.isbn)?.book;
      const { identity, known } = who.get(b.series)!;
      const { title, subtitle } = said ? fullTitle(said) : { title: '', subtitle: null };
      const verdict = title && known
        ? bookIdentity({ title, subtitle, authors: said!.authors, publisher: said!.publisher, isbn: b.isbn }, b, identity, doubts.get(`${b.series} ${b.isbn}`))
        : null;
      const settled = verdict && verdict.verdict !== 'unconfirmed';
      const { error } = await db
        .from('isbn_checks')
        .update({
          isbndb_at: new Date().toISOString(),
          ...(settled ? { verdict: verdict.verdict, why: verdict.why ?? null, checked_by: 'isbndb' } : {}),
        })
        .eq('series_id', b.series)
        .eq('isbn', b.isbn);
      if (error) throw new Error(`second look not noted: ${error.message}`);
      out.secondLook++;
      if (settled) out.settled++;
    }
  }
  // What it confirmed can settle the volumes around it.
  for (const s of doubtful) await isbnGate(db, s.id, who.get(s.id)!.identity, { known: who.get(s.id)!.known }).check([]);
  return out;
}

const YEN_PAGES = 150; // per run
const YEN_MS = 125e3;

/**
 * Which of Yen Press's ISBNs are paper and which ebooks, from its own pages (mode "isbn-check", see
 * yen-press.ts). Its list of titles is read once a week, each title's page once.
 */
async function yenRun(db: Client) {
  const inTime = () => Date.now() - WORKER_STARTED < YEN_MS;
  if (!inTime()) return 'no time left';
  const out = { listed: 0, read: 0, ebooks: 0, broken: 0, stopped: '' };
  const { data: last, error: lastErr } = await db
    .from('yen_titles').select('listed_at').not('path', 'is', null).order('listed_at', { ascending: false }).limit(1);
  if (lastErr) return `skipped: ${lastErr.message}`;
  if (!last?.length || Date.parse(last[0].listed_at) < Date.now() - 7 * 864e5) {
    const listed_at = new Date().toISOString();
    const rows = yenTitles((await yenSitemap()) ?? '');
    // A novel's page needn't be read. The others' kind isn't touched: it comes from their page.
    const books = rows.filter((t) => !t.novel).map(({ isbn, path }) => ({ isbn, path, listed_at }));
    const novels = rows.filter((t) => t.novel).map(({ isbn, path }) => ({ isbn, path, listed_at, read_at: listed_at, kind: 'novel' as YenKind }));
    for (const part of [novels, books])
      for (let i = 0; i < part.length; i += 1000) {
        const { error } = await db.from('yen_titles').upsert(part.slice(i, i + 1000));
        if (error) throw new Error(`Yen Press's list not saved: ${error.message}`);
      }
    out.listed = rows.length;
  }
  const { data, error } = await db.rpc('yen_titles_next', { p_limit: YEN_PAGES });
  if (error) return `skipped: ${error.message}`;
  const queue = (data ?? []) as { isbn: string; path: string }[];
  const done = new Set<string>(); // a page gives both editions, so the other one's needn't be read
  const worker = async () => {
    for (let t = queue.shift(); t && inTime() && !out.stopped; t = queue.shift()) {
      if (done.has(t.isbn)) continue;
      try {
        const page = await yenTitlePage(t.path).catch(() => undefined);
        // Some pages always fail on their side. They go to the back; many of them, and the site is down.
        if (page === undefined) {
          const { error: failErr } = await db.from('yen_titles').update({ failed_at: new Date().toISOString() }).eq('isbn', t.isbn);
          if (failErr) throw new Error(failErr.message);
          if (++out.broken >= 60 && out.broken > out.read) throw new Error('Yen Press gives no pages');
          continue;
        }
        const books = yenPage(page ?? '');
        for (const b of books) done.add(b.isbn);
        const { data: n, error: noteErr } = await db.rpc('yen_titles_note', { p_isbn: t.isbn, p_books: books });
        if (noteErr) throw new Error(noteErr.message);
        out.read++;
        out.ebooks += (n as number) ?? 0;
      } catch (e) {
        out.stopped = e instanceof Error ? e.message : String(e);
      }
    }
  };
  await Promise.all([worker(), worker(), worker()]);
  return out;
}

const ISBNDB_BULKS_PER_RUN = 3; // requests of 100 ISBNs
const ISBNDB_COVERS_MB = 100; // the most its cover files may take of the plan's 1 GB
const ISBNDB_DETAILS_MS = 30e3;

/**
 * ISBNdb's date, description and, where we have none, cover for each book in the catalogue, kept
 * apart in isbndb_books (see isbndb-details.ts). A book that isn't the volume its ISBN is saved
 * for gives nothing: only the reason is noted, as that ISBN is probably wrong. Runs in every step but 'off'.
 */
async function isbndbDetailsRun(db: Client) {
  const key = env('ISBNDB_API_KEY');
  if (!key) return 'no key yet';
  const started = Date.now();
  const out = { asked: 0, found: 0, wrong: 0, covers: 0, noCover: 0, stopped: '' };
  const { error: tidyErr } = await db.rpc('isbndb_details_tidy');
  if (tidyErr) return `skipped: ${tidyErr.message}`;
  const { data: held } = await db.from('isbndb_books').select('cover_bytes').not('cover_path', 'is', null).limit(1000);
  let bytes = ((held ?? []) as { cover_bytes: number }[]).reduce((n, r) => n + r.cover_bytes, 0);
  const { data, error } = await db.rpc('isbndb_details_next', { p_limit: ISBNDB_BULK * ISBNDB_BULKS_PER_RUN });
  if (error) return `skipped: ${error.message}`;
  const todo = (data ?? []) as {
    isbn: string;
    cover: boolean;
    sure: boolean;
    number: number;
    edition: string;
    id: string; // of its series, as are the rest
    anilist_id: number | null;
    mu_id: number | null;
    names: (string | null)[];
    publishers: MuPublisher[] | null;
  }[];
  if (!todo.length) return 'nothing left to ask';
  for (let i = 0; i < todo.length && Date.now() - started < ISBNDB_DETAILS_MS; i += ISBNDB_BULK) {
    const asked = todo.slice(i, i + ISBNDB_BULK);
    let found: Awaited<ReturnType<typeof isbndbByIsbn>>;
    try {
      found = await isbndbByIsbn(asked.map((a) => a.isbn), key);
    } catch (e) {
      out.stopped = e instanceof Error ? e.message : String(e);
      break;
    }
    const creators = await creatorsOf([...new Map(asked.map((a) => [a.id, a])).values()]);
    const doubts = new Map<string, string>();
    for (const a of asked) {
      const d = found.get(a.isbn);
      if (!d) continue;
      const names = [...new Set(a.names.filter((n): n is string => Boolean(n)))];
      const publishers = englishPublishers({ publishers: a.publishers ?? [] });
      const doubt = doubtLeft(wrongBook(d.book, a, names, { publishers, creators: creators.get(a.id) ?? null }), a.sure);
      if (!doubt) continue;
      doubts.set(a.isbn, doubt);
      found.delete(a.isbn);
    }
    const now = new Date().toISOString();
    // Saved before any picture, so a removal in between leaves no file behind.
    const { data: rows, error: saveErr } = await db
      .from('isbndb_books')
      .upsert(
        asked.map(({ isbn }) => ({
          isbn,
          release_date: found.get(isbn)?.release_date ?? null,
          date_approximate: found.get(isbn)?.date_approximate ?? false,
          description: found.get(isbn)?.description ?? null,
          doubt: doubts.get(isbn) ?? null,
          asked_at: now,
        })),
      )
      .select('isbn');
    if (saveErr) throw new Error(`ISBNdb details not saved: ${saveErr.message}`);
    if (!rows?.length) return { ...out, stopped: 'removed' };
    out.asked += asked.length;
    out.found += found.size;
    out.wrong += doubts.size;
    const queue = asked.filter((a) => a.cover);
    const worker = async () => {
      for (let a = queue.shift(); a; a = queue.shift()) {
        // Out of time: not marked as tried, so it is asked about again.
        if (Date.now() - started > ISBNDB_DETAILS_MS + 15e3) return;
        const cover = await isbndbCover(found.get(a.isbn)?.images ?? []);
        const path = cover && bytes + cover.bytes.length < ISBNDB_COVERS_MB * 1e6 ? `${a.isbn}-${Date.now().toString(36)}.${cover.ext}` : null;
        if (cover && path) {
          bytes += cover.bytes.length;
          const { error: upErr } = await db.storage
            .from('isbndb-covers')
            .upload(path, cover.bytes, { contentType: cover.type, upsert: true, cacheControl: '86400' });
          if (upErr) continue;
        }
        const { data: kept } = await db
          .from('isbndb_books')
          .update({ cover_path: path, cover_bytes: path ? cover!.bytes.length : 0, cover_tried_at: new Date().toISOString() })
          .eq('isbn', a.isbn)
          .select('isbn');
        if (path && !kept?.length) await db.storage.from('isbndb-covers').remove([path]);
        else if (path) out.covers++;
        else out.noCover++;
      }
    };
    await Promise.all([worker(), worker(), worker(), worker()]);
  }
  return out;
}

/** The first of ISBNdb's pictures that is a real cover, or null. */
async function isbndbCover(urls: string[]) {
  for (const url of urls) {
    try {
      const res = await fetch(url, { signal: AbortSignal.timeout(10000) });
      if (!res.ok) {
        await res.body?.cancel();
        continue;
      }
      const bytes = new Uint8Array(await res.arrayBuffer());
      const size = imageSize(bytes);
      if (!size || bytes.length > 3e6 || size.width < 200 || !coverShapeOk(size.width, size.height)) continue;
      if (rejectCover(url, { ...size, bytes: bytes.length })) continue;
      // Its stand-ins are small; decoding only those keeps the run light.
      if (size.width <= 300 && size.type === 'image/jpeg') {
        const img = jpeg.decode(bytes, { useTArray: true, maxResolutionInMP: 1, formatAsRGBA: true });
        if (looksMadeUp(img.data, img.width, img.height)) continue;
      }
      return { bytes, type: size.type, ext: size.type.split('/')[1].replace('jpeg', 'jpg') };
    } catch {
      // The next one.
    }
  }
  return null;
}

/** Deletes ISBNdb's cover files no book uses any more: all of them, after a removal. */
async function emptyIsbndbCoverTrash(db: Client) {
  let removed = 0;
  for (let round = 0; round < 10; round++) {
    const { data } = await db.from('isbndb_cover_trash').select('path').limit(100);
    const paths = ((data ?? []) as { path: string }[]).map((r) => r.path);
    if (!paths.length) break;
    const { error } = await db.storage.from('isbndb-covers').remove(paths);
    if (error) return `stopped: ${error.message}`;
    await db.from('isbndb_cover_trash').delete().in('path', paths);
    removed += paths.length;
  }
  return removed;
}

/**
 * One series with ISBNs that only ISBNdb gave is looked up again with the other sources, each about
 * once a week: what they find is noted as confirmed, or stored in its place (see isbndbOnly), so
 * less and less would go if ISBNdb asked us to stop. Needs no key, and does nothing without any.
 */
async function isbndbRecheck(db: Client) {
  if (Date.now() - WORKER_STARTED > LANE_START_MS) return 'no time left';
  // Its turn is noted as it is picked, so one cut off by the time limit isn't picked every run.
  const { data: id, error } = await db.rpc('isbndb_recheck_next');
  if (error) return `skipped: ${error.message}`;
  if (!id) return 'nothing to look for';
  const { data: s } = await db.from('series').select('*').eq('id', id).single();
  if (!s) return 'nothing to look for';
  const { data: titles } = await db.from('series_titles').select('title').eq('series_id', id);
  try {
    await syncEnglishVolumes(db, s as never, (titles ?? []).map((t: { title: string }) => t.title), {
      google: false,
      libraryIfEmpty: true,
      mangaUpdates: true,
      searchUntil: WORKER_STARTED + LANE_SEARCH_MS,
    });
    return s.title_display;
  } catch (e) {
    return `${s.title_display}: ${e instanceof Error ? e.message : e}`;
  }
}

/**
 * The series nobody follows that the catalog sweep most needs to look at (sweepDue), without
 * reading the whole catalogue: the ones reported, never checked or with problems (few), plus
 * the longest since a check.
 */
async function unfollowedDue(db: Client) {
  type S = Record<string, unknown> & SweepSeries & { id: string; title_display: string };
  const unfollowed = () => db.from('series').select('*, user_series(series_id)').is('user_series', null);
  const results = await Promise.all([
    unfollowed().not('health_requested_at', 'is', null).limit(20),
    unfollowed().is('health_checked_at', null).order('health_retry_after', { ascending: true, nullsFirst: true }).limit(20),
    unfollowed().neq('health_problems', '{}').order('health_checked_at', { ascending: true }).limit(50),
    unfollowed().not('health_checked_at', 'is', null).order('health_checked_at', { ascending: true }).limit(50),
  ]);
  const rows = new Map<string, S>();
  for (const { data } of results) for (const r of (data ?? []) as S[]) rows.set(r.id, r);
  return sweepDue([...rows.values()], Date.now())[0];
}

// Cover copies in Cloudflare R2 (see _shared/cover-copies.ts). Secrets: R2_ACCOUNT_ID,
// R2_ACCESS_KEY_ID, R2_SECRET_ACCESS_KEY (a token for the covers bucket only), R2_BUCKET.
const COVER_COPY_TRASH_PER_RUN = 30; // copies no volume uses any more, deleted per run

function r2() {
  const [account, id, secret, bucket] = ['R2_ACCOUNT_ID', 'R2_ACCESS_KEY_ID', 'R2_SECRET_ACCESS_KEY', 'R2_BUCKET'].map(env);
  if (!account || !id || !secret || !bucket) return null;
  const aws = new AwsClient({ accessKeyId: id, secretAccessKey: secret, service: 's3', region: 'auto' });
  const url = (key: string) => `https://${account}.r2.cloudflarestorage.com/${bucket}/${key}`;
  return {
    async put(key: string, bytes: Uint8Array, type: string) {
      const res = await aws.fetch(url(key), {
        method: 'PUT',
        body: bytes.slice(), // a copy backed by a plain ArrayBuffer, as fetch expects
        headers: { 'Content-Type': type, 'Cache-Control': 'public, max-age=2592000' },
        signal: AbortSignal.timeout(15000),
      });
      await res.body?.cancel();
      if (!res.ok) throw new Error(`R2 upload ${res.status}`);
    },
    async remove(key: string) {
      const res = await aws.fetch(url(key), { method: 'DELETE', signal: AbortSignal.timeout(15000) });
      await res.body?.cancel();
      // 404: already gone.
      if (!res.ok && res.status !== 404) throw new Error(`R2 delete ${res.status}`);
    },
  };
}

/** Deletes copies no volume uses any more (cover_copy_trash) from the bucket. */
async function emptyCoverCopyTrash(db: Client, bucket: NonNullable<ReturnType<typeof r2>>) {
  const { data } = await db.from('cover_copy_trash').select('key').order('trashed_at').limit(COVER_COPY_TRASH_PER_RUN);
  let removed = 0;
  for (const { key } of (data ?? []) as { key: string }[]) {
    try {
      await bucket.remove(key);
      await db.from('cover_copy_trash').delete().eq('key', key);
      removed++;
    } catch {
      break; // tried again next run
    }
  }
  return removed;
}

async function catalogLinks(db: Client, dry: boolean) {
  const recheckBefore = new Date(Date.now() - LANE_LINK_RECHECK_DAYS * 864e5).toISOString();
  // Cover copies: allowed only with the secrets set, the owner's switch on and under the caps.
  const bucket = r2();
  const { data: state, error: stateErr } = await db.rpc('cover_copy_state');
  const s = (state ?? {}) as { setting?: string; stored_bytes?: number; uploads_this_month?: number };
  let stored = Number(s.stored_bytes ?? 0);
  let uploads = Number(s.uploads_this_month ?? 0);
  const allowance = stateErr
    ? { allowed: false, reason: `migration not run yet (${stateErr.message})` }
    : coverCopyAllowance({ setting: s.setting ?? null, storedBytes: stored, uploadsThisMonth: uploads, configured: !!bucket });
  const copying = allowance.allowed && !!bucket;
  // Series nobody follows only (followed series' volumes are the cover copy job's), picked in
  // the database (see catalog_link_candidates). While copying (or previewing copies), volumes
  // that have a checked link but no copy yet are picked up too.
  const { data: ids, error: idsErr } = await db.rpc('catalog_link_candidates', {
    p_limit: LANE_LINKS_PER_RUN,
    p_recheck_before: recheckBefore,
    p_copy_backlog: copying || (dry && !!bucket),
  });
  if (idsErr) return `skipped: ${idsErr.message}`;
  const { data, error } = await db
    .from('volumes')
    .select('id, isbn, cover_url, cover_link, cover_copy, cover_copy_bytes, source')
    .in('id', (ids ?? []) as string[]);
  if (error) return `skipped: ${error.message}`;
  type Vol = {
    id: string;
    isbn: string;
    cover_url: string | null;
    cover_link: string | null;
    cover_copy: string | null;
    cover_copy_bytes: number | null;
    source: string;
  };
  const vols = (data ?? []) as unknown as Vol[];
  let linked = 0;
  let replaced = 0;
  let none = 0;
  let copied = 0;
  const wouldCopy: { volume: string; from: string; kb: number }[] = [];
  let copyFull = 0;
  const copyFailed: string[] = [];
  const queue = [...vols];
  const worker = async () => {
    for (let v = queue.shift(); v; v = queue.shift()) {
      const found = await findCover(v);
      if (found === 'retry') continue;
      const changed = !!found && found.url !== v.cover_link;
      // A new copy when there's none yet or the picture changed; a broken link keeps its copy.
      const wantsCopy = !!found && (changed || !v.cover_copy);
      if (dry) {
        // The preview: which pictures would be copied, whether or not copies are switched on.
        if (wantsCopy) wouldCopy.push({ volume: v.id, from: found.url, kb: Math.round(found.bytes.length / 1000) });
        continue;
      }
      const patch: Record<string, unknown> = { cover_checked_at: new Date().toISOString() };
      if (found) {
        if (changed) {
          patch.cover_link = found.url;
          if (v.cover_link) replaced++;
        }
        linked++;
        if (wantsCopy && copying && bucket) {
          if (!mayUpload(stored, uploads, found.bytes.length)) copyFull++;
          else {
            stored += found.bytes.length; // counted before the upload, so the workers share one total
            uploads++;
            const key = coverCopyKey(v.id, found.type);
            try {
              await bucket.put(key, found.bytes, found.type);
              patch.cover_copy = key;
              patch.cover_copy_bytes = found.bytes.length;
              copied++;
            } catch (e) {
              stored -= found.bytes.length;
              copyFailed.push(e instanceof Error ? e.message : String(e));
            }
          }
        }
      } else none++;
      const { error: upErr } = await db.from('volumes').update(patch).eq('id', v.id);
      if (patch.cover_copy) {
        // The old copy goes once the new one is recorded; a failed save drops the new one instead.
        const unused = upErr ? (patch.cover_copy as string) : v.cover_copy;
        const bytes = upErr ? (patch.cover_copy_bytes as number) : (v.cover_copy_bytes ?? 0);
        if (unused) await db.from('cover_copy_trash').upsert({ key: unused, bytes }, { onConflict: 'key' });
      }
    }
  };
  await Promise.all([worker(), worker(), worker()]);
  let trashed = 0;
  if (!dry && bucket) trashed = await emptyCoverCopyTrash(db, bucket);
  if (!dry && uploads > Number(s.uploads_this_month ?? 0))
    await db.rpc('cover_copy_uploaded', { p_uploads: uploads - Number(s.uploads_this_month ?? 0) });
  return {
    checked: vols.length,
    linked,
    replaced,
    noCover: none,
    copies: copying
      ? { copied, storedMB: Math.round(stored / 1e5) / 10, uploadsThisMonth: uploads, trashed,
          ...(copyFull ? { capReached: copyFull } : {}), ...(copyFailed.length ? { failed: copyFailed.slice(0, 3) } : {}) }
      : dry
        ? { status: allowance.allowed ? 'on' : `off: ${allowance.reason}`, wouldCopy }
        : `off: ${allowance.reason}`,
  };
}

const DATABASE_LIMIT_BYTES = 500e6; // Supabase free plan

/**
 * Emails the owner when cover storage nears its cap or the database nears the free plan's
 * 500 MB (see usageWarnings: once per step, 75%, 90% and 100%). Runs with the hourly covers.
 */
async function checkUsage(db: Client, dry: boolean, summary: Summary) {
  let stored = 0;
  for (let offset = 0; ; offset += 1000) {
    const { data: files, error } = await db.storage.from('covers').list('', { limit: 1000, offset });
    if (error) return void (summary.usage = `skipped: couldn't measure storage (${error.message})`);
    stored += (files ?? []).reduce((n, f) => n + ((f.metadata?.size as number | undefined) ?? 0), 0);
    if (!files || files.length < 1000) break;
  }
  const { data: dbBytes, error: sizeErr } = await db.rpc('database_size_bytes');
  const measures: UsageMeasure[] = [
    { key: 'covers', label: 'Cover storage', used: stored, limit: coverStorageLimit(env('COVERS_STORAGE_LIMIT_MB')) },
  ];
  if (!sizeErr && typeof dbBytes === 'number')
    measures.push({ key: 'database', label: 'Database', used: dbBytes, limit: DATABASE_LIMIT_BYTES });
  const { data: rows, error: rowsErr } = await db.from('usage_warnings').select('key, step');
  // Before the migration: measure, but don't email (nowhere to remember what was sent).
  if (rowsErr) return void (summary.usage = `skipped: ${rowsErr.message}`);
  const warned = Object.fromEntries(((rows ?? []) as { key: string; step: number }[]).map((r) => [r.key, r.step]));
  const { send, steps } = usageWarnings(measures, warned);
  summary.usage = {
    ...Object.fromEntries(measures.map((m) => [m.key, `${Math.round(m.used / 1e6)} of ${Math.round(m.limit / 1e6)} MB`])),
    warned: send.map((s) => `${s.key} ${s.step}%`),
  };
  if (dry) return;
  if (send.length) {
    const mail = usageEmail(send);
    const res = await emailOwner(db, mail.subject, mail.text);
    // Not remembered when the email failed, so it's tried again next hour.
    if (!res.sent) return void ((summary.usage as Record<string, unknown>).emailError = res.error);
  }
  const now = new Date().toISOString();
  await db
    .from('usage_warnings')
    .upsert(Object.entries(steps).map(([key, step]) => ({ key, step, updated_at: now })), { onConflict: 'key' });
}

/** The second home for the readers' copies: a private R2 bucket, never the public covers one. */
function backupR2() {
  const bucket = env('BACKUP_R2_BUCKET');
  const account = env('R2_ACCOUNT_ID');
  const id = env('BACKUP_R2_ACCESS_KEY_ID') || env('R2_ACCESS_KEY_ID');
  const secret = env('BACKUP_R2_SECRET_ACCESS_KEY') || env('R2_SECRET_ACCESS_KEY');
  if (!bucket || !account || !id || !secret) return null;
  if (bucket === env('R2_BUCKET')) throw new Error('BACKUP_R2_BUCKET is the public covers bucket');
  const aws = new AwsClient({ accessKeyId: id, secretAccessKey: secret, service: 's3', region: 'auto' });
  return async (method: 'GET' | 'PUT' | 'DELETE', file: string, bytes?: Uint8Array) => {
    const res = await aws.fetch(`https://${account}.r2.cloudflarestorage.com/${bucket}/${file}`, {
      method,
      body: bytes?.slice(),
      headers: bytes ? { 'Content-Type': 'application/gzip', 'Cache-Control': 'private, no-store' } : {},
      signal: AbortSignal.timeout(30000),
    });
    const body = new Uint8Array(await res.arrayBuffer());
    if (!res.ok && !(method === 'DELETE' && res.status === 404)) throw new Error(`R2 ${method} ${res.status}`);
    return body;
  };
}

type Second = NonNullable<ReturnType<typeof backupR2>>;

/** Sends a copy to Cloudflare, reads it back, and drops ones past 30 days there. */
async function saveSecond(second: Second, day: string, bytes: Uint8Array) {
  await second('PUT', backupFile(day), bytes);
  await unpackCopy(await second('GET', backupFile(day)));
  // A few days' worth, in case a day was missed; one already gone is fine.
  for (let i = 1; i <= 5; i++)
    await second('DELETE', backupFile(backupDay(Date.parse(day) - (BACKUP_KEEP_DAYS + i) * 86_400_000)));
}

/** Today's copy is saved, but not in Cloudflare yet (just set up, or it failed): sends that same file. */
async function catchUpSecond(db: Client, day: string): Promise<string> {
  let result = 'saved';
  try {
    const second = backupR2();
    if (!second) return 'not set up';
    const { data, error } = await db.storage.from(BACKUP_BUCKET).download(backupFile(day));
    if (error) throw new Error(error.message);
    await saveSecond(second, day, new Uint8Array(await data.arrayBuffer()));
  } catch (e) {
    result = e instanceof Error ? e.message : String(e);
  }
  await db.from('backup_log').update({ second_copy: result }).eq('day', day);
  return result;
}

/** Saves today's copy unless it is there, reads it back to check it, and drops ones past 30 days. */
async function backup(db: Client, dry: boolean, summary: Summary) {
  const now = Date.now();
  const day = backupDay(now);
  const { data: done } = await db.from('backup_log').select('second_copy').eq('day', day).is('error', null).maybeSingle();
  if (done) {
    summary.backup = 'already saved today';
    if (!dry && done.second_copy !== 'saved') summary.secondCopy = await catchUpSecond(db, day);
    return;
  }
  const row = { day, marks: 0, follows: 0, bytes: 0, second_copy: null as string | null, error: null as string | null };
  try {
    const { data, error } = await db.rpc('reader_backup');
    if (error) throw new Error(error.message);
    const copy = data as ReaderCopy;
    const bytes = await packCopy(copy);
    Object.assign(row, { marks: copy.user_volumes.length, follows: copy.user_series.length, bytes: bytes.length });
    if (dry) return void (summary.backup = row);
    const files = db.storage.from(BACKUP_BUCKET);
    const up = await files.upload(backupFile(day), bytes, { contentType: 'application/gzip', upsert: true });
    if (up.error) throw new Error(up.error.message);
    const back = await files.download(backupFile(day));
    if (back.error) throw new Error(back.error.message);
    const saved = await unpackCopy(new Uint8Array(await back.data.arrayBuffer()));
    if (saved.user_volumes.length !== row.marks || saved.user_series.length !== row.follows)
      throw new Error('the saved copy differs from the database');
    try {
      const second = backupR2();
      if (second) await saveSecond(second, day, bytes);
      row.second_copy = second ? 'saved' : 'not set up';
    } catch (e) {
      row.second_copy = e instanceof Error ? e.message : String(e);
    }
    const { data: list } = await files.list('', { limit: 1000 });
    const old = oldBackups((list ?? []).map((f) => f.name), now);
    if (old.length) await files.remove(old);
  } catch (e) {
    row.error = e instanceof Error ? e.message : String(e);
  }
  summary.backup = row;
  if (dry) return;
  const { error } = await db.from('backup_log').upsert({ ...row, saved_at: new Date().toISOString() }, { onConflict: 'day' });
  if (error) throw new Error(`backup log: ${error.message}`);
}

/** Emails the owner, at most once a day, when the copies stop or look wrong. */
async function checkBackup(db: Client, dry: boolean, summary: Summary) {
  const { data, error } = await db.from('backup_log').select('*').order('day', { ascending: false }).limit(10);
  // No rows yet: the first copy is taken within an hour of the job's start.
  if (error || !data?.length) return;
  const problem = backupProblem(data as BackupRow[], Date.now());
  summary.backupCheck = problem ?? 'ok';
  if (!problem || dry) return;
  const { data: last } = await db.from('usage_warnings').select('updated_at').eq('key', 'backup').maybeSingle();
  if (last && Date.now() - Date.parse(last.updated_at as string) < 86_400_000) return;
  const mail = await emailOwner(db, 'Manga Tracker: a problem with the daily backup', problem);
  if (mail.sent) await db.from('usage_warnings').upsert({ key: 'backup', step: 1, updated_at: new Date().toISOString() });
}

async function restore(db: Client, body: Record<string, unknown>, summary: Summary) {
  const day = String(body.day ?? '');
  if (!/^\d{4}-\d{2}-\d{2}$/.test(day)) throw new Error('restore needs a day, like 2027-01-15');
  let bytes: Uint8Array;
  if (body.from === 'r2') {
    const second = backupR2();
    if (!second) throw new Error('the second copy is not set up');
    bytes = await second('GET', backupFile(day));
  } else {
    const { data, error } = await db.storage.from(BACKUP_BUCKET).download(backupFile(day));
    if (error) throw new Error(`no copy for ${day}: ${error.message}`);
    bytes = new Uint8Array(await data.arrayBuffer());
  }
  const { data, error } = await db.rpc('reader_restore', {
    p_copy: await unpackCopy(bytes),
    p_email: body.email ? String(body.email) : null,
    p_add_books: body.add_books === true,
    p_apply: body.apply === true,
  });
  if (error) throw new Error(error.message);
  summary.restore = data;
}

Deno.serve(async (req) => {
  if (!env('ALERTS_SECRET') || req.headers.get('x-alerts-secret') !== env('ALERTS_SECRET')) {
    return new Response('Forbidden', { status: 403 });
  }
  const url = new URL(req.url);
  const body = req.method === 'POST' ? await req.json().catch(() => ({})) : {};
  const mode = String(url.searchParams.get('mode') ?? body.mode ?? 'all');
  const dry = url.searchParams.has('dry_run') || Boolean(body.dry_run);
  const batch = Number(url.searchParams.get('batch') ?? body.batch ?? DEFAULT_BATCH);
  const db = createClient(env('SUPABASE_URL'), env('SUPABASE_SERVICE_ROLE_KEY'), { auth: { persistSession: false } });
  const summary: Summary = { mode, dry_run: dry };
  const started = WORKER_STARTED;
  try {
    if (mode === 'test') await test(db, String(url.searchParams.get('email') ?? body.email ?? ''), summary);
    if (mode === 'accounts') await accounts(db, summary);
    if (mode === 'devices') await devices(db, String(url.searchParams.get('email') ?? body.email ?? ''), summary);
    if (mode === 'resync') {
      await resync(
        db,
        Number(url.searchParams.get('batch') ?? body.batch ?? 3),
        String(url.searchParams.get('before') ?? body.before ?? new Date().toISOString()),
        String(url.searchParams.get('after') ?? body.after ?? ''),
        summary,
      );
    }
    // The volume lists and the health check are the slow parts. Each has a run of its own ("health"
    // at :30), and stops in time; the quick steps have run by then.
    if (mode === 'refresh' || mode === 'all') await refresh(db, batch, dry, summary, started);
    if (mode === 'all' || mode === 'health') {
      if (!dry) summary.bugReports = await emailPendingBugReports(db);
      await refreshStatuses(db, dry, summary);
      await health(db, dry, summary, started);
      await refreshTitleIndex(db, dry, summary, TITLE_PAGES_PER_RUN, started + 120e3);
    }
    if (mode === 'statuses') await refreshStatuses(db, dry, summary);
    if (mode === 'titles')
      await refreshTitleIndex(
        db,
        dry,
        summary,
        Number(url.searchParams.get('batch') ?? body.batch ?? TITLE_PAGES_PER_RUN),
      );
    if (mode === 'catalog') await catalogLane(db, dry, summary);
    if (mode === 'catalog-more') summary.more = await catalogMore(db, dry);
    if (mode === 'isbndb') {
      if (!dry) summary.isbndbDetails = await isbndbDetailsRun(db).catch((e) => `failed: ${e instanceof Error ? e.message : e}`);
      summary.isbndb = await isbndbRun(db, dry);
      if (!dry) summary.isbndbRecheck = await isbndbRecheck(db);
    }
    if (mode === 'isbn-check' && !dry) {
      summary.isbnCheck = await isbnCheckRun(db);
      summary.yenPress = await yenRun(db).catch((e) => `failed: ${e instanceof Error ? e.message : e}`);
    }
    if (mode === 'catalog-links') summary.links = await catalogLinks(db, dry);
    if (mode === 'cover-index')
      await indexCovers(db, Number(url.searchParams.get('batch') ?? body.batch ?? COVER_INDEX_BATCH), dry, summary);
    // Cover copies run on their own schedule (mode "covers", every 10 minutes at :08): decoding pictures
    // uses a lot of CPU time, and inside the hourly refresh it pushed the run past the edge
    // function's CPU limit, which stopped the run before covers, cleanup and the rest.
    if (mode === 'all') await cacheCovers(db, 80, dry, summary);
    // Cleanup and the usage check once an hour (the covers run at :08), not on every 10-minute covers run.
    if (mode === 'all' || mode === 'cleanup' || (mode === 'covers' && new Date().getUTCMinutes() < 10))
      await cleanupCovers(db, dry, summary);
    if (mode === 'usage' || (mode === 'covers' && new Date().getUTCMinutes() < 10)) await checkUsage(db, dry, summary);
    if (mode === 'covers' && new Date().getUTCMinutes() < 10) await checkBackup(db, dry, summary);
    if (mode === 'backup') await backup(db, dry, summary);
    if (mode === 'restore') await restore(db, body, summary);
    if (mode === 'inspect')
      await inspect(
        db,
        String(url.searchParams.get('title') ?? body.title ?? ''),
        Number(url.searchParams.get('number') ?? body.number),
        summary,
      );
    if (mode === 'covers' && !dry) summary.isbndbCoversDeleted = await emptyIsbndbCoverTrash(db);
    if (mode === 'covers')
      await cacheCovers(
        db,
        Number(url.searchParams.get('batch') ?? body.batch ?? COVERS_BATCH),
        dry,
        summary,
        url.searchParams.has('recheck') || Boolean(body.recheck),
      );
    if (mode === 'send' || mode === 'all') await send(db, dry, summary);
    return Response.json(summary);
  } catch (e) {
    summary.error = e instanceof Error ? e.message : String(e);
    return Response.json(summary, { status: 500 });
  }
});
