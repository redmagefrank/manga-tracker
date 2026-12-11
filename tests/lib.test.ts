import assert from 'node:assert/strict';
import { test } from 'node:test';

import {
  classifyVolumes,
  parseVolumeRange,
  seriesTotals,
  totalsLine,
  type VolumeInput,
} from '../src/lib/collection.ts';
import { buildTitleEntries, kanaToRomaji, normalizeTitle, rankByQuery, titleKeys } from '../src/lib/titles.ts';

test('kana romanizes with Hepburn, sokuon and long vowel marks', () => {
  assert.equal(kanaToRomaji('ちょっと'), 'chotto');
  assert.equal(kanaToRomaji('マッチ'), 'matchi');
  assert.equal(kanaToRomaji('ワンピース'), 'wanpiisu');
  assert.equal(kanaToRomaji('しょうねん'), 'shounen');
});

const overlaps = (a: string, b: string) => titleKeys(a).some((k) => titleKeys(b).includes(k));

test('romaji spellings of the same title share a key', () => {
  assert.ok(overlaps('Shōnen', 'Shounen'));
  assert.ok(overlaps('Shōnen', 'Shonen'));
  assert.ok(overlaps('Sōsō no Frieren', 'Sousou no Frieren'));
  assert.equal(normalizeTitle("Frieren: Beyond Journey's End"), 'frieren beyond journeys end');
  assert.equal(normalizeTitle('Kusuriya no Hitorigoto'), normalizeTitle('KUSURIYA NO HITORIGOTO!'));
  assert.equal(normalizeTitle('ＳＰＹ　ＦＡＭＩＬＹ'), normalizeTitle('Spy Family'));
});

test('katakana and hiragana titles normalize equal', () => {
  assert.equal(normalizeTitle('チェンソーマン'), normalizeTitle('ちぇんそーまん'));
});

test('title entries drop duplicate normalized forms', () => {
  const entries = buildTitleEntries({
    romaji: 'Sousou no Frieren',
    english: "Frieren: Beyond Journey's End",
    native: '葬送のフリーレン',
    synonyms: ['Sōsō no Frieren', 'Frieren'],
  });
  const norms = entries.map((e) => e.normalized);
  assert.equal(new Set(norms).size, norms.length);
  assert.ok(norms.includes('soso no frieren'));
  assert.ok(norms.includes('frieren beyond journeys end'));
  assert.ok(norms.includes('sousou no frieren'));
  assert.equal(entries.filter((e) => e.normalized === 'soso no frieren').length, 1);
});

const today = '2026-12-11';

test('out-of-order ownership marks the gap below the highest owned volume', () => {
  const vols: VolumeInput[] = [
    { number: 1, owned: false, read: false },
    { number: 2, owned: true, read: true },
    { number: 3, owned: true, read: false },
    { number: 4, owned: false, read: true },
    { number: 5, owned: false, read: false, releaseDate: '2027-03-03' },
  ];
  const states = classifyVolumes(vols, today).map((v) => v.state);
  assert.deepEqual(states, ['missing-gap', 'owned', 'owned', 'missing', 'upcoming']);
});

test('read is independent of owned', () => {
  const vols: VolumeInput[] = [{ number: 1, owned: false, read: true }];
  const t = seriesTotals(vols, today);
  assert.equal(t.readCount, 1);
  assert.equal(t.ownedCount, 0);
  assert.equal(t.missingCount, 1);
});

test('series totals and summary line', () => {
  const vols: VolumeInput[] = [];
  for (let n = 1; n <= 15; n++) vols.push({ number: n, owned: n > 3, read: false });
  vols.push({ number: 16, owned: false, read: false, releaseDate: '2027-03-03' });
  vols.push({ number: 1, edition: 'box-set', owned: true, read: false });
  const t = seriesTotals(vols, today);
  assert.equal(t.releasedCount, 15);
  assert.equal(t.ownedCount, 12);
  assert.equal(t.missingCount, 3);
  assert.equal(t.gapCount, 3);
  assert.equal(t.latestReleased, 15);
  assert.equal(totalsLine(t), 'Owned 12 of 15 · 3 missing · latest vol. 15 (next: vol. 16, Mar 3, 2027)');
});

test('volume ranges parse', () => {
  assert.deepEqual(parseVolumeRange('1-3, 5, 7 to 8'), [1, 2, 3, 5, 7, 8]);
  assert.deepEqual(parseVolumeRange('4-2'), [2, 3, 4]);
  assert.throws(() => parseVolumeRange('abc'));
});

test('type-ahead ranks exact and prefix matches first, across languages', () => {
  const items = [
    { id: 'ln', names: ['Frieren: Beyond Journey\'s End (Novel)', 'Sousou no Frieren'] },
    { id: 'other', names: ['Spy x Family', 'SPY×FAMILY'] },
    { id: 'apothecary', names: ['The Apothecary Diaries', 'Kusuriya no Hitorigoto', '薬屋のひとりごと'] },
    { id: 'frieren', names: ['Frieren', 'Sousou no Frieren', '葬送のフリーレン'] },
  ];
  const byName = (q: string) => rankByQuery(items, (i) => i.names, q).map((r) => r.item.id);
  assert.equal(byName('frieren')[0], 'frieren');
  assert.equal(byName('kusuriya')[0], 'apothecary');
  assert.equal(byName('apothecary')[0], 'apothecary');
  assert.equal(byName('diaries')[0], 'apothecary');
  assert.equal(byName('薬屋')[0], 'apothecary');
  assert.equal(byName('sōsō')[0], 'ln');
  const ranked = rankByQuery(items, (i) => i.names, 'kusu');
  assert.equal(ranked[0].matchedName, 'Kusuriya no Hitorigoto');
  assert.equal(ranked.at(-1)!.score, 0);
});
