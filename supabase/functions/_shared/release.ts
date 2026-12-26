// Whether a book is out. A missing or rough date isn't proof that it is, so a book only counts
// as released when its date says so or the books around it do. Pure: shared by the app and the
// server job, so a tile, a total and an alert never disagree.

export type ReleaseBook = {
  number: number;
  edition: string;
  /** YYYY-MM-DD, or null when no source gives a date. */
  date: string | null;
  /** Only the month is known (the 1st), or only the year (January 1st). */
  approximate: boolean;
  source?: string | null;
  /** The reader owns it or has read it, so it's out (unless it is dated later: marked early). */
  held?: boolean;
};

/**
 * released: out.
 * upcoming: known not to be out yet.
 * unknown:  no date, or a rough one that may not have passed; nothing says it is out.
 */
export type ReleaseState = 'released' | 'upcoming' | 'unknown';

/** Only the year is known: sources' "2027" is stored as January 1st, marked approximate. */
export function yearOnly(date: string, approximate: boolean): boolean {
  return approximate && date.endsWith('-01-01');
}

/** The last day a date can mean: the end of its month or year when that's all that's known. */
export function latestDate(date: string, approximate: boolean): string {
  if (!approximate || !date.endsWith('-01')) return date;
  const year = Number(date.slice(0, 4));
  const month = yearOnly(date, approximate) ? 12 : Number(date.slice(5, 7));
  return new Date(Date.UTC(year, month, 0)).toISOString().slice(0, 10);
}

const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/** "Mar 3, 2027", "Mar 2027" when only the month is known, "2027" when only the year is. */
export function releaseDateText(date: string, approximate = false): string {
  const [y, m, d] = date.split('-').map(Number);
  if (yearOnly(date, approximate)) return String(y);
  return approximate ? `${MONTHS[m - 1]} ${y}` : `${MONTHS[m - 1]} ${d}, ${y}`;
}

/**
 * How long after the last dated book an undated one is taken to be out: volumes of a running
 * series come months apart, so one still undated years later is an old book with a missing date.
 */
const YEARS_AFTER_LAST_DATED = 3;

function addYears(date: string, years: number): string {
  return `${Number(date.slice(0, 4)) + years}${date.slice(4)}`;
}

/** Sources that name a book without a catalogue listing: typed in, or only a number in a run. */
const UNLISTED = new Set(['manual', 'inferred']);

/** The state of each book, given every book of the series (in the same order). */
export function releaseStates(books: ReleaseBook[], today: string): ReleaseState[] {
  const toCome = (b: ReleaseBook) => Boolean(b.date && b.date > today);
  const lines = new Map<string, ReleaseBook[]>();
  for (const b of books) lines.set(b.edition, [...(lines.get(b.edition) ?? []), b]);
  const byBook = new Map<ReleaseBook, ReleaseState>();
  for (const line of lines.values()) {
    line.sort((a, b) => a.number - b.number);
    const dated = line.filter((b) => b.date);
    // Volumes come out in order: everything up to the highest one known to be out is out too.
    const highestOut = Math.max(
      -Infinity,
      ...line
        .filter((b) => (b.held && !toCome(b)) || (b.date && latestDate(b.date, b.approximate) <= today))
        .map((b) => b.number),
    );
    for (const b of line) byBook.set(b, stateOf(b, dated, highestOut, today));
  }
  return books.map((b) => byBook.get(b)!);
}

function stateOf(b: ReleaseBook, dated: ReleaseBook[], highestOut: number, today: string): ReleaseState {
  if (b.date && b.date > today) return 'upcoming';
  if (b.held) return 'released';
  if (b.date) {
    return latestDate(b.date, b.approximate) <= today || b.number < highestOut ? 'released' : 'unknown';
  }
  if (b.number < highestOut) return 'released';
  const before = dated.filter((d) => d.number < b.number);
  if (before.some((d) => d.date! > today)) return 'upcoming';
  const last = before.at(-1);
  if (last) {
    const years = YEARS_AFTER_LAST_DATED + (b.number - last.number - 1);
    return addYears(latestDate(last.date!, last.approximate), years) <= today ? 'released' : 'unknown';
  }
  // No date anywhere below it. A list typed in by hand, or known only by number, is of books that
  // exist; a catalogue's listing can be for a book still to come.
  return !b.source || UNLISTED.has(b.source) ? 'released' : 'unknown';
}
