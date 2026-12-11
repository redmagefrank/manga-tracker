// Physical collection logic: owned / read / missing per volume and per-series totals.
// Pure functions with no imports so they can be unit tested with plain Node.

export type VolumeInput = {
  number: number;
  edition?: string;
  /** ISO date (YYYY-MM-DD). Null or undefined means released, date unknown. */
  releaseDate?: string | null;
  owned: boolean;
  read: boolean;
  wishlist?: boolean;
  preordered?: boolean;
};

/**
 * missing-gap: released, not owned, and below the highest owned volume (a hole in the shelf).
 * missing:     released, not owned, after the highest owned volume.
 * upcoming:    not released yet.
 * owned:       owned (read or not; read is shown separately).
 */
export type VolumeState = 'owned' | 'missing-gap' | 'missing' | 'upcoming';

export type VolumeView = VolumeInput & { state: VolumeState; released: boolean };

export type SeriesTotals = {
  releasedCount: number;
  ownedCount: number;
  missingCount: number;
  gapCount: number;
  readCount: number;
  latestReleased: number | null;
  nextVolume: { number: number; releaseDate: string | null } | null;
};

export function isReleased(releaseDate: string | null | undefined, today: string): boolean {
  return !releaseDate || releaseDate <= today;
}

export function todayIso(now: Date = new Date()): string {
  const y = now.getFullYear();
  const m = String(now.getMonth() + 1).padStart(2, '0');
  const d = String(now.getDate()).padStart(2, '0');
  return `${y}-${m}-${d}`;
}

/** Only standard editions count toward totals; special editions and box sets are extras. */
function isStandard(v: VolumeInput): boolean {
  return !v.edition || v.edition === 'standard';
}

export function classifyVolumes(volumes: VolumeInput[], today: string): VolumeView[] {
  const standard = volumes.filter(isStandard);
  const highestOwned = standard.reduce((max, v) => (v.owned && v.number > max ? v.number : max), -Infinity);
  return [...volumes]
    .sort((a, b) => a.number - b.number || (a.edition ?? '').localeCompare(b.edition ?? ''))
    .map((v) => {
      const released = isReleased(v.releaseDate, today);
      let state: VolumeState;
      if (v.owned) state = 'owned';
      else if (!released) state = 'upcoming';
      else if (isStandard(v) && v.number < highestOwned) state = 'missing-gap';
      else state = 'missing';
      return { ...v, released, state };
    });
}

export function seriesTotals(volumes: VolumeInput[], today: string): SeriesTotals {
  const views = classifyVolumes(volumes.filter(isStandard), today);
  const released = views.filter((v) => v.released);
  const upcoming = views.filter((v) => !v.released);
  const next = upcoming[0];
  return {
    releasedCount: released.length,
    ownedCount: views.filter((v) => v.owned).length,
    missingCount: views.filter((v) => v.state === 'missing' || v.state === 'missing-gap').length,
    gapCount: views.filter((v) => v.state === 'missing-gap').length,
    readCount: views.filter((v) => v.read).length,
    latestReleased: released.length ? released[released.length - 1].number : null,
    nextVolume: next ? { number: next.number, releaseDate: next.releaseDate ?? null } : null,
  };
}

const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

export function formatDate(iso: string): string {
  const [y, m, d] = iso.split('-').map(Number);
  return `${MONTHS[m - 1]} ${d}, ${y}`;
}

/** "Mar 3, 2027", or "Mar 2027" when only the month is known. */
export function shortDate(iso: string, approximate = false): string {
  const [y, m] = iso.split('-').map(Number);
  return approximate ? `${MONTHS[m - 1]} ${y}` : formatDate(iso);
}

/** "Owned 12 of 15 · 3 missing · latest vol. 15 (next: vol. 16, Mar 3, 2027)" */
export function totalsLine(t: SeriesTotals): string {
  if (t.releasedCount === 0 && !t.nextVolume) return 'No volumes added yet';
  const parts = [`Owned ${t.ownedCount} of ${t.releasedCount}`];
  parts.push(t.missingCount === 0 ? 'none missing' : `${t.missingCount} missing`);
  if (t.latestReleased !== null) parts.push(`latest vol. ${t.latestReleased}`);
  let line = parts.join(' · ');
  if (t.nextVolume) {
    const when = t.nextVolume.releaseDate ? `, ${formatDate(t.nextVolume.releaseDate)}` : '';
    line += ` (next: vol. ${t.nextVolume.number}${when})`;
  }
  return line;
}

/** Parses "1-12", "1, 3, 5-7" into a sorted list of volume numbers. */
export function parseVolumeRange(input: string): number[] {
  const out = new Set<number>();
  for (const part of input.split(',')) {
    const p = part.trim();
    if (!p) continue;
    const m = p.match(/^(\d+)\s*(?:-|–|to)\s*(\d+)$/i);
    if (m) {
      const a = Number(m[1]);
      const b = Number(m[2]);
      const [lo, hi] = a <= b ? [a, b] : [b, a];
      if (hi - lo > 500) throw new Error(`Range ${p} is too large`);
      for (let n = lo; n <= hi; n++) out.add(n);
    } else if (/^\d+$/.test(p)) {
      out.add(Number(p));
    } else {
      throw new Error(`Could not read "${p}". Use numbers like 1-12 or 1, 3, 5`);
    }
  }
  return [...out].sort((a, b) => a - b);
}
