// Milestone badges for the stats page, worked out from the collection as it is now (nothing
// extra is saved). Each track has tiers: the badge shows the highest tier reached, and the next
// tier's progress. Pure, so it can be unit tested.

import type { CollectionStats } from './stats.ts';

export type Milestone = {
  key: string;
  icon: string;
  /** "Collector", "Completionist", ... */
  title: string;
  /** What the next (or the last) tier asks for, e.g. "Own 250 volumes". */
  goal: string;
  /** Tiers reached, out of `tiers`. */
  level: number;
  tiers: number;
  value: number;
  /** The next tier's target, or null when every tier is reached. */
  next: number | null;
};

type Track = {
  key: string;
  icon: string;
  title: string;
  steps: number[];
  goal: (n: number) => string;
  value: (s: CollectionStats) => number;
};

const plural = (n: number, one: string, many: string) => `${n} ${n === 1 ? one : many}`;

export const TRACKS: Track[] = [
  {
    key: 'volumes',
    icon: '📚',
    title: 'Collector',
    steps: [10, 50, 100, 250, 500, 1000],
    goal: (n) => `Own ${n} volumes`,
    value: (s) => s.owned,
  },
  {
    key: 'series',
    icon: '🗂️',
    title: 'Curator',
    steps: [5, 10, 25, 50, 100],
    goal: (n) => `Collect ${n} series`,
    value: (s) => s.series,
  },
  {
    key: 'complete',
    icon: '🏆',
    title: 'Completist',
    steps: [1, 5, 10, 25, 50],
    goal: (n) => `Complete ${plural(n, 'finished series', 'finished series')}`,
    value: (s) => s.shelfMix.complete,
  },
  {
    key: 'read',
    icon: '📖',
    title: 'Bookworm',
    steps: [25, 100, 250, 500, 1000],
    goal: (n) => `Read ${n} volumes`,
    value: (s) => s.read,
  },
  {
    key: 'fully-read',
    icon: '✅',
    title: 'Finisher',
    steps: [1, 5, 10, 25],
    goal: (n) => `Read every volume of ${plural(n, 'series', 'series')}`,
    value: (s) => s.fullyRead,
  },
  {
    key: 'variety',
    icon: '🧭',
    title: 'Explorer',
    steps: [5, 10, 20, 30],
    goal: (n) => `Collect series in ${n} genres or themes`,
    value: (s) => s.genreVariety,
  },
  {
    key: 'long-run',
    icon: '🗻',
    title: 'Long haul',
    steps: [20, 50, 75, 100],
    goal: (n) => `Own ${n} volumes of one series`,
    value: (s) => s.longestRun,
  },
  {
    key: 'shelf',
    icon: '📏',
    title: 'Shelf space',
    steps: [1, 2, 5, 10],
    goal: (n) => `Fill ${n} m of shelf`,
    value: (s) => s.shelfMetres,
  },
];

export function milestones(stats: CollectionStats): Milestone[] {
  return TRACKS.map((t) => {
    const value = t.value(stats);
    const level = t.steps.filter((n) => value >= n).length;
    const next = level < t.steps.length ? t.steps[level] : null;
    return {
      key: t.key,
      icon: t.icon,
      title: t.title,
      goal: t.goal(next ?? t.steps[t.steps.length - 1]),
      level,
      tiers: t.steps.length,
      value,
      next,
    };
  });
}

/** Tiers reached across all tracks, and how many there are. */
export function milestoneCount(list: Milestone[]): { earned: number; total: number } {
  return list.reduce((a, m) => ({ earned: a.earned + m.level, total: a.total + m.tiers }), { earned: 0, total: 0 });
}

/** What a reached tier asked for, e.g. "Own 100 volumes", for the "new milestone" banner. */
export function tierGoal(key: string, level: number): string {
  const t = TRACKS.find((x) => x.key === key);
  return t && level > 0 ? t.goal(t.steps[Math.min(level, t.steps.length) - 1]) : '';
}

/**
 * Tracks whose tier went up since `seen` (key → tier last shown), highest jump first.
 * Nothing seen yet means a first look: nothing is new, so a whole collection doesn't
 * arrive as a pile of banners.
 */
export function newlyEarned(list: Milestone[], seen: Record<string, number> | null): Milestone[] {
  if (!seen) return [];
  return list.filter((m) => m.level > (seen[m.key] ?? 0));
}

export function levels(list: Milestone[]): Record<string, number> {
  return Object.fromEntries(list.map((m) => [m.key, m.level]));
}
