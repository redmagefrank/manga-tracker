import assert from 'node:assert/strict';
import { test } from 'node:test';

import {
  bookLabel,
  calendarBooks,
  calendarPages,
  comingUp,
  dayGroups,
  firstPage,
  matchesFilter,
  monthWeeks,
  searchBooks,
  type CalendarBook,
} from '../src/lib/calendar.ts';
import { monthName } from '../src/lib/stats.ts';

let n = 0;
const book = (date: string, over: Partial<CalendarBook> = {}): CalendarBook => ({
  id: `b${++n}`,
  seriesId: 's',
  title: 'A',
  names: ['A'],
  number: 2,
  edition: 'standard',
  coversFrom: null,
  coversTo: null,
  isbn: null,
  date,
  approximate: false,
  follow: null,
  owned: false,
  preordered: false,
  ...over,
});

test('the calendar runs from the start of this month, with year-only books on their own page', () => {
  const today = '2027-01-10';
  const books = calendarBooks(
    [
      book('2027-01-01', { approximate: true }), // only "2027"
      book('2027-03-01', { approximate: true }), // only "March 2027"
      book('2026-12-29'),
      book('2027-01-05'),
      book('2028-05-02'),
    ],
    today,
  );
  assert.deepEqual(calendarPages(books, today), ['2027-01', '2027-03', '2027', '2028-05']);
  assert.equal(books.length, 4);
  // A year that is over: its "sometime this year" books are out.
  assert.equal(calendarBooks([book('2026-01-01', { approximate: true })], '2026-12-31').length, 0);
});

test('a book listed under two series shows once, under the one you follow', () => {
  const books = calendarBooks(
    [
      book('2027-02-02', { isbn: '1', seriesId: 'other' }),
      book('2027-02-02', { isbn: '1', seriesId: 'mine', follow: 'library' }),
    ],
    '2027-01-10',
  );
  assert.deepEqual(books.map((b) => b.seriesId), ['mine']);
});

test('it opens on this month, or the next one once nothing more is dated this month', () => {
  const next = book('2027-02-02');
  assert.equal(firstPage([book('2027-01-31'), next], '2027-01-31'), '2027-01');
  assert.equal(firstPage([book('2027-01-05'), next], '2027-01-31'), '2027-02');
  assert.equal(firstPage([], '2027-01-31'), '2027-01');
});

test('weeks start on Sunday and cover the whole month', () => {
  const weeks = monthWeeks('2027-01'); // January 1, 2027 is a Friday
  assert.deepEqual(weeks[0], [null, null, null, null, null, '2027-01-01', '2027-01-02']);
  assert.ok(weeks.every((w) => w.length === 7));
  assert.equal(monthWeeks('2028-02').flat().filter(Boolean).length, 29);
});

test('days still to come first, then no day yet, then what is already out', () => {
  const groups = dayGroups(
    [
      book('2027-01-01', { approximate: false }),
      book('2027-01-05'),
      book('2027-01-12'),
      book('2027-01-26'),
      book('2027-01-31', { approximate: true }),
    ],
    '2027-01-12',
    monthName,
  );
  assert.deepEqual(
    groups.map((g) => g.title),
    ['Today, January 12', 'Tuesday, January 26', 'January 2027, day not announced', 'Tuesday, January 5', 'Friday, January 1'],
  );
  assert.deepEqual(groups.map((g) => g.out), [false, false, false, true, true]);
});

test('filters, search and labels', () => {
  const b = book('2027-02-02', { number: 1, follow: 'wishlist', names: ['Frieren', '葬送のフリーレン'] });
  assert.ok(matchesFilter(b, 'first') && matchesFilter(b, 'wishlist') && !matchesFilter(b, 'library'));
  assert.equal(searchBooks([b], 'frier').length, 1);
  assert.equal(searchBooks([b], 'naruto').length, 0);
  assert.equal(bookLabel(b), 'Vol. 1');
  assert.equal(bookLabel({ number: 2, edition: 'omnibus', coversFrom: 4, coversTo: 6 }), 'Omnibus 2 (vols. 4–6)');
  assert.equal(bookLabel({ number: 4, edition: 'special', coversFrom: 4, coversTo: 4 }), 'Special edition 4');
});

test('coming up: the next books you don\'t own, soonest first', () => {
  const list = comingUp(
    [
      book('2027-01-05', { id: 'out' }),
      book('2027-01-01', { id: 'year only', approximate: true }),
      book('2027-02-01', { id: 'february', approximate: true }),
      book('2027-02-16', { id: 'feb 16' }),
      book('2027-01-12', { id: 'owned', owned: true }),
      book('2027-01-10', { id: 'today' }),
      book('2027-03-02', { id: 'past the limit' }),
    ],
    '2027-01-10',
    3,
  );
  assert.deepEqual(list.map((b) => b.id), ['today', 'feb 16', 'february']);
});
