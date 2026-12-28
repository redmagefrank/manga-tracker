// Collection stats: totals, the unread backlog, series closest to complete and with the
// biggest gaps, and upcoming releases by month. Pure, so it can be unit tested.

import { classifyVolumes, seriesTotals, shelfBadge, type VolumeInput } from './collection.ts';
import { yearOnly } from '../../supabase/functions/_shared/release.ts';
import { AUDIENCES, GENRES, THEMES } from './genres.ts';

export type StatsSeries = {
  id: string;
  title: string;
  volumes: VolumeInput[];
  status?: string | null;
  genres?: string[] | null;
  tags?: string[] | null;
};

/** Where each series stands on the shelf; every series is in exactly one. */
export type ShelfMix = { complete: number; caughtUp: number; missing: number };
/** Publication status of the series, counted like My Manga's status filter. */
export type Publication = { ongoing: number; finished: number; hiatus: number };
export type NameCount = { name: string; count: number };
export type BigSeries = { id: string; title: string; owned: number; released: number };

/** Roughly how thick a manga volume is, for the shelf length. */
export const CM_PER_VOLUME = 1.8;

export type SeriesCount = { id: string; title: string; missing: number };
export type Upcoming = {
  id: string;
  title: string;
  number: number;
  date: string;
  approximate: boolean;
  preordered: boolean;
};

export type CollectionStats = {
  series: number;
  owned: number;
  missing: number;
  preordered: number;
  unread: number;
  /** Unread share of owned volumes, 0–100. */
  unreadPercent: number;
  /** Volumes owned as themselves (not through a separate omnibus): what unread counts against. */
  readable: number;
  /** Released volumes on the main shelves, and the share of them owned, 0–100. */
  released: number;
  /** Of those, the ones owned: a book marked owned before it's out isn't counted. */
  ownedReleased: number;
  completionPercent: number;
  shelfMix: ShelfMix;
  publication: Publication;
  /** Read share of `readable`, 0–100, and series with every released volume read. */
  readPercent: number;
  read: number;
  fullyRead: number;
  topGenres: NameCount[];
  audiences: NameCount[];
  biggest: BigSeries[];
  /** Owned volumes laid side by side, in metres. */
  shelfMetres: number;
  /** Different genres and themes across the collection. */
  genreVariety: number;
  /** Most volumes owned in one series. */
  longestRun: number;
  closest: SeriesCount[];
  biggestGaps: SeriesCount[];
  /** "2027-03" (or "2027" when only the year is known) → releases then, soonest first. */
  upcomingByMonth: { month: string; releases: Upcoming[] }[];
};

export function collectionStats(list: StatsSeries[], today: string, top = 5): CollectionStats {
  let owned = 0;
  let missing = 0;
  let preordered = 0;
  let unread = 0;
  let readable = 0;
  let released = 0;
  let ownedReleased = 0;
  let fullyRead = 0;
  const mix: ShelfMix = { complete: 0, caughtUp: 0, missing: 0 };
  const publication: Publication = { ongoing: 0, finished: 0, hiatus: 0 };
  const big: BigSeries[] = [];
  const incomplete: SeriesCount[] = [];
  const upcoming: Upcoming[] = [];
  for (const s of list) {
    const units = classifyVolumes(s.volumes, today).filter((v) => v.unit);
    const t = seriesTotals(s.volumes, today);
    for (const v of units) {
      if (v.state === 'owned') {
        owned++;
        // Volumes inside an owned omnibus count too, read once the omnibus is read.
        readable++;
        if (!v.read && !v.readViaOmnibus && !v.readViaVolumes) unread++;
      }
      if (v.state === 'upcoming' || v.state === 'unknown') {
        if (v.preordered) preordered++;
        if (v.state === 'upcoming' && v.releaseDate)
          upcoming.push({
            id: s.id,
            title: s.title,
            number: v.number,
            date: v.releaseDate,
            approximate: Boolean(v.dateApproximate),
            preordered: Boolean(v.preordered),
          });
      }
    }
    released += t.releasedCount;
    ownedReleased += t.ownedCount;
    if (t.allRead && t.readingOwnedCount > 0) fullyRead++;
    const shelf = shelfBadge(s.status, t);
    if (t.missingCount > 0 || !shelf) mix.missing++;
    else if (shelf === 'complete') mix.complete++;
    else mix.caughtUp++;
    // Separate from the shelf: a series on hiatus can still be missing volumes.
    if (s.status === 'RELEASING') publication.ongoing++;
    else if (s.status === 'FINISHED') publication.finished++;
    else if (s.status === 'HIATUS') publication.hiatus++;
    if (t.ownedCount) big.push({ id: s.id, title: s.title, owned: t.ownedCount, released: t.releasedCount });
    missing += t.missingCount;
    if (t.missingCount > 0) incomplete.push({ id: s.id, title: s.title, missing: t.missingCount });
  }
  const byTitle = (a: SeriesCount, b: SeriesCount) => a.title.localeCompare(b.title);
  const months = new Map<string, Upcoming[]>();
  for (const u of upcoming.sort((a, b) => a.date.localeCompare(b.date) || a.title.localeCompare(b.title))) {
    const m = u.date.slice(0, yearOnly(u.date, u.approximate) ? 4 : 7);
    months.set(m, [...(months.get(m) ?? []), u]);
  }
  const count = (names: string[]) =>
    names
      .map((name) => ({
        name,
        count: list.filter((s) => (s.genres ?? []).includes(name) || (s.tags ?? []).includes(name)).length,
      }))
      .filter((c) => c.count > 0)
      .sort((a, b) => b.count - a.count || a.name.localeCompare(b.name));
  const topics = count([...GENRES, ...THEMES]);
  const read = readable - unread;
  return {
    released,
    ownedReleased,
    completionPercent: released ? Math.round((ownedReleased / released) * 100) : 0,
    shelfMix: mix,
    publication,
    read,
    readPercent: readable ? Math.round((read / readable) * 100) : 0,
    fullyRead,
    topGenres: topics.slice(0, top),
    audiences: count(AUDIENCES),
    biggest: big.sort((a, b) => b.owned - a.owned || a.title.localeCompare(b.title)).slice(0, top),
    shelfMetres: Math.round((owned * CM_PER_VOLUME) / 10) / 10,
    genreVariety: topics.length,
    longestRun: big.reduce((m, b) => Math.max(m, b.owned), 0),
    series: list.length,
    owned,
    missing,
    preordered,
    unread,
    unreadPercent: readable ? Math.round((unread / readable) * 100) : 0,
    readable,
    closest: [...incomplete].sort((a, b) => a.missing - b.missing || byTitle(a, b)).slice(0, top),
    biggestGaps: [...incomplete].sort((a, b) => b.missing - a.missing || byTitle(a, b)).slice(0, top),
    upcomingByMonth: [...months].map(([month, releases]) => ({ month, releases })),
  };
}

const MONTH_NAMES = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/** "2027-03" → "March 2027" */
export function monthName(month: string): string {
  const [y, m] = month.split('-').map(Number);
  return m ? `${MONTH_NAMES[m - 1]} ${y}` : String(y);
}

/** A count with thousands separators ("21,372"). */
export function countText(n: number): string {
  return String(n).replace(/\B(?=(\d{3})+$)/g, ',');
}

/** A share as a whole percent that says 100% only when nothing is left, and 0% only when nothing is there. */
export function percentText(part: number, total: number): string {
  if (!total || !part) return '0%';
  if (part >= total) return '100%';
  return `${Math.min(99, Math.max(1, Math.round((part / total) * 100)))}%`;
}
