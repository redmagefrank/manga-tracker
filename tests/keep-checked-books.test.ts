// What the lookup may overwrite on a saved volume. The cases are from the count of Jan 2, 2027.
import assert from 'node:assert/strict';
import { test } from 'node:test';

import { betterDate, isbnGate, mayReplace } from '../supabase/functions/_shared/isbn-gate.ts';
import type { SeriesIdentity } from '../supabase/functions/_shared/book-identity.ts';

const day = (date: string | null) => ({ date, approximate: false });
const year = (y: number) => ({ date: `${y}-01-01`, approximate: true });

test('My Sketchy Roommate: a source that knows only the year keeps the exact date', () => {
  assert.equal(betterDate(day('2026-12-15'), year(2026), false), false);
  // A delay, a first date, a better one, or another book's date still comes in.
  assert.equal(betterDate(day('2026-12-15'), day('2027-01-12'), false), true);
  assert.equal(betterDate(day(null), year(2026), false), true);
  assert.equal(betterDate(year(2026), day('2026-12-15'), false), true);
  assert.equal(betterDate(year(2026), year(2027), false), true);
  assert.equal(betterDate(day('2011-07-26'), year(2015), true), true);
  assert.equal(betterDate(day('2026-12-15'), day(null), false), false);
});

test('Rave Master 4: a checked ISBN is not replaced by another printing that also passes', () => {
  assert.equal(mayReplace('confirmed', { verdict: 'confirmed', settled: true }), false);
  assert.equal(mayReplace('confirmed', { verdict: 'confirmed', settled: false }), true);
  assert.equal(mayReplace('unconfirmed', { verdict: 'confirmed', settled: false }), false);
  assert.equal(mayReplace('unconfirmed', { verdict: 'refused', settled: false }), true);
  assert.equal(mayReplace('unconfirmed', null), true);
  assert.equal(mayReplace('refused', null), false);
});

test('the gate knows which saved ISBNs a person settled', async () => {
  const row = (isbn: string, verdict: string, checked_by: string) => ({
    isbn, edition: 'standard', number: 4, verdict, checked_by, why: null, source: null, book: null, rules: 2,
  });
  const rows = [
    row('9781591822110', 'confirmed', 'person'),
    row('9781594971785', 'refused', 'person'),
    row('9781595327932', 'confirmed', 'open library'),
  ];
  const db = { from: () => ({ select: () => ({ eq: () => Promise.resolve({ data: rows }) }), upsert: () => Promise.resolve({}) }) };
  const gate = isbnGate(db as never, 's', {} as SeriesIdentity);
  await gate.check([{ isbn: '9781591822110', edition: 'standard', number: 4 }]);
  assert.deepEqual([...gate.settled], ['9781591822110']);
});
