// Cover copies in Cloudflare R2: object names and the cost stop gaps.
import assert from 'node:assert/strict';
import { test } from 'node:test';

import {
  COVER_COPY_MAX_BYTES,
  COVER_COPY_MAX_UPLOADS_PER_MONTH,
  coverCopyAllowance,
  coverCopyKey,
  coverCopyUrl,
  mayUpload,
} from '../supabase/functions/_shared/cover-copies.ts';

const on = { setting: 'on', storedBytes: 0, uploadsThisMonth: 0, configured: true };

test('a new object name each time, with the picture type', () => {
  assert.equal(coverCopyKey('abc', 'image/jpeg', 36), 'v/abc-10.jpg');
  assert.equal(coverCopyKey('abc', 'image/png', 36), 'v/abc-10.png');
  assert.notEqual(coverCopyKey('abc', 'image/jpeg', 1), coverCopyKey('abc', 'image/jpeg', 2));
  assert.equal(coverCopyUrl('v/abc-10.jpg'), 'https://covers.fmangatracker.com/v/abc-10.jpg');
});

test('copies stay off until the secrets are set and the owner switches them on', () => {
  assert.equal(coverCopyAllowance({ ...on, configured: false }).allowed, false);
  assert.equal(coverCopyAllowance({ ...on, setting: 'off' }).allowed, false);
  assert.equal(coverCopyAllowance({ ...on, setting: null }).allowed, false);
  assert.equal(coverCopyAllowance(on).allowed, true);
});

test('the storage and monthly upload caps stop copies', () => {
  assert.equal(coverCopyAllowance({ ...on, storedBytes: COVER_COPY_MAX_BYTES }).allowed, false);
  assert.equal(coverCopyAllowance({ ...on, uploadsThisMonth: COVER_COPY_MAX_UPLOADS_PER_MONTH }).allowed, false);
  assert.equal(mayUpload(COVER_COPY_MAX_BYTES - 100, 0, 100), true);
  assert.equal(mayUpload(COVER_COPY_MAX_BYTES - 100, 0, 101), false);
  assert.equal(mayUpload(0, COVER_COPY_MAX_UPLOADS_PER_MONTH - 1, 1), true);
  assert.equal(mayUpload(0, COVER_COPY_MAX_UPLOADS_PER_MONTH, 1), false);
  // Under R2's free plan: 10 GB and 1 million uploads a month.
  assert.ok(COVER_COPY_MAX_BYTES < 10e9 && COVER_COPY_MAX_UPLOADS_PER_MONTH < 1e6);
});
