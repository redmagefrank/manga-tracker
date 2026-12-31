// The release calendar: books by month and day. Pure (importing only other pure files), so it
// can be unit tested with plain Node.

import { editionLabel, isCollected } from './collection.ts';
import { normalizeTitle } from './titles.ts';
import { latestDate, yearOnly } from '../../supabase/functions/_shared/release.ts';

export type CalendarBook = {
  id: string;
  seriesId: string;
  title: string;
  /** Every name the series goes by, for searching. */
  names: string[];
  number: number;
  edition: string;
  coversFrom: number | null;
  coversTo: number | null;
  isbn: string | null;
  date: string;
  /** Only the month, or only the year, of the date is known. */
  approximate: boolean;
  /** Whether you follow its series: in your library, on your wishlist, or not at all. */
  follow: 'library' | 'wishlist' | null;
  owned: boolean;
  preordered: boolean;
};

export type CalendarFilter = 'all' | 'library' | 'wishlist' | 'first';

const DAYS = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];

/** The calendar page a book is on: "2027-03", or "2027" when only the year is known. */
export const pageOf = (b: Pick<CalendarBook, 'date' | 'approximate'>): string =>
  b.date.slice(0, yearOnly(b.date, b.approximate) ? 4 : 7);

/** Pages in order, a year's own page (books with no month yet) after its months. */
const pageOrder = (page: string) => (page.length === 4 ? `${page}-99` : page);
export const comparePages = (a: string, b: string) => pageOrder(a).localeCompare(pageOrder(b));

/**
 * The books the calendar shows: from the start of this month on, plus the ones dated only to a
 * year that isn't over. A book listed under two series shows once, under the one you follow.
 */
export function calendarBooks<B extends CalendarBook>(books: B[], today: string): B[] {
  const rank = (b: B) => (b.follow === 'library' ? 0 : b.follow === 'wishlist' ? 1 : 2);
  const seen = new Set<string>();
  return books
    .filter((b) =>
      yearOnly(b.date, b.approximate) ? latestDate(b.date, true) > today : b.date.slice(0, 7) >= today.slice(0, 7),
    )
    .sort((a, b) => rank(a) - rank(b))
    .filter((b) => {
      if (!b.isbn) return true;
      if (seen.has(b.isbn)) return false;
      seen.add(b.isbn);
      return true;
    })
    .sort(
      (a, b) =>
        comparePages(pageOf(a), pageOf(b)) ||
        a.date.localeCompare(b.date) ||
        a.title.localeCompare(b.title) ||
        a.number - b.number,
    );
}

/**
 * The next books to come out that you don't own, soonest first, for the row on My Manga. One
 * dated only to a month comes after that month's dated ones; one dated only to a year is left out.
 */
export function comingUp<B extends CalendarBook>(books: B[], today: string, limit = 10): B[] {
  const due = (b: B) => latestDate(b.date, b.approximate);
  return calendarBooks(books, today)
    .filter((b) => !b.owned && !yearOnly(b.date, b.approximate) && due(b) >= today)
    .sort((a, b) => due(a).localeCompare(due(b)))
    .slice(0, limit);
}

export function matchesFilter(b: CalendarBook, filter: CalendarFilter): boolean {
  if (filter === 'all') return true;
  return filter === 'first' ? b.number === 1 : b.follow === filter;
}

/** Books of series with a name containing the typed text. */
export function searchBooks<B extends CalendarBook>(books: B[], query: string): B[] {
  const q = normalizeTitle(query);
  return q ? books.filter((b) => b.names.some((n) => normalizeTitle(n).includes(q))) : books;
}

/** Every page with a book on it, and this month's even without one. */
export function calendarPages(books: CalendarBook[], today: string): string[] {
  return [...new Set([today.slice(0, 7), ...books.map(pageOf)])].sort(comparePages);
}

/** The page to open on: this month, or the next one with books once nothing more is dated this month. */
export function firstPage(books: CalendarBook[], today: string): string {
  const month = today.slice(0, 7);
  if (books.some((b) => pageOf(b) === month && !b.approximate && b.date >= today)) return month;
  return calendarPages(books, today).find((p) => p.length === 7 && p > month) ?? month;
}

/** The weeks of a month, Sunday first, with null for days outside it. */
export function monthWeeks(month: string): (string | null)[][] {
  const [y, m] = month.split('-').map(Number);
  const cells: (string | null)[] = Array(new Date(Date.UTC(y, m - 1, 1)).getUTCDay()).fill(null);
  const days = new Date(Date.UTC(y, m, 0)).getUTCDate();
  for (let d = 1; d <= days; d++) cells.push(`${month}-${String(d).padStart(2, '0')}`);
  while (cells.length % 7) cells.push(null);
  return Array.from({ length: cells.length / 7 }, (_, i) => cells.slice(i * 7, i * 7 + 7));
}

export type DayGroup<B> = { key: string; title: string; out: boolean; books: B[] };

/**
 * One page's books by day: today and on first, then those with no day yet, then what already
 * came out this month, newest first.
 */
export function dayGroups<B extends CalendarBook>(books: B[], today: string, monthTitle: (page: string) => string) {
  const groups = new Map<string, DayGroup<B>>();
  for (const b of books) {
    const key = b.approximate ? pageOf(b) : b.date;
    let g = groups.get(key);
    if (!g) {
      const title = !b.approximate
        ? dayTitle(b.date, today, monthTitle)
        : key.length === 4
          ? `Sometime in ${key}`
          : `${monthTitle(key)}, day not announced`;
      groups.set(key, (g = { key, title, out: !b.approximate && b.date < today, books: [] }));
    }
    g.books.push(b);
  }
  // A month's undated books go after its last day.
  const order = (g: DayGroup<B>) => (g.key.length === 10 ? g.key : g.key.length === 7 ? `${g.key}-99` : pageOrder(g.key));
  const all = [...groups.values()].sort((a, b) => order(a).localeCompare(order(b)));
  return [...all.filter((g) => !g.out), ...all.filter((g) => g.out).reverse()];
}

/** "Tuesday, January 5", or "Today, January 5". */
function dayTitle(date: string, today: string, monthTitle: (page: string) => string): string {
  const day = date === today ? 'Today' : DAYS[new Date(`${date}T00:00:00Z`).getUTCDay()];
  return `${day}, ${monthTitle(date.slice(0, 7)).split(' ')[0]} ${Number(date.slice(8))}`;
}

/** "Vol. 3", "Omnibus 2 (vols. 4–6)", "Special edition 4". */
export function bookLabel(b: Pick<CalendarBook, 'number' | 'edition' | 'coversFrom' | 'coversTo'>): string {
  if (!isCollected(b.edition)) return `Vol. ${b.number}`;
  const name = b.edition === 'special' ? 'Special edition' : (editionLabel(b.edition) ?? 'Edition');
  const holds =
    b.coversFrom != null && b.coversTo != null && b.coversTo > b.coversFrom
      ? ` (vols. ${b.coversFrom}–${b.coversTo})`
      : '';
  return `${name} ${b.number}${holds}`;
}
