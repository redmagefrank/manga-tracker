// Collection stats: totals, the unread backlog, series closest to complete and with the
// biggest gaps, and upcoming releases by month. Pure, so it can be unit tested.

import { classifyVolumes, seriesTotals, type VolumeInput } from './collection.ts';

export type StatsSeries = { id: string; title: string; volumes: VolumeInput[] };

export type SeriesCount = { id: string; title: string; missing: number };
export type Upcoming = { id: string; title: string; number: number; date: string; preordered: boolean };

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
  closest: SeriesCount[];
  biggestGaps: SeriesCount[];
  /** "2027-03" → releases that month, soonest first. */
  upcomingByMonth: { month: string; releases: Upcoming[] }[];
};

export function collectionStats(list: StatsSeries[], today: string, top = 5): CollectionStats {
  let owned = 0;
  let missing = 0;
  let preordered = 0;
  let unread = 0;
  let readable = 0;
  const incomplete: SeriesCount[] = [];
  const upcoming: Upcoming[] = [];
  for (const s of list) {
    const units = classifyVolumes(s.volumes, today).filter((v) => v.unit);
    const t = seriesTotals(s.volumes, today);
    for (const v of units) {
      if (v.state === 'owned') {
        owned++;
        // Reading counts volumes owned as themselves, not through a separate omnibus.
        if (v.owned) readable++;
        if (v.owned && !v.read) unread++;
      }
      if (v.state === 'upcoming') {
        if (v.preordered) preordered++;
        if (v.releaseDate)
          upcoming.push({
            id: s.id,
            title: s.title,
            number: v.number,
            date: v.releaseDate,
            preordered: Boolean(v.preordered),
          });
      }
    }
    missing += t.missingCount;
    if (t.missingCount > 0) incomplete.push({ id: s.id, title: s.title, missing: t.missingCount });
  }
  const byTitle = (a: SeriesCount, b: SeriesCount) => a.title.localeCompare(b.title);
  const months = new Map<string, Upcoming[]>();
  for (const u of upcoming.sort((a, b) => a.date.localeCompare(b.date) || a.title.localeCompare(b.title))) {
    const m = u.date.slice(0, 7);
    months.set(m, [...(months.get(m) ?? []), u]);
  }
  return {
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
  return `${MONTH_NAMES[m - 1]} ${y}`;
}
