// Saved test cases: series that were once found wrongly or not at all. Each runs the real
// lookup against a stand-in for the book catalogues, built from what they actually answered,
// so a later change can't quietly break them again.

import assert from 'node:assert/strict';
import { afterEach, test } from 'node:test';

import { aniListInfo } from '../supabase/functions/_shared/anilist-info.ts';
import { knownEditions, searchCatalog, withoutJapaneseSuffix } from '../supabase/functions/_shared/catalog-search.ts';
import { findEnglishVolumes, linesHeldElsewhere, syncEnglishVolumes } from '../supabase/functions/_shared/volume-lookup.ts';

type Doc = { title: string; isbn?: string[]; language?: string[]; publish_date?: string[]; publisher?: string[] };
type Handler = (url: URL, body: string) => unknown;

const realFetch = globalThis.fetch;
afterEach(() => {
  globalThis.fetch = realFetch;
});

/** Answers catalogue requests from `routes` (host → handler); Wikipedia knows nothing unless given. */
function fakeWeb(routes: Record<string, Handler>) {
  const seen: string[] = [];
  globalThis.fetch = (async (input: string | URL | Request, init?: RequestInit) => {
    const url = new URL(typeof input === 'string' ? input : input instanceof URL ? input.href : input.url);
    seen.push(url.href);
    const handler = routes[url.host];
    if (handler) return Response.json(handler(url, String(init?.body ?? '')));
    if (url.host === 'en.wikipedia.org') return Response.json({ query: { search: [], allpages: [] } });
    return new Response('not found', { status: 404 });
  }) as typeof fetch;
  return seen;
}

const eng = (title: string, isbn: string, date = '2020'): Doc => ({
  title,
  isbn: [isbn],
  language: ['eng'],
  publish_date: [date],
});

// Other books that share these names (from Open Library's real answers).
const UNRELATED_MODEL: Doc[] = Array.from({ length: 200 }, (_, i) =>
  eng(
    ['Model Systems in Behavioral Ecology', 'Handbook of model rocketry', 'Mathematical Models'][i % 3],
    `978000000${String(i).padStart(4, '0')}`,
  ),
);
const MODEL_VOLUMES: Doc[] = [
  eng('Model (Model), Vol. 1 (Model)', '9781591827115', '2004'),
  eng('Model (Model), Vol. 2 (Model)', '9781591827122', '2004'),
  eng('Model, Vol. 3', '9781591827139', '2005'),
  eng('Model Volume 4 (Model)', '9781591827146', '2005'),
  eng('Model Vol. 5', '9781595320070', '2005'),
  eng('Model Volume 6 (Model)', '9781595320087', '2006'),
  eng('Model Volume 7 (Model)', '9781595320094', '2006'),
  { title: 'Model, Tome 2 :', isbn: ['9782752202116'], language: ['fre'] },
];

test('Model by Lee So-young: found by its author, all 7 Tokyopop volumes', async () => {
  fakeWeb({
    'graphql.anilist.co': () => ({
      data: {
        Media: {
          volumes: 7,
          format: 'MANGA',
          staff: { edges: [{ role: 'Story', node: { name: { full: 'So-Yeong Lee', last: 'Lee' } } }] },
        },
      },
    }),
    'openlibrary.org': (url) =>
      // The name alone is buried under other books called "Model"; with the author it isn't.
      url.searchParams.get('author') === 'Lee'
        ? { docs: [...MODEL_VOLUMES, ...UNRELATED_MODEL.slice(0, 20)] }
        : { docs: UNRELATED_MODEL },
  });
  const info = await aniListInfo(30455);
  assert.deepEqual(info?.authors, ['Lee']);
  const { volumes } = await findEnglishVolumes(
    { title_english: 'Model', title_display: 'Model', title_romaji: 'Model' },
    [],
    { authors: info?.authors },
  );
  assert.deepEqual(
    volumes.map((v) => [v.number, v.isbn]),
    MODEL_VOLUMES.slice(0, 7).map((d, i) => [i + 1, d.isbn![0]]),
  );
});

test('Dr. STONE Reboot: Byakuya: one book, catalogued without its subtitle', async () => {
  fakeWeb({
    'openlibrary.org': (url) =>
      /reboot/i.test(url.searchParams.get('q') ?? '')
        ? {
            docs: [eng('Dr. STONE Reboot', '9781974720835', 'Mar 02, 2021'), eng('Dr. STONE, Vol. 1', '9781974702619')],
          }
        : { docs: [] },
  });
  const { volumes } = await findEnglishVolumes(
    {
      title_english: 'Dr. STONE Reboot: Byakuya',
      title_display: 'Dr. STONE Reboot: Byakuya',
      title_romaji: 'Dr. STONE reboot: Byakuya',
    },
    [],
    { oneVolume: true },
  );
  assert.deepEqual(
    volumes.map((v) => [v.number, v.isbn]),
    [[1, '9781974720835']],
  );
});

const DEVILS_CANDY: Doc[] = [
  eng("The devil's candy", '9780330327510', '1991'),
  eng("Devil's Candy", '9781980568735', '2018'),
  // A different comic with the same name, from another publisher.
  eng("Devil's Candy Book 2", '9781946698520', '2019'),
  eng("Devil's Candy, Vol. 2", '9781974726592', '2023'),
  eng("Devil's Candy, Vol. 3", '9781974726608', '2023'),
  eng("Devil's Candy, Vol. 5", '9781974726622', '2024'),
  eng("Devil's Candy, Vol. 4", '9781974726615', '2024'),
  eng("Devil's Candy, Vol. 1", '9781974723522', '2022'),
  eng("Summary of Julie Salamon's the Devil's Candy", '9798350002058', '2023'),
];

test("Devil's Candy: found by search with a proper name, and the VIZ books only", async () => {
  fakeWeb({ 'openlibrary.org': () => ({ docs: DEVILS_CANDY }) });
  const found = await searchCatalog("devil's candy");
  assert.equal(found[0]?.name, "Devil's Candy");
  assert.equal(found[0]?.volumes, 5);
  const { volumes } = await findEnglishVolumes({
    title_english: "Devil's Candy",
    title_display: "Devil's Candy",
    title_romaji: null,
  });
  assert.deepEqual(
    volumes.map((v) => [v.number, v.isbn]),
    [
      [1, '9781974723522'],
      [2, '9781974726592'],
      [3, '9781974726608'],
      [4, '9781974726615'],
      [5, '9781974726622'],
    ],
  );
});

test('Bleach: Open Library\'s "BLEACH―ブリーチ―" books are offered as Bleach, not as a copy under the Japanese name', async () => {
  fakeWeb({
    'openlibrary.org': () => ({
      docs: [
        { title: 'BLEACH―ブリーチ― 1', isbn: ['9781591164418', '9784088731384'], language: ['eng', 'jpn'] },
        { title: 'BLEACH―ブリーチ― 2', isbn: ['9781591164425'], language: ['eng', 'jpn'] },
        { title: 'Bleach―ブリーチ― 3', isbn: ['9781591164432'], language: ['eng', 'jpn'] },
      ],
    }),
  });
  const found = await searchCatalog('bleach');
  assert.deepEqual(
    found.map((c) => [c.name, c.volumes]),
    [['Bleach', 3]],
  );
});

test('Japanese name after the English one: only that part is dropped', () => {
  assert.equal(withoutJapaneseSuffix('BLEACH―ブリーチ―'), 'BLEACH');
  assert.equal(withoutJapaneseSuffix('NARUTO―ナルト―'), 'NARUTO');
  assert.equal(withoutJapaneseSuffix('Spy x Family'), 'Spy x Family');
  assert.equal(withoutJapaneseSuffix('Kaiju No. 8'), 'Kaiju No. 8');
  assert.equal(withoutJapaneseSuffix('ブリーチ'), 'ブリーチ'); // nothing English left: kept
});

test("Fruits Basket: a collector's line another series already holds isn't saved again", async () => {
  // "Fruits Basket Collector's Edition" is followed as its own series, holding vol. 1.
  const held = new Map([['9780316360166', 'collectors-edition-series']]);
  const db = {
    from: () => ({
      select: () => ({
        in: (_: string, isbns: string[]) => ({
          neq: (_c: string, seriesId: string) =>
            Promise.resolve({
              data: isbns.filter((i) => held.has(i) && held.get(i) !== seriesId).map((isbn) => ({ isbn })),
              error: null,
            }),
        }),
      }),
    }),
  };
  const lines = await linesHeldElsewhere(db, 'fruits-basket', [
    { line: 'collector', isbn: '9780316360166' },
    { line: 'collector', isbn: '9781975358297' }, // a reprint's ISBN: the line is skipped all the same
    { line: 'omnibus', isbn: '9781111111111' },
  ]);
  assert.deepEqual([...lines], ['collector']);
  // The series that holds it keeps saving it.
  assert.deepEqual([...(await linesHeldElsewhere(db, 'collectors-edition-series', [{ line: 'collector', isbn: '9780316360166' }]))], []);
});

test('Pretty Guardian Sailor Moon: the 12-volume Kodansha edition is offered and keeps its own ISBNs', async () => {
  const [edition] = knownEditions('sailor moon');
  assert.equal(edition?.title, 'Pretty Guardian Sailor Moon');
  assert.equal(edition?.isbns.length, 12);
  assert.equal(edition?.isbns[0], '9781935429746');
  assert.equal(edition?.status, 'FINISHED'); // so a full shelf shows Complete, not Caught up
  // Saved as a list of ISBNs, it is never looked up again (so the 1990s Mixx edition can't mix in),
  // but it is stamped as read, so the hourly re-read doesn't pick it again every run.
  const seen = fakeWeb({});
  const writes: unknown[] = [];
  const db = {
    from: (table: string) => {
      assert.equal(table, 'series', 'no books should be saved');
      return {
        update: (patch: Record<string, unknown>) => {
          assert.deepEqual(Object.keys(patch), ['volumes_synced_at']);
          writes.push(patch);
          return { eq: async () => ({ error: null }) };
        },
      };
    },
  };
  const r = await syncEnglishVolumes(db, {
    id: 'x',
    title_english: 'Pretty Guardian Sailor Moon',
    title_display: 'Pretty Guardian Sailor Moon',
    title_romaji: null,
    format: 'ISBN_LIST',
  });
  assert.equal(r.found, 0);
  assert.deepEqual(seen, []);
  assert.equal(writes.length, 1);
});

test('Tokyo Revengers: printed two volumes to a book, shown as 2-in-1s with the print ISBNs', async () => {
  const entry = (n: number, digital: string, print: string) =>
    `{{Graphic novel list\n|VolumeNumber    = ${n}\n|OriginalRelDate = May 17, 2017\n|LicensedRelDate = October 16, 2018 (digital)<br />July 26, 2022 (physical)\n|LicensedISBN    = ${digital}\n|LicensedISBN_note = (digital)<br />{{ISBNT|${print}}} (physical)\n}}\n`;
  const wikitext =
    '==Volume list==\n' +
    entry(1, '978-1-64212-515-3', '978-1-63858-571-8') +
    entry(2, '978-1-64212-580-1', '978-1-63858-571-8') +
    entry(3, '978-1-64212-600-6', '978-1-63858-572-5') +
    entry(4, '978-1-64212-601-3', '978-1-63858-572-5');
  fakeWeb({
    'en.wikipedia.org': (url) => {
      const p = url.searchParams;
      if (p.get('list') === 'search') return { query: { search: [{ title: 'List of Tokyo Revengers chapters' }] } };
      if (p.get('list') === 'allpages') return { query: { allpages: [{ title: 'List of Tokyo Revengers chapters' }] } };
      return { parse: { wikitext } };
    },
    // Digital single volumes are also listed; the print edition is 2-in-1s only.
    'openlibrary.org': () => ({
      docs: [eng('Tokyo Revengers, Vol. 1', '9781642125153'), eng('Tokyo Revengers, Vol. 2', '9781642125801')],
    }),
  });
  const r = await findEnglishVolumes({
    title_english: 'Tokyo Revengers',
    title_display: 'Tokyo Revengers',
    title_romaji: 'Tokyo Revengers',
  });
  assert.equal(r.volumes.length, 0);
  assert.deepEqual(
    r.omnibuses.map((o) => [o.number, o.coversFrom, o.coversTo, o.isbn]),
    [
      [1, 1, 2, '9781638585718'],
      [2, 3, 4, '9781638585725'],
    ],
  );
});

test('Rosen Maiden (misspelt): the search finds Rozen Maiden', async () => {
  const { closestName, suggestSpelling } = await import('../supabase/functions/_shared/spelling.ts');
  // What Wikipedia's search answered for "Rosen Maiden manga".
  const titles = ['Rozen Maiden', 'List of Tokyopop publications', 'Maria-sama ga Miteru', 'Varney the Vampire'];
  assert.equal(closestName('Rosen Maiden', titles), 'Rozen Maiden');
  assert.equal(closestName('Rozen Maiden', titles), null); // already right
  assert.equal(closestName('Model', ['Modal', 'Mode']), null); // too short to guess
  fakeWeb({ 'en.wikipedia.org': () => ({ query: { search: titles.map((title) => ({ title })) } }) });
  assert.equal(await suggestSpelling('rosen maiden'), 'Rozen Maiden');
});

test('Twisted-Wonderland: The Manga - Anthology: found through the edition subtitle', async () => {
  // Open Library's work record is just "Disney Twisted-Wonderland"; the volume and the word
  // "Anthology" are only on the edition it returns alongside.
  const anthology = {
    title: 'Disney Twisted-Wonderland',
    isbn: ['9781974746064'],
    language: ['eng'],
    publish_date: ['2025'],
    editions: {
      docs: [
        {
          title: 'Disney Twisted-Wonderland',
          subtitle: 'the Manga - Anthology, Vol. 2',
          isbn: ['9781974746064', '1974746062'],
          language: ['eng'],
          publish_date: ['2025'],
        },
      ],
    },
  };
  const others = [
    eng('Disney Twisted-Wonderland: The Manga – Book of Octavinelle, Vol. 1', '9781974755837', '2025'),
    eng('Disney Twisted-Wonderland: The Manga – Book of Savanaclaw, Vol. 1', '9781974752898', '2025'),
    eng('Twisted Wonderland Coloring Book', '9781000000001', '2021'),
  ];
  fakeWeb({ 'openlibrary.org': () => ({ docs: [anthology, ...others] }) });
  const { volumes } = await findEnglishVolumes(
    {
      title_english: 'Twisted-Wonderland: The Manga—Anthology',
      title_display: 'Twisted-Wonderland: The Manga—Anthology',
      title_romaji: 'Disney Twisted-Wonderland Anthology Comic',
    },
    [],
  );
  assert.deepEqual(
    volumes.map((v) => [v.number, v.isbn, v.inferred]),
    [
      [1, null, true],
      [2, '9781974746064', false],
    ],
  );
});

test("Komi's one-chapter original is not given the full series' 37 volumes", async () => {
  // MangaUpdates only has the full series, under the very name AniList gives the one-shot.
  const lookup = async (format: string) => {
    fakeWeb({
      'graphql.anilist.co': () => ({ data: { Media: { volumes: null, format, status: 'FINISHED' } } }),
      'api.mangaupdates.com': (url) =>
        url.pathname.endsWith('/search')
          ? { results: [{ record: { series_id: 1, title: 'Komi-san wa Komyushou desu.' } }] }
          : {
              title: 'Komi-san wa Komyushou desu.',
              associated: [{ title: "Komi Can't Communicate" }],
              publishers: [{ type: 'English', publisher_name: 'Viz', notes: '37 Volumes; Complete' }],
            },
      'openlibrary.org': () => ({ docs: [], numFound: 0 }),
    });
    const saved: { number: number }[] = [];
    // Stands in for the database: an empty catalogue that notes the books saved to it.
    const table = (name: string) => {
      const q: unknown = new Proxy(() => {}, {
        get: (_, key) => {
          if (key === 'then') return (done: (r: unknown) => void) => done({ data: [], error: null, count: 0 });
          return (rows: unknown) => {
            if (name === 'volumes' && (key === 'insert' || key === 'upsert')) saved.push(...[rows].flat() as never[]);
            return q;
          };
        },
      });
      return q;
    };
    await syncEnglishVolumes(
      { from: table },
      {
        id: 'x',
        anilist_id: 86813,
        title_english: null,
        title_display: 'Komi-san wa Komyushou desu.',
        title_romaji: 'Komi-san wa Komyushou desu.',
        format,
      },
      [],
      { mangaUpdates: true },
    );
    return saved.length;
  };
  assert.equal(await lookup('ONE_SHOT'), 0);
  assert.equal(await lookup('MANGA'), 37); // the full series still gets its numbers
});
