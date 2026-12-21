import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';

import {
  apartLines,
  classifyVolumes,
  inexactLines,
  seriesTotals,
  sharedVolumes,
  type VolumeInput,
} from '../src/lib/collection.ts';
import { exactContents } from '../src/lib/exact-contents.ts';

const today = '2026-12-19';
const singles = (n: number, owned: number[] = []): VolumeInput[] =>
  Array.from({ length: n }, (_, i) => ({ number: i + 1, owned: owned.includes(i + 1), read: false }));
const book = (edition: string, number: number, from: number, to: number, extra: Partial<VolumeInput> = {}) => ({
  number,
  edition,
  coversFrom: from,
  coversTo: to,
  owned: false,
  read: false,
  ...extra,
});
const single = (vs: VolumeInput[], n: number) =>
  classifyVolumes(vs, today).find((v) => (v.edition ?? 'standard') === 'standard' && v.number === n)!;

test('the app and the server use the same exact-contents rule', () => {
  assert.equal(
    readFileSync('src/lib/exact-contents.ts', 'utf8'),
    readFileSync('supabase/functions/_shared/exact-contents.ts', 'utf8'),
  );
});

test('a plain N-in-1 run marks its singles owned, even with a short or long last book', () => {
  // Tokyo Revengers: 2-in-1s, the last one holding 29-31.
  const vs = [
    ...singles(31),
    ...Array.from({ length: 14 }, (_, i) => book('omnibus', i + 1, i * 2 + 1, i * 2 + 2)),
    book('omnibus', 15, 29, 31, { owned: true }),
  ];
  assert.equal(single(vs, 30).state, 'owned');
  assert.equal(single(vs, 30).omnibusLabel, 'Omnibus 15');
});

test('Ranma ½: 2-in-1s numbered by the Japanese count mark no singles, even entered by hand', () => {
  const vs = [
    ...singles(36),
    ...Array.from({ length: 19 }, (_, i) =>
      book('omnibus', i + 1, i * 2 + 1, i * 2 + 2, { source: 'manual', owned: i === 0 }),
    ),
  ];
  assert.equal(single(vs, 1).state, 'missing');
  assert.equal(single(vs, 1).viaOmnibus, false);
  assert.deepEqual([...inexactLines(vs)], ['omnibus']);
});

test('a guessed range (not a plain run, not entered by hand) marks nothing', () => {
  // Gunslinger Girl's omnibus 1 was saved as vols. 7-8.
  const vs = [...singles(15), book('omnibus', 1, 7, 8, { owned: true }), book('omnibus', 2, 9, 10)];
  assert.equal(single(vs, 7).state, 'missing');
  // The same range checked by hand against the publisher counts.
  const hand = [...singles(15), book('omnibus', 1, 7, 8, { owned: true, source: 'manual' })];
  assert.equal(single(hand, 7).state, 'owned');
});

test('Fullmetal Edition: books without ranges mark nothing and their line is flagged', () => {
  const vs = [...singles(27), { number: 1, edition: 'named:Fullmetal Edition', owned: true, read: false }];
  assert.equal(single(vs, 1).state, 'missing');
  assert.ok(inexactLines(vs).has('named:Fullmetal Edition'));
});

test('Hellsing Deluxe 2 and 3 share vol. 8: owned only with both, partial with one', () => {
  const deluxe = (owned2: boolean, owned3: boolean) => [
    ...singles(10),
    book('deluxe', 1, 1, 4, { source: 'manual' }),
    book('deluxe', 2, 5, 8, { source: 'manual', owned: owned2 }),
    book('deluxe', 3, 8, 10, { source: 'manual', owned: owned3 }),
  ];
  const one = deluxe(true, false);
  assert.equal(single(one, 7).state, 'owned');
  assert.equal(single(one, 8).state, 'missing');
  assert.deepEqual(single(one, 8).partial, { owned: ['Deluxe 2'], missing: ['Deluxe 3'] });
  assert.equal(seriesTotals(one, today).ownedCount, 3); // vols. 5-7
  const both = deluxe(true, true);
  assert.equal(single(both, 8).state, 'owned');
  assert.equal(single(both, 8).omnibusLabel, 'Deluxe 2 and 3');
  assert.equal(single(both, 8).partial, undefined);
  assert.deepEqual(sharedVolumes(both), [{ number: 8, edition: 'deluxe', books: 'Deluxe 2 and 3' }]);
});

test('Angelic Layer: both omnibuses hold part of vol. 3', () => {
  const vs = [
    ...singles(5),
    book('omnibus', 1, 1, 3, { source: 'manual', owned: true }),
    book('omnibus', 2, 3, 5, { source: 'manual' }),
  ];
  assert.equal(single(vs, 2).state, 'owned');
  assert.equal(single(vs, 3).state, 'missing');
  assert.ok(single(vs, 3).partial);
  // Owning the single itself settles it.
  const own3 = vs.map((v) => (v.edition === undefined && v.number === 3 ? { ...v, owned: true } : v));
  assert.equal(single(own3, 3).state, 'owned');
  assert.equal(single(own3, 3).partial, undefined);
});

test('read through shared books needs every book read', () => {
  const vs = [
    ...singles(10),
    book('deluxe', 2, 5, 8, { source: 'manual', owned: true, read: true }),
    book('deluxe', 3, 8, 10, { source: 'manual', owned: true }),
  ];
  assert.equal(single(vs, 7).readViaOmnibus, true);
  assert.equal(single(vs, 8).readViaOmnibus, false);
});

test('two books of a line sharing more than one volume: neither counts', () => {
  // Bleach 3-in-1 25 once said 49-50, inside book 17's 49-51.
  const rows = [
    { number: 17, edition: 'omnibus', source: 'manual', covers_from: 49, covers_to: 51 },
    { number: 25, edition: 'omnibus', source: 'manual', covers_from: 49, covers_to: 50 },
    { number: 74, edition: 'standard', covers_from: null, covers_to: null },
  ];
  const exact = exactContents(rows);
  assert.equal(exact(rows[0]), false);
  assert.equal(exact(rows[1]), false);
});

test('reader marks stay: an owned single is owned whatever the books say', () => {
  const vs = [...singles(36, [5]), book('omnibus', 1, 1, 2, { source: 'manual' })];
  assert.equal(single(vs, 5).state, 'owned');
});

import { ownAllPlan, ownAllWarning } from '../src/lib/collection.ts';

test('Own all: marks the released books of one section and warns about shared volumes', () => {
  const vs = [
    ...singles(6, [1]),
    { number: 7, owned: false, read: false, releaseDate: '2027-03-01' },
    book('omnibus', 1, 1, 3, { owned: true }),
    book('omnibus', 2, 4, 6),
  ];
  const regular = ownAllPlan(vs, 'standard', today);
  assert.deepEqual(
    regular.toOwn.map((v) => v.number),
    [2, 3, 4, 5, 6],
  ); // not 1 (owned) or 7 (upcoming)
  assert.deepEqual(regular.overlaps, [{ section: 'omnibus', owned: 1, total: 2, volumes: [1, 2, 3, 4, 5, 6] }]);
  assert.equal(
    ownAllWarning('standard', regular.overlaps),
    'Some of these volumes are also in Omnibus (vols. 1–6; you own 1 of 2). Owning all regular volumes may mean owning the same volumes twice.',
  );
  const omni = ownAllPlan(vs, 'omnibus', today);
  assert.deepEqual(
    omni.toOwn.map((v) => v.number),
    [2],
  );
  assert.match(ownAllWarning('omnibus', omni.overlaps)!, /Regular volumes \(vols\. 1–6; you own 1 of 7\)/);
});

test('Own all: no warning when no other section holds the same volumes', () => {
  // Fullmetal Edition books don't say what they hold, so nothing is known to overlap.
  const vs = [...singles(3), { number: 1, edition: 'named:Fullmetal Edition', owned: false, read: false }];
  const plan = ownAllPlan(vs, 'named:Fullmetal Edition', today);
  assert.equal(plan.toOwn.length, 1);
  assert.equal(ownAllWarning('named:Fullmetal Edition', plan.overlaps), null);
});

test('Ranma ½ 2-in-1s run past the last single: shown as a set of their own, singles kept', () => {
  // VIZ's singles stop at 36; the 2-in-1s follow the 38 Japanese volumes.
  const vs = [
    ...singles(36, [1, 2]),
    ...Array.from({ length: 19 }, (_, i) =>
      book('omnibus', i + 1, i * 2 + 1, i * 2 + 2, { source: 'manual', owned: i === 0 }),
    ),
  ];
  assert.deepEqual([...apartLines(vs)], [['omnibus', { reach: 38, lastSingle: 36 }]]);
  // Owned singles stay owned; owning 2-in-1 no. 1 marks nothing else.
  assert.equal(single(vs, 1).state, 'owned');
  assert.equal(single(vs, 3).state, 'missing');
  // A line within the singles is not set apart.
  assert.equal(apartLines([...singles(31), book('omnibus', 1, 1, 2)]).size, 0);
});
