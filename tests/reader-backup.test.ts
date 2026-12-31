// The daily copy of what readers entered: file names, clean-up, reading back and warnings.
import assert from 'node:assert/strict';
import { test } from 'node:test';

import { backupDay, backupFile, backupProblem, oldBackups, packCopy, unpackCopy } from '../supabase/functions/_shared/reader-backup.ts';

const now = Date.parse('2027-02-01T09:24:00Z');
const row = (day: string, marks = 100, more = {}) => ({ day, marks, second_copy: 'saved', error: null, saved_at: `${day}T00:24:00Z`, ...more });

test('copies are kept 30 days, and other files are never deleted', () => {
  assert.equal(backupFile(backupDay(now)), 'readers-2027-02-01.json.gz');
  const files = ['readers-2027-02-01.json.gz', 'readers-2027-01-02.json.gz', 'readers-2027-01-01.json.gz', 'before-merge.json.gz'];
  assert.deepEqual(oldBackups(files, now), ['readers-2027-01-01.json.gz']);
});

test('a copy reads back the same, and a cut-off one is refused', async () => {
  const copy = { version: 1, taken_at: 'x', user_series: [{ notes: 'é漫画' }], user_volumes: [1, 2] };
  const bytes = await packCopy(copy);
  assert.deepEqual(await unpackCopy(bytes), copy);
  await assert.rejects(unpackCopy(bytes.slice(0, bytes.length - 12)));
  await assert.rejects(unpackCopy(await packCopy({ ...copy, version: 2 })));
});

test('the owner hears when copies stop, marks vanish or the second copy fails', () => {
  assert.equal(backupProblem([row('2027-02-01'), row('2027-01-31')], now), null);
  assert.equal(backupProblem([row('2027-02-01', 100, { second_copy: 'not set up' })], now), null);
  assert.match(backupProblem([row('2027-02-01', 0, { error: 'full' }), row('2027-01-30')], now) ?? '', /since 2027-01-30.*full/);
  assert.equal(backupProblem([row('2027-02-01', 0, { error: 'full' }), row('2027-01-31')], now), null); // tried again within the hour
  assert.match(backupProblem([row('2027-02-01', 40), row('2027-01-31')], now) ?? '', /down from 100/);
  assert.match(backupProblem([row('2027-02-01', 100, { second_copy: 'R2 PUT 403' })], now) ?? '', /R2 PUT 403/);
});
