// The catalogue lists printed English manga only: telling print publishers from ebook stores,
// the manga from the novel it was adapted from, and finding books the catalogues file oddly.

import assert from 'node:assert/strict';
import { test } from 'node:test';

import { printedInEnglish } from '../supabase/functions/_shared/english-index.ts';
import { edgeIsbns, plainFirstVolume, renamedVolume } from '../supabase/functions/_shared/isbn-neighbours.ts';
import { otherPrintings } from '../supabase/functions/_shared/volume-lookup.ts';
import {
  mangaPublisherFits,
  openLibraryListings,
  printedPublisher,
  publisherGroup,
} from '../supabase/functions/_shared/volume-parse.ts';

const english = (publisher_name: string, notes = '') => ({ publisher_name, notes, type: 'English' });

test('print check: ebook stores and chapter apps with no notes are not printed editions', () => {
  // As MangaUpdates lists them (December 2026).
  assert.equal(printedInEnglish([english('Harlequin K.K.'), english('SoftBank Creative')]), false);
  assert.equal(printedInEnglish([english('Tapastic', 'Complete/Expired')]), false);
  assert.equal(printedInEnglish([english('BisouBisou Comics'), english('MangaPlaza'), english('Renta!')]), false);
  assert.equal(printedPublisher(english('Manga Plaza', '4 volumes, ongoing')), false);
  assert.equal(printedPublisher(english('Some New App')), false);
  assert.equal(printedPublisher(english('Some New App', '89 Chapters; Complete')), false);
});

test('print check: print publishers count, with or without notes', () => {
  for (const [name, notes] of [
    ['Viz', 'Spring 2026'],
    ['Juné', '1 Volume - Dropped'],
    ['June', 'Complete/Print'],
    ['Seven Seas', 'March 2027'],
    ['Drawn & Quarterly', ''],
    ['Shogakukan Asia', '4 Volumes - Ongoing'],
    ['A Small Press', '1 Volume; Complete'],
    ['Lezhin US', 'Digital - Complete & Print - Complete - 9 Vol'],
    ['Harlequin Ginger Blossom (HarperCollins)', '1 Volume; Complete'],
  ])
    assert.equal(printedPublisher(english(name, notes)), true, `${name} ${notes}`);
});

test('print check: physical books beside a digital run, and small print houses', () => {
  for (const [name, notes] of [
    ['Seven Seas', '4 Omnibuses; Physical | 8 Volumes; Digital'],
    ['WEBTOON Unscrolled', ''],
    ['Tyndale House', ''],
    ['PictureBox', ''],
    ['Breakdown Press', ''],
    ['ComicsOne', ''],
    ['Crossed Hearts', 'December 2026'],
    ['Ink Pop', 'Spring 2027'],
    ['Omoi', ''],
    ['Alien Books', ''],
    ["Devil's Due Publishing", ''],
  ])
    assert.equal(printedPublisher(english(name, notes)), true, `${name} ${notes}`);
});

test("a novel with the manga's name is told apart by its publisher", () => {
  const expected = ['Seven Seas'];
  assert.equal(mangaPublisherFits('Harlequin Mills & Boon', expected), false);
  assert.equal(mangaPublisherFits('Seven Seas Entertainment', expected), true);
  assert.equal(mangaPublisherFits('VIZ Media LLC', []), true);
  assert.equal(mangaPublisherFits('Fanfare', []), true);
  assert.equal(mangaPublisherFits(null, expected), true);
});

test('an edition filed as an ebook is no listing', () => {
  const doc = (format: string) => ({
    title: 'Ichi the Witch, Vol. 1',
    isbn: ['9781974700462'],
    language: ['eng'],
    editions: { docs: [{ title: 'Ichi the Witch, Vol. 1', isbn: ['9781974700462'], format: [format] }] },
  });
  assert.equal(openLibraryListings([doc('Kindle Edition')]).length, 0);
  assert.equal(openLibraryListings([doc('Paperback')]).length, 1);
});

test('No Longer Heroine 1: found where the run points, under its earlier title', () => {
  const line = [
    { number: 1, isbn: null },
    { number: 2, isbn: '9781975346508' },
    { number: 3, isbn: '9781975346522' },
  ];
  assert.equal(edgeIsbns(line, 1, new Set())[0], '9781975346485');
  const book = { title: 'Heroine No More, Vol. 1', isbn13: '9781975346485', language: 'en', authors: ['Momoko Koda'] };
  assert.equal(renamedVolume(book, 1, ['Koda'])?.isbn, '9781975346485');
  assert.equal(renamedVolume(book, 2, ['Koda']), null);
  assert.equal(renamedVolume(book, 1, ['Takaki']), null);
  assert.equal(renamedVolume({ ...book, authors: undefined }, 1, ['Koda']), null);
});

test('edge ISBNs: only next to two books in a row from one run', () => {
  const at = (number: number, isbn: string | null) => ({ number, isbn });
  // After the last known book too.
  assert.equal(edgeIsbns([at(2, '9781975346508'), at(3, '9781975346522')], 4, new Set())[0], '9781975346546');
  assert.deepEqual(edgeIsbns([at(2, '9781975346508')], 1, new Set()), []);
  assert.deepEqual(edgeIsbns([at(2, '9781974701520'), at(3, '9781974702220')], 1, new Set()), []);
  assert.deepEqual(edgeIsbns([at(2, '9781975346508'), at(4, '9781975346546')], 3, new Set()), []);
});

test('Black Torch 1: listed with no number, next to volume 2 from the same publisher', () => {
  const singles = [
    { number: 1, isbn: null },
    { number: 2, isbn: '9781974701520', release_date: '2018-11-06' },
  ];
  const listings = [
    { title: 'Black torch', isbn13: '9781974700462', language: 'en', publishedDate: '2018' },
    { title: 'Black torch', isbn13: '9780856520310', language: 'en', publishedDate: '1978' },
    { title: 'Black torch', isbn13: '9781974701520', language: 'en', publishedDate: '2018' },
  ];
  const used = new Set(['9781974701520']);
  assert.equal(plainFirstVolume(listings, ['Black Torch'], singles, used)?.isbn, '9781974700462');
  // Without volume 2, or with two that fit, nothing is taken.
  assert.equal(plainFirstVolume(listings, ['Black Torch'], [singles[0]], used), null);
  const twice = [...listings, { title: 'Black Torch', isbn13: '9781974700479', language: 'en', publishedDate: '2018' }];
  assert.equal(plainFirstVolume(twice, ['Black Torch'], singles, used), null);
});

test('printings: the same volume from another publisher is kept, a second ISBN from the same one is not', () => {
  const book = (n: number, isbn13: string, publisher: string, publishedDate: string) => ({
    title: `Some Series, Vol. ${n}`,
    isbn13,
    publisher,
    publishedDate,
    language: 'en',
  });
  const listings = [
    book(1, '9781591820840', 'Tokyopop', '2003-04-08'),
    book(1, '9781612622699', 'Kodansha Comics', '2014-05-06'),
    book(1, '9781612622705', 'Kodansha Comics', '2014-05-06'),
  ];
  const main = {
    number: 1,
    isbn: '9781612622699',
    releaseDate: '2014-05-06',
    approximateDate: false,
    coverUrl: null,
    inferred: false,
  };
  const found = otherPrintings([main], listings, ['Some Series']);
  assert.deepEqual(
    found.map((p) => [p.number, p.isbn, p.publisher]),
    [[1, '9781591820840', 'tokyopop']],
  );
  assert.equal(publisherGroup('VIZ Media LLC; Shogakukan'), 'viz');
  assert.equal(publisherGroup('Tokyopop; Kodansha Comics'), null);
});

test('print check: a printed edition noted beside a digital one', () => {
  // As MangaUpdates lists them.
  for (const [name, notes] of [
    ['Kodansha Comics', '10 Volumes - Ongoing; Early Digital'], // The Witch and the Beast
    ['Viz', 'Digital simulpub | 13 Volumes - Ongoing'], // Choujin X
    ['Viz', 'Digital - Complete | 2 Vols - Complete'], // Kaiju No. 8: B-Side
    ['Net Comics', 'Published, 2 Volumes - Ongoing / Online, Volumes 1-7  - Complete'], // 10, 20, and 30
  ])
    assert.equal(printedPublisher(english(name, notes)), true, `${name} ${notes}`);
  for (const [name, notes] of [
    ['Kodansha USA', '22 Volumes - Ongoing | Digital'], // the whole entry is digital
    ['Kodansha USA', '13 Vols - Complete; digital'],
    ['Kodansha Comics', '34 Volumes (Complete) - Digital'],
    ['Seven Seas', 'Digital: 6 Volumes | Cancelled: 3 Volumes'],
    ['Coolmic', '27 Volumes - Ongoing; Early Digital'], // only sells ebooks
    ['K Manga', 'Digital simulpub | 13 Volumes'],
  ])
    assert.equal(printedPublisher(english(name, notes)), false, `${name} ${notes}`);
});

test('print check: a licence that never became a book', () => {
  assert.equal(printedInEnglish([english('Viz', 'Dropped')]), false);
  assert.equal(printedInEnglish([english('Viz', '20 Chapters - Canceled')]), false); // Cobra, in a magazine
  assert.equal(printedInEnglish([english('ComicsOne', 'Defunct, Never released')]), false); // Lupin III Y
  assert.equal(printedInEnglish([english('TokyoPop', 'Canceled / 4 Vols')]), true); // Demon Sacred
  assert.equal(printedInEnglish([english('Del Rey', 'Defunct / 9 Vols - Complete')]), true);
});

test('print check: app chapters and ebooks of publishers that also print', () => {
  // As MangaUpdates lists them: VIZ beside MANGA Plus is the Shonen Jump app, until its entry counts books.
  assert.equal(printedInEnglish([english('MANGA Plus'), english('Viz')]), false); // Raise Me, Hero!
  assert.equal(printedInEnglish([english('MANGA Plus'), english('Viz', '3 Volumes - Ongoing')]), true);
  assert.equal(printedInEnglish([english('Viz')]), true);
  // NETCOMICS beside the ebook shops, or alone as in its years of print (The Starry Night).
  assert.equal(printedInEnglish([english('Lezhin US'), english('NetComics', 'Defunct')]), false);
  assert.equal(printedInEnglish([english('Renta!'), english('Net Comics', '4 Volumes - Ongoing')]), true);
  assert.equal(printedInEnglish([english('Manta'), english('NETCOMICS', 'Print')]), true);
  assert.equal(printedInEnglish([english('Net Comics')]), true);
  assert.equal(printedInEnglish([english('Juné')]), false);
  assert.equal(printedInEnglish([english('Juné', '1 Volume - Complete/Print')]), true);
  assert.equal(printedInEnglish([english('Animate International')]), false);
  assert.equal(printedInEnglish([english('Animate International', '1 Volume - Complete')]), true);
  assert.equal(printedInEnglish([english('Orange Inc.', '10 Volumes - Ongoing')]), false);
});
