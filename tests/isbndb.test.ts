// ISBNdb: only volume numbers and ISBNs come out, from printed English books of the series.
import assert from 'node:assert/strict';
import test from 'node:test';

import {
  isbndbListings,
  isbndbMatches,
  isbndbVolumes,
  IsbndbRefused,
  type IsbndbBook,
} from '../supabase/functions/_shared/isbndb.ts';

const book = (title: string, isbn13: string, more: Partial<IsbndbBook> = {}): IsbndbBook => ({
  title,
  isbn13,
  publisher: 'Titan Manga',
  language: 'en',
  binding: 'Paperback',
  date_published: '2024-01-02',
  ...more,
});
const names = ["Darwin's Game"];

test('ISBNdb: printed volumes are matched, and ebooks, novels and other books are left out', () => {
  const listings = isbndbListings(
    [
      book("Darwin's Game Vol. 1", '9781787740006', { binding: 'Hardcover' }),
      book("Darwin's Game Vol. 1", '9781787740013'),
      book("Darwin's Game", '9781787740020', { title_long: "Darwin's Game Vol. 2" }),
      book("Darwin's Game Vol. 3", '9781787740037', { binding: 'Kindle Edition' }),
      book("Darwin's Game Vol. 4", '9781787740044', { date_published: '2027-02-01' }),
      book("Darwin's Game Vol. 5", '9781787740051', { publisher: 'Yen On' }),
      book("Darwin's Game Vol. 6", '9781787740068', { language: 'fr' }),
      book("Darwin's Game Vol. 7", '9781787740075', { publisher: 'Some Novel House' }),
      book("Darwin's Game Vol. 8", '9781787740082', { date_published: 1999 }),
      book('Another Game Vol. 9', '9781787740099'),
      book("Darwin's Game Vol. 10", '9782355927157'),
    ],
    { publishers: ['Titan Comics'], startYear: 2012, today: '2026-12-26' },
  );
  assert.deepEqual(isbndbMatches(listings, names), [
    { edition: 'standard', number: 1, isbn: '9781787740013' },
    { edition: 'standard', number: 2, isbn: '9781787740020' },
  ]);
  // Its dates and pictures are never passed on.
  assert.ok(listings.every((l) => !l.publishedDate && !l.thumbnail));
});

test('ISBNdb: an unnumbered book counts only for a series that is one book', () => {
  const listings = isbndbListings([book("Darwin's Game", '9781787740013')]);
  assert.equal(isbndbMatches(listings, names).length, 1);
  assert.equal(isbndbMatches(listings, names, { multiVolume: true }).length, 0);
});

test('ISBNdb: the second name is asked only when the first finds nothing, and a refused key stops', async () => {
  const realFetch = globalThis.fetch;
  const asked: string[] = [];
  let status = 200;
  globalThis.fetch = (async (input: string | URL | Request, init?: RequestInit) => {
    const url = new URL(String(input));
    assert.equal(new Headers(init?.headers).get('Authorization'), 'key');
    asked.push(url.searchParams.get('text') ?? '');
    if (status !== 200) return new Response('{"message":"no"}', { status });
    if (url.searchParams.get('text') !== 'Kakkou no Iinazuke') return new Response('', { status: 404 });
    return Response.json({ total: 1, data: [book('Kakkou no Iinazuke 1', '9781787740013')] });
  }) as typeof fetch;
  try {
    const both = ['A Couple of Cuckoos', 'Kakkou no Iinazuke'];
    const r = await isbndbVolumes(both, 'key', { gapMs: 0 });
    assert.deepEqual(r, { found: [{ edition: 'standard', number: 1, isbn: '9781787740013' }], books: 1, requests: 2 });
    assert.deepEqual(asked, both);
    for (status of [401, 429]) await assert.rejects(isbndbVolumes(both, 'key', { gapMs: 0 }), IsbndbRefused);
    status = 500;
    await assert.rejects(isbndbVolumes(both, 'key', { gapMs: 0 }), /ISBNdb said 500/);
  } finally {
    globalThis.fetch = realFetch;
  }
});
