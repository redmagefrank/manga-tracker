import assert from 'node:assert/strict';
import { test } from 'node:test';

import type { VolumeInput } from '../src/lib/collection.ts';
import { newlySeen, readBarcode, scanAnswer, scanLabel, typedIsbn, volumeList } from '../src/lib/scan.ts';

const TODAY = '2027-01-10';
const vol = (number: number, over: Partial<VolumeInput> = {}): VolumeInput => ({
  number,
  edition: 'standard',
  releaseDate: '2020-01-01',
  owned: false,
  read: false,
  source: 'imported',
  ...over,
});
const omnibus = (number: number, coversFrom: number, coversTo: number, over: Partial<VolumeInput> = {}) =>
  vol(number, { edition: 'omnibus', coversFrom, coversTo, ...over });

test('only a book barcode with a right check digit is an ISBN', () => {
  assert.deepEqual(readBarcode('9781421580364'), { isbn: '9781421580364' });
  assert.equal(readBarcode('9781421580365'), null); // one digit misread
  assert.equal(readBarcode('036000291452'), 'store'); // a shop's UPC
  assert.equal(readBarcode('0036000291452'), 'store'); // the same, as an iPhone reports it
  assert.equal(readBarcode('9790060115615'), 'store'); // printed music
  assert.equal(readBarcode('https://example.com'), null);
});

test('typed ISBNs: dashes, 10 digits, and a slip is refused', () => {
  assert.equal(typedIsbn(' 978-1-4215-8036-4 '), '9781421580364');
  assert.equal(typedIsbn('0-306-40615-2'), '9780306406157');
  assert.equal(typedIsbn('080442957x'), '9780804429573');
  assert.equal(typedIsbn('0306406153'), null);
  assert.equal(typedIsbn('97814215803'), null);
  assert.equal(typedIsbn('036000291452'), null);
});

test('a barcode held in view counts once, and again after it was away', () => {
  assert.equal(newlySeen(null, 'a', 0), true);
  assert.equal(newlySeen({ code: 'a', at: 1000 }, 'a', 1200), false);
  assert.equal(newlySeen({ code: 'a', at: 1000 }, 'b', 1200), true);
  assert.equal(newlySeen({ code: 'a', at: 1000 }, 'a', 5000), true);
});

test('labels', () => {
  assert.equal(scanLabel(vol(3)), 'Vol. 3');
  assert.equal(scanLabel(vol(15, { coversFrom: 15, coversTo: 17 })), 'Vol. 15–17');
  assert.equal(scanLabel(omnibus(2, 4, 6)), 'Omnibus 2 (vols. 4–6)');
  assert.equal(volumeList([4]), 'vol. 4');
  assert.equal(volumeList([7, 1, 5, 3, 6]), 'vols. 1, 3 and 5–7');
});

test('a single: owned, owned inside an omnibus, or not owned', () => {
  const books = [vol(1), vol(2, { owned: true }), vol(3), vol(4), vol(5), vol(6), omnibus(1, 1, 3), omnibus(2, 4, 6, { owned: true })];
  assert.equal(scanAnswer(books, books[1], TODAY).own, 'yes');
  assert.equal(scanAnswer(books, books[0], TODAY).own, 'no');
  const inside = scanAnswer(books, books[4], TODAY);
  assert.equal(inside.own, 'inside');
  assert.equal(inside.detail, "It's inside your Omnibus 2.");
});

test('an omnibus: how much of it you already have as singles', () => {
  const books = [vol(1, { owned: true }), vol(2, { owned: true }), vol(3), vol(4), omnibus(1, 1, 2), omnibus(2, 3, 4)];
  assert.equal(scanAnswer(books, books[4], TODAY).own, 'inside');
  assert.equal(scanAnswer(books, books[5], TODAY).own, 'no');
  const three = [vol(1, { owned: true }), vol(2), vol(3, { owned: true }), omnibus(1, 1, 3)];
  const part = scanAnswer(three, three[3], TODAY);
  assert.equal(part.own, 'part');
  assert.equal(part.detail, 'You already have vols. 1 and 3, and not vol. 2.');
});

test('a book whose volume list is a guess says nothing about the singles', () => {
  // Reaches past the last single, so it is numbered its own way (Ranma ½'s 2-in-1s).
  const books = [vol(1, { owned: true }), vol(2, { owned: true }), omnibus(1, 1, 2, { owned: true }), omnibus(2, 3, 4)];
  const single = [vol(1), vol(2), omnibus(1, 1, 2, { owned: true }), omnibus(2, 3, 4)];
  assert.equal(scanAnswer(single, single[0], TODAY).own, 'no');
  assert.equal(scanAnswer(books, books[3], TODAY).own, 'no');
});

test('a volume split between two books, with one of them owned', () => {
  const deluxe = (n: number, from: number, to: number, owned = false) =>
    vol(n, { edition: 'deluxe', coversFrom: from, coversTo: to, owned, source: 'manual' });
  const books = [...Array.from({ length: 10 }, (_, i) => vol(i + 1)), deluxe(2, 5, 8, true), deluxe(3, 8, 10)];
  const answer = scanAnswer(books, books[7], TODAY);
  assert.equal(answer.own, 'part');
  assert.equal(answer.detail, 'Your Deluxe 2 holds some of it; the rest is in Deluxe 3.');
});

test('a preordered book says so', () => {
  const books = [vol(1, { preordered: true })];
  assert.equal(scanAnswer(books, books[0], TODAY).detail, 'You marked it preordered.');
});
