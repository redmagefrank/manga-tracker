import assert from 'node:assert/strict';
import { test } from 'node:test';

import { classifyVolumes, ownAllPlan, seriesTotals, totalsLine, type VolumeInput } from '../src/lib/collection.ts';
import { libraryCsv } from '../src/lib/export-csv.ts';
import { collectionStats, monthName } from '../src/lib/stats.ts';
import { alertEvents, mistakenReleases } from '../supabase/functions/_shared/alerts.ts';
import { latestDate, releaseDateText, releaseStates } from '../supabase/functions/_shared/release.ts';

const today = '2026-12-26';
type Row = [number: number, date: string | null, approximate?: boolean, source?: string];
const states = (rows: Row[], day = today) =>
  releaseStates(
    rows.map(([number, date, approximate = false, source = 'imported']) => ({
      number,
      edition: 'standard',
      date,
      approximate,
      source,
    })),
    day,
  );
const vol = (number: number, releaseDate: string | null, more: Partial<VolumeInput> = {}): VolumeInput => ({
  number,
  edition: 'standard',
  releaseDate,
  source: 'imported',
  owned: false,
  read: false,
  ...more,
});

test('release: a rough date is out once the whole month or year has passed', () => {
  assert.equal(latestDate('2026-02-01', true), '2026-02-28');
  assert.equal(latestDate('2026-01-01', true), '2026-12-31');
  assert.equal(latestDate('2026-01-01', false), '2026-01-01');
  assert.deepEqual(states([[1, '2026-01-01', true]]), ['unknown']);
  assert.deepEqual(states([[1, '2026-01-01', true]], '2026-12-31'), ['released']);
  assert.deepEqual(states([[1, '2026-12-01', true]]), ['unknown']);
  assert.deepEqual(states([[1, '2026-11-01', true]]), ['released']);
  assert.deepEqual(states([[1, '2027-01-01', true]]), ['upcoming']);
  assert.deepEqual(states([[1, '2026-01-01']]), ['released']);
  assert.equal(releaseDateText('2027-01-01', true), '2027');
  assert.equal(releaseDateText('2027-03-01', true), 'Mar 2027');
  assert.equal(releaseDateText('2027-01-01'), 'Jan 1, 2027');
});

test('release: a later volume that is out proves the earlier ones are', () => {
  assert.deepEqual(
    states([
      [1, null],
      [2, '2026-01-01', true],
      [3, '2026-06-02'],
    ]),
    ['released', 'released', 'released'],
  );
  // Only within its own line of books.
  const [single] = releaseStates(
    [
      { number: 1, edition: 'standard', date: null, approximate: false, source: 'imported' },
      { number: 2, edition: 'omnibus', date: '2020-01-02', approximate: false, source: 'imported' },
    ],
    today,
  );
  assert.equal(single, 'unknown');
});

test('release: an undated volume after a recent or coming one is not called out', () => {
  // Blue Lock 39 after 37 (May 2026); Campfire Cooking 13 after 11 (May 2027).
  assert.deepEqual(
    states([
      [37, '2026-05-12'],
      [39, null],
    ]),
    ['released', 'unknown'],
  );
  assert.deepEqual(
    states([
      [11, '2027-05-11'],
      [13, null],
    ]),
    ['upcoming', 'upcoming'],
  );
});

test('release: old books that only lack a date still count as out', () => {
  // Sailor Moon 9-12 after 8 (2018), and a list typed in by hand with no dates at all.
  assert.deepEqual(
    states([
      [8, '2018-01-01', true, 'manual'],
      [12, null, false, 'manual'],
    ]),
    ['released', 'released'],
  );
  assert.deepEqual(
    states([
      [1, null, false, 'manual'],
      [2, null, false, 'inferred'],
    ]),
    ['released', 'released'],
  );
  // A catalogue listing with no date anywhere can be a book still to come.
  assert.deepEqual(states([[1, null]]), ['unknown']);
});

test('release: a book you hold is out, and so are the ones before it', () => {
  const vols = [vol(1, null), vol(2, null, { owned: true }), vol(3, null)];
  assert.deepEqual(
    classifyVolumes(vols, today).map((v) => v.state),
    ['missing-gap', 'owned', 'unknown'],
  );
});

test('release: books that may not be out are not missing, new, or part of Own all', () => {
  const vols = [vol(1, '2026-05-05', { owned: true }), vol(2, '2026-01-01', { dateApproximate: true }), vol(3, null)];
  const t = seriesTotals(vols, today);
  assert.deepEqual([t.releasedCount, t.missingCount, t.latestReleased, t.newRelease], [1, 0, 1, null]);
  assert.deepEqual(ownAllPlan(vols, 'standard', today).toOwn, []);
  assert.deepEqual(t.nextVolume, { number: 2, releaseDate: '2026-01-01', dateText: '2026', dueDate: null });
  // A dated volume to come is the next one, before one with no date.
  const dated = seriesTotals([...vols, vol(4, '2027-03-02')], today);
  assert.equal(totalsLine(dated), 'Owned 1 of 1 · none missing · latest vol. 1 (next: vol. 4, Mar 2, 2027)');
});

test('release: a month-only book is new when its month ends; a year-only one never is', () => {
  const month = [vol(1, '2026-12-01', { dateApproximate: true })];
  assert.equal(seriesTotals(month, '2026-12-30').newRelease, null);
  assert.equal(seriesTotals(month, '2026-12-31').newRelease?.number, 1);
  const year = [vol(1, '2026-01-01', { dateApproximate: true })];
  assert.equal(seriesTotals(year, '2027-01-01').releasedCount, 1);
  assert.equal(seriesTotals(year, '2027-01-01').newRelease, null);
});

test('release: stats and the spreadsheet show a rough date as rough', () => {
  const volumes = [vol(1, '2027-01-01', { dateApproximate: true })];
  const { upcomingByMonth } = collectionStats([{ id: 's', title: 'S', volumes }], today);
  assert.deepEqual(
    upcomingByMonth.map((m) => monthName(m.month)),
    ['2027'],
  );
  assert.match(libraryCsv([{ title: 'S', status: null, volumes }], today), /,2027,Not out yet,/);
});

test('alerts: a book with no date is not recorded until its date is known, then alerts twice', () => {
  const follow = { user_id: 'u', series_id: 's', alerts_enabled: true, alerts_baselined_at: '2026-01-01T00:00:00Z' };
  const book = (id: string, number: number, release_date: string | null, date_approximate = false) => ({
    id,
    series_id: 's',
    number,
    edition: 'standard',
    release_date,
    date_approximate,
    source: 'imported',
  });
  const run = (vols: ReturnType<typeof book>[], known: string[], day: string) =>
    alertEvents([follow], vols, new Set(known), day).map((e) => [e.volume_id, e.kind, e.notify]);
  const base = book('v1', 1, '2026-05-12');
  const known = ['u|v1|released'];
  assert.deepEqual(run([base, book('v2', 2, null)], known, today), []);
  const dated = [base, book('v2', 2, '2027-02-02')];
  assert.deepEqual(run(dated, known, today), [['v2', 'announced', true]]);
  assert.deepEqual(run(dated, [...known, 'u|v2|announced'], '2027-02-02'), [['v2', 'released', true]]);
  // Only the year is known: announced ahead of it, never sent as out now.
  assert.deepEqual(run([base, book('v2', 2, '2027-01-01', true)], known, today), [['v2', 'announced', true]]);
  assert.deepEqual(run([base, book('v2', 2, '2026-01-01', true)], known, today), []);
  assert.deepEqual(run([base, book('v2', 2, '2026-01-01', true)], known, '2027-01-01'), [['v2', 'released', false]]);
});

test('alerts: quiet "released" records of books that are not out are taken back', () => {
  const vols = [
    { id: 'v1', series_id: 's', number: 1, edition: 'standard', release_date: '2026-05-12', source: 'imported' },
    { id: 'v2', series_id: 's', number: 2, edition: 'standard', release_date: null, source: 'imported' },
    { id: 'v3', series_id: 's', number: 3, edition: 'standard', release_date: '2027-05-12', source: 'imported' },
  ];
  const seen = (volume_id: string, notify = false, kind = 'released') => ({ user_id: 'u', volume_id, kind, notify });
  const all = [seen('v1'), seen('v2'), seen('v3', true), seen('v3', false, 'announced'), seen('gone')];
  assert.deepEqual(mistakenReleases(all, vols, today), [seen('v2')]);
});

test('release: marking a book dated later as owned does not make it, or the ones before it, out', () => {
  const vols = [vol(1, null), vol(2, '2027-02-02', { owned: true })];
  assert.deepEqual(
    classifyVolumes(vols, today).map((v) => [v.state, v.released]),
    [
      ['unknown', false],
      ['owned', false],
    ],
  );
});
