import assert from 'node:assert/strict';
import { test } from 'node:test';

import { removalWarning } from '../src/lib/collection.ts';

const mark = (owned: boolean, read = false, preordered = false) => ({ owned, read, preordered, wishlist: false });

test('no warning when you own none of the books', () => {
  assert.equal(removalWarning([]), null);
  // Read, wishlisted or preordered alone doesn't ask: only owned books do.
  assert.equal(removalWarning([mark(false, true), mark(false, false, true), mark(false)]), null);
});

test('warns when you own any book, naming what gets cleared', () => {
  assert.equal(
    removalWarning([mark(true, true), mark(true), mark(false, false, true), mark(false)]),
    'You own 2 books in this series. Removing it clears your marks on it: Owned on 2 books, Read on 1 and ' +
      'Preordered on 1, plus any chapters you marked read. If you add it back later, it starts with nothing marked.',
  );
});

test('one owned book, nothing else marked', () => {
  assert.equal(
    removalWarning([mark(true), mark(false)]),
    'You own 1 book in this series. Removing it clears your marks on it: Owned on 1 book, plus any chapters ' +
      'you marked read. If you add it back later, it starts with nothing marked.',
  );
});
