// Physical collection logic: owned / read / missing per volume and per-series totals.
// Pure functions (importing only other pure files) so they can be unit tested with plain Node.

import { exactContents, lineMismatch } from './exact-contents.ts';
import {
  latestDate,
  releaseDateText,
  releaseStates,
  yearOnly,
  type ReleaseState,
} from '../../supabase/functions/_shared/release.ts';

export type VolumeInput = {
  number: number;
  edition?: string;
  /** ISO date (YYYY-MM-DD). Null or undefined: no source gives one (see release.ts). */
  releaseDate?: string | null;
  /** Only the month or the year of releaseDate is known. */
  dateApproximate?: boolean;
  owned: boolean;
  read: boolean;
  wishlist?: boolean;
  preordered?: boolean;
  /** Omnibus editions: the single volumes collected in it. */
  coversFrom?: number | null;
  coversTo?: number | null;
  /** 'manual' when entered by hand from a publisher's listing (see exact-contents). */
  source?: string | null;
};

/**
 * missing-gap: released, not owned, and below the highest owned volume (a hole in the shelf).
 * missing:     released, not owned, after the highest owned volume.
 * upcoming:    not released yet.
 * unknown:     no date, or only a month or year that isn't over, and nothing says it is out.
 * owned:       owned (read or not; read is shown separately), or collected in an owned omnibus.
 * optional:    an omnibus you don't own, when the series is tracked by single volumes.
 */
export type VolumeState = 'owned' | 'missing-gap' | 'missing' | 'upcoming' | 'unknown' | 'optional';

export type VolumeView = VolumeInput & {
  state: VolumeState;
  released: boolean;
  /** Counts toward the series totals (single volumes, or omnibuses for omnibus-only releases). */
  unit: boolean;
  /** Owned because an owned omnibus collects it. */
  viaOmnibus: boolean;
  /** The owned omnibus that collects it ("Omnibus 1"), when viaOmnibus. */
  omnibusLabel?: string;
  /** Read because the owned omnibus that collects it is marked read. */
  readViaOmnibus: boolean;
  /**
   * Not owned yet, but part of it is: you own some, not all, of the books that share it
   * ("Deluxe 2" of Hellsing Deluxe 2 and 3, which each hold part of vol. 8).
   */
  partial?: { owned: string[]; missing: string[] };
  /**
   * A collected or special edition whose volumes are all read already (as single volumes or in
   * another edition): the same story, so it isn't a second unread book.
   */
  readViaVolumes: boolean;
};

export type SeriesTotals = {
  releasedCount: number;
  ownedCount: number;
  missingCount: number;
  gapCount: number;
  readCount: number;
  /**
   * Released main-shelf volumes you own, as themselves or inside an omnibus or other collected
   * edition: what reading progress counts.
   */
  readingOwnedCount: number;
  /**
   * Of those, the ones read (marked read themselves, or inside an omnibus marked read): the
   * reading bar is ownedReadCount of readingOwnedCount.
   */
  ownedReadCount: number;
  /** Every released main-shelf volume is marked read. */
  allRead: boolean;
  /** The volume after the highest one read (or the first), when it is out and not read yet. */
  nextToRead: number | null;
  latestReleased: number | null;
  nextVolume: {
    number: number;
    releaseDate: string | null;
    /** The date in words: "Mar 3, 2027", "Mar 2027" or "2027". */
    dateText: string | null;
    /** The day to sort and filter by; null when no month is known. */
    dueDate: string | null;
  } | null;
  /** "vol." or "omnibus": what the numbers in the totals count. */
  unitLabel: 'vol.' | 'omnibus';
  /**
   * The newest volume out in the last NEW_RELEASE_DAYS days that isn't owned yet: shown as a
   * "New" badge on the series until it's bought or the days pass.
   */
  newRelease: { number: number; releaseDate: string; dateApproximate?: boolean } | null;
};

/** How long a newly released volume is flagged as new. */
export const NEW_RELEASE_DAYS = 14;

/** The date `days` before `today` (both YYYY-MM-DD). */
export function daysBefore(today: string, days: number): string {
  return new Date(Date.parse(`${today}T00:00:00Z`) - days * 86400e3).toISOString().slice(0, 10);
}

/** Whether each book is out, judged from its date and the books around it (see release.ts). */
export function volumeReleases(volumes: VolumeInput[], today: string): ReleaseState[] {
  return releaseStates(
    volumes.map((v) => ({
      number: v.number,
      edition: v.edition ?? 'standard',
      date: v.releaseDate ?? null,
      approximate: Boolean(v.dateApproximate),
      source: v.source,
      held: v.owned || v.read,
    })),
    today,
  );
}

export function todayIso(now: Date = new Date()): string {
  const y = now.getFullYear();
  const m = String(now.getMonth() + 1).padStart(2, '0');
  const d = String(now.getDate()).padStart(2, '0');
  return `${y}-${m}-${d}`;
}

/** Collected editions: omnibus, deluxe, collector's, perfect and complete editions. */
const COLLECTED = new Set(['omnibus', 'deluxe', 'collector', 'perfect', 'complete', 'special', 'black', 'allinone']);
/** Short name of an edition line, as shown on tiles: "Omnibus 2", "Deluxe 1". */
export const EDITION_LABEL: Record<string, string> = {
  omnibus: 'Omnibus',
  deluxe: 'Deluxe',
  collector: "Collector's",
  perfect: 'Perfect',
  complete: 'Complete',
  special: 'Special',
  black: 'Black Edition',
  allinone: 'All-in-One',
};
/** A line the publisher names its own way, stored as "named:" and its name ("named:Fullmetal Edition"). */
const NAMED = 'named:';
export const isCollected = (edition: string | undefined | null) =>
  Boolean(edition && (COLLECTED.has(edition) || edition.startsWith(NAMED)));
/** The short name of an edition line: "Omnibus", "Black Edition", "Fullmetal Edition". */
export function editionLabel(edition: string | undefined | null): string | undefined {
  if (!edition) return undefined;
  return EDITION_LABEL[edition] ?? (edition.startsWith(NAMED) ? edition.slice(NAMED.length) : undefined);
}
const isOmnibus = (v: VolumeInput) => isCollected(v.edition);
/** Standard single volumes. Special editions and box sets are extras. */
const isStandard = (v: VolumeInput) => !v.edition || v.edition === 'standard';

/**
 * The shelf unit of a series: single volumes, or omnibuses when the series is only
 * published as omnibuses in English (e.g. 2-in-1 editions).
 */
function unitOf(volumes: VolumeInput[]): (v: VolumeInput) => boolean {
  const lines = new Set(volumes.filter(isOmnibus).map((v) => v.edition));
  const main = lines.has('omnibus') ? 'omnibus' : [...lines][0];
  const singles = volumes.filter(isStandard).length;
  if (!singles || !main) return singles ? isStandard : (v) => v.edition === main;
  // Mostly published as collected editions (e.g. Vinland Saga's 2-in-1s, with only the newest
  // volume listed alone): the collected line is the shelf unit, not the odd single.
  const coveredByMain = volumes
    .filter((v) => v.edition === main && v.coversFrom != null)
    .reduce((n, v) => n + ((v.coversTo ?? v.coversFrom!) - v.coversFrom! + 1), 0);
  return singles * 2 < coveredByMain ? (v) => v.edition === main : isStandard;
}

/** "Deluxe 2", "Special edition": a collected book's short name. */
export function bookName(v: Pick<VolumeInput, 'edition' | 'number'>): string {
  return v.edition === 'special' ? 'Special edition' : `${editionLabel(v.edition) ?? 'Omnibus'} ${v.number}`;
}

/** "Deluxe 2 and 3", "Omnibus 1, 2 and 3": books of one line, named together. */
export function bookNames(books: Pick<VolumeInput, 'edition' | 'number'>[]): string {
  if (books.length === 1) return bookName(books[0]);
  const label = books[0].edition === 'special' ? 'Special edition' : (editionLabel(books[0].edition) ?? 'Omnibus');
  const nums = books.map((b) => String(b.number));
  return `${label} ${nums.slice(0, -1).join(', ')} and ${nums[nums.length - 1]}`;
}

type Holding = { books: VolumeInput[]; owned: boolean; partly: boolean; read: boolean };

/**
 * For each single-volume number, the books of each collected line that hold it, counting only
 * books whose volume list is exact (see exact-contents). A volume held by two books of a line
 * is owned through that line only when both are owned.
 */
function holdings(volumes: VolumeInput[]): Map<number, Holding[]> {
  const rows = volumes.map((v) => ({
    v,
    number: v.number,
    edition: v.edition ?? 'standard',
    source: v.source ?? null,
    covers_from: v.coversFrom ?? null,
    covers_to: v.coversTo ?? null,
  }));
  const exact = exactContents(rows);
  const byNumberLine = new Map<number, Map<string, VolumeInput[]>>();
  for (const r of rows) {
    if (!isOmnibus(r.v) || !exact(r)) continue;
    for (let n = r.covers_from!; n <= r.covers_to!; n++) {
      const lines = byNumberLine.get(n) ?? byNumberLine.set(n, new Map()).get(n)!;
      (lines.get(r.edition) ?? lines.set(r.edition, []).get(r.edition)!).push(r.v);
    }
  }
  const out = new Map<number, Holding[]>();
  for (const [n, lines] of byNumberLine)
    out.set(
      n,
      [...lines.values()].map((books) => {
        books.sort((a, b) => a.number - b.number);
        return {
          books,
          owned: books.every((b) => b.owned),
          partly: books.some((b) => b.owned) && !books.every((b) => b.owned),
          read: books.every((b) => b.read),
        };
      }),
    );
  return out;
}

/**
 * Volumes two books of the same line share ("vol. 8 is in Deluxe 2 and 3"), for a note on the
 * series page. Only books with exact volume lists count.
 */
export function sharedVolumes(volumes: VolumeInput[]): { number: number; edition: string; books: string }[] {
  const out: { number: number; edition: string; books: string }[] = [];
  for (const [n, hs] of holdings(volumes))
    for (const h of hs)
      if (h.books.length > 1) out.push({ number: n, edition: h.books[0].edition ?? '', books: bookNames(h.books) });
  return out.sort((a, b) => a.number - b.number);
}

/**
 * Lines of collected books whose books don't stand for the singles: their volume lists are
 * missing, worked out rather than stated, or numbered another way than the singles.
 */
export function inexactLines(volumes: VolumeInput[]): Set<string> {
  const held = new Set<string>();
  for (const hs of holdings(volumes).values()) for (const h of hs) held.add(h.books[0].edition ?? '');
  return new Set(volumes.filter((v) => isOmnibus(v) && !held.has(v.edition ?? '')).map((v) => v.edition ?? ''));
}

/**
 * Lines of collected books numbered another way than the singles: they reach past the last
 * single (Ranma ½'s 2-in-1s follow the 38 Japanese volumes, VIZ's singles stop at 36). Each maps
 * to how far the line and the singles go, for the series page to show the line as a set of its
 * own rather than as volumes it can't place.
 */
export function apartLines(volumes: VolumeInput[]): Map<string, { reach: number; lastSingle: number }> {
  const rows = volumes.map((v) => ({
    number: v.number,
    edition: v.edition ?? 'standard',
    covers_from: v.coversFrom ?? null,
    covers_to: v.coversTo ?? null,
  }));
  const out = new Map<string, { reach: number; lastSingle: number }>();
  for (const edition of new Set(rows.filter((r) => isCollected(r.edition)).map((r) => r.edition))) {
    const why = lineMismatch(rows, edition)?.match(/vol\. (\d+), past the last single \(vol\. (\d+)\)/);
    if (why) out.set(edition, { reach: Number(why[1]), lastSingle: Number(why[2]) });
  }
  return out;
}

export function classifyVolumes(volumes: VolumeInput[], today: string): VolumeView[] {
  const isUnit = unitOf(volumes);
  // Singles collected in owned books count as owned, and as read once those are read: only books
  // whose volume lists are exact, and only when every book of the line holding that volume is
  // owned (two books sharing a volume each hold only part of it).
  const held = holdings(volumes);
  const covered = new Map<number, { label: string; read: boolean }>();
  const partly = new Map<number, { owned: string[]; missing: string[] }>();
  for (const [n, hs] of held) {
    const whole = hs.filter((h) => h.owned);
    if (whole.length) {
      const pick = whole.find((h) => h.read) ?? whole[0];
      const label = pick.books[0].edition === 'special' ? 'Special edition' : bookNames(pick.books);
      covered.set(n, { label, read: pick.read });
      continue;
    }
    const part = hs.find((h) => h.partly);
    if (part)
      partly.set(n, {
        owned: part.books.filter((b) => b.owned).map(bookName),
        missing: part.books.filter((b) => !b.owned).map(bookName),
      });
  }
  // Single volumes read, themselves or inside a read edition.
  const readSingles = new Set(volumes.filter((v) => isStandard(v) && v.read).map((v) => v.number));
  for (const [n, c] of covered) if (c.read) readSingles.add(n);
  const exactBooks = new Set<VolumeInput>();
  for (const hs of held.values()) for (const h of hs) for (const b of h.books) exactBooks.add(b);
  const contentsRead = (v: VolumeInput) => {
    if (!isOmnibus(v) || v.read || !exactBooks.has(v)) return false;
    for (let n = v.coversFrom!; n <= v.coversTo!; n++) if (!readSingles.has(n)) return false;
    return true;
  };
  const ownedUnit = (v: VolumeInput) => v.owned || (isStandard(v) && covered.has(v.number));
  const highestOwned = volumes
    .filter(isUnit)
    .reduce((max, v) => (ownedUnit(v) && v.number > max ? v.number : max), -Infinity);
  const releases = volumeReleases(volumes, today);
  const releaseOf = new Map(volumes.map((v, i) => [v, releases[i]]));
  return [...volumes]
    .sort((a, b) => (a.edition ?? '').localeCompare(b.edition ?? '') || a.number - b.number)
    .map((v) => {
      const release = releaseOf.get(v)!;
      const released = release === 'released';
      const unit = isUnit(v);
      const via = isStandard(v) ? covered.get(v.number) : undefined;
      const viaOmnibus = !v.owned && Boolean(via);
      const readViaOmnibus = !v.read && Boolean(via?.read);
      let state: VolumeState;
      if (v.owned || viaOmnibus) state = 'owned';
      else if (release !== 'released') state = release;
      else if (!unit) state = 'optional';
      else if (v.number < highestOwned) state = 'missing-gap';
      else state = 'missing';
      return {
        ...v,
        released,
        state,
        unit,
        viaOmnibus,
        readViaOmnibus,
        readViaVolumes: contentsRead(v),
        ...(viaOmnibus ? { omnibusLabel: via!.label } : {}),
        ...(isStandard(v) && !v.owned && !via && partly.has(v.number) ? { partial: partly.get(v.number)! } : {}),
      };
    });
}

function nextToRead(released: { number: number; read: boolean }[]): number | null {
  const highestRead = released.reduce((max, v) => (v.read && v.number > max ? v.number : max), -Infinity);
  return released.find((v) => v.number > highestRead && !v.read)?.number ?? null;
}

/** "Read 7 of 12", "All read" or "Not started" for the owned volumes; null when none are owned. */
export function readingLine(t: SeriesTotals): string | null {
  if (!t.readingOwnedCount) return null;
  if (t.ownedReadCount === t.readingOwnedCount) return 'All read';
  if (t.ownedReadCount === 0 && t.readCount === 0) return 'Not started';
  return `Read ${t.ownedReadCount} of ${t.readingOwnedCount}`;
}

/** Read itself, inside an owned omnibus that's marked read, or (an edition) read as its volumes. */
const isRead = (v: VolumeView) => v.read || v.readViaOmnibus || v.readViaVolumes;

function nextDate({ releaseDate, dateApproximate = false }: VolumeInput) {
  if (!releaseDate) return { releaseDate: null, dateText: null, dueDate: null };
  return {
    releaseDate,
    dateText: releaseDateText(releaseDate, dateApproximate),
    dueDate: yearOnly(releaseDate, dateApproximate) ? null : latestDate(releaseDate, dateApproximate),
  };
}

export function seriesTotals(volumes: VolumeInput[], today: string): SeriesTotals {
  const views = classifyVolumes(volumes, today).filter((v) => v.unit);
  const released = views.filter((v) => v.released);
  const upcoming = views.filter((v) => !v.released);
  // A dated one says more than one whose date isn't known.
  const next = upcoming.find((v) => v.state === 'upcoming' && v.releaseDate) ?? upcoming[0];
  const omnibusUnits = views.length > 0 && isCollected(views[0].edition);
  const newSince = daysBefore(today, NEW_RELEASE_DAYS);
  const isNew = (v: VolumeView) =>
    v.releaseDate &&
    !yearOnly(v.releaseDate, Boolean(v.dateApproximate)) &&
    latestDate(v.releaseDate, Boolean(v.dateApproximate)) > newSince;
  const fresh = released.filter((v) => isNew(v) && v.state !== 'owned').pop();
  return {
    releasedCount: released.length,
    ownedCount: released.filter((v) => v.state === 'owned').length,
    missingCount: views.filter((v) => v.state === 'missing' || v.state === 'missing-gap').length,
    gapCount: views.filter((v) => v.state === 'missing-gap').length,
    readCount: views.filter(isRead).length,
    readingOwnedCount: released.filter((v) => v.state === 'owned').length,
    ownedReadCount: released.filter((v) => v.state === 'owned' && isRead(v)).length,
    allRead: released.length > 0 && released.every(isRead),
    nextToRead: nextToRead(released.map((v) => ({ number: v.number, read: isRead(v) }))),
    latestReleased: released.length ? released[released.length - 1].number : null,
    nextVolume: next ? { number: next.number, ...nextDate(next) } : null,
    // A main omnibus line that is the shelf unit is numbered like volumes ("Vol. 2").
    unitLabel: omnibusUnits && views[0].edition !== 'omnibus' ? 'omnibus' : 'vol.',
    newRelease: fresh?.releaseDate
      ? {
          number: fresh.number,
          releaseDate: fresh.releaseDate,
          ...(fresh.dateApproximate ? { dateApproximate: true } : {}),
        }
      : null,
  };
}

export const formatDate = (iso: string): string => releaseDateText(iso);

/** "Mar 3, 2027", "Mar 2027" when only the month is known, "2027" when only the year is. */
export const shortDate = releaseDateText;

/** "Owned 12 of 15 · 3 missing · latest vol. 15 (next: vol. 16, Mar 3, 2027)" */
export function totalsLine(t: SeriesTotals): string {
  if (t.releasedCount === 0 && !t.nextVolume) return 'No volumes added yet';
  const parts = [`Owned ${t.ownedCount} of ${t.releasedCount}`];
  parts.push(t.missingCount === 0 ? 'none missing' : `${t.missingCount} missing`);
  if (t.latestReleased !== null) parts.push(`latest ${t.unitLabel} ${t.latestReleased}`);
  let line = parts.join(' · ');
  if (t.nextVolume) {
    const when = t.nextVolume.dateText ? `, ${t.nextVolume.dateText}` : '';
    line += ` (next: ${t.unitLabel} ${t.nextVolume.number}${when})`;
  }
  return line;
}

/** Under a cover on My Manga: "Owned 12 of 15". What's missing is already on the cover's badge. */
export function cardLine(t: SeriesTotals): string {
  if (t.releasedCount) return `Owned ${t.ownedCount} of ${t.releasedCount}`;
  if (!t.nextVolume) return 'No volumes added yet';
  return `Next: ${t.unitLabel} ${t.nextVolume.number}${t.nextVolume.dateText ? ` · ${t.nextVolume.dateText}` : ''}`;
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

/**
 * The badge for a series you own every released volume of: "complete" when the series has
 * finished and no more English volumes are announced, otherwise "caught-up" (more to come, or
 * not known to have finished). Preorders and future volumes don't count either way.
 */
export function shelfBadge(
  status: string | null | undefined,
  t: Pick<SeriesTotals, 'ownedCount' | 'releasedCount' | 'missingCount' | 'nextVolume'>,
): 'complete' | 'caught-up' | null {
  if (t.ownedCount === 0 || t.missingCount > 0 || t.ownedCount < t.releasedCount) return null;
  return status === 'FINISHED' && !t.nextVolume ? 'complete' : 'caught-up';
}

const PUBLICATION_STATUS: Record<string, string> = {
  RELEASING: 'Ongoing',
  FINISHED: 'Finished',
  HIATUS: 'On hiatus',
  NOT_YET_RELEASED: 'Not yet released',
  CANCELLED: 'Cancelled',
};

/** AniList's publication status in words: "Ongoing", "Finished", "On hiatus"… */
export function publicationStatus(status: string | null | undefined): string | null {
  if (!status) return null;
  return PUBLICATION_STATUS[status] ?? status.charAt(0) + status.slice(1).toLowerCase();
}

/** Publication-status filter: every series, or only ongoing, finished or on-hiatus ones. */
export type StatusFilter = 'any' | 'RELEASING' | 'FINISHED' | 'HIATUS';
export const STATUS_FILTERS: { key: StatusFilter; label: string }[] = [
  { key: 'any', label: 'Any' },
  { key: 'RELEASING', label: 'Ongoing' },
  { key: 'FINISHED', label: 'Finished' },
  { key: 'HIATUS', label: 'On hiatus' },
];
export function matchesStatus(status: string | null | undefined, filter: StatusFilter): boolean {
  return filter === 'any' || status === filter;
}

/** For A to Z lists only: a leading "The" is skipped ("The Cain Saga" sorts under C). */
export function titleSortKey(title: string): string {
  return title.replace(/^the\s+/i, '');
}

/** Compares two titles for A to Z order (see titleSortKey). Never used to match titles. */
export function compareTitles(a: string, b: string): number {
  return titleSortKey(a).localeCompare(titleSortKey(b), undefined, { sensitivity: 'base' });
}

/** The section a volume is shown in on the series page: 'standard' or its edition line. */
export const sectionOf = (v: VolumeInput) => (isStandard(v) ? 'standard' : (v.edition ?? 'standard'));

/** "regular volumes", "Omnibus", "Deluxe": a section's name in a sentence. */
export function sectionName(section: string): string {
  return section === 'standard'
    ? 'regular volumes'
    : section === 'special'
      ? 'special editions'
      : (editionLabel(section) ?? 'editions');
}

export type SectionOverlap = {
  section: string;
  /** Books of that section you own, of how many. */
  owned: number;
  total: number;
  /** The single volumes both sections hold, in order. */
  volumes: number[];
};

/**
 * What "Own all" would do in one section of a series: the released books in it you don't own
 * yet, and the other sections holding some of the same volumes (only books whose volume lists
 * are exact count; see exact-contents). Books that aren't out, or may not be, aren't included.
 */
export function ownAllPlan<V extends VolumeInput>(
  volumes: V[],
  section: string,
  today: string,
): { toOwn: V[]; overlaps: SectionOverlap[] } {
  const inSection = volumes.filter((v) => sectionOf(v) === section);
  const releases = volumeReleases(volumes, today);
  const out = new Set(volumes.filter((_, i) => releases[i] === 'released'));
  const toOwn = inSection.filter((v) => !v.owned && out.has(v));
  const rows = volumes.map((v) => ({
    v,
    number: v.number,
    edition: v.edition ?? 'standard',
    source: v.source ?? null,
    covers_from: v.coversFrom ?? null,
    covers_to: v.coversTo ?? null,
  }));
  const exact = exactContents(rows);
  const heldBy = (s: string) => {
    const out = new Set<number>();
    for (const r of rows) {
      if (sectionOf(r.v) !== s) continue;
      if (s === 'standard') out.add(r.number);
      else if (exact(r)) for (let n = r.covers_from!; n <= r.covers_to!; n++) out.add(n);
    }
    return out;
  };
  const mine = heldBy(section);
  const overlaps: SectionOverlap[] = [];
  for (const other of new Set(volumes.map(sectionOf))) {
    if (other === section) continue;
    const theirs = heldBy(other);
    const shared = [...mine].filter((n) => theirs.has(n)).sort((a, b) => a - b);
    if (!shared.length) continue;
    const books = volumes.filter((v) => sectionOf(v) === other);
    overlaps.push({ section: other, owned: books.filter((v) => v.owned).length, total: books.length, volumes: shared });
  }
  return { toOwn, overlaps };
}

/** The one-line warning shown before "Own all" when other sections hold the same volumes. */
export function ownAllWarning(overlaps: SectionOverlap[]): string | null {
  if (!overlaps.length) return null;
  const names = overlaps.map((o) => (o.section === 'standard' ? 'the regular volumes' : sectionName(o.section)));
  const list = names.length > 1 ? `${names.slice(0, -1).join(', ')} and ${names[names.length - 1]}` : names[0];
  return `Some are also in ${list}.`;
}

/**
 * The warning shown before removing a series from your library or wishlist, when you own any of
 * its books: removing it clears every mark on them (the database does it, see
 * 20261234800000_library_removal_clears_marks.sql). Null when you own none of them, so removing
 * goes ahead without asking.
 */
export function removalWarning(marks: { owned: boolean; read: boolean; preordered?: boolean }[]): string | null {
  const owned = marks.filter((m) => m.owned).length;
  if (!owned) return null;
  const read = marks.filter((m) => m.read).length;
  const preordered = marks.filter((m) => m.preordered).length;
  const books = (n: number) => `${n} ${n === 1 ? 'book' : 'books'}`;
  const cleared = [`Owned on ${books(owned)}`];
  if (read) cleared.push(`Read on ${read}`);
  if (preordered) cleared.push(`Preordered on ${preordered}`);
  const list =
    cleared.length > 1 ? `${cleared.slice(0, -1).join(', ')} and ${cleared[cleared.length - 1]}` : cleared[0];
  return (
    `You own ${books(owned)} in this series. Removing it clears your marks on it: ${list}. ` +
    'If you add it back later, it starts with nothing marked.'
  );
}
