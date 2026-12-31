// Yen Press's own pages tell its ebooks' ISBNs from its paperbacks'.
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { YEN_ISBN, yenPage, yenTitles } from '../supabase/functions/_shared/yen-press.ts';

const block = (label: string, isbn: string, size = '') => `<!-- ${label} -->
  <div class="detail-info">${size && `<span class="type">Trim Size</span><p class="info">${size}</p>`}
  <span class="type">ISBN</span>
  <p class="info">${isbn}</p></div>`;

test('the page says which ISBN is the ebook\'s, whichever comes first', () => {
  const ebook = { isbn: '9781975317478', kind: 'ebook' };
  const print = { isbn: '9781975317485', kind: 'print' };
  assert.deepEqual(yenPage(block('Digital', ebook.isbn) + block('Main', print.isbn, '5"x7.5"')), [ebook, print]);
  assert.deepEqual(yenPage(block('Main', print.isbn, '5"x7.5"') + block('Digital', ebook.isbn)), [print, ebook]);
});

test('a Yen On book is a novel, on paper too', () => {
  const page = block('Main', '9798855428780', '5.5"x8.25"').replace('</div>', '<span class="type">Imprint</span>\n<p class="info">Yen On</p></div>');
  assert.deepEqual(yenPage(page), [{ isbn: '9798855428780', kind: 'novel' }]);
  assert.deepEqual(yenPage(page.replace('Yen On', 'Yen Press')), [{ isbn: '9798855428780', kind: 'print' }]);
});

test('a page that is unclear says nothing', () => {
  assert.deepEqual(yenPage(''), []);
  assert.deepEqual(yenPage(block('Main', '9781975317485')), []); // no size: not shown to be paper
  assert.deepEqual(yenPage(block('Digital', '9781975317485') + block('Main', '9781975317485', '5"x7.5"')), []);
});

test('the sitemap gives each title once, and tells novels', () => {
  const loc = (p: string) => `<url><loc>\n  https://yenpress.com${p}\n</loc></url>`;
  const novels = ['9781975372460-date-a-live-vol-17-light-novel', '9781975300001-solo-leveling-vol-2-novel', '9781975300002-semantic-error-novel-5', '9798400905544-omniscient-reader-s-viewpoint-novel-vol-6'];
  const books = ['9781975317485-white-cat-vol-1', '9781975300003-the-novel-s-extra-vol-1', '9781975341367-the-mortal-instruments-the-graphic-novel-vol-10'];
  const map = loc('/series/x') + [...novels, ...books, books[0]].map((t) => loc(`/titles/${t}`)).join('');
  const found = yenTitles(map);
  assert.deepEqual(found.filter((t) => t.novel).map((t) => t.path.slice(8)), novels);
  assert.deepEqual(found.filter((t) => !t.novel).map((t) => t.path.slice(8)), books);
  assert.ok(YEN_ISBN.test('9781975317485') && !YEN_ISBN.test('9781975980000'));
});
