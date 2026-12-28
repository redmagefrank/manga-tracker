// New-volume alerts: which volumes are news for whom, and the digest email.
// Pure functions, shared by the server job and the unit tests.

import { latestDate, releaseDateText, releaseStates, yearOnly, type ReleaseState } from './release.ts';

export type AlertKind = 'announced' | 'released';

export type AlertVolume = {
  id: string;
  series_id: string;
  number: number;
  edition: string;
  release_date: string | null; // null = no source gives one (see release.ts)
  date_approximate?: boolean;
  source?: string | null;
  covers_from?: number | null;
  covers_to?: number | null;
};

export type AlertFollow = {
  user_id: string;
  series_id: string;
  alerts_enabled: boolean;
  /** When this series' alerts started; before that, existing volumes are recorded as already known. */
  alerts_baselined_at: string | null;
};

export type AlertEvent = { user_id: string; volume_id: string; kind: AlertKind; notify: boolean };

/** A release found long after the fact (an old volume newly listed) isn't news. */
const RECENT_RELEASE_DAYS = 14;

function daysBefore(iso: string, days: number): string {
  const d = new Date(`${iso}T00:00:00Z`);
  d.setUTCDate(d.getUTCDate() - days);
  return d.toISOString().slice(0, 10);
}

/** Whether each volume is out, by id. */
function volumeStates(volumes: AlertVolume[], today: string): Map<string, ReleaseState> {
  const bySeries = new Map<string, AlertVolume[]>();
  for (const v of volumes) bySeries.set(v.series_id, [...(bySeries.get(v.series_id) ?? []), v]);
  const out = new Map<string, ReleaseState>();
  for (const vols of bySeries.values()) {
    const states = releaseStates(
      vols.map((v) => ({
        number: v.number,
        edition: v.edition,
        date: v.release_date,
        approximate: Boolean(v.date_approximate),
        source: v.source,
      })),
      today,
    );
    vols.forEach((v, i) => out.set(v.id, states[i]));
  }
  return out;
}

/** Came out on or after `since`, as far as its date says; a bare year is too rough to be news. */
function releasedSince(v: AlertVolume, since: string): boolean {
  if (!v.release_date) return false;
  const approximate = Boolean(v.date_approximate);
  return !yearOnly(v.release_date, approximate) && latestDate(v.release_date, approximate) >= since;
}

export type SeenAlert = { user_id: string; volume_id: string; kind: string; notify: boolean };

/**
 * Quiet "released" records of volumes that aren't out after all (they had no date when they were
 * recorded). Left in place, they would swallow the alert on the day the volume does come out.
 */
export function mistakenReleases(seen: SeenAlert[], volumes: AlertVolume[], today: string): SeenAlert[] {
  const states = volumeStates(volumes, today);
  return seen.filter((a) => {
    const state = states.get(a.volume_id);
    return a.kind === 'released' && !a.notify && state !== undefined && state !== 'released';
  });
}

/**
 * Works out the alerts to record. `known` holds "user|volume|kind" for alerts already recorded.
 * - The first time a series is checked for a person, everything already listed is recorded as
 *   known without notifying, so adding a series never floods the inbox.
 * - After that, a newly listed upcoming volume is "announced", and a volume reaching its
 *   release date (or newly listed with a recent date) is "released".
 * - A volume that may or may not be out, or is coming without a date, isn't recorded at all, so
 *   it's still news once its date is known.
 */
export function alertEvents(
  follows: AlertFollow[],
  volumes: AlertVolume[],
  known: Set<string>,
  today: string,
): AlertEvent[] {
  const bySeries = new Map<string, AlertVolume[]>();
  for (const v of volumes) {
    const list = bySeries.get(v.series_id) ?? [];
    list.push(v);
    bySeries.set(v.series_id, list);
  }
  const recent = daysBefore(today, RECENT_RELEASE_DAYS);
  const states = volumeStates(volumes, today);
  const out: AlertEvent[] = [];
  for (const f of follows) {
    if (!f.alerts_enabled) continue;
    const baseline = !f.alerts_baselined_at;
    for (const v of bySeries.get(f.series_id) ?? []) {
      const state = states.get(v.id);
      if (state === 'unknown' || (state === 'upcoming' && !v.release_date)) continue;
      const released = state === 'released';
      const kind: AlertKind = released ? 'released' : 'announced';
      if (known.has(`${f.user_id}|${v.id}|${kind}`)) continue;
      let notify = !baseline;
      if (released && !releasedSince(v, recent)) notify = false;
      out.push({ user_id: f.user_id, volume_id: v.id, kind, notify });
    }
  }
  return out;
}

export type DigestItem = {
  kind: AlertKind;
  seriesTitle: string;
  number: number;
  edition: string;
  releaseDate: string | null;
  dateApproximate?: boolean;
  coversFrom?: number | null;
  coversTo?: number | null;
  owned?: boolean;
  preordered?: boolean;
  /** Lets a phone notification open the series it is about. */
  seriesId?: string;
  /** The omnibus line is the series' English numbering (published only as 2-in-1s etc.). */
  omnibusIsShelf?: boolean;
};

const EDITION_NAME: Record<string, string> = {
  omnibus: 'Omnibus',
  deluxe: 'Deluxe edition',
  collector: "Collector's edition",
  perfect: 'Perfect edition',
  complete: 'Complete edition',
  special: 'Special edition',
  black: 'Black Edition',
  allinone: 'All-in-One Edition',
};
/** A line stored under the publisher's own name for it ("named:Grimoire Edition"). */
const editionName = (edition: string) =>
  EDITION_NAME[edition] ?? (edition.startsWith('named:') ? edition.slice('named:'.length) : 'Edition');

export function itemLabel(i: DigestItem): string {
  if (i.edition === 'omnibus' && i.omnibusIsShelf) return `${i.seriesTitle}, Vol. ${i.number}`;
  const name =
    i.edition === 'standard'
      ? `Vol. ${i.number}`
      : `${editionName(i.edition)} ${i.number}${i.coversFrom != null ? ` (vols. ${i.coversFrom}–${i.coversTo})` : ''}`;
  return `${i.seriesTitle}, ${name}`;
}

const escapeHtml = (s: string) =>
  s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');

/** One email listing everything new: volumes out now, then newly announced ones with their dates. */
export function digestEmail(items: DigestItem[]): { subject: string; text: string; html: string } {
  const sort = (a: DigestItem, b: DigestItem) =>
    (a.releaseDate ?? '').localeCompare(b.releaseDate ?? '') ||
    a.seriesTitle.localeCompare(b.seriesTitle) ||
    a.number - b.number;
  const out = items.filter((i) => i.kind === 'released').sort(sort);
  const announced = items.filter((i) => i.kind === 'announced').sort(sort);
  const note = (i: DigestItem) => (i.owned ? ' (already on your shelf)' : i.preordered ? ' (you preordered it)' : '');
  const outLine = (i: DigestItem) =>
    `${itemLabel(i)}${i.releaseDate ? `, out ${releaseDateText(i.releaseDate, i.dateApproximate)}` : ''}${note(i)}`;
  const annLine = (i: DigestItem) =>
    `${itemLabel(i)}, coming ${i.releaseDate ? releaseDateText(i.releaseDate, i.dateApproximate) : 'soon'}${note(i)}`;

  const parts: string[] = [];
  if (out.length) parts.push(`${out.length} out now`);
  if (announced.length) parts.push(`${announced.length} announced`);
  const subject =
    items.length === 1
      ? out.length
        ? `Out now: ${itemLabel(out[0])}`
        : `Announced: ${itemLabel(announced[0])}`
      : `New manga volumes: ${parts.join(', ')}`;

  const section = (title: string, lines: string[]) =>
    lines.length ? `${title}\n${lines.map((l) => `- ${l}`).join('\n')}\n` : '';
  const text = [section('Out now', out.map(outLine)), section('Newly announced', announced.map(annLine))]
    .filter(Boolean)
    .join('\n');
  const htmlSection = (title: string, lines: string[]) =>
    lines.length
      ? `<h3 style="margin:16px 0 6px">${title}</h3><ul style="margin:0;padding-left:20px">${lines.map((l) => `<li>${escapeHtml(l)}</li>`).join('')}</ul>`
      : '';
  const html = `<div style="font-family:system-ui,sans-serif;font-size:15px;line-height:1.5">${htmlSection('Out now', out.map(outLine))}${htmlSection(
    'Newly announced',
    announced.map(annLine),
  )}<p style="color:#666;font-size:13px;margin-top:20px">From your Manga Tracker. Turn alerts off for a series on its page.</p></div>`;
  return { subject, text, html };
}

/**
 * The phone notification for a digest: the same title as the email, a short body, and the
 * screen to open when it's tapped (the series, when everything is about one series).
 */
export function pushMessage(items: DigestItem[]): { title: string; body: string; url: string } {
  const { subject } = digestEmail(items);
  const lines = items.slice(0, 3).map((i) => `${itemLabel(i)} ${i.kind === 'released' ? 'is out' : 'announced'}`);
  if (items.length > 3) lines.push(`and ${items.length - 3} more`);
  const series = new Set(items.map((i) => i.seriesId));
  const only = series.size === 1 ? [...series][0] : undefined;
  return {
    title: subject,
    body: items.length === 1 ? 'Tap to see it in your collection.' : lines.join('\n'),
    url: only ? `/series/${only}` : '/',
  };
}
