// The Library of Congress as a book source: which records count, and when it is asked.
// Records are cut down from real answers (December 2026).

import assert from 'node:assert/strict';
import { test } from 'node:test';

import { fetchLibraryOfCongress, libraryListings } from '../supabase/functions/_shared/library-of-congress.ts';
import { findEnglishVolumes } from '../supabase/functions/_shared/volume-lookup.ts';

type Rec = { about: string; title: string; b?: string; n?: string; publisher: string; isbns: [string, string?][]; genre?: string; planned?: string };
const COMIC = '181114m20192023nyua     6    000 1 eng  ';
const PROSE = '220429m20229999nyua          000 1 eng  ';
const record = (r: Rec) => `<zs:record><zs:recordData><record xmlns="http://www.loc.gov/MARC21/slim">
  <controlfield tag="008">${r.about}</controlfield>
  ${r.isbns.map(([a, q]) => `<datafield tag="020" ind1=" " ind2=" "><subfield code="a">${a}</subfield>${q ? `<subfield code="q">${q}</subfield>` : ''}</datafield>`).join('\n')}
  <datafield tag="245" ind1="1" ind2="0">
    <subfield code="a">${r.title}</subfield>${r.b ? `<subfield code="b">${r.b}</subfield>` : ''}${r.n ? `<subfield code="n">${r.n}</subfield>` : ''}
  </datafield>
  <datafield tag="264" ind1=" " ind2="1"><subfield code="a">New York :</subfield><subfield code="b">${r.publisher}</subfield></datafield>
  ${r.planned ? `<datafield tag="263" ind1=" " ind2=" "><subfield code="a">${r.planned}</subfield></datafield>` : ''}
  ${r.genre ? `<datafield tag="655" ind1=" " ind2="7"><subfield code="a">${r.genre}</subfield></datafield>` : ''}
</record></zs:recordData></zs:record>`;
const answer = (...recs: Rec[]) => `<?xml version="1.0"?><zs:searchRetrieveResponse><zs:records>${recs.map(record).join('')}</zs:records></zs:searchRetrieveResponse>`;
const short = (xml: string, opts = {}) => libraryListings(xml, { today: '2026-12-26', releasedCount: 9, ...opts }).map((l) => [l.title, l.isbn13, l.publishedDate]);

const plunderer: Rec = {
  about: COMIC,
  title: 'Plunderer /',
  publisher: 'Yen Press,',
  isbns: [['9781975383466', '(v. 1 ; pbk.)'], ['1975383461', '(v. 1 ; pbk.)'], ['9781975383497', '(v. 2 ; pbk.)']],
};

test('one record gives a listing for each volume; only the first has a year', () => {
  assert.deepEqual(short(answer(plunderer), { publishers: ['Yen Press'] }), [
    ['Plunderer, Vol. 1', '9781975383466', '2019'],
    ['Plunderer, Vol. 2', '9781975383497', null],
  ]);
});

test('a volume that may not be out yet is never listed as released', () => {
  const listed = (r: Partial<Rec>, releasedCount: number | null = null) =>
    libraryListings(answer({ ...plunderer, ...r }), { today: '2026-12-26', releasedCount }).map((l) => [
      l.isbn13,
      l.publishedDate,
      l.approximateDate ?? false,
    ]);
  const [one, two] = ['9781975383466', '9781975383497'];
  // The run ended in 2023: both are out.
  assert.deepEqual(listed({}), [[one, '2019', false], [two, null, false]]);
  // Still running: the second only counts once MangaUpdates counts it.
  const running = COMIC.replace('20192023', '20199999');
  assert.deepEqual(listed({ about: running }), [[one, '2019', false]]);
  assert.deepEqual(listed({ about: running }, 1), [[one, '2019', false]]);
  assert.deepEqual(listed({ about: running }, 2), [[one, '2019', false], [two, null, false]]);
  // Began this year with no month: not known to be out, unless it's counted.
  const thisYear = COMIC.replace('20192023', '20269999');
  assert.deepEqual(listed({ about: thisYear }), []);
  assert.deepEqual(listed({ about: thisYear }, 1), [[one, '2026', false]]);
  // Planned for a month: upcoming until that month is over, even if it's already counted.
  const next = COMIC.replace('20192023', '20279999');
  assert.deepEqual(listed({ about: next, planned: '2702' }, 1), [[one, '2027-02-28', true]]);
  assert.deepEqual(listed({ about: next }, 2), []);
});

test('light novels and other prose of the same name are left out', () => {
  const novel = { ...plunderer, about: PROSE };
  assert.deepEqual(short(answer({ ...novel, title: 'Higehiro /', publisher: 'Yen On,', genre: 'Light novels.' })), []);
  // Same publisher as the manga, and nothing in the record says it's a comic.
  assert.deepEqual(short(answer({ ...novel, publisher: 'Seven Seas,' })), []);
  // Yen Press prints only comics now, but printed novels too before Yen On.
  assert.equal(short(answer(novel)).length, 2);
  assert.deepEqual(short(answer({ ...novel, about: PROSE.replace('m20229999', 'm20129999') })), []);
  assert.deepEqual(short(answer({ ...plunderer, genre: 'Light novels.' })), []);
  assert.deepEqual(short(answer({ ...plunderer, publisher: 'Yen On,' })), []);
  // A genre that says comics is enough when the code is missing.
  assert.equal(short(answer({ ...novel, publisher: 'Seven Seas,', genre: 'Fantasy comics.' })).length, 2);
});

test('ebooks and library bindings are left out, and the paperback comes before the hardcover', () => {
  const rec: Rec = {
    ...plunderer,
    title: 'I shall master this family :',
    b: 'the comic /',
    publisher: 'Ink Pop/RH Graphic,',
    isbns: [
      ['9798217224241', 'hardcover v. 1'],
      ['9798217224234', 'trade paperback v. 1'],
      ['9798217224258', 'ebook v. 1'],
      ['9781668804582', 'v. 2 FollettBound'],
      ['9798217224272', 'hardcover v. 2'],
    ],
  };
  assert.deepEqual(short(answer(rec), { publishers: ['Ink Pop'] }).map((l) => l.slice(0, 2)), [
    ['I shall master this family, Vol. 1', '9798217224234'],
    ['I shall master this family, Vol. 2', '9798217224272'],
  ]);
  // The whole record is an electronic book.
  assert.deepEqual(short(answer({ ...plunderer, about: `${COMIC.slice(0, 23)}o${COMIC.slice(24)}` })), []);
});

test("another publisher's comic, an older book and other languages are left out", () => {
  assert.deepEqual(short(answer({ ...plunderer, publisher: 'DC Comics,' }), { publishers: ['Yen Press'] }), []);
  // A long name is telling enough on its own, from any manga publisher.
  const fox = { ...plunderer, title: 'A snow fox at the Northern Fort /' };
  assert.equal(short(answer({ ...fox, publisher: 'Graphix,' }), { publishers: ['Omoi'] }).length, 2);
  assert.equal(short(answer({ ...fox, publisher: 'Unknown House,' }), { publishers: ['Omoi'] }).length, 0);
  assert.deepEqual(short(answer(plunderer), { startYear: 2020 }), []);
  assert.deepEqual(short(answer({ ...plunderer, about: COMIC.replace('eng', 'jpn') })), []);
  // The same company under its imprint's name.
  assert.equal(short(answer({ ...plunderer, publisher: 'WEBTOON Unscrolled,' }), { publishers: ['LINE Webtoon'] }).length, 2);
  assert.equal(short(answer({ ...plunderer, publisher: 'Ize Press,' }), { publishers: ['Yen Press'] }).length, 2);
});

test('a volume number in the title is kept once, and names are decoded', () => {
  const rec: Rec = { ...plunderer, title: 'Cats &amp; dogs.', n: 'Volume 2 /', isbns: [['9781935654223', 'v. 2 : pbk.']] };
  assert.deepEqual(short(answer(rec)).map((l) => l[0]), ['Cats & dogs., Volume 2']);
});

test('requests are kept apart, and a failure is just an empty answer', async () => {
  const realFetch = globalThis.fetch;
  const at: number[] = [];
  let query = '';
  globalThis.fetch = (async (input: string | URL | Request) => {
    at.push(Date.now());
    query = new URL(String(input)).searchParams.get('query') ?? '';
    return new Response('busy', { status: 502 });
  }) as typeof fetch;
  try {
    const both = await Promise.all([1, 2].map(() => fetchLibraryOfCongress('Darwin\'s "Game"', { gapMs: 60 })));
    assert.deepEqual(both, [[], []]);
    assert.ok(at[1] - at[0] >= 55, `only ${at[1] - at[0]} ms apart`);
    assert.equal(query, 'bath.title="darwins game"');
  } finally {
    globalThis.fetch = realFetch;
  }
});

test('the Library is asked once, only when no book has an ISBN, and before Google Books', async () => {
  const realFetch = globalThis.fetch;
  const realTimeout = globalThis.setTimeout;
  let asked: string[] = [];
  let openLibrary: Record<string, unknown>[] = [];
  globalThis.fetch = (async (input: string | URL | Request) => {
    const url = new URL(String(input));
    if (url.hostname === 'openlibrary.org') return Response.json({ docs: openLibrary });
    if (url.hostname === 'lx2.loc.gov' || url.hostname === 'www.googleapis.com') asked.push(url.hostname);
    if (url.hostname === 'lx2.loc.gov') return new Response(answer(plunderer));
    return Response.json({});
  }) as typeof fetch;
  // The pause between requests isn't waited out here.
  globalThis.setTimeout = ((f: () => void) => realTimeout(f, 0)) as unknown as typeof setTimeout;
  const find = async (libraryIfEmpty: boolean) => {
    asked = [];
    const { volumes } = await findEnglishVolumes({ title_english: 'Plunderer', title_display: 'Plunderer', title_romaji: null } as never, [], {
      google: false,
      googleIfEmpty: 'key',
      libraryIfEmpty,
      printCheck: false,
      multiVolume: true,
      publishers: ['Yen Press'],
    });
    return volumes.filter((v) => v.isbn).map((v) => [v.number, v.isbn]);
  };
  try {
    assert.deepEqual(await find(true), [[1, '9781975383466'], [2, '9781975383497']]);
    assert.deepEqual(asked, ['lx2.loc.gov']);
    assert.deepEqual(await find(false), []);
    assert.deepEqual(asked, ['www.googleapis.com']);
    // Listed without an ISBN: the Library fills it in.
    openLibrary = [{ title: 'Plunderer, Vol. 1', language: ['eng'], publisher: ['Yen Press'] }];
    assert.deepEqual(await find(true), [[1, '9781975383466'], [2, '9781975383497']]);
    openLibrary = [{ title: 'Plunderer, Vol. 1', isbn: ['9781975383466'], language: ['eng'], publisher: ['Yen Press'] }];
    assert.deepEqual(await find(true), [[1, '9781975383466']]);
    assert.deepEqual(asked, []);
  } finally {
    globalThis.fetch = realFetch;
    globalThis.setTimeout = realTimeout;
  }
});
