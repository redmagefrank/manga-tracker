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

test('a page that is unclear says nothing', () => {
  assert.deepEqual(yenPage(''), []);
  assert.deepEqual(yenPage(block('Main', '9781975317485')), []); // no size: not shown to be paper
  assert.deepEqual(yenPage(block('Digital', '9781975317485') + block('Main', '9781975317485', '5"x7.5"')), []);
});

test('the sitemap gives each title once, without novels', () => {
  const loc = (p: string) => `<url><loc>\n  https://yenpress.com${p}\n</loc></url>`;
  const map = loc('/series/x') + loc('/titles/9781975317485-white-cat-vol-1') + loc('/titles/9781975317485-white-cat-vol-1') +
    loc('/titles/9781975372460-date-a-live-vol-17-light-novel') + loc('/titles/9781975341367-the-graphic-novels-of-x');
  assert.deepEqual(yenTitles(map).map((t) => t.isbn), ['9781975317485', '9781975341367']);
  assert.ok(YEN_ISBN.test('9781975317485') && !YEN_ISBN.test('9781975980000'));
});
