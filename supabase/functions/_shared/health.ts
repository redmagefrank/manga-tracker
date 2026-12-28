// Spots series whose volume list or covers look wrong, in words for the person. Used by the
// alert job's weekly health check (which retries first and records what's left) and tested
// on its own. The catalog sweep (completeness, healthDue) decides how often each series is
// looked at again.

import { exactContents } from './exact-contents.ts';
import { lineGaps, lineSearchName, type LineGap } from './volume-parse.ts';

export type HealthVolume = {
  number: number;
  edition: string;
  isbn: string | null;
  source: string;
  release_date: string | null;
  cover_path: string | null;
  cover_checked_at: string | null;
  /** A cover link from a catalogue, when one was found (cover_path is the stored copy). */
  cover_url?: string | null;
  /** A cover link the server checked works (series nobody follows have no stored copy). */
  cover_link?: string | null;
  /** Collected editions: the single volumes inside. */
  covers_from?: number | null;
  covers_to?: number | null;
};

export type HealthInput = {
  volumes: HealthVolume[];
  /** English volumes MangaUpdates lists, when it gives a count. */
  englishVolumes?: number | null;
  today: string;
  /** Books that came out in English only as ebooks ("omnibus:10", "standard:17"): never missing. */
  digitalOnly?: readonly string[] | null;
  /** Lines that ended at a given book ("omnibus:3"): no book past it is missing. */
  lineEnds?: readonly string[] | null;
};

/** What's wrong with a series' list, or [] when it looks fine. */
export function healthProblems({ volumes, englishVolumes, today, digitalOnly, lineEnds }: HealthInput): string[] {
  const out: string[] = [];
  const books = volumes.filter((v) => v.isbn || v.source === 'manual');
  if (!books.length) {
    // Every volume came out only as an ebook, so there's no book to find.
    if (!volumes.length && digitalOnly?.length) return out;
    out.push('No English volumes found');
    return out;
  }
  const standard = volumes.filter((v) => v.edition === 'standard');
  const highest = Math.max(0, ...standard.filter((v) => v.isbn || v.source === 'manual').map((v) => v.number));
  // Singles printed in English only inside a collected book (Air Gear 15-17 came out as one
  // 3-in-1) have no book of their own, and that's right. Only a book whose volume list is exact
  // (see exact-contents) excuses a single.
  const exact = exactContents(volumes);
  const inCollected = (n: number) => volumes.some((o) => o.isbn && exact(o) && o.covers_from! <= n && n <= o.covers_to!);
  const gaps = standard
    .filter((v) => v.number < highest && !v.isbn && v.source !== 'manual' && !inCollected(v.number))
    .map((v) => v.number)
    .sort((a, b) => a - b);
  if (gaps.length) out.push(`No book found for ${volumeList(gaps)}`);
  // Collected editions are numbered their own way, so the count is only compared for singles.
  const collected = books.some((v) => v.edition !== 'standard');
  // MangaUpdates can count ebooks and announced volumes too (Goong: 28 as ebooks, 18 printed), so
  // a line known to end earlier isn't short of them.
  if (englishVolumes && !collected && highest < printedSingles(englishVolumes, digitalOnly, lineEnds))
    out.push(`MangaUpdates lists ${englishVolumes} English volumes; books found up to vol. ${highest}`);
  // Collected books saved without the volumes they hold: owning one can't fill in the singles.
  // Checked per line of editions. Not flagged: a line of one book (a one-off printing, such as
  // a lone collector's or anniversary edition, Naruto's), or a line with more books than could
  // each hold two of these singles (Rozen Maiden's seven Collector's Editions gather a revised,
  // longer run than Tokyopop's eight volumes): neither is a set of omnibuses of these singles.
  // Nor a book checked by hand (source 'manual') and left without volumes: its publisher doesn't
  // list them and no other source was found, so it stays uncounted on purpose (Frank, Dec 21:
  // Tokyo Babylon's and Planetes' omnibuses don't say which volumes they hold).
  const noRange: number[] = [];
  if (standard.length) {
    for (const edition of new Set(volumes.filter((v) => v.edition !== 'standard').map((v) => v.edition))) {
      const line = volumes.filter((v) => v.edition === edition);
      const missing = line.filter((v) => v.covers_from == null && v.source !== 'manual');
      if (!missing.length || line.length < 2 || line.length * 2 > standard.length) continue;
      noRange.push(...missing.map((v) => v.number));
    }
    noRange.sort((a, b) => a - b);
  }
  // Books missing from the middle of a collected line (omnibus, Deluxe, Collector's, named
  // lines): only numbers below its highest book that exists or is announced (missingLineBooks).
  const missingBooks = new Map<string, number[]>();
  for (const g of missingLineBooks(volumes, today, digitalOnly ?? [], lineEnds ?? []).filter((g) => !g.hasIsbn))
    missingBooks.set(g.edition, [...(missingBooks.get(g.edition) ?? []), g.number]);
  for (const [edition, numbers] of missingBooks) {
    // Named by book, not by single: "Deluxe Edition 4–7" (Monster Musume's books 4–7 would hold
    // vols. 10–21; "vol. 4–7" read as the singles inside Deluxe 2 and 3).
    const name = edition === 'omnibus' ? 'omnibus' : lineSearchName(edition);
    out.push(`Missing ${name} books for ${name} ${bookList(numbers.sort((a, b) => a - b))}`);
  }
  if (noRange.length) out.push(`Not known which volumes are inside the collected books, for ${volumeList(noRange)}`);
  // A single whose ISBN comes from another publisher than the volumes on both sides of it, when
  // those two agree: most likely another book's or edition's number (a box set, a library
  // rebind, a different printing), which gives a real-looking but wrong cover. A change of
  // publisher part for a run of volumes (VIZ moved from 1-59116 to 1-4215) isn't flagged, and
  // ISBNs set by hand are trusted.
  const withIsbn = standard.filter((v) => v.isbn).sort((a, b) => a.number - b.number);
  const prefix = (isbn: string) => isbn.replace(/[^\dX]/gi, '').slice(0, 7);
  const oddPublisher = withIsbn
    .filter((v, i) => {
      const before = withIsbn[i - 1];
      const after = withIsbn[i + 1];
      if (!before || !after || v.source === 'manual') return false;
      const p = prefix(v.isbn!);
      return prefix(before.isbn!) === prefix(after.isbn!) && p !== prefix(before.isbn!);
    })
    .map((v) => v.number);
  if (oddPublisher.length)
    out.push(`ISBN from a different publisher than the volumes around it, for ${volumeList(oddPublisher)}`);
  // One ISBN on two singles, or on a single and the collected book that holds it: at least one is
  // another book's. The lookup settles most of these itself (see settleRepeatedIsbns).
  const collectedIsbns = new Set(
    volumes.filter((v) => v.edition !== 'standard' && v.covers_from != null && v.covers_to! > v.covers_from).map((v) => v.isbn),
  );
  const repeatedIsbn = withIsbn
    .filter((v) => collectedIsbns.has(v.isbn) || withIsbn.some((o) => o !== v && o.isbn === v.isbn))
    .map((v) => v.number);
  if (repeatedIsbn.length) out.push(`Same ISBN saved on more than one book, for ${volumeList(repeatedIsbn)}`);
  // Released books the cover search has looked at and found nothing for.
  const noCover = volumes
    .filter((v) => v.isbn && !v.cover_path && !v.cover_link && v.cover_checked_at && (!v.release_date || v.release_date <= today))
    .map((v) => v.number)
    .sort((a, b) => a - b);
  if (noCover.length) out.push(`No cover found for ${volumeList(noCover)}`);
  return out;
}

/**
 * Problems the app shows as soon as a series is opened, without waiting for the weekly check:
 * volumes listed but not one book (ISBN) found for any of them, as for Barrage, which looked
 * finished with a lone vol. 1 and no cover.
 */
export function immediateProblems(volumes: Pick<HealthVolume, 'isbn' | 'source'>[]): string[] {
  return volumes.length && !volumes.some((v) => v.isbn || v.source === 'manual') ? ['No English volumes found'] : [];
}

/**
 * The books a collected line is missing (see lineGaps), going only by books that exist or are
 * announced: a number below the line's highest known book with no book of its own. Nothing is
 * guessed past that book, whether the line looks finished or still running (Frank, Dec 21):
 * Monster Musume Deluxe 3 (due June 2027) is the last known, so Deluxe 4–7 aren't missing, and
 * neither is a line that stopped (Slime's omnibus 3, Negima!'s 9 in print).
 */
export function missingLineBooks(
  volumes: HealthVolume[],
  today: string,
  digitalOnly: readonly string[] = [],
  lineEnds: readonly string[] = [],
): LineGap[] {
  const highest = new Map<string, number>();
  for (const v of volumes)
    if (v.edition !== 'standard' && (v.isbn || v.source === 'manual'))
      highest.set(v.edition, Math.max(highest.get(v.edition) ?? 0, v.number));
  return lineGaps(shelf(volumes), today, digitalOnly, lineEnds).filter(
    (g) => fullBook(g) && g.number < (highest.get(g.edition) ?? 0),
  );
}

/** The last printed single, for a series whose singles are known to have ended ("standard:18"). */
function singlesEnd(lineEnds?: readonly string[] | null): number {
  const end = lineEnds?.find((e) => e.startsWith('standard:'));
  return end ? Number(end.slice('standard:'.length)) : Infinity;
}

/** The last single there should be in print, of `count` in English: not an ebook-only one at the end. */
function printedSingles(count: number, digitalOnly?: readonly string[] | null, lineEnds?: readonly string[] | null) {
  let last = Math.min(count, singlesEnd(lineEnds));
  while (last > 0 && digitalOnly?.includes(`standard:${last}`)) last--;
  return last;
}

/** [1,2,3,5] → "1–3, 5": books of a collected line, which aren't singles. */
const bookList = (numbers: number[]) => volumeList(numbers).replace(/^vol\. /, '');

/** A book of an irregular line, or a full (not the final, partial) book of a regular one. */
const fullBook = (g: LineGap) => !g.size || g.to! - g.from! + 1 === g.size;

const shelf = (volumes: HealthVolume[]) =>
  volumes.map((v) => ({ ...v, covers_from: v.covers_from ?? null, covers_to: v.covers_to ?? null }));

/** [1,2,3,5] → "vol. 1–3, 5" */
export function volumeList(numbers: number[]): string {
  const parts: string[] = [];
  for (let i = 0; i < numbers.length; i++) {
    let j = i;
    while (j + 1 < numbers.length && numbers[j + 1] === numbers[j] + 1) j++;
    parts.push(j > i ? `${numbers[i]}–${numbers[j]}` : String(numbers[i]));
    i = j;
  }
  return `vol. ${parts.slice(0, 6).join(', ')}${parts.length > 6 ? '…' : ''}`;
}

/**
 * The stored problems that the series' volumes still show now. Used when the app loads a
 * series, so a warning goes away as soon as its cause is fixed, not at the next weekly check.
 * Never adds a problem the check didn't report.
 */
export function stillProblems(stored: string[], input: HealthInput): string[] {
  if (!stored.length) return stored;
  const now = healthProblems(input);
  const kind = (p: string) => p.replace(/ for .*$/, '');
  const highest = Math.max(
    0,
    ...input.volumes.filter((v) => v.edition === 'standard' && (v.isbn || v.source === 'manual')).map((v) => v.number),
  );
  return stored.flatMap((p) => {
    const count = p.match(/^MangaUpdates lists (\d+)/);
    if (count) return highest < printedSingles(Number(count[1]), input.digitalOnly, input.lineEnds) ? [p] : [];
    const fresh = now.find((n) => kind(n) === kind(p));
    return fresh ? [fresh] : [];
  });
}

export type Completeness = {
  /** 0–100: half for books found, half for covers found, over the books there should be. */
  score: number;
  /** Released books there should be: singles up to the highest found, plus collected books. */
  expected: number;
  books: number;
  covers: number;
};

/**
 * How complete a series' list is, for the catalog sweep: every released single up to the
 * highest found and every known collected book should have a book (ISBN) and a cover.
 * Missing books a collected line should have (see lineGaps) count as expected but not found.
 */
export function completeness(
  volumes: HealthVolume[],
  today: string,
  digitalOnly: readonly string[] = [],
  lineEnds: readonly string[] = [],
): Completeness {
  const isBook = (v: HealthVolume) => Boolean(v.isbn) || v.source === 'manual';
  const released = (v: HealthVolume) => !v.release_date || v.release_date <= today;
  const standard = volumes.filter((v) => v.edition === 'standard');
  const highest = Math.max(0, ...standard.filter(isBook).map((v) => v.number));
  const exact = exactContents(volumes);
  const inCollected = (n: number) => volumes.some((o) => o.isbn && exact(o) && o.covers_from! <= n && n <= o.covers_to!);
  const wanted = [
    ...standard.filter((v) => v.number <= highest && released(v) && (isBook(v) || !inCollected(v.number))),
    ...volumes.filter((v) => v.edition !== 'standard' && released(v)),
  ];
  const missingOmnibus = missingLineBooks(volumes, today, digitalOnly, lineEnds).filter((g) => !g.hasRow).length;
  const expected = wanted.length + missingOmnibus;
  if (!expected) return { score: 0, expected: 0, books: 0, covers: 0 };
  const books = wanted.filter(isBook).length;
  const covers = wanted.filter((v) => isBook(v) && (v.cover_path || v.cover_link || v.cover_url)).length;
  return { score: Math.floor((50 * (books + covers)) / expected), expected, books, covers };
}

export type SweepSeries = {
  status?: string | null;
  health_problems?: string[] | null;
  health_checked_at?: string | null;
  health_requested_at?: string | null;
  /** Checks in a row that still found something wrong. */
  health_misses?: number | null;
  /** A catalogue was down at the last check: not checked again before this time. */
  health_retry_after?: string | null;
  /** Its books changed since its problems were worked out (set by the database). */
  health_stale?: boolean | null;
};

/** Hours a series waits after a check that a catalogue outage cut short. */
export const SWEEP_RETRY_HOURS = 6;

/** Checks in a row a series gets daily before it is left for a person and checked weekly. */
export const SWEEP_DAILY_TRIES = 3;

/**
 * How many days until a series is looked at again by the catalog sweep: daily while it has
 * gaps (until SWEEP_DAILY_TRIES checks in a row fail, then weekly), weekly while it's still
 * coming out, monthly once it's finished and complete. Never checked, or reported: now.
 */
export function sweepEveryDays(s: SweepSeries): number {
  if (s.health_requested_at || !s.health_checked_at) return 0;
  if (s.health_problems?.length) return (s.health_misses ?? 0) < SWEEP_DAILY_TRIES ? 1 : 7;
  return s.status === 'FINISHED' || s.status === 'CANCELLED' ? 30 : 7;
}

/** The series due a check now, most urgent first: reported, never checked, with gaps, then most
 * overdue. */
export function sweepDue<T extends SweepSeries>(series: T[], now: number): T[] {
  const overdue = (s: T) =>
    s.health_checked_at ? now - Date.parse(s.health_checked_at) - sweepEveryDays(s) * 864e5 : 1e15;
  return series
    // Cut short by an outage: waits its turn, so it doesn't take a place every hour.
    .filter((s) => !s.health_retry_after || Date.parse(s.health_retry_after) <= now)
    .filter((s) => sweepEveryDays(s) === 0 || overdue(s) >= 0)
    .sort(
      (a, b) =>
        Number(Boolean(b.health_requested_at)) - Number(Boolean(a.health_requested_at)) ||
        Number(!b.health_checked_at) - Number(!a.health_checked_at) ||
        Number(Boolean(b.health_problems?.length)) - Number(Boolean(a.health_problems?.length)) ||
        overdue(b) - overdue(a),
    );
}

/** Whether a person needs to look: the sweep's daily tries ran out with problems left. */
export function needsPerson(s: SweepSeries): boolean {
  return Boolean(s.health_problems?.length) && (s.health_misses ?? 0) >= SWEEP_DAILY_TRIES;
}

/**
 * The series whose volume list was read again after their last health check, so Needs
 * attention shows problems from an older list: oldest list check first.
 */
export function staleHealth<T extends SweepSeries & { volumes_synced_at?: string | null }>(
  series: T[],
  since: number,
  now = Date.now(),
): T[] {
  return series
    .filter(
      (s) =>
        s.volumes_synced_at &&
        Date.parse(s.volumes_synced_at) >= since &&
        // Waiting out an outage: the health check looks it up again then.
        (!s.health_retry_after || Date.parse(s.health_retry_after) <= now) &&
        (!s.health_checked_at || Date.parse(s.health_checked_at) < Date.parse(s.volumes_synced_at)),
    )
    .sort((a, b) => (a.health_checked_at ?? '').localeCompare(b.health_checked_at ?? ''));
}

/** The books of a line that two series share, in words: "vol. 2", "vol. 1–4, Omnibus 1". */
export function sharedBookList(books: { edition: string; number: number }[]): string {
  return [...new Set(books.map((b) => b.edition))]
    .sort((a, b) => Number(b === 'standard') - Number(a === 'standard') || a.localeCompare(b))
    .map((edition) => {
      const numbers = books.filter((b) => b.edition === edition).map((b) => b.number).sort((a, b) => a - b);
      return edition === 'standard' ? volumeList(numbers) : `${lineSearchName(edition)} ${bookList(numbers)}`;
    })
    .join(', ');
}

/** The English volume count an earlier check read from MangaUpdates, from its problem line. */
export function savedEnglishCount(problems: string[] | null | undefined): number | null {
  for (const p of problems ?? []) {
    const m = /^MangaUpdates lists (\d+) English volumes/.exec(p);
    if (m) return Number(m[1]);
  }
  return null;
}
