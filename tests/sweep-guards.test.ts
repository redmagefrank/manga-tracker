// Guards that keep the sweep from saving books of another kind or another series into a
// series' rows, or from adding a book the series already has under another line or number.

import assert from 'node:assert/strict';
import { test } from 'node:test';

import {
  isbnSavedElsewhere,
  lineEnd,
  repeatedLines,
  settleRepeatedIsbns,
  withoutParentNames,
} from '../supabase/functions/_shared/volume-lookup.ts';
import {
  notMangaBook,
  oddPublisherIsbn,
  openLibraryListings,
  parseVolumes,
  shortenedNames,
} from '../supabase/functions/_shared/volume-parse.ts';

test('Overlord: the light novels and audiobooks Open Library files as "Overlord, Volume N" are left out', () => {
  // What Open Library answered for "Overlord 1" and "Overlord 7" (trimmed).
  const docs = [
    {
      title: 'オーバーロード1 不死者の王',
      subject: ['series:オーバーロード (light novel)', 'Comics & graphic novels, manga, fantasy'],
      isbn: ['9780316272247'],
      language: ['eng', 'jpn'],
      editions: {
        docs: [
          {
            title: 'Overlord, Volume 1',
            subtitle: 'The Undead King',
            isbn: ['9780316272247'],
            format: ['Hardcover'],
            publisher: ['Yen On'],
          },
        ],
      },
    },
    {
      title: 'Overlord 7',
      subtitle: 'The Invaders of the Great Tomb',
      isbn: ['9781975346805'],
      language: ['eng'],
      editions: {
        docs: [{ title: 'Overlord 7', isbn: ['9781975346805'], format: ['eAudiobook'], publisher: ['Yen Audio'] }],
      },
    },
    {
      title: 'オーバーロード 13 (manga)',
      subject: ['series:オーバーロード (manga)'],
      isbn: ['9781975323097'],
      language: ['eng'],
      editions: {
        docs: [
          { title: 'Overlord, Vol. 13', isbn: ['9781975323097'], format: ['paperback'], publisher: ['Yen Press'] },
        ],
      },
    },
  ];
  const listings = openLibraryListings(docs);
  assert.deepEqual([...new Set(listings.map((l) => l.isbn13))], ['9781975323097']);
  assert.deepEqual(
    parseVolumes(listings, ['Overlord'])
      .filter((v) => v.isbn)
      .map((v) => [v.number, v.isbn]),
    [[13, '9781975323097']],
  );
});

test('Mushoku Tensei: Airship novels and Seven Seas manga with the same title are told apart', () => {
  assert.equal(notMangaBook({ publisher: ['Airship'] }), true);
  assert.equal(notMangaBook({ publisher: 'Seven Seas Entertainment' }), false);
  assert.equal(
    notMangaBook({ subject: ['series:無職転生 〜異世界行ったら本気だす〜 (light novel)', 'light novel'] }),
    true,
  );
  assert.equal(notMangaBook({ workTitle: 'Mushoku Tensei (Light Novel) Vol. 25' }), true);
  assert.equal(notMangaBook({ subject: ['series:無職転生 〜異世界行ったら本気だす〜 (manga)', 'Manga'] }), false);
  // "Comics & graphic novels" is a comic, not a novel.
  assert.equal(notMangaBook({ subject: ['Comics & graphic novels, manga, horror'] }), false);
  // A publisher that prints both stays in; so does a book listed by both a novel and a manga publisher.
  assert.equal(notMangaBook({ publisher: ['Yen Press'] }), false);
  assert.equal(notMangaBook({ publisher: ['Yen On', 'Yen Press'] }), false);
  assert.equal(notMangaBook({ format: ['Audio CD'] }), true);
  assert.equal(notMangaBook({ format: ['paperback', 'Audio CD'] }), false);
});

test('Vampire Hunter D: a refill from another publisher than the volumes on both sides is refused', () => {
  const singles = [
    { number: 2, isbn: '9781569707876' }, // Digital Manga
    { number: 3, isbn: null },
    { number: 4, isbn: '9781569707890' }, // Digital Manga
  ];
  assert.equal(oddPublisherIsbn(singles, 3, '9781595820150'), true); // Dark Horse's novel 3
  assert.equal(oddPublisherIsbn(singles, 3, '9781569707883'), false); // DMP's manga 3
  // A run moving to a new prefix (Seven Seas) is fine: the two sides differ.
  const moved = [
    { number: 8, isbn: '9781626929456' },
    { number: 10, isbn: '9781645052043' },
  ];
  assert.equal(oddPublisherIsbn(moved, 9, '9781642751192'), false);
  // Nothing on one side: nothing to compare with.
  assert.equal(oddPublisherIsbn(moved, 11, '9781595820150'), false);
});

test('Negima!? Neo: its MangaUpdates name "Negima!?" is the parent series and is not searched', async () => {
  const main = ['Negima!? Neo: Magister Negi Magi', 'Negima!? Neo: Magister Negi Magi', 'Mahou Sensei Negima!? Neo'];
  const other = ['Negima!? neo', 'Magister Negi Magi Neo', 'Negima!?', 'Negima!? (FUJIMA Takuya)'];
  assert.deepEqual(shortenedNames(main, other), ['Negima!?']);
  // A name that is the series' own main name is never "shortened" ("Full Moon").
  assert.deepEqual(shortenedNames(['Full Moon', 'Full Moon wo Sagashite'], ['Full Moon']), []);
  // A subtitle left out is not a shorter name: "Frieren" for "Frieren: Beyond Journey's End".
  assert.deepEqual(shortenedNames(["Frieren: Beyond Journey's End"], ['Frieren']), []);

  const titles = [
    { series_id: 'negima', normalized: 'negima' },
    { series_id: 'moriarty', normalized: 'moriarty' },
  ];
  const db = {
    from: () => ({
      select: () => ({
        in: (_: string, keys: string[]) =>
          Promise.resolve({ data: titles.filter((t) => keys.includes(t.normalized)), error: null }),
      }),
    }),
  };
  assert.deepEqual(await withoutParentNames(db, 'neo', main, other), [
    'Negima!? neo',
    'Magister Negi Magi Neo',
    'Negima!? (FUJIMA Takuya)',
  ]);
  // A nickname no other series goes by is kept ("Moriarty" for Moriarty the Patriot).
  assert.deepEqual(await withoutParentNames(db, 'moriarty', ['Moriarty the Patriot'], ['Moriarty']), ['Moriarty']);

  // And with it gone, the main series' "Negima, Vol. 5" no longer fills Neo's vol. 5.
  const kept = await withoutParentNames(db, 'neo', main, other);
  const found = parseVolumes(
    [
      { title: 'Negima, Vol. 5', isbn13: '9780345477859', language: 'eng', publishedDate: '2005' },
      { title: 'Negima!? Neo, Vol. 2', isbn13: '9780345510174', language: 'eng', publishedDate: '2008' },
    ],
    [...main, ...kept],
  );
  assert.deepEqual(
    found.filter((v) => v.isbn).map((v) => [v.number, v.isbn]),
    [[2, '9780345510174']],
  );
});

test('Negima!: the omnibus line found again under the full name is not added back', () => {
  const saved = [
    { edition: 'omnibus', number: 1, isbn: '9780307291103' },
    { edition: 'omnibus', number: 2, isbn: '9781935429630' },
    { edition: 'standard', number: 1, isbn: '9780345470461' },
  ];
  const found = [
    { line: 'omnibus', isbn: '9780307291103' },
    { line: 'named:Negima Magister Negi Magi Omnibus', isbn: '9780307291103' },
    { line: 'named:Negima Magister Negi Magi Omnibus', isbn: null },
    { line: 'deluxe', isbn: '9781111111111' }, // a new line with books of its own: saved
  ];
  assert.deepEqual([...repeatedLines(saved, found)], ['named:Negima Magister Negi Magi Omnibus']);
  // A line the series already has is updated as before.
  assert.deepEqual(
    [...repeatedLines([...saved, { edition: 'deluxe', number: 1, isbn: '9780307291103' }], found)],
    ['named:Negima Magister Negi Magi Omnibus'],
  );
});

test('Classmates: Wikipedia\'s Japanese count ("vol. 9", "2-in-1s") adds nothing the English shelf already has', () => {
  const saved = [
    { edition: 'standard', number: 5, isbn: '9781648276545' },
    { edition: 'standard', number: 6, isbn: '9781685793234' },
    { edition: 'standard', number: 7, isbn: '9798893739732' },
  ];
  assert.equal(isbnSavedElsewhere(saved, 'standard', 9, '9798893739732'), true);
  assert.equal(isbnSavedElsewhere(saved, 'standard', 7, '9798893739732'), false); // its own row
  assert.equal(isbnSavedElsewhere(saved, 'standard', 8, null), false);
  assert.deepEqual(
    [
      ...repeatedLines(saved, [
        { line: 'omnibus', isbn: '9781648276545' },
        { line: 'omnibus', isbn: '9781685793234' },
      ]),
    ],
    ['omnibus'],
  );
  assert.equal(lineEnd(['standard:7', 'omnibus:3'], 'standard'), 7);
  assert.equal(lineEnd(["named:Master's Edition:5"], "named:Master's Edition"), 5);
  assert.equal(lineEnd(['omnibus:3'], 'standard'), null);
  assert.equal(lineEnd(null, 'standard'), null);
});

test('Open Library: a q search under 3 characters is never sent, and only 429 or 5xx counts as an outage', async () => {
  const { openLibraryQueryOk, openLibraryOutage } = await import('../supabase/functions/_shared/volume-lookup.ts');
  for (const short of ['X', 'MV', 'K2', 'X!']) assert.equal(openLibraryQueryOk(short), false, short);
  for (const ok of ['X 1999', 'X/1999', 'Kei Tu', 'MV 1']) assert.equal(openLibraryQueryOk(ok), true, ok);
  assert.equal(openLibraryOutage(422), false);
  assert.equal(openLibraryOutage(404), false);
  assert.equal(openLibraryOutage(429), true);
  assert.equal(openLibraryOutage(503), true);
  assert.equal(openLibraryOutage(undefined), true); // no answer at all
});

test('Open Library: wildcards in a name are left out of a search (a leading * times out)', async () => {
  const { openLibraryQuery } = await import('../supabase/functions/_shared/volume-lookup.ts');
  assert.equal(openLibraryQuery('a Former Lover (*but with Zero Likability)'), 'a Former Lover ( but with Zero Likability)');
  assert.equal(openLibraryQuery('Is This a Zombie? 2'), 'Is This a Zombie 2');
  assert.equal(openLibraryQuery('No Longer Heroine 1'), 'No Longer Heroine 1');
  assert.equal(openLibraryQuery('***'), '');
});

test('Health sweep: a series cut short by an outage waits out health_retry_after', async () => {
  const { sweepDue } = await import('../supabase/functions/_shared/health.ts');
  const now = Date.parse('2026-12-21T15:00:00Z');
  const waiting = { title: 'X', health_checked_at: null, health_retry_after: '2026-12-21T18:00:00Z' };
  const due = { title: 'Mixed Vegetables', health_checked_at: null, health_retry_after: '2026-12-21T14:00:00Z' };
  assert.deepEqual(
    sweepDue([waiting, due], now).map((s) => s.title),
    ['Mixed Vegetables'],
  );
});

test('Health catch-up: series whose list was read after their last check, oldest check first', async () => {
  const { staleHealth, savedEnglishCount } = await import('../supabase/functions/_shared/health.ts');
  const since = Date.parse('2026-12-21T01:00:00Z');
  const now = Date.parse('2026-12-21T15:00:00Z');
  const rows = [
    { t: 'current', volumes_synced_at: '2026-12-21T05:00:00Z', health_checked_at: '2026-12-21T05:00:01Z' },
    { t: 'old list', volumes_synced_at: '2026-12-20T05:00:00Z', health_checked_at: '2026-12-19T05:00:00Z' },
    { t: 'stale b', volumes_synced_at: '2026-12-21T06:00:00Z', health_checked_at: '2026-12-20T06:00:00Z' },
    { t: 'stale a', volumes_synced_at: '2026-12-21T07:00:00Z', health_checked_at: '2026-12-18T06:00:00Z' },
    { t: 'never', volumes_synced_at: '2026-12-21T07:00:00Z', health_checked_at: null },
    {
      t: 'waiting',
      volumes_synced_at: '2026-12-21T07:00:00Z',
      health_checked_at: null,
      health_retry_after: '2026-12-21T20:00:00Z',
    },
  ];
  assert.deepEqual(
    staleHealth(rows, since, now).map((r) => r.t),
    ['never', 'stale a', 'stale b'],
  );
  assert.equal(savedEnglishCount(['50% complete', 'MangaUpdates lists 18 English volumes; books found up to vol. 6']), 18);
  assert.equal(savedEnglishCount(['Vol. 3: no ISBN']), null);
});

test('a collected line still coming out is not missing books it has not reached yet', async () => {
  const { healthProblems, completeness } = await import('../supabase/functions/_shared/health.ts');
  const book = (number: number, edition: string, isbn: string | null, release_date: string | null, from?: number) => ({
    number,
    edition,
    isbn,
    source: 'imported',
    release_date,
    cover_path: 'x',
    cover_checked_at: null,
    covers_from: from ?? null,
    covers_to: from ? from + 2 : null,
  });
  const singles = Array.from({ length: 21 }, (_, i) => book(i + 1, 'standard', `97816269${String(i).padStart(5, '0')}`, '2020-01-01'));
  // Monster Musume: Deluxe 1-3 hold vols. 1-9, Deluxe 3 is due June 2027; 21 singles out.
  const deluxe = [
    book(1, 'deluxe', '9798895618714', '2025-01-01', 1),
    book(2, 'deluxe', '9798895618721', '2026-02-24', 4),
    book(3, 'deluxe', '9798902096825', '2027-06-01', 7),
  ];
  const today = '2026-12-21';
  assert.deepEqual(healthProblems({ volumes: [...singles, ...deluxe], today }), []);
  assert.equal(completeness([...singles, ...deluxe], today).expected, 23); // 21 singles, Deluxe 1-2 (3 not out yet)
  // A gap below the newest known book is still missing, named by book, not by single.
  const gap = [...singles, deluxe[0], deluxe[2]];
  assert.deepEqual(healthProblems({ volumes: gap, today }), ['Missing Deluxe Edition books for Deluxe Edition 2']);
  // Nothing is guessed past the last known book, even when the line stopped years ago.
  const stopped = [...singles, book(1, 'deluxe', '1', '2019-01-01', 1), book(2, 'deluxe', '2', '2019-06-01', 4)];
  assert.deepEqual(healthProblems({ volumes: stopped, today }), []);
});

test('possible duplicates name the shared books of each series', async () => {
  const { sharedBookList } = await import('../supabase/functions/_shared/health.ts');
  assert.equal(sharedBookList([{ edition: 'standard', number: 2 }]), 'vol. 2');
  assert.equal(
    sharedBookList([
      { edition: 'omnibus', number: 1 },
      { edition: 'standard', number: 3 },
      { edition: 'standard', number: 1 },
      { edition: 'standard', number: 2 },
    ]),
    'vol. 1–3, Omnibus 1',
  );
});

test('looking up missing books stops at its time limit, keeping what was found', async () => {
  const { fillMissingIsbns, fillCollectedBooks } = await import('../supabase/functions/_shared/volume-lookup.ts');
  const rows = [
    { id: 'a', number: 1, edition: 'standard', isbn: '9781320909815', release_date: '2010-01-01', covers_from: null, covers_to: null, source: 'imported' },
    ...[2, 3, 4, 5, 6].map((n) => ({ id: `v${n}`, number: n, edition: 'standard', isbn: null, release_date: n === 6 ? '2012-01-01' : null, covers_from: null, covers_to: null, source: 'inferred' })),
    ...[1, 3].map((n) => ({ id: `o${n}`, number: n, edition: 'omnibus', isbn: `978197470001${n}`, release_date: '2015-01-01', covers_from: n * 3 - 2, covers_to: n * 3, source: 'imported' })),
  ];
  const db = { from: () => ({ select: () => ({ eq: async () => ({ data: rows, error: null }) }) }) };
  const real = globalThis.fetch;
  let asked = 0;
  globalThis.fetch = (async () => {
    asked++;
    return new Response(JSON.stringify({ docs: [], numFound: 0 }), { status: 200 });
  }) as typeof fetch;
  try {
    const run = async (until?: number) => {
      asked = 0;
      await fillMissingIsbns(db as never, 's', ['Version'], '', false, '', 6, [], until);
      const singles = asked;
      await fillCollectedBooks(db as never, 's', ['Version'], '', false, '', until);
      return [singles, asked - singles];
    };
    const [singles, collected] = await run();
    assert.ok(singles >= 5 && collected >= 1, `${singles} and ${collected}`); // no limit: every gap is searched
    assert.deepEqual(await run(Date.now() - 1), [0, 0]); // time is up: nothing more is asked
  } finally {
    globalThis.fetch = real;
  }
});

const book = (number: number, isbn: string | null, source = 'imported') => ({ number, isbn, source });

test('one ISBN is never saved on two volumes: the one whose place it fits keeps it', () => {
  // Wikipedia gives Ao Haru Ride 4 volume 3's ISBN.
  const list = [
    book(2, '9781974702664'),
    book(3, '9781974702671'),
    book(4, '9781974702671'),
    book(5, '9781974702695'),
  ];
  const fresh = settleRepeatedIsbns([], list);
  assert.deepEqual([[...fresh.drop], [...fresh.clear]], [[4], []]);
  assert.deepEqual([...fresh.shared], ['9781974702671']);
  // Saved that way already: the wrong one is cleared, to be looked up.
  const again = settleRepeatedIsbns(list, list);
  assert.deepEqual([[...again.drop], [...again.clear]], [[4], [4]]);
  // Once volume 4 has its own, the list's mistake doesn't undo it.
  const right = list.map((b) => (b.number === 4 ? book(4, '9781974702688') : b));
  const kept = settleRepeatedIsbns(right, list);
  assert.deepEqual([[...kept.drop], [...kept.clear]], [[4], []]);
});

test('a repeated ISBN: later volumes, books entered by hand and two that swap', () => {
  // The Devil Does Exist 11 was given volume 6's.
  const devil = [
    book(5, '9781401205492'),
    book(6, '9781401210205'),
    book(7, '9781401210212'),
    book(10, '9781401210243'),
    book(11, '9781401210205'),
  ];
  assert.deepEqual([...settleRepeatedIsbns([], devil).drop], [11]);
  // Entered by hand: always right.
  const byHand = settleRepeatedIsbns([book(1, '9781598163476', 'manual')], [book(10, '9781598163476')]);
  assert.deepEqual([...byHand.drop], [10]);
  // A corrected list that swaps two volumes' ISBNs repeats nothing.
  const swap = settleRepeatedIsbns(
    [book(1, '9781974702657'), book(2, '9781974702664')],
    [book(1, '9781974702664'), book(2, '9781974702657')],
  );
  assert.equal(swap.drop.size + swap.clear.size, 0);
});

test("an ISBN on three volumes is a collected book's: none of them keeps it (Genshiken 1-3)", () => {
  const isbn = '9781935429364';
  const r = settleRepeatedIsbns([book(1, isbn), book(2, isbn), book(3, isbn)], [book(1, isbn), book(2, isbn)]);
  assert.deepEqual([...r.clear], [1, 2, 3]);
  assert.deepEqual([...r.drop], [1, 2]);
});

test('a search Open Library gives up on is asked again among publishers of manga', async () => {
  const { findEnglishVolumes } = await import('../supabase/functions/_shared/volume-lookup.ts');
  const real = globalThis.fetch;
  const asked: string[] = [];
  let limiting = false;
  globalThis.fetch = (async (input: string | URL) => {
    const url = new URL(String(input));
    if (!url.pathname.endsWith('/search.json')) return new Response('{}', { status: 404 });
    const q = url.searchParams.get('q') ?? '';
    asked.push(q);
    if (limiting) return new Response('', { status: 429 });
    if (!q.includes('publisher:(')) return new Response('', { status: 503 });
    return Response.json({
      docs: [{ key: '/works/1', title: 'Heart on Fire', isbn: ['9781421500003'], language: ['eng'], publisher: ['VIZ Media'],
        editions: { docs: [{ key: '/books/1', title: 'Heart on Fire, Vol. 1', isbn: ['9781421500003'], language: ['eng'], publisher: ['VIZ Media'] }] } }],
    });
  }) as typeof fetch;
  try {
    const series = { title_english: 'Heart on Fire', title_romaji: 'Heart on Fire' };
    const options = { printCheck: false, publishers: ['Animate International'] };
    const found = await findEnglishVolumes(series as never, [], options as never);
    assert.deepEqual(found.volumes.map((v) => v.isbn), ['9781421500003']);
    assert.ok(!found.problems?.some((p) => p.includes('Open Library')), String(found.problems));
    assert.ok(asked.some((q) => q.includes('"animate international"')));
    limiting = true;
    asked.length = 0;
    const later = await findEnglishVolumes(series as never, [], options as never);
    assert.ok(later.problems?.includes('Open Library is limiting requests right now'));
    assert.ok(!asked.some((q) => q.includes('publisher:(')), 'asked twice while it was limiting requests');
  } finally {
    globalThis.fetch = real;
  }
});
