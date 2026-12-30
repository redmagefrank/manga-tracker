// ISBNdb: only volume numbers and ISBNs come out, from printed English books of the series.
import assert from 'node:assert/strict';
import test from 'node:test';

import { aniListCreators, mangaUpdatesCreators } from '../supabase/functions/_shared/creators.ts';
import { doubtLeft, isbndbByIsbn, isbndbDetails, looksMadeUp, wrongBook } from '../supabase/functions/_shared/isbndb-details.ts';
import { seriesIdentity } from '../supabase/functions/_shared/book-identity.ts';
import {
  bookDoubt,
  isbndbPicks,
  isbndbListings,
  isbndbMatches,
  isbndbVolumes,
  IsbndbRefused,
  settler,
  type IsbndbBook,
  type IsbndbMatch,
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
      book("Darwin's Game Vol. 5", '9781787740051', { publisher: 'Tantor Audio' }),
      book("Darwin's Game Vol. 6", '9781787740068', { language: 'fr' }),
      book("Darwin's Game Vol. 1", '9781787740075', { publisher: 'Yen On' }), // weighed later, after the others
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
    { edition: 'standard', number: 1, isbn: '9781787740075' },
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
    const r = await isbndbVolumes(both, 'key', { gapMs: 0, publishers: ['Titan Comics'], creators: null });
    assert.deepEqual({ ...r, found: strip(r.found) }, {
      found: [{ edition: 'standard', number: 1, isbn: '9781787740013', doubt: 'series details missing' }],
      books: 1,
      requests: 2,
    });
    assert.deepEqual(asked, both);
    for (status of [401, 429]) await assert.rejects(isbndbVolumes(both, 'key', { gapMs: 0, publishers: ['Titan Comics'], creators: null }), IsbndbRefused);
    status = 500;
    await assert.rejects(isbndbVolumes(both, 'key', { gapMs: 0, publishers: ['Titan Comics'], creators: null }), /ISBNdb said 500/);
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

const pancreas = aniListCreators({
  id: 99609,
  source: 'NOVEL',
  staff: {
    edges: [
      { role: 'Story & Art', node: { name: { full: 'Izumi Kirihara', last: 'Kirihara', native: '桐原いづみ' } } },
      { role: 'Original Story', node: { name: { full: 'Yoru Sumino', last: 'Sumino', native: '住野よる' } } },
      { role: 'Translator (English)', node: { name: { full: 'Beni Axia Conrad', last: 'Conrad' } } },
    ],
  },
});
const oneAuthor = aniListCreators({
  id: 1,
  source: 'ORIGINAL',
  staff: { edges: [{ role: 'Story & Art', node: { name: { full: 'Yūki Ōtaka', last: 'Ōtaka' } } }] },
});
const strip = (found: IsbndbMatch[]) => found.map(({ book: _, ...m }) => m);

test('ISBNdb: a printed book of another name, author or publisher is told from the manga', () => {
  const series = { publishers: ['Seven Seas'], creators: pancreas };
  const b = (more: Partial<IsbndbBook>) => book('Pancreas', '9781642750331', { publisher: 'Seven Seas Entertainment', ...more });
  // The novel that got through the first test: its own writer and illustrator, tagged as manga.
  assert.equal(bookDoubt(b({ authors: ['Yoru Sumino', 'loundraw'], subjects: ['Manga'] }), series, true), 'may be the novel');
  assert.equal(bookDoubt(b({ authors: ['Sumino, Yoru'], subjects: ['Light novels'] }), series), 'a novel');
  assert.equal(bookDoubt(b({ authors: ['Sumino, Yoru', 'Kirihara, Izumi'] }), series, true), null);
  assert.equal(bookDoubt(b({ authors: ['桐原 いづみ'] }), series), null);
  // A novel label doesn't rule out a book that names the manga's artist.
  assert.equal(bookDoubt(b({ authors: ['Yoru Sumino', 'Izumi Kirihara'], publisher: 'Airship' }), series), null);
  assert.equal(bookDoubt(b({ authors: ['Yoru Sumino'], publisher: 'Airship' }), series), 'a novel');
  assert.equal(bookDoubt(b({ publisher: 'Airship' }), series), 'may be the novel');

  const plain = { publishers: ['Titan Comics'], creators: oneAuthor };
  assert.equal(bookDoubt(b({ authors: ['Otaka, Yuuki'], publisher: 'Titan Manga' }), plain), null);
  assert.equal(bookDoubt(b({ publisher: 'Titan Manga' }), plain), 'no author given');
  assert.equal(bookDoubt(b({ authors: ['Jane Doe'], publisher: 'Titan Manga' }), plain), 'another author');
  assert.equal(bookDoubt(b({ authors: ['Jane Doe'], publisher: 'Some Novel House' }), plain), 'another book');
  assert.equal(bookDoubt(b({ authors: ['Yuki Otaka'], publisher: 'Some Novel House' }), plain), 'another publisher');
  assert.equal(bookDoubt(b({ authors: ['Yuki Otaka'], publisher: 'Yen Press' }), plain), null); // a new licence
  assert.equal(bookDoubt(b({ authors: ['Yuki Otaka'], publisher: undefined }), plain), 'no publisher given');
  assert.equal(bookDoubt(b({ authors: ['Yuki Otaka'] }), { ...plain, creators: null }), 'series details missing');
  assert.equal(mangaUpdatesCreators({ authors: [{ name: 'ODA Eiichiro', type: 'Artist' }] }).artists[0][0].join(), 'oda');
});

const found = (number: number, isbn: string, more: Partial<IsbndbMatch> = {}): IsbndbMatch => ({ edition: 'standard', number, isbn, ...more });
const print = async () => 'print' as const;

test('ISBNdb: a print book listed after its ebook is saved, and what is unclear is held with the reason', async () => {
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
  const verdict = async (isbn: string) => (isbn === '9781787740020' ? 'ebook' : 'print');
  assert.deepEqual(await isbndbPicks(isbndbMatches(listings, names), saved, verdict, { count: 5 }), {
    picks: [
      { number: 2, edition: 'standard', isbn: '9781787740037' },
      { number: 3, edition: 'standard', isbn: '9781787740044' },
    ],
    held: [{ number: 9, edition: 'standard', isbn: '9781787740051', why: 'past the last known volume' }],
  });
  // The count is a volume behind; and a 979 book without a picture may still be a printed one.
  const more = [found(2, '9781787740020'), found(3, '9798855402292')];
  assert.deepEqual(await isbndbPicks(more, [], async (i) => (i.startsWith('979') ? 'ebook' : 'print'), { count: 1 }), {
    picks: [{ number: 2, edition: 'standard', isbn: '9781787740020' }],
    held: [{ number: 3, edition: 'standard', isbn: '9798855402292', why: 'not proven to be in print' }],
  });
});

test('ISBNdb: a book without a volume number is saved only for a series of one volume', async () => {
  const one = [found(1, '9781787740013', { unnumbered: true })];
  const two = [...one, found(1, '9781787740020', { unnumbered: true })];
  const why = async (f: IsbndbMatch[], count: number | null) => (await isbndbPicks(f, [], print, { count })).held.map((h) => h.why);
  assert.deepEqual(await why(one, 1), []);
  assert.deepEqual(await why(one, null), ['no volume number']);
  assert.deepEqual(await why(two, 1), ['two books fit', 'two books fit']);
});

test('ISBNdb: a doubtful book is settled by Open Library, or held', async () => {
  const real = globalThis.fetch;
  let authors = [{ name: 'Yuki Otaka' }];
  globalThis.fetch = (async (input: string | URL | Request) => {
    const isbn = new URL(String(input)).searchParams.get('bibkeys')!;
    if (isbn !== 'ISBN:9781787740013') return Response.json({});
    return Response.json({ [isbn]: { title: "Darwin's Game Vol. 1", authors, publishers: [{ name: 'A Distributor' }], details: {} } });
  }) as typeof fetch;
  try {
    const series = { publishers: ['Titan Comics'], creators: oneAuthor };
    const doubtful = [1, 2].map((n) => {
      const isbn = n === 1 ? '9781787740013' : '9781787740020';
      return found(n, isbn, { doubt: 'no author given', book: book(`Darwin's Game Vol. ${n}`, isbn) });
    });
    const r = await isbndbPicks(doubtful, [], print, { settle: settler(names, series) });
    assert.deepEqual(r.picks.map((p) => p.number), [1]);
    assert.deepEqual(r.held.map((h) => [h.number, h.why]), [[2, 'no author given']]);
    authors = [{ name: 'Jane Doe' }];
    assert.equal((await isbndbPicks(doubtful, [], print, { settle: settler(names, series) })).picks.length, 0);
  } finally {
    globalThis.fetch = real;
  }
});

test("ISBNdb: a related series' book is refused, and one its own record contradicts is held", async () => {
  const alita = ['Battle Angel Alita'];
  const creators = {
    ...aniListCreators({ id: 1, staff: { edges: [{ role: 'Story & Art', node: { name: { full: 'Yukito Kishiro', last: 'Kishiro' } } }] } }),
    spinOffs: ['Battle Angel Alita: Last Order'],
  };
  const identity = seriesIdentity(alita, [], creators, ['Viz']);
  const by = (title: string, isbn: string) => book(title, isbn, { authors: ['Yukito Kishiro'], publisher: 'VIZ Media' });
  const all = [by('Battle Angel Alita, Vol. 1', '9781787740013'), by('Battle Angel Alita, Vol. 2', '9781787740020'), by('Battle Angel Alita, Vol. 12: Last Order', '9781787740037')];
  const matches = isbndbMatches(isbndbListings(all, { publishers: ['Viz'] }), alita).map((m) => ({ ...m, book: all.find((b) => b.isbn13 === m.isbn) }));
  const records = async () => new Map([['9781787740020', { title: 'Battle Angel Alita, Vol. 7', authors: ['Yukito Kishiro'], publisher: 'Viz' }]]);
  const r = await isbndbPicks(matches, [], print, { identity, records });
  assert.deepEqual(r.picks.map((p) => p.number), [1]);
  assert.deepEqual(r.held.map((h) => [h.number, h.why]), [[2, 'another title'], [12, 'another title']]);
});

test('ISBNdb: Google Books tells the novel from the manga made from it', async () => {
  const mage = ['Bakery Mage'];
  const person = (role: string, full: string, last: string) => ({ role, node: { name: { full, last } } });
  const staff = { edges: [person('Original Story', 'Mia Kudo', 'Kudo'), person('Art', 'Ren Hoshi', 'Hoshi'), person('Original Character Design', 'Yu Asagi', 'Asagi')] };
  const said: Record<string, 'novel' | 'manga' | null> = { '9781787740013': 'novel', '9781787740020': 'manga', '9781787740037': null };
  const run = async (source: string, authors: string[]) => {
    const creators = aniListCreators({ id: 1, source, staff });
    const all = Object.keys(said).map((isbn, i) => book(`Bakery Mage, Vol. ${i + 1}`, isbn, { authors, publisher: 'Yen Press' }));
    const series = { publishers: ['Yen Press'], creators };
    const matches = isbndbMatches(isbndbListings(all, series), mage).map((m) => {
      const b = all.find((x) => x.isbn13 === m.isbn)!;
      return { ...m, book: b, doubt: bookDoubt(b, series) ?? undefined };
    });
    const r = await isbndbPicks(matches, [], print, { identity: seriesIdentity(mage, [], creators, ['Yen Press']), kind: async (i) => said[i] });
    return [r.picks.map((p) => p.number), r.held.map((h) => [h.number, h.why])];
  };
  // Known to come from a novel: only the writer is named, or the novel's illustrator beside the artist.
  const strict = [[2], [[1, 'a novel'], [3, 'may be the novel']]];
  assert.deepEqual(await run('LIGHT_NOVEL', ['Mia Kudo']), strict);
  assert.deepEqual(await run('LIGHT_NOVEL', ['Mia Kudo', 'Ren Hoshi', 'Yu Asagi']), strict);
  // Not known to: the novel is still told from it, and the rest is taken as the manga.
  assert.deepEqual(await run('ORIGINAL', ['Mia Kudo']), [[2, 3], [[1, 'a novel']]]);
  assert.deepEqual(await run('ORIGINAL', ['Mia Kudo', 'Ren Hoshi']), [[1, 2, 3], []]);
});

test("ISBNdb's details: dates, plain descriptions and https pictures, asked for by ISBN", async () => {
  const { book, ...details } = isbndbDetails({
      isbn13: '9781787740013',
      date_published: '2019-05-01T00:00:00Z',
      synopsis: '<p>Kaname gets an invitation&nbsp;to a game.</p><p>It&#39;s &amp; stays deadly.</p>',
      image: 'http://x.test/a.jpg',
      image_original: 'https://x.test/b.jpg',
    })!;
  assert.equal(book.isbn13, '9781787740013'); // to check it, never saved
  assert.deepEqual(details,
    {
      isbn: '9781787740013',
      release_date: '2019-05-01',
      date_approximate: false,
      description: "Kaname gets an invitation to a game.\nIt's & stays deadly.",
      images: ['https://x.test/b.jpg'],
    },
  );
  assert.deepEqual(
    [2019, '0000-00-00', undefined].map((d) => isbndbDetails({ isbn13: '1', date_published: d })?.release_date),
    ['2019-01-01', null, null],
  );
  const real = globalThis.fetch;
  globalThis.fetch = (async (_: unknown, init?: RequestInit) => {
    assert.deepEqual(JSON.parse(String(init?.body)), { isbns: ['9781787740013'] });
    return Response.json({ data: [{ isbn13: '9781787740013' }, { isbn13: '9781787740020' }] });
  }) as typeof fetch;
  try {
    assert.deepEqual([...(await isbndbByIsbn(['9781787740013'], 'key')).keys()], ['9781787740013']);
    globalThis.fetch = (async () => new Response('', { status: 403 })) as typeof fetch;
    await assert.rejects(isbndbByIsbn(['9781787740013'], 'key'), IsbndbRefused);
  } finally {
    globalThis.fetch = real;
  }
});

test("ISBNdb's details are used only for the volume they are about", () => {
  const series = { publishers: ['Titan Comics'], creators: oneAuthor };
  const check = (b: Partial<IsbndbBook>, number = 1, edition = 'standard') =>
    wrongBook(book('', '9781787740013', { authors: ['Yuki Otaka'], ...b }), { number, edition }, names, series);
  assert.equal(check({ title: "Darwin's Game Vol. 2" }, 2), null);
  assert.equal(check({ title: "Darwin's Game Vol. 2" }, 3), 'another title');
  assert.equal(check({ title: "Darwin's Game" }), null);
  // With an ISBN another source has confirmed, a title without its number is no reason to doubt.
  assert.equal(doubtLeft('another title', true), null);
  assert.equal(doubtLeft('another title', false), 'another title');
  assert.equal(doubtLeft('a novel', true), 'a novel');
  // Another book of the same name, as for Helter Skelter, The Swamp and Dominion.
  assert.equal(check({ title: "Darwin's Game", authors: ['Patricia Moyes'], publisher: 'Holt' }), 'another book');
  assert.equal(check({ title: "Darwin's Game", authors: ['Yuki Otaka', 'x'], subjects: ['Light novels'] }), 'may be the novel');
  assert.equal(check({ title: 'Something Else' }), 'another title');
  assert.equal(check({ title: "Darwin's Game Vol. 2", authors: [] }, 2), null);
  assert.equal(check({ title: "Darwin's Game", authors: [] }), 'no author given');
  assert.equal(check({ title: "Darwin's Game Vol. 2", publisher: 'Turtleback Books' }, 2), null);
  assert.equal(check({ title: "Darwin's Game Omnibus 1" }, 1, 'omnibus'), null);
  assert.equal(check({ title: 'Inside Scouts' }, 1, 'omnibus'), 'another title');
});

test("ISBNdb's stand-in cover is told from a real one", () => {
  const picture = (shade: (x: number, y: number) => number[]) => {
    const px = new Uint8Array(4 * 300 * 450);
    for (let y = 0; y < 450; y++) for (let x = 0; x < 300; x++) px.set([...shade(x, y), 255], 4 * (y * 300 + x));
    return px;
  };
  assert.ok(looksMadeUp(picture((_, y) => (y < 180 ? [0, 0, 0] : [130, 160, 150])), 300, 450));
  assert.ok(!looksMadeUp(picture((x, y) => [(x * 7 + y) % 256, (y * 5) % 256, (x * y) % 256]), 300, 450));
  assert.ok(!looksMadeUp(picture(() => [240, 235, 225]), 300, 450));
});
