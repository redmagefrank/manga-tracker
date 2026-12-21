// Guards that keep the sweep from saving books of another kind or another series into a
// series' rows, or from adding a book the series already has under another line or number.

import assert from 'node:assert/strict';
import { test } from 'node:test';

import {
  isbnSavedElsewhere,
  lineEnd,
  repeatedLines,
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
