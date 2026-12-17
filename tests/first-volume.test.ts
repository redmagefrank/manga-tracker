// Search covers for series nobody has added yet (findFirstVolume): the lookup order and the
// English-publisher check, with every source's answer faked.
import assert from 'node:assert/strict';
import test from 'node:test';

type Answer = { match: (url: string, body: string) => boolean; json: unknown; status?: number };

async function withFetch<T>(answers: Answer[], run: (asked: string[]) => Promise<T>): Promise<T> {
  const realFetch = globalThis.fetch;
  const asked: string[] = [];
  globalThis.fetch = (async (input: string | URL | Request, init?: RequestInit) => {
    const url = String(input instanceof Request ? input.url : input);
    const body = typeof init?.body === 'string' ? init.body : '';
    asked.push(url);
    const a = answers.find((x) => x.match(url, body));
    return new Response(JSON.stringify(a?.json ?? {}), { status: a?.status ?? (a ? 200 : 404) });
  }) as typeof fetch;
  try {
    return await run(asked);
  } finally {
    globalThis.fetch = realFetch;
  }
}

const olDoc = (title: string, isbn: string) => ({ key: '/works/x', title, isbn: [isbn], language: ['eng'] });

test('search covers: Open Library by AniList names comes first, and nothing else is asked', async () => {
  const { findFirstVolume } = await import('../supabase/functions/_shared/first-volume.ts');
  const hit = await withFetch(
    [
      {
        match: (u) => u.startsWith('https://openlibrary.org/search.json') && u.includes('Kusuriya'),
        json: { docs: [olDoc('The Apothecary Diaries, Vol. 1', '9781646090709')] },
      },
    ],
    async (asked) => {
      const r = await findFirstVolume(['The Apothecary Diaries', 'Kusuriya no Hitorigoto']);
      assert.ok(!asked.some((u) => u.includes('mangaupdates') || u.includes('wikipedia')));
      return r;
    },
  );
  // The romaji name finds the book when the English name's search turns up nothing.
  assert.deepEqual(hit, { isbn: '9781646090709', source: 'open-library' });
});

test('search covers: the English name MangaUpdates lists finds books AniList names miss', async () => {
  const { findFirstVolume } = await import('../supabase/functions/_shared/first-volume.ts');
  const hit = await withFetch(
    [
      {
        match: (u, b) => u.endsWith('/series/search') && b.includes('Shingeki'),
        json: { results: [{ record: { series_id: 7, title: 'Shingeki no Kyojin' } }] },
      },
      {
        match: (u) => u.endsWith('/series/7'),
        json: {
          title: 'Shingeki no Kyojin',
          associated: [{ title: 'Attack on Titan' }],
          publishers: [{ publisher_name: 'Kodansha USA', type: 'English' }],
        },
      },
      {
        match: (u) => u.startsWith('https://openlibrary.org/search.json') && u.includes('Attack'),
        json: { docs: [olDoc('Attack on Titan 1', '9781612620244')] },
      },
    ],
    () => findFirstVolume([null, 'Shingeki no Kyojin']),
  );
  assert.deepEqual(hit, { isbn: '9781612620244', source: 'mangaupdates-name' });
});

test('search covers: Google Books skips other publishers and is asked only with a key', async () => {
  const { findFirstVolume } = await import('../supabase/functions/_shared/first-volume.ts');
  const answers: Answer[] = [
    {
      match: (u, b) => u.endsWith('/series/search') && b.includes('Obscure'),
      json: { results: [{ record: { series_id: 9, title: 'Obscure Manga' } }] },
    },
    {
      match: (u) => u.endsWith('/series/9'),
      json: { title: 'Obscure Manga', publishers: [{ publisher_name: 'Seven Seas', type: 'English' }] },
    },
    {
      match: (u) => u.startsWith('https://www.googleapis.com/books/v1/volumes'),
      json: {
        items: [
          {
            volumeInfo: {
              title: 'Obscure Manga, Vol. 1',
              publisher: 'Some Other Press',
              industryIdentifiers: [{ type: 'ISBN_13', identifier: '9781111111111' }],
            },
          },
          {
            volumeInfo: {
              title: 'Obscure Manga',
              subtitle: 'Vol. 1',
              publisher: 'Seven Seas Entertainment',
              industryIdentifiers: [{ type: 'ISBN_13', identifier: '9781222222222' }],
            },
          },
        ],
      },
    },
  ];
  const noKey = await withFetch(answers, () => findFirstVolume(['Obscure Manga']));
  assert.equal(noKey, null);
  let google = 0;
  const hit = await withFetch(answers, () =>
    findFirstVolume(['Obscure Manga'], { googleKey: 'k', onGoogle: () => google++ }),
  );
  assert.deepEqual(hit, { isbn: '9781222222222', source: 'google-books' });
  assert.equal(google, 1);
});
