import assert from 'node:assert/strict';
import { test } from 'node:test';

import { givesUp, isNoAnswer } from '../src/lib/connection.ts';
import type { LibraryEntry, UserVolume } from '../src/lib/data.ts';
import { savedCopies, type Store } from '../src/lib/saved-copy.ts';
import { savedWhen } from '../src/lib/saved-when.ts';

const none: UserVolume = { owned: false, read: false, wishlist: false, preordered: false };
const entry = (id: string, wishlist = false) =>
  ({
    series_id: id,
    wishlist,
    series: { id, title_display: id },
    volumes: [1, 2].map((n) => ({ id: `${id}-${n}`, number: n, user_volumes: [] })),
  }) as unknown as LibraryEntry;

function phone() {
  const files = new Map<string, string>();
  const store: Store = {
    read: async (n) => files.get(n) ?? null,
    write: async (n, t) => void files.set(n, t),
    remove: async (n) => void files.delete(n),
  };
  // Opening the app again: the same files, nothing in memory.
  return { files, open: () => savedCopies(store) };
}

test('the shelf is there after the app is closed, for the same person only', async () => {
  const p = phone();
  const app = p.open();
  await app.save('library', 'frank', [entry('a')], app.changeCount());
  assert.equal((await p.open().read('library', 'frank'))?.entries[0].series_id, 'a');
  assert.equal(await p.open().read('library', 'someone else'), null);
  assert.equal(await p.open().read('wishlist', 'frank'), null);
});

test('a mark saved on the server is in the copy without loading the list again', async () => {
  const p = phone();
  const app = p.open();
  await app.save('library', 'frank', [entry('a'), entry('b')], app.changeCount());
  await app.setMarks(new Map([['b-2', { ...none, owned: true }]]));
  const b = (await p.open().read('library', 'frank'))!.entries[1];
  assert.deepEqual(
    b.volumes.map((v) => v.user_volumes[0]?.owned ?? false),
    [false, true],
  );
});

test('a list that was loading while a mark was saved does not undo it', async () => {
  const app = phone().open();
  await app.save('library', 'frank', [entry('a')], app.changeCount());
  const before = app.changeCount();
  await app.setMarks(new Map([['a-1', { ...none, owned: true }]]));
  await app.save('library', 'frank', [entry('a')], before);
  assert.equal((await app.read('library', 'frank'))!.entries[0].volumes[0].user_volumes[0].owned, true);
});

test('starting to collect moves a series from the wishlist to the library, and removing drops it', async () => {
  const app = phone().open();
  await app.save('library', 'frank', [entry('a')], app.changeCount());
  await app.save('wishlist', 'frank', [entry('w', true)], app.changeCount());
  const ids = async (s: 'library' | 'wishlist') => (await app.read(s, 'frank'))!.entries.map((e) => e.series_id);
  await app.setFollow('w', { wishlist: false });
  assert.deepEqual([await ids('library'), await ids('wishlist')], [['w', 'a'], []]);
  await app.setFollow('a', { notes: 'x' });
  assert.deepEqual(await ids('library'), ['w', 'a']);
  await app.drop('w');
  assert.deepEqual(await ids('library'), ['a']);
});

test('signing out takes the copy off the phone, even with a list still loading', async () => {
  const p = phone();
  const app = p.open();
  const before = app.changeCount();
  await app.save('library', 'frank', [entry('a')], before);
  await app.clear();
  await app.save('library', 'frank', [entry('a')], before);
  assert.equal(p.files.size, 0);
  assert.equal(await app.read('library', 'frank'), null);
});

test('a damaged copy counts as none', async () => {
  const p = phone();
  p.files.set('library', '{"version":1,"userId":"frank","entr');
  assert.equal(await p.open().read('library', 'frank'), null);
});

test('only a request that got no answer counts as no signal', () => {
  for (const m of ['TypeError: Network request failed', 'TypeError: Failed to fetch', 'AbortError: Aborted'])
    assert.ok(isNoAnswer(m), m);
  assert.ok(!isNoAnswer('new row violates row-level security policy'));
});

test('reads and shelf changes give up on a dead connection; lookups may take their time', () => {
  const at = (path: string) => `https://x.supabase.co${path}`;
  assert.ok(givesUp(at('/rest/v1/volumes?select=*'), 'GET'));
  assert.ok(givesUp(at('/rest/v1/user_volumes'), 'POST'));
  assert.ok(givesUp(at('/auth/v1/token?grant_type=refresh_token'), 'POST'));
  assert.ok(!givesUp(at('/functions/v1/sync-series'), 'POST'));
  assert.ok(!givesUp(at('/rest/v1/rpc/catalog_totals'), 'POST'));
});

test('the copy says when it is from', () => {
  const now = new Date(2026, 11, 31, 16, 0);
  assert.equal(savedWhen(new Date(2026, 11, 31, 14, 5).toISOString(), now), '2:05 PM today');
  assert.equal(savedWhen(new Date(2026, 11, 30, 0, 30).toISOString(), now), '12:30 AM yesterday');
  assert.equal(savedWhen(new Date(2026, 11, 28, 9, 0).toISOString(), now), '9:00 AM on Dec 28');
});
