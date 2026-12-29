// ISBNdb: only volume numbers and ISBNs come out, from printed English books of the series.
import assert from 'node:assert/strict';
import test from 'node:test';

import {
  isbndbPicks,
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
    { edition: 'standard', number: 1, isbn: '9781787740006' }, // the hardcover, after the paperback
  ]);
  // Its dates and pictures are never passed on.
  assert.ok(listings.every((l) => !l.publishedDate && !l.thumbnail));
});

test('ISBNdb: an unnumbered book counts only for a series that is one book', () => {
  const listings = isbndbListings([book("Darwin's Game", '9781787740013')]);
  assert.deepEqual(isbndbMatches(listings, names), [
    { edition: 'standard', number: 1, isbn: '9781787740013', unnumbered: true },
  ]);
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

test("an ISBN only ISBNdb gave is looked for elsewhere: confirmed, replaced, or left, and never used itself", async () => {
  const { fillMissingIsbns } = await import('../supabase/functions/_shared/volume-lookup.ts');
  const row = (number: number, isbn: string | null) => ({
    id: `v${number}`, number, edition: 'standard', isbn, release_date: '2015-01-01', covers_from: null, covers_to: null, source: 'imported',
  });
  // Vol. 1 is another source's. ISBNdb gave 2 (Open Library has it too), 3 (it has another) and 4 (it has none).
  const rows = [row(1, '9781421500010'), row(2, '9781421500027'), row(3, '9781421500034'), row(4, '9781421500041')];
  const saved: unknown[] = [];
  const db = {
    from: () => ({
      select: () => ({ eq: async () => ({ data: rows, error: null }) }),
      update: (patch: Record<string, unknown>) => ({
        eq: (_: string, id: string) => ({
          eq: async (c: string, v: string) => (saved.push([id, patch.isbn, c, v]), { error: null }),
          is: async (c: string) => (saved.push([id, patch.isbn, c, null]), { error: null }),
        }),
      }),
    }),
  };
  const real = globalThis.fetch;
  const asked: string[] = [];
  globalThis.fetch = (async (input: string | URL | Request) => {
    const url = new URL(String(input));
    if (!url.hostname.includes('openlibrary')) return new Response('', { status: 404 });
    const q = url.searchParams.get('q') ?? '';
    asked.push(q);
    const n = /(\d+)$/.exec(q)?.[1];
    const isbn = n === '2' ? '9781421500027' : n === '3' ? '9781421509990' : null;
    const docs = isbn && !q.includes('isbn')
      ? [{ title: `Darwin's Game, Vol. ${n}`, isbn: [isbn], publisher: ['VIZ Media'], language: ['eng'], publish_date: ['2005'] }]
      : [];
    return new Response(JSON.stringify({ docs, numFound: docs.length }), { status: 200 });
  }) as typeof fetch;
  try {
    const confirmed: unknown[] = [];
    const theirs = new Set(['9781421500027', '9781421500034', '9781421500041']);
    await fillMissingIsbns(db as never, 's', ["Darwin's Game"], '', false, '', 4, [], undefined, undefined, theirs, confirmed as never);
    assert.deepEqual(confirmed, [{ number: 2, edition: 'standard', isbn: '9781421500027' }]);
    assert.deepEqual(saved, [['v3', '9781421509990', 'isbn', '9781421500034']]);
    assert.ok(!asked.some((q) => [...theirs].some((i) => q.includes(i))), `asked for ${asked}`);
  } finally {
    globalThis.fetch = real;
  }
});

test('ISBNdb: a print book listed after its ebook is found, and only missing volumes are filled', async () => {
  const listings = isbndbListings([
    book("Darwin's Game Vol. 1", '9781787740013'),
    book("Darwin's Game Vol. 2", '9781787740020'), // the ebook, not marked as one
    book("Darwin's Game Vol. 2", '9781787740037'),
    book("Darwin's Game Vol. 3", '9781787740044'),
    book("Darwin's Game Vol. 9", '9781787740051'),
  ]);
  const saved = [
    { number: 1, edition: 'standard', isbn: '9781787749993', release_date: null },
    { number: 2, edition: 'standard', isbn: null, release_date: null },
  ];
  const isPrint = async (isbn: string) => isbn !== '9781787740020';
  assert.deepEqual(await isbndbPicks(isbndbMatches(listings, names), saved, isPrint, 5), [
    { number: 2, edition: 'standard', isbn: '9781787740037' },
    { number: 3, edition: 'standard', isbn: '9781787740044' }, // 9 is past the 5 volumes known to be out
  ]);
});

test('ISBNdb: two printed books by the bare name are left out, as one may be the novel', async () => {
  const one = [book("Darwin's Game", '9781787740013')];
  const two = [...one, book("Darwin's Game", '9781787740020')];
  const picks = (books: IsbndbBook[], ebook = '') =>
    isbndbPicks(isbndbMatches(isbndbListings(books), names), [], async (i) => i !== ebook);
  assert.deepEqual(await picks(two), []);
  assert.deepEqual(await picks(one), [{ number: 1, edition: 'standard', isbn: '9781787740013' }]);
  assert.deepEqual(await picks(two, '9781787740020'), [{ number: 1, edition: 'standard', isbn: '9781787740013' }]);
});
