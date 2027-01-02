// Only a printed book's ISBN is ever saved. The cover sites tell an ebook's from a print one: they
// have a picture for the print book and none for the ebook (see printVerdict).

import assert from 'node:assert/strict';
import { afterEach, test } from 'node:test';

import { healthProblems, stillProblems } from '../supabase/functions/_shared/health.ts';
import { ownBooksOnly, printIsbnsOnly, printVerdict } from '../supabase/functions/_shared/volume-lookup.ts';
import type { IsbnGate } from '../supabase/functions/_shared/isbn-gate.ts';
import type { ParsedVolume } from '../supabase/functions/_shared/volume-parse.ts';

const realFetch = globalThis.fetch;
afterEach(() => {
  globalThis.fetch = realFetch;
});

/** A picture of this size, as far as its header says. */
function png(width: number, height: number): Response {
  const b = new Uint8Array(32);
  b.set([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);
  new DataView(b.buffer).setUint32(16, width);
  new DataView(b.buffer).setUint32(20, height);
  return new Response(b);
}

/** Cover sites that have the books in `prh` and `amazon` only, and stand-ins for the rest. */
function covers(have: { prh?: string[]; amazon?: string[]; down?: 'prh' | 'amazon' }) {
  const seen: string[] = [];
  globalThis.fetch = (async (input: string | URL) => {
    const url = new URL(String(input));
    seen.push(url.href);
    const prh = url.host === 'images.penguinrandomhouse.com';
    if (have.down === (prh ? 'prh' : 'amazon')) return new Response('busy', { status: 503 });
    const book = url.pathname.split('/').pop()!;
    if (prh) return have.prh?.includes(book) ? png(300, 450) : png(297, 449);
    return have.amazon?.includes(book.slice(0, 10)) ? png(330, 500) : png(1, 1);
  }) as typeof fetch;
  return seen;
}

const inDays = (n: number) => new Date(Date.now() + n * 864e5).toISOString().slice(0, 10);

test('print or ebook: told by the covers', async () => {
  covers({ prh: ['9781975346485', '9798888774144'], amazon: ['1421584018'] });
  assert.equal(await printVerdict('9781975346485', '2022-11-22'), 'print'); // No Longer Heroine 1
  assert.equal(await printVerdict('9781975346492', '2022-11-22'), 'ebook'); // its ebook, next door
  // 979-8 books, which Amazon has no ISBN-10 for (Blue Lock 28: the paperback, then the ebook).
  assert.equal(await printVerdict('9798888774144', '2025-06-10'), 'print');
  assert.equal(await printVerdict('9798894781549', '2025-06-10'), 'ebook');
  assert.equal(await printVerdict('9781421584010', '2015-05-05'), 'print'); // only Amazon has it
});

test('print or ebook: an undated ebook, or one given the paperback\'s old date, is still caught', async () => {
  covers({});
  assert.equal(await printVerdict('9781974704125', null), 'ebook'); // Queen's Quality 4
  assert.equal(await printVerdict('9781975333737', '2010-04-20'), 'ebook'); // Cirque Du Freak 5
});

test('print or ebook: books no picture says anything about are kept', async () => {
  const seen = covers({});
  assert.equal(await printVerdict('9798888779999', inDays(90)), 'print'); // not out yet
  assert.equal(await printVerdict('9781974799992', inDays(-20)), 'print'); // just out
  assert.equal(await printVerdict('9781591827115', '2004-01-01'), 'print'); // Tokyopop, long gone
  assert.deepEqual(seen, []);
});

test('print or ebook: a block that never holds print needs no asking', async () => {
  const seen = covers({});
  assert.equal(await printVerdict('9781642125153', '2018-10-16'), 'ebook');
  assert.deepEqual(seen, []);
});

test('print or ebook: a cover site that is down settles nothing, unless the other has the book', async () => {
  covers({ down: 'prh', amazon: ['1975346483'] });
  assert.equal(await printVerdict('9781975346485', '2022-11-22'), 'print');
  assert.equal(await printVerdict('9781975346492', '2022-11-22'), 'unsure');
  covers({ down: 'amazon' });
  assert.equal(await printVerdict('9781975346492', '2022-11-22'), 'unsure');
});

test('saving: only clearly printed ISBNs go in, and saved ones are not asked about again', async () => {
  const book = (number: number, isbn: string): ParsedVolume => ({
    number,
    isbn,
    releaseDate: '2022-01-01',
    approximateDate: true,
    coverUrl: `https://example.com/${isbn}.jpg`,
    inferred: false,
  });
  const seen = covers({ prh: ['9781975346485'] });
  const out = await printIsbnsOnly(
    [book(1, '9781975346485'), book(2, '9781975346515'), book(3, '9781975346539')],
    new Map([[3, '9781975346539']]),
  );
  assert.deepEqual(
    out.map((v) => [v.number, v.isbn, Boolean(v.coverUrl)]),
    [
      [1, '9781975346485', true],
      [2, null, false],
      [3, '9781975346539', true],
    ],
  );
  assert.ok(!seen.some((u) => u.includes('9781975346539')));
});

test('needs attention: volumes that came out only as ebooks are not missing', () => {
  const book = (number: number) => ({
    number,
    edition: 'standard',
    isbn: `97816472923${number}0`,
    source: 'imported',
    release_date: '2022-01-01',
    cover_path: 'x',
    cover_checked_at: null,
  });
  const today = '2026-12-26';
  // Every volume was an ebook (My Home Hero): nothing to find. With none listed, it still says so.
  assert.deepEqual(healthProblems({ volumes: [], today, digitalOnly: ['standard:1'] }), []);
  assert.deepEqual(healthProblems({ volumes: [], today }), ['No English volumes found']);
  // MangaUpdates counts 5, and 4-5 are ebooks (Medaka Kuroiwa 17-24). A print one past them still counts.
  const series = { volumes: [1, 2, 3].map(book), today, englishVolumes: 5 };
  const short = ['MangaUpdates lists 5 English volumes; books found up to vol. 3'];
  assert.deepEqual(healthProblems(series), short);
  assert.deepEqual(healthProblems({ ...series, digitalOnly: ['standard:4', 'standard:5'] }), []);
  assert.deepEqual(healthProblems({ ...series, digitalOnly: ['standard:4'] }), short);
  assert.deepEqual(stillProblems(short, { ...series, digitalOnly: ['standard:4', 'standard:5'] }), []);
});

test('Rave Master 35: a Tokyopop book announced but never printed is not saved', async () => {
  const book = (number: number, isbn: string): ParsedVolume => ({
    number, isbn, releaseDate: '2009-01-01', approximateDate: true, coverUrl: null, inferred: false,
  });
  covers({ amazon: ['142781676X'] });
  assert.equal(await printVerdict('9781427801616', '2009-01-01'), 'unsure');
  assert.equal(await printVerdict('9781427816764', '2011-01-01'), 'print'); // has a picture
  const found = [book(3, '9781427816764'), book(4, '9781427801616')];
  assert.deepEqual((await printIsbnsOnly(found)).map((v) => v.number), [3]); // no volume 4 either
  // One that is listed already, or has real volumes after it, only goes without the ISBN.
  assert.deepEqual((await printIsbnsOnly(found, new Map([[4, null]]))).map((v) => v.isbn), ['9781427816764', null]);
});

test("InuYasha VIZBIG 1: a library's rebound copy doesn't replace the normal book", async () => {
  const [normal, rebound] = ['9781421532806', '9781451714333'];
  const gate = (saved: 'confirmed' | 'refused'): IsbnGate => ({
    check: async (books) => new Map(books.map((b) => [b.isbn, b.isbn === normal ? saved : 'confirmed'])),
    unchecked: new Set(),
    settled: new Set(),
  });
  const found: ParsedVolume[] = [
    { number: 1, isbn: rebound, releaseDate: '2009-01-01', approximateDate: true, coverUrl: null, inferred: false },
  ];
  const kept = async (saved: 'confirmed' | 'refused') =>
    (await ownBooksOnly(found, new Map([[1, { isbn: normal }]]), 'named:VIZBIG Edition', gate(saved)))[0].isbn;
  assert.equal(await kept('confirmed'), null); // nothing to put in its place
  assert.equal(await kept('refused'), rebound);
});
