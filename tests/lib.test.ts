import assert from 'node:assert/strict';
import { test } from 'node:test';

import {
  classifyVolumes,
  parseVolumeRange,
  seriesTotals,
  totalsLine,
  type VolumeInput,
} from '../src/lib/collection.ts';
import {
  buildTitleEntries,
  kanaToRomaji,
  normalizeTitle,
  likeFragment,
  rankByQuery,
  titleKeys,
} from '../src/lib/titles.ts';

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
  assert.equal(totalsLine(t, true), 'Owned 12 of 15'); // complete series show only the count
});

test('volume ranges parse', () => {
  assert.deepEqual(parseVolumeRange('1-3, 5, 7 to 8'), [1, 2, 3, 5, 7, 8]);
  assert.deepEqual(parseVolumeRange('4-2'), [2, 3, 4]);
  assert.throws(() => parseVolumeRange('abc'));
});

test('type-ahead ranks exact and prefix matches first, across languages', () => {
  const items = [
    { id: 'ln', names: ["Frieren: Beyond Journey's End (Novel)", 'Sousou no Frieren'] },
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

import { parseVolumes, splitVolume } from '../supabase/functions/_shared/volume-parse.ts';

test('volume numbers are read from listing titles', () => {
  assert.deepEqual(splitVolume("Frieren: Beyond Journey's End, Vol. 3"), {
    base: "Frieren: Beyond Journey's End",
    number: 3,
  });
  assert.deepEqual(splitVolume('The Apothecary Diaries 07 (Manga)'), { base: 'The Apothecary Diaries', number: 7 });
  assert.equal(splitVolume('One Piece, Volume 105')?.number, 105);
  assert.equal(splitVolume('Chainsaw Man, Vol. 1').number, 1);
});

test('English volumes are parsed, de-duplicated and gaps filled', () => {
  const vols = parseVolumes(
    [
      {
        title: "Frieren: Beyond Journey's End, Vol. 1",
        language: 'en',
        publishedDate: '2021-11-09',
        isbn13: '9781974725762',
      },
      {
        title: "Frieren: Beyond Journey's End, Vol. 1",
        language: 'en',
        publishedDate: '2021',
        isbn13: '9781974728954',
      }, // ebook
      { title: "Frieren: Beyond Journey's End", subtitle: 'Vol. 2', language: 'en', publishedDate: '2022-01-11' },
      { title: "Frieren: Beyond Journey's End, Vol. 4", language: 'en', publishedDate: '2022-05-10' },
      { title: "Frieren: Beyond Journey's End, Vol. 14", language: 'en', publishedDate: '2027-03-03' },
      { title: "Frieren: Beyond Journey's End -Prelude-, Vol. 1", language: 'en', publishedDate: '2026-01-01' },
      { title: "Frieren: Beyond Journey's End Box Set, Vol. 1", language: 'en', publishedDate: '2025-01-01' },
      { title: 'Frieren, Vol. 2', language: 'es', publishedDate: '2022-01-01' },
    ],
    ["Frieren: Beyond Journey's End", 'Sousou no Frieren'],
  );
  assert.deepEqual(
    vols.map((v) => v.number),
    [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14],
  );
  assert.equal(vols[0].releaseDate, '2021-11-09');
  assert.equal(vols[0].isbn, '9781974725762');
  assert.equal(vols[2].inferred, true);
  assert.equal(vols[2].releaseDate, null);
  assert.equal(vols.at(-1)!.releaseDate, '2027-03-03');
});

test('publisher title styles all parse to the same series', () => {
  const titles = ['The Apothecary Diaries', 'Kusuriya no Hitorigoto'];
  const vols = parseVolumes(
    [
      { title: 'The Apothecary Diaries 12', isbn13: '9781646097685' },
      { title: 'The Apothecary Diaries 15 (Manga)', isbn13: '9781646094561' },
      { title: 'The Apothecary Diaries, Vol. 10', isbn13: '9781646096213', publishedDate: '2023-11-28' },
      { title: 'The Apothecary Diaries (Manga), Vol. 16', isbn13: '9798899100208' },
      { title: 'The Apothecary Diaries (Manga), Vol. 03', isbn13: '9781646095544' },
      { title: 'The Apothecary Diaries Manga, Vol. 15', isbn13: '9781646099139' },
      { title: 'The Apothecary Diaries (Manga), Vol. 05', isbn13: '9786525916019' }, // Brazilian edition
      { title: 'The Apothecary Diaries (Light Novel), Vol. 4', isbn13: '9781646090000' },
      { title: 'The Apothecary Diaries Vols. 1-3 Box Set', isbn13: '9781646090001' },
    ],
    titles,
  );
  const real = vols.filter((v) => !v.inferred).map((v) => v.number);
  assert.deepEqual(real, [3, 10, 12, 15, 16]);
  assert.equal(vols.length, 16); // 1-16, gaps inferred
  assert.equal(vols.find((v) => v.number === 5)!.isbn, null); // Brazilian ISBN ignored
});

test('series names containing numbers are not split wrongly', () => {
  const vols = parseVolumes(
    [{ title: 'Mob Psycho 100, Vol. 2' }, { title: 'Mob Psycho 100' }, { title: 'Kaiju No. 8, Vol. 3' }],
    ['Mob Psycho 100', 'Kaiju No. 8'],
  );
  assert.deepEqual(
    vols.filter((v) => !v.inferred).map((v) => v.number),
    [2, 3],
  );
});

import { readFileSync } from 'node:fs';
import { openLibraryDate, openLibraryListings } from '../supabase/functions/_shared/volume-parse.ts';

test('Sgt. Frog: Open Library listings give volumes 1 to 21 (real data, Dec 2026)', () => {
  const docs = JSON.parse(readFileSync(new URL('./fixtures/openlibrary-sgt-frog.json', import.meta.url), 'utf8'));
  const vols = parseVolumes(openLibraryListings(docs), ['Sgt. Frog', 'Keroro Gunsou']);
  assert.deepEqual(
    vols.map((v) => v.number),
    Array.from({ length: 21 }, (_, i) => i + 1),
  );
  assert.equal(vols.filter((v) => v.inferred).length, 0);
  assert.equal(vols.find((v) => v.number === 20)!.releaseDate, '2010-11-30');
  assert.equal(vols.find((v) => v.number === 21)!.releaseDate, '2011-11-09');
});

test('Open Library dates', () => {
  assert.equal(openLibraryDate(['Nov 30, 2010']), '2010-11-30');
  assert.equal(openLibraryDate(['May 2004']), '2004-05');
  assert.equal(openLibraryDate(['2008', 'May 13, 2008']), '2008-05-13');
});

import { matchKey, searchNames } from '../supabase/functions/_shared/volume-parse.ts';

test('Yu Yu Hakusho: "YuYu Hakusho, Vol. 17" counts for "Yu Yu Hakusho" (real data, Dec 2026)', () => {
  const { docs } = JSON.parse(
    readFileSync(new URL('./fixtures/openlibrary-yuyu-hakusho.json', import.meta.url), 'utf8'),
  );
  const vols = parseVolumes(openLibraryListings(docs), ['Yu Yu Hakusho']);
  assert.deepEqual(
    vols.map((v) => v.number),
    Array.from({ length: 19 }, (_, i) => i + 1),
  );
  assert.equal(vols.filter((v) => v.inferred).length, 0);
  assert.ok(vols.every((v) => !v.isbn || /^97(80|81|98)/.test(v.isbn)));
  // The romaji name with long vowels finds the same volumes.
  assert.equal(parseVolumes(openLibraryListings(docs), ['Yuu☆Yuu☆Hakusho']).length, 19);
});

test('series names match regardless of spacing and hyphens', () => {
  assert.equal(matchKey('YuYu Hakusho'), matchKey('Yu Yu Hakusho'));
  assert.equal(matchKey('Yu-Yu Hakusho'), matchKey('Yu Yu Hakusho'));
  assert.notEqual(matchKey('Frieren Prelude'), matchKey('Frieren'));
});

test('catalogue searches cover respaced and alternate names', () => {
  assert.deepEqual(searchNames(['Yu Yu Hakusho', 'Yu Yu Hakusho', 'Yuu☆Yuu☆Hakusho', '幽☆遊☆白書']), [
    'Yu Yu Hakusho',
    'Yuyu Hakusho',
    'Yuu☆Yuu☆Hakusho',
    'Yuuyuu Hakusho',
  ]);
  assert.deepEqual(searchNames(['Sgt. Frog', 'Keroro Gunsou']), ['Sgt. Frog', 'Keroro Gunsou']);
});

import { parseOmnibuses, wikiDate, wikiTitleMatches, wikiVolumes } from '../supabase/functions/_shared/volume-parse.ts';

// Shaped like the real "List of That Time I Got Reincarnated as a Slime volumes" (Dec 2026):
// light novels first, then the manga and its spin-offs, each under its own heading.
const SLIME_WIKI = `
==Light novels==
{{Graphic novel list/header
 | Language = Japanese
}}
{{Graphic novel list
 | VolumeNumber    = 1
 | RelDate         = May 30, 2014
 | LicensedRelDate = December 19, 2017
 | LicensedISBN    = 978-1-9753-0112-7
}}
==Manga==
===''That Time I Got Reincarnated as a Slime''===
{{Graphic novel list/header
 | Language        = Japanese
 | SecondLanguage  = English
}}
{{Graphic novel list
 | VolumeNumber    = 1
 | RelDate         = October 30, 2015
 | ISBN            = 978-4-06-376578-6
 | LicensedRelDate = August 22, 2017<ref>{{cite web|title=Slime 1|publisher=[[Kodansha USA]]}}</ref>
 | LicensedISBN    = 978-1-63236-506-4
 | ChapterList     =
{{Numbered list|start=1
| {{Nihongo|"Death and Reincarnation"|死亡～そして転生|Shibō ~ Soshite Tensei}}
}}
 | LineColor       = BFEFFF
}}
{{Graphic novel list
 | VolumeNumber    = 2
 | LicensedRelDate = {{Start date|2017|10|24}}
 | LicensedISBN    = 978-1-63236-507-1
}}
{{Graphic novel list
 | VolumeNumber    = 3
 | LicensedRelDate = March 2, 2027
 | LicensedISBN    = 978-1-64651-999-9
}}
{{Graphic novel list
 | VolumeNumber    = 4
 | LicensedRelDate = —
 | LicensedISBN    =
}}
===''That Time I Got Reincarnated as a Slime: Trinity in Tempest''===
{{Graphic novel list
 | VolumeNumber    = 1
 | LicensedRelDate = May 5, 2020
 | LicensedISBN    = 978-1-64651-111-1
}}
`;

test('Wikipedia: picks the manga section named like the series, skipping novels and spin-offs', () => {
  const vols = wikiVolumes(SLIME_WIKI, ['That Time I Got Reincarnated as a Slime', 'Tensei Shitara Slime Datta Ken']);
  assert.deepEqual(
    vols.map((v) => [v.number, v.releaseDate, v.isbn]),
    [
      [1, '2017-08-22', '9781632365064'],
      [2, '2017-10-24', '9781632365071'],
      [3, '2027-03-02', '9781646519999'],
    ],
  );
  const spinoff = wikiVolumes(SLIME_WIKI, ['That Time I Got Reincarnated as a Slime: Trinity in Tempest']);
  assert.deepEqual(
    spinoff.map((v) => v.number),
    [1],
  );
});

test('Wikipedia: "Blue Lock volumes" headings, generic headings and print dates', () => {
  const blue = `== ''Blue Lock'' volumes ==
{{Graphic novel list
|VolumeNumber    = 1
|LicensedRelDate = March 16, 2021 (digital)<br>June 21, 2022 (print)
|LicensedISBN    = 978-1-64-651654-4
}}
== ''Blue Lock: Episode Nagi'' volumes ==
{{Graphic novel list
|VolumeNumber    = 1
|LicensedRelDate = May 7, 2024
|LicensedISBN    = 978-1-64-651999-0
}}`;
  assert.deepEqual(
    wikiVolumes(blue, ['Blue Lock']).map((v) => [v.number, v.releaseDate]),
    [[1, '2022-06-21']],
  );
  const generic = `==Volume list==\n{{Graphic novel list\n| VolumeNumber = 1\n| LicensedRelDate = 2021\n| LicensedISBN = 1974725766\n}}`;
  assert.deepEqual(
    wikiVolumes(generic, ['Frieren']).map((v) => [v.number, v.approximateDate, v.isbn]),
    [[1, true, '9781974725762']],
  );
  assert.deepEqual(wikiDate('22 August 2017'), { date: '2017-08-22', approximate: false });
  assert.ok(wikiTitleMatches('List of Frieren chapters', ["Frieren: Beyond Journey's End"]));
  assert.ok(wikiTitleMatches('List of YuYu Hakusho chapters', ['Yu Yu Hakusho']));
  assert.ok(!wikiTitleMatches('List of Blue Exorcist chapters', ['Blue Lock']));
  // A list about a series whose name is just the first word doesn't count.
  assert.ok(!wikiTitleMatches('List of Monster chapters', ['The Monster & The Ghost', 'Monster and Ghost']));
  assert.ok(wikiTitleMatches('List of The Monster and the Ghost chapters', ['The Monster & The Ghost']));
  assert.ok(
    wikiTitleMatches('List of Frieren chapters', [
      "Frieren: Beyond Journey's End",
      "FRIEREN: BEYOND JOURNEY'S END",
      'Sousou no Frieren',
      'Frieren',
    ]),
  );
  // A spin-off whose subtitle is part of its own name: the list before it is the parent's.
  assert.ok(!wikiTitleMatches('List of Fairy Tail chapters', ['Fairy Tail: City Hero', 'FAIRY TAIL CITY HERO']));
  assert.ok(
    !wikiTitleMatches('List of Higurashi When They Cry chapters', [
      'Higurashi WHEN THEY CRY: Abducted by Demons Arc',
      'Higurashi no Naku Koro ni: Onikakushi-hen',
    ]),
  );
  assert.ok(
    !wikiTitleMatches('List of Tail of the Moon chapters', [
      'Tail of the Moon: The Other Hanzo(u)',
      'Tsuki no Toiki: Ai no Kizu',
      'Tail of the Moon Prequel: The Other Hanzo',
    ]),
  );
});

test('Wikipedia volumes anchor the list; other sources fill in but cannot run far past it', () => {
  const wiki = wikiVolumes(SLIME_WIKI, ['That Time I Got Reincarnated as a Slime']);
  const listings = [
    {
      title: 'That Time I Got Reincarnated as a Slime 1 (Manga)',
      language: 'en',
      publishedDate: '2016-01-01',
      isbn13: '9781632365064',
      thumbnail: 'https://c/1',
    },
    {
      title: 'That Time I Got Reincarnated as a Slime 2 (Manga)',
      language: 'en',
      publishedDate: '2017',
      isbn13: '9780000000002',
      thumbnail: 'https://c/other',
    },
    { title: 'That Time I Got Reincarnated as a Slime, Vol. 20', language: 'en', publishedDate: '2024' },
  ];
  const vols = parseVolumes(listings, ['That Time I Got Reincarnated as a Slime'], wiki);
  assert.deepEqual(
    vols.map((v) => v.number),
    [1, 2, 3],
  );
  assert.equal(vols[0].releaseDate, '2017-08-22'); // the Wikipedia date wins
  assert.equal(vols[0].coverUrl, 'https://c/1'); // same ISBN: cover kept
  assert.equal(vols[1].coverUrl, null); // different book: cover not borrowed
});

test('omnibus editions: ranges, N-in-1 numbering and gaps', () => {
  const L = (title: string, publishedDate = '2025') => ({ title, language: 'en', publishedDate });
  const hk = parseOmnibuses(
    [
      L('Hokkaido Gals Are Super Adorable! (Omnibus) Vol. 1-2', '2025-01-14'),
      L('Hokkaido Gals Are Super Adorable! (Omnibus) Vol. 3-4'),
      L('Hokkaido Gals Are Super Adorable! (Omnibus) Vol. 7-8', '2027-02-01'),
    ],
    ['Hokkaido Gals Are Super Adorable!'],
  );
  assert.deepEqual(
    hk.map((o) => [o.number, o.coversFrom, o.coversTo, o.inferred]),
    [
      [1, 1, 2, false],
      [2, 3, 4, false],
      [3, 5, 6, true],
      [4, 7, 8, false],
    ],
  );
  assert.equal(
    parseVolumes([L('Hokkaido Gals Are Super Adorable! (Omnibus) Vol. 1-2')], ['Hokkaido Gals Are Super Adorable!'])
      .length,
    0,
  );
  const fma = parseOmnibuses(
    [
      L('Fullmetal Alchemist (3-in-1 Edition), Vol. 2: Includes vols. 4, 5 & 6'),
      L('Fullmetal Alchemist 3-in-1 Edition, Vol. 3'),
      L('Fullmetal Alchemist Box Set'),
    ],
    ['Fullmetal Alchemist'],
  );
  assert.deepEqual(
    fma.map((o) => [o.number, o.coversFrom, o.coversTo]),
    [
      [1, 1, 3],
      [2, 4, 6],
      [3, 7, 9],
    ],
  );
});

test('owning an omnibus counts the singles inside it; omnibus-only series count omnibuses', () => {
  const today = '2026-12-11';
  const singles = [1, 2, 3, 4].map((n) => ({ number: n, owned: n === 4, read: false }));
  const omni = { number: 1, edition: 'omnibus', coversFrom: 1, coversTo: 2, owned: true, read: false };
  const views = classifyVolumes([...singles, omni], today);
  assert.deepEqual(
    views.filter((v) => v.unit).map((v) => [v.number, v.state, v.viaOmnibus]),
    [
      [1, 'owned', true],
      [2, 'owned', true],
      [3, 'missing-gap', false],
      [4, 'owned', false],
    ],
  );
  const unowned = classifyVolumes([...singles, { ...omni, owned: false }], today).find((v) => v.edition === 'omnibus');
  assert.equal(unowned?.state, 'optional');

  const only = [1, 2, 3].map((n) => ({
    number: n,
    edition: 'omnibus',
    owned: n !== 2,
    read: false,
    releaseDate: n === 3 ? '2027-02-01' : null,
  }));
  const t = seriesTotals(only, today);
  assert.equal(totalsLine(t), 'Owned 1 of 2 · 1 missing · latest vol. 2 (next: vol. 3, Feb 1, 2027)');
});

import { mergeOmnibuses, wikiEditions } from '../supabase/functions/_shared/volume-parse.ts';

test('Wikipedia: volumes sharing one English ISBN are an omnibus (Hokkaido Gals, real layout Dec 2026)', () => {
  const row = (n: number, date: string, isbn: string) =>
    `{{Graphic novel list\n| VolumeNumber    = ${n}\n| OriginalRelDate = 2020\n| LicensedRelDate = ${date}\n| LicensedISBN    = ${isbn}\n}}\n`;
  const text =
    '==== Volumes ====\n{{Graphic novel list/header\n| OneLanguage = no\n}}\n' +
    row(1, 'December 9, 2025', '979-8-89561-702-1') +
    row(2, 'December 9, 2025', '979-8-89561-702-1') +
    row(3, 'March 31, 2026', '979-8-89561-863-9') +
    row(4, 'March 31, 2026', '979-8-89561-863-9') +
    row(5, '—', '') +
    row(6, '—', '');
  const { volumes, omnibuses } = wikiEditions(text, ['Hokkaido Gals Are Super Adorable!']);
  assert.equal(volumes.length, 0);
  assert.deepEqual(
    omnibuses.map((o) => [o.number, o.coversFrom, o.coversTo, o.releaseDate, o.isbn]),
    [
      [1, 1, 2, '2025-12-09', '9798895617021'],
      [2, 3, 4, '2026-03-31', '9798895618639'],
    ],
  );
  const merged = mergeOmnibuses(omnibuses, [
    {
      line: 'omnibus' as const,
      number: 1,
      coversFrom: 1,
      coversTo: 2,
      releaseDate: '2025',
      approximateDate: true,
      isbn: '9798895617021',
      coverUrl: 'https://c/1',
      inferred: false,
    },
    {
      line: 'omnibus' as const,
      number: 3,
      coversFrom: 5,
      coversTo: 6,
      releaseDate: '2027-01-01',
      approximateDate: false,
      isbn: null,
      coverUrl: null,
      inferred: false,
    },
  ]);
  assert.deepEqual(
    merged.map((o) => [o.number, o.coversFrom, o.releaseDate, o.coverUrl]),
    [
      [1, 1, '2025-12-09', 'https://c/1'],
      [2, 3, '2026-03-31', null],
      [3, 5, '2027-01-01', null],
    ],
  );
});

test('collected editions: deluxe hardcovers are their own line (Monster Musume, real titles Dec 2026)', () => {
  const L = (title: string, publishedDate = '2025', isbn13: string | null = null) => ({
    title,
    language: 'en',
    publishedDate,
    isbn13,
  });
  const names = ['Monster Musume', 'Monster Musume no Iru Nichijou'];
  const eds = parseOmnibuses(
    [
      L('Monster Musume: Deluxe Edition 1 (Vol. 1-3 Hardcover Omnibus)', '2025-10-28', '9798895618714'),
      L('Monster Musume: Deluxe Edition 2 (Vol. 4-6 Hardcover Omnibus)', '2027-01-26', '9798895618721'),
      L('Monster Musume Vol. 3', '2015'),
      L('Berserk Deluxe Edition Volume 1'),
    ],
    names,
  );
  assert.deepEqual(
    eds.map((o) => [o.line, o.number, o.coversFrom, o.coversTo, o.releaseDate]),
    [
      ['deluxe', 1, 1, 3, '2025-10-28'],
      ['deluxe', 2, 4, 6, '2027-01-26'],
    ],
  );
  // Deluxe editions are not single volumes.
  assert.equal(parseVolumes([L('Monster Musume: Deluxe Edition 1 (Vol. 1-3 Hardcover Omnibus)')], names).length, 0);
  // A series can have an omnibus line and a deluxe line side by side.
  const both = parseOmnibuses([L('Berserk Deluxe Edition Volume 2'), L('Berserk (Omnibus) Vol. 1-2')], ['Berserk']);
  assert.deepEqual(
    both.map((o) => [o.line, o.number, o.coversFrom]),
    [
      ['omnibus', 1, 1],
      ['deluxe', 1, null],
      ['deluxe', 2, null],
    ],
  );
});

import { alertEvents, digestEmail, pushMessage } from '../supabase/functions/_shared/alerts.ts';

test('alerts: first check records what exists; later checks notify announcements and releases', () => {
  const today = '2026-12-11';
  const vols = [
    { id: 'v1', series_id: 's', number: 1, edition: 'standard', release_date: '2020-01-01' },
    { id: 'v2', series_id: 's', number: 2, edition: 'standard', release_date: '2027-02-02' },
    { id: 'box', series_id: 's', number: 1, edition: 'box-set', release_date: '2027-02-02' },
  ];
  const fresh = { user_id: 'u', series_id: 's', alerts_enabled: true, alerts_baselined_at: null };
  const first = alertEvents([fresh], vols, new Set(), today);
  assert.deepEqual(
    first.map((e) => [e.volume_id, e.kind, e.notify]),
    [
      ['v1', 'released', false],
      ['v2', 'announced', false],
      ['box', 'announced', false],
    ],
  );
  const known = new Set(first.map((e) => `${e.user_id}|${e.volume_id}|${e.kind}`));
  const armed = { ...fresh, alerts_baselined_at: '2026-12-01T00:00:00Z' };
  assert.equal(alertEvents([armed], vols, known, today).length, 0);
  // A new volume is announced, and later vol. 2 comes out.
  const more = [...vols, { id: 'v3', series_id: 's', number: 3, edition: 'standard', release_date: '2027-05-04' }];
  assert.deepEqual(
    alertEvents([armed], more, known, today).map((e) => [e.volume_id, e.kind, e.notify]),
    [['v3', 'announced', true]],
  );
  assert.deepEqual(
    alertEvents([armed], vols, known, '2027-02-02').map((e) => [e.volume_id, e.kind, e.notify]),
    [
      ['v2', 'released', true],
      ['box', 'released', true],
    ],
  );
  // Old volumes newly found in a catalogue are recorded, not announced as news.
  const old = [...vols, { id: 'v0', series_id: 's', number: 9, edition: 'standard', release_date: '2019-05-05' }];
  assert.deepEqual(
    alertEvents([armed], old, known, today).map((e) => [e.volume_id, e.notify]),
    [['v0', false]],
  );
  assert.equal(alertEvents([{ ...armed, alerts_enabled: false }], more, known, today).length, 0);
});

test('alerts: digest email', () => {
  const one = digestEmail([
    {
      kind: 'released',
      seriesTitle: 'Frieren',
      number: 15,
      edition: 'standard',
      releaseDate: '2026-12-08',
      preordered: true,
    },
  ]);
  assert.equal(one.subject, 'Out now: Frieren, Vol. 15');
  assert.match(one.text, /Out now\n- Frieren, Vol\. 15, out Dec 8, 2026 \(you preordered it\)/);
  const many = digestEmail([
    {
      kind: 'announced',
      seriesTitle: 'Monster Musume',
      number: 2,
      edition: 'deluxe',
      releaseDate: '2027-01-26',
      coversFrom: 4,
      coversTo: 6,
    },
    { kind: 'released', seriesTitle: 'Dandadan', number: 22, edition: 'standard', releaseDate: '2026-12-09' },
    {
      kind: 'announced',
      seriesTitle: 'Sakamoto <Days>',
      number: 25,
      edition: 'standard',
      releaseDate: '2027-03-01',
      dateApproximate: true,
    },
  ]);
  assert.equal(many.subject, 'New manga volumes: 1 out now, 2 announced');
  assert.match(many.text, /Monster Musume, Deluxe edition 2 \(vols\. 4–6\), coming Jan 26, 2027/);
  assert.match(many.text, /Sakamoto <Days>, Vol\. 25, coming Mar 2027/);
  assert.match(many.html, /Sakamoto &lt;Days&gt;/);
});

test('phone notification for a digest', () => {
  const item = (n: number, seriesId: string, kind: 'released' | 'announced' = 'released') => ({
    kind,
    seriesTitle: seriesId === 'a' ? 'Frieren' : 'Blue Lock',
    number: n,
    edition: 'standard',
    releaseDate: '2026-12-01',
    seriesId,
  });
  const one = pushMessage([item(15, 'a')]);
  assert.equal(one.title, 'Out now: Frieren, Vol. 15');
  assert.equal(one.url, '/series/a');
  const many = pushMessage([item(15, 'a'), item(16, 'a', 'announced'), item(30, 'b'), item(31, 'b'), item(32, 'b')]);
  assert.equal(many.url, '/');
  assert.equal(many.body.split('\n').length, 4);
  assert.match(many.body, /and 2 more$/);
  assert.match(many.body, /Frieren, Vol. 16 announced/);
});

test('reads cover image sizes from file headers', async () => {
  const { imageSize, isPlaceholderCover } = await import('../supabase/functions/_shared/cover-sources.ts');
  const fs = await import('node:fs');
  const read = (f: string) => new Uint8Array(fs.readFileSync(new URL(`./fixtures/images/${f}`, import.meta.url)));
  assert.deepEqual(imageSize(read('real.jpg')), { width: 300, height: 450, type: 'image/jpeg' });
  assert.deepEqual(imageSize(read('square.png')), { width: 300, height: 300, type: 'image/png' });
  assert.deepEqual(imageSize(read('w.webp')), { width: 280, height: 400, type: 'image/webp' });
  assert.equal(imageSize(new TextEncoder().encode('<html>not an image</html>')), null);
  assert.ok(isPlaceholderCover('https://images.penguinrandomhouse.com/cover/1', 297, 449));
  assert.ok(!isPlaceholderCover('https://images.penguinrandomhouse.com/cover/1', 284, 400));
});

test('saved covers from before the official-only rule are skipped; "+" counts in names', async () => {
  const { savedAt, OFFICIAL_COVERS_SINCE } = await import('../supabase/functions/_shared/cover-sources.ts');
  const { matchKey } = await import('../supabase/functions/_shared/volume-parse.ts');
  const id = '0f8fad5b-d9cb-469f-a165-70867728950e';
  const before = Date.parse('2026-12-13T20:00:00Z');
  const after = OFFICIAL_COVERS_SINCE + 60_000;
  assert.equal(savedAt(`${id}-${before.toString(36)}.jpg`), before);
  assert.ok((savedAt(`${id}-${after.toString(36)}.jpg`) ?? 0) >= OFFICIAL_COVERS_SINCE);
  assert.equal(savedAt(`${id}.jpg`), null); // the oldest naming, no time
  const { isCurrentSavedCover } = await import('../supabase/functions/_shared/cover-sources.ts');
  assert.ok(isCurrentSavedCover(`${id}-c4-${after.toString(36)}.jpg`));
  assert.ok(!isCurrentSavedCover(`${id}-c3-${after.toString(36)}.jpg`)); // saved before the printed-page check
  assert.ok(!isCurrentSavedCover(`${id}-${after.toString(36)}.jpg`));
  assert.notEqual(matchKey('.hack//G.U.+'), matchKey('.hack//G.U.'));
  assert.equal(matchKey('.hack//G.U.+'), matchKey('.hack//G.U. Plus'));
  assert.notEqual(matchKey('+Anima'), matchKey('Anima'));
});

test('a finished series stops at its volume count: no sequel volumes (The Cain Saga, Dec 2026)', () => {
  const L = (title: string, isbn13: string) => ({ title, language: 'en', publishedDate: '2006', isbn13 });
  const names = ['The Cain Saga', 'Count Cain', 'Godchild'];
  const listings = [
    L('The Cain Saga, Vol. 1', '9781421502335'),
    L('The Cain Saga, Vol. 5', '9781421506340'),
    L('Godchild, Vol. 6', '9781421510163'),
  ];
  const wiki = [1, 2, 3, 4, 5].map((number) => ({
    number,
    releaseDate: '2006-01-01',
    approximateDate: false,
    isbn: null,
    coverUrl: null,
    inferred: false,
  }));
  assert.deepEqual(
    parseVolumes(listings, names, wiki, 5).map((v) => v.number),
    [1, 2, 3, 4, 5],
  );
  // Without Wikipedia's list a count never cuts real volumes (Zelda: Four Swords counts as 1).
  const fs = [
    L('The Legend of Zelda: Four Swords, Vol. 1', '9781421523323'),
    L('The Legend of Zelda: Four Swords, Vol. 2', '9781421523330'),
  ];
  const fsNames = ['The Legend of Zelda: Four Swords'];
  assert.deepEqual(
    parseVolumes(fs, fsNames, [], 1).map((v) => v.number),
    [1, 2],
  );
  // A Wikipedia list longer than the count still wins.
  const ref = [6].map((number) => ({
    number,
    releaseDate: '2007-01-01',
    approximateDate: false,
    isbn: null,
    coverUrl: null,
    inferred: false,
  }));
  assert.ok(parseVolumes(listings, names, ref, 5).some((v) => v.number === 6));
});

test('cover choice: publisher scans first, then the sharpest (Sgt. Frog, Dec 2026)', async () => {
  const { pickBestCover, coverCandidates, isPlaceholderCover } =
    await import('../supabase/functions/_shared/cover-sources.ts');
  const urls = coverCandidates({ cover_url: null, isbn: '9781427810397' });
  assert.match(urls[0], /images\/P\/1427810397\.01\._SCRMZZZZZZ_SX900_\.jpg$/);
  assert.match(urls[1], /penguinrandomhouse/);
  // Publisher scans, then Google Books; never Open Library.
  assert.equal(urls.length, 4);
  assert.match(urls[3], /books\.google/);
  const withOl = coverCandidates({ cover_url: 'https://covers.openlibrary.org/b/id/1-M.jpg', isbn: '9781427810397' });
  assert.ok(!withOl.some((u) => u.includes('openlibrary')));
  // An ebook-only ISBN (979-8) still gets Google's picture.
  assert.match(coverCandidates({ cover_url: null, isbn: '9798889330417' }).at(-1)!, /books\.google/);
  const opt = (url: string, width: number, height: number, saved = false) => ({ url, width, height, bytes: 1, saved });
  const amazonL = opt(urls[0], 900, 1339);
  const amazonS = opt(urls[2], 336, 500);
  const ol = opt('https://covers.openlibrary.org/b/isbn/9781427810397-L.jpg', 341, 500);
  const saved = opt('https://x.supabase.co/storage/v1/object/public/covers/a.jpg', 1200, 1800, true);
  const google = opt('https://books.google.com/books/content?vid=ISBN1', 300, 445);
  // Sharpest publisher scan wins, even listed last.
  assert.equal(pickBestCover([ol, google, amazonS, amazonL, saved], null)?.url, amazonL.url);
  // Open Library only when nothing more trusted answered; the saved copy is the last resort.
  assert.equal(pickBestCover([ol, google], null)?.url, google.url);
  assert.equal(pickBestCover([saved, ol], null)?.url, ol.url);
  assert.equal(pickBestCover([saved], null)?.url, saved.url);
  // A link set by hand beats everything; a wrong-shaped picture loses a step.
  const manual = opt('https://example.com/mine.jpg', 200, 300);
  assert.equal(pickBestCover([amazonL, manual], manual.url)?.url, manual.url);
  assert.equal(pickBestCover([opt(urls[0], 900, 900), amazonS], null)?.url, amazonS.url);
  assert.equal(pickBestCover([], null), null);
  // A fallback that isn't cover-shaped (a photo of a book on a table) or is a thumbnail is dropped.
  assert.equal(pickBestCover([opt(ol.url, 640, 480)], null), null);
  assert.equal(pickBestCover([opt(google.url, 128, 192)], null), null);
  // Google's "image not available" card at the larger size counts as a placeholder.
  assert.ok(isPlaceholderCover('https://books.google.com/books/content?vid=ISBN1&fife=w800', 800, 1115));
});

test('a lone newest volume after 2-in-1s counts as the next omnibus', async () => {
  const { wikiEditions } = await import('../supabase/functions/_shared/volume-parse.ts');
  const row = (n: number, isbn: string) =>
    `{{Graphic novel list\n| VolumeNumber = ${n}\n| OriginalRelDate = 2010\n| LicensedRelDate = May 1, 2020\n| LicensedISBN = ${isbn}\n}}\n`;
  const text =
    '==Volumes==\n' +
    row(1, '978-1-61262-660-4') +
    row(2, '978-1-61262-660-4') +
    row(3, '978-1-61262-661-1') +
    row(4, '978-1-61262-661-1') +
    row(5, '979-8-89830-243-6');
  const eds = wikiEditions(text, ['Vinland Saga']);
  assert.equal(eds.volumes.length, 0);
  assert.deepEqual(
    eds.omnibuses.map((o) => [o.number, o.coversFrom, o.coversTo]),
    [
      [1, 1, 2],
      [2, 3, 4],
      [3, 5, 5],
    ],
  );
});

test('mostly 2-in-1 series use the 2-in-1s as the shelf unit', () => {
  const books = Array.from({ length: 14 }, (_, i) => ({
    number: i + 1,
    edition: 'omnibus',
    coversFrom: i * 2 + 1,
    coversTo: i * 2 + 2,
    releaseDate: '2020-01-01',
    owned: false,
    read: false,
  }));
  const lone = { number: 29, edition: 'standard', releaseDate: '2026-10-06', owned: false, read: false };
  const views = classifyVolumes([...books, lone] as never, '2026-12-11');
  assert.ok(views.filter((v) => v.edition === 'omnibus').every((v) => v.unit));
  assert.ok(!views.find((v) => v.edition === 'standard')!.unit);
});

test('alerts name 2-in-1 shelf volumes by their English number', async () => {
  const { itemLabel } = await import('../supabase/functions/_shared/alerts.ts');
  const base = { kind: 'released' as const, seriesTitle: 'Vinland Saga', releaseDate: null, edition: 'omnibus' };
  assert.equal(
    itemLabel({ ...base, number: 15, coversFrom: 29, coversTo: 30, omnibusIsShelf: true }),
    'Vinland Saga, Vol. 15',
  );
  assert.equal(itemLabel({ ...base, number: 2, coversFrom: 4, coversTo: 6 }), 'Vinland Saga, Omnibus 2 (vols. 4–6)');
});

test('a released volume with no ISBN is looked up on its own', async () => {
  const { fillMissingIsbns } = await import('../supabase/functions/_shared/volume-lookup.ts');
  const rows = [
    {
      id: 'a',
      number: 18,
      edition: 'standard',
      isbn: '9781421524498',
      release_date: '2010-01-05',
      covers_from: null,
      covers_to: null,
    },
    { id: 'b', number: 19, edition: 'standard', isbn: null, release_date: null, covers_from: null, covers_to: null },
    // Japanese-only: past the last English volume, so not searched
    { id: 'c', number: 21, edition: 'standard', isbn: null, release_date: null, covers_from: null, covers_to: null },
    {
      id: 'd',
      number: 20,
      edition: 'standard',
      isbn: '9781421524511',
      release_date: null,
      covers_from: null,
      covers_to: null,
    },
  ];
  const updates: [string, Record<string, unknown>][] = [];
  const db = {
    from: () => ({
      select: () => ({ eq: async () => ({ data: rows, error: null }) }),
      update: (patch: Record<string, unknown>) => ({
        eq: (_c: string, id: string) => ({ is: async () => (updates.push([id, patch]), { error: null }) }),
      }),
    }),
  };
  const searched: string[] = [];
  const realFetch = globalThis.fetch;
  globalThis.fetch = (async (input: string | URL) => {
    const url = new URL(String(input));
    searched.push(url.searchParams.get('q') ?? '');
    const body =
      url.hostname === 'openlibrary.org'
        ? {
            docs: [
              {
                title: 'YuYu Hakusho, Vol. 19',
                language: ['eng'],
                isbn: ['9781421524504'],
                publish_date: ['April 6, 2010'],
              },
            ],
          }
        : { totalItems: 0, items: [] };
    return new Response(JSON.stringify(body), { status: 200 });
  }) as typeof fetch;
  try {
    const n = await fillMissingIsbns(db as never, 's', ['Yu Yu Hakusho', 'YuYu Hakusho']);
    assert.equal(n, 1);
    assert.deepEqual(
      updates.map(([id, p]) => [id, p.isbn]),
      [['b', '9781421524504']],
    );
    assert.ok(searched.some((q) => /19/.test(q)));
    assert.ok(!searched.some((q) => /\b21\b/.test(q)));
  } finally {
    globalThis.fetch = realFetch;
  }
});

async function sweepSingles(rows: Record<string, unknown>[]) {
  const { fillMissingIsbns } = await import('../supabase/functions/_shared/volume-lookup.ts');
  const updates: [string, unknown][] = [];
  const db = {
    from: () => ({
      select: () => ({ eq: async () => ({ data: rows, error: null }) }),
      update: (patch: Record<string, unknown>) => ({
        eq: (_c: string, id: string) => ({ is: async () => (updates.push([id, patch.isbn]), { error: null }) }),
      }),
    }),
  };
  const searched: string[] = [];
  const realFetch = globalThis.fetch;
  globalThis.fetch = (async (input: string | URL) => {
    const url = new URL(String(input));
    searched.push(url.searchParams.get('q') ?? '');
    const body =
      url.hostname === 'openlibrary.org'
        ? {
            docs: [
              {
                title: 'Blade of the Immortal, Vol. 1',
                language: ['eng'],
                isbn: ['9781569712399'],
                publish_date: ['1997'],
              },
            ],
          }
        : { totalItems: 0, items: [] };
    return new Response(JSON.stringify(body), { status: 200 });
  }) as typeof fetch;
  try {
    const filled = await fillMissingIsbns(db as never, 's', ['Blade of the Immortal']);
    return { filled, updates, searched };
  } finally {
    globalThis.fetch = realFetch;
  }
}

const row = (id: string, number: number, edition: string, isbn: string | null, from?: number, to?: number) => ({
  id,
  number,
  edition,
  isbn,
  release_date: null,
  covers_from: from ?? null,
  covers_to: to ?? null,
});

test('a missing single is still searched when a collected book also holds it', async () => {
  // Blade of the Immortal: Dark Horse printed the singles, then a Deluxe reprint of them.
  const { filled, updates } = await sweepSingles([
    row('s1', 1, 'standard', null),
    row('s2', 2, 'standard', '9781569713006'),
    row('d1', 1, 'deluxe', '9781506701981', 1, 3),
  ]);
  assert.equal(filled, 1);
  assert.deepEqual(updates, [['s1', '9781569712399']]);
});

test('a series printed only as collected books does not search for singles', async () => {
  const { filled, searched } = await sweepSingles([
    row('s1', 1, 'standard', null),
    row('s2', 2, 'standard', null),
    row('o1', 1, 'omnibus', '9781506701981', 1, 2),
  ]);
  assert.equal(filled, 0);
  assert.equal(searched.length, 0);
});

test('a flat grey "no image" box is not taken for a cover', async () => {
  const { looksBlank } = await import('../supabase/functions/_shared/cover-sources.ts');
  assert.equal(looksBlank(3315, 332, 500), true); // flat grey JPEG
  assert.equal(looksBlank(5790, 332, 500), true); // grey box with "image not available" text
  assert.equal(looksBlank(29912, 265, 400), false); // real cover
  assert.equal(looksBlank(1011, 128, 184), false); // tiny thumbnails are left to the other checks
});

test('volumes printed two to a book (print ISBN in a note) become 2-in-1s', async () => {
  const { wikiEditions, shelfIsbn } = await import('../supabase/functions/_shared/volume-parse.ts');
  const entry = (n: number, digital: string, print: string) =>
    `{{Graphic novel list\n|VolumeNumber    = ${n}\n|OriginalRelDate = May 17, 2017\n|LicensedRelDate = October 16, 2018 (digital)<ref name="a">x</ref><br />July 26, 2022 (physical)\n|LicensedISBN    = ${digital}\n|LicensedISBN_note = (digital)<br />{{ISBNT|${print}}} (physical)\n}}\n`;
  const text =
    '==Volume list==\n' +
    entry(1, '978-1-64212-515-3', '978-1-63858-571-8') +
    entry(2, '978-1-64212-580-1', '978-1-63858-571-8') +
    entry(3, '978-1-64212-600-6', '978-1-63858-572-5') +
    entry(4, '978-1-64212-601-3', '978-1-63858-572-5');
  assert.equal(
    shelfIsbn('978-1-64212-515-3', '(digital)<br />{{ISBNT|978-1-63858-571-8}} (physical)'),
    '9781638585718',
  );
  // Kodansha's digital-imprint ISBN alone: an ebook, so no print ISBN is known.
  assert.equal(shelfIsbn('978-1-64212-515-3', undefined), null);
  assert.equal(shelfIsbn('978-1-63858-571-8', undefined), '9781638585718');
  const { volumes, omnibuses } = wikiEditions(text, ['Tokyo Revengers']);
  assert.equal(volumes.length, 0);
  assert.deepEqual(
    omnibuses.map((o) => [o.number, o.coversFrom, o.coversTo, o.isbn, o.releaseDate]),
    [
      [1, 1, 2, '9781638585718', '2022-07-26'],
      [2, 3, 4, '9781638585725', '2022-07-26'],
    ],
  );
});

test('a repeated ISBN with a different date is a separate book', async () => {
  const { wikiEditions } = await import('../supabase/functions/_shared/volume-parse.ts');
  const row = (n: number, date: string, isbn: string) =>
    `{{Graphic novel list\n|VolumeNumber    = ${n}\n|LicensedRelDate = ${date}\n|LicensedISBN    = ${isbn}\n}}\n`;
  const text =
    '==Volumes==\n' +
    row(1, 'August 27, 2024', '979-8-88843-862-6') +
    row(2, 'August 27, 2024', '979-8-88843-862-6') +
    row(3, 'November 5, 2024', '979-8-88843-862-6') +
    row(4, 'November 5, 2024', '979-8-88843-862-6');
  const { omnibuses } = wikiEditions(text, ['Tokyo Revengers']);
  assert.deepEqual(
    omnibuses.map((o) => [o.coversFrom, o.coversTo, o.isbn]),
    [
      [1, 2, '9798888438626'],
      [3, 4, null],
    ],
  );
});

test('MangaUpdates English volume counts are read from publisher notes', async () => {
  const { englishVolumes, volumesInNote } = await import('../supabase/functions/_shared/mangaupdates.ts');
  assert.equal(volumesInNote('12 Volumes (Complete)'), 12);
  assert.equal(volumesInNote('Vol 1-18'), 18);
  assert.equal(volumesInNote('Ongoing'), null);
  assert.equal(
    englishVolumes({
      publishers: [
        { publisher_name: 'Kodansha', type: 'Original', notes: '18 Volumes' },
        { publisher_name: 'Mixx', type: 'English', notes: '18 Volumes (Complete)' },
        { publisher_name: 'Kodansha USA', type: 'English', notes: '12 Volumes (Complete)' },
      ],
    }),
    18,
  );
  const { englishComplete } = await import('../supabase/functions/_shared/mangaupdates.ts');
  assert.equal(englishComplete({ publishers: [{ type: 'English', notes: '12 Volumes (Complete)' }] }), true);
  assert.equal(englishComplete({ publishers: [{ type: 'English', notes: '5 Volumes (Ongoing)' }] }), false);
  assert.equal(englishComplete({ publishers: [{ type: 'Original', notes: '18 Volumes (Complete)' }] }), false);
});

test('catalogue series names get proper capitals', async () => {
  const { titleCase } = await import('../supabase/functions/_shared/volume-parse.ts');
  assert.equal(titleCase("devil's candy"), "Devil's Candy");
  assert.equal(titleCase('the rising of the shield hero'), 'The Rising of the Shield Hero');
  assert.equal(titleCase('Godchild'), 'Godchild');
});

import { singleVolume } from '../supabase/functions/_shared/volume-parse.ts';
import { creatorSurnames } from '../supabase/functions/_shared/anilist-info.ts';

test('a one-book series becomes volume 1, including under its name without the subtitle', () => {
  const listings = [
    { title: 'Dr. STONE Reboot', isbn13: '9781974720835', publishedDate: '2021-03-02', language: 'eng' },
    { title: 'Dr. STONE, Vol. 1', isbn13: '9781974702619', publishedDate: '2018-09-04', language: 'eng' },
  ];
  const names = ['Dr. STONE Reboot: Byakuya'];
  assert.equal(singleVolume(listings, names), null); // only with the one-volume hint
  const one = singleVolume(listings, names, true);
  assert.equal(one?.number, 1);
  assert.equal(one?.isbn, '9781974720835');
  // An unnumbered book whose title is the name itself counts without the hint.
  assert.equal(singleVolume([{ title: "Devil's Candy", isbn13: '9781974723522' }], ["Devil's Candy"])?.number, 1);
  // Novels and box sets don't.
  assert.equal(singleVolume([{ title: 'Model', subtitle: 'Box Set', isbn13: '9781591827115' }], ['Model']), null);
  // Unless the word is part of the series' own name.
  assert.equal(
    singleVolume(
      [{ title: 'Disney Twisted-Wonderland', subtitle: 'the Manga - Anthology', isbn13: '9781974746064' }],
      ['Twisted-Wonderland: The Manga - Anthology'],
    )?.number,
    1,
  );
});

test('game guides and art books are never a manga volume', () => {
  const names = ["The Legend of Zelda: Majora's Mask"];
  const guides = [
    {
      title: "The Legend of Zelda: Majora's Mask",
      subtitle: "Prima's Official Strategy Guide",
      isbn13: '9780761530817',
      language: 'en',
    },
    {
      title: "The Legend of Zelda: Majora's Mask",
      subtitle: "Collector's Edition Guide",
      isbn13: '9780744017793',
      publisher: 'Prima Games',
      language: 'en',
    },
    { title: 'The Legend of Zelda', subtitle: 'Hyrule Historia', isbn13: '9781616550417', language: 'en' },
    { title: 'The Legend of Zelda', subtitle: 'Art & Artifacts', isbn13: '9781506703312', language: 'en' },
    { title: 'The Legend of Zelda', subtitle: 'Encyclopedia', isbn13: '9781506707389', language: 'en' },
  ];
  assert.equal(singleVolume(guides, names, true), null);
  const manga = {
    title: "The Legend of Zelda: Majora's Mask",
    isbn13: '9781421523293',
    publisher: 'VIZ Media LLC',
    language: 'en',
  };
  assert.equal(singleVolume([...guides, manga], names, true)?.isbn, '9781421523293');
  // Nor a numbered one.
  assert.deepEqual(
    parseVolumes(
      [{ title: 'Pokemon Sun & Moon, Vol. 1', subtitle: 'Official Strategy Guide', isbn13: '9780744017090' }],
      ['Pokemon Sun & Moon'],
    ),
    [],
  );
  // A series whose own name has one of the words keeps its books.
  assert.equal(singleVolume([{ title: 'Prima Doll', isbn13: '9781975350000' }], ['Prima Doll'])?.number, 1);
});

test('volumes filed as "Model (Model), Vol. 1 (Model)" match the series', () => {
  const vols = parseVolumes(
    [
      { title: 'Model (Model), Vol. 1 (Model)', isbn13: '9781591827115', language: 'eng' },
      { title: 'Model Volume 4 (Model)', isbn13: '9781591827146', language: 'eng' },
      { title: 'Model Vol. 5', isbn13: '9781595320070', language: 'eng' },
    ],
    ['Model'],
  );
  assert.deepEqual(
    vols.map((v) => [v.number, v.isbn]),
    [
      [1, '9781591827115'],
      [2, null],
      [3, null],
      [4, '9781591827146'],
      [5, '9781595320070'],
    ],
  );
});

test('AniList credits give the family names of the writer and artist only', () => {
  assert.deepEqual(
    creatorSurnames([
      { role: 'Original Story', node: { name: { full: 'Riichirou Inagaki', last: 'Inagaki' } } },
      { role: 'Story & Art', node: { name: { full: 'Boichi', last: null } } },
      { role: 'Translator (German)', node: { name: { full: 'Nana Umino', last: 'Umino' } } },
    ]),
    ['Inagaki', 'Boichi'],
  );
});

test('the health check names what is wrong in words', async () => {
  const { healthProblems, volumeList } = await import('../supabase/functions/_shared/health.ts');
  const v = (number: number, isbn: string | null, extra: Record<string, unknown> = {}) => ({
    number,
    edition: 'standard',
    isbn,
    source: isbn ? 'openlibrary' : 'inferred',
    release_date: '2020-01-01',
    cover_path: 'x.jpg',
    cover_checked_at: '2026-01-01',
    ...extra,
  });
  assert.equal(volumeList([1, 2, 3, 5]), 'vol. 1–3, 5');
  assert.deepEqual(healthProblems({ volumes: [], today: '2026-12-12' }), ['No English volumes found']);
  assert.deepEqual(healthProblems({ volumes: [v(1, '9781'), v(2, '9782')], today: '2026-12-12' }), []);
  assert.deepEqual(
    healthProblems({
      volumes: [v(1, '9781'), v(2, null), v(3, '9783', { cover_path: null })],
      englishVolumes: 5,
      today: '2026-12-12',
    }),
    [
      'No book found for vol. 2',
      'MangaUpdates lists 5 English volumes; books found up to vol. 3',
      'No cover found for vol. 3',
    ],
  );
  // A series nobody follows has no stored cover copies, only checked links: a link is a cover.
  assert.deepEqual(
    healthProblems({ volumes: [v(1, '9781', { cover_path: null, cover_link: 'https://x/1.jpg' })], today: '2026-12-12' }),
    [],
  );
  // Air Gear 15-17 were printed in English only as one 3-in-1: not a gap.
  assert.deepEqual(
    healthProblems({
      volumes: [
        v(14, '9780345508171'),
        v(15, null),
        v(16, null),
        v(17, null),
        v(18, '9781935429098'),
        v(1, '9780345508188', { edition: 'omnibus', covers_from: 15, covers_to: 17, source: 'manual' }),
      ],
      today: '2026-12-12',
    }),
    [],
  );
  // A book whose range was only worked out doesn't excuse the singles it seems to hold.
  assert.deepEqual(
    healthProblems({
      volumes: [
        v(14, '9780345508171'),
        v(15, null),
        v(16, null),
        v(17, null),
        v(18, '9781935429098'),
        v(1, '9780345508188', { edition: 'omnibus', covers_from: 15, covers_to: 17 }),
      ],
      today: '2026-12-12',
    }),
    ['No book found for vol. 15–17'],
  );
  // Tokyo Mew Mew's omnibuses were saved without the volumes they hold.
  assert.deepEqual(
    healthProblems({
      volumes: [
        v(1, '9781'), v(2, '9782'), v(3, '9783'), v(4, '9784'),
        v(1, '9781935429876', { edition: 'omnibus' }), v(2, '9781935429883', { edition: 'omnibus' }),
      ],
      today: '2026-12-12',
    }),
    ['Not known which volumes are inside the collected books, for vol. 1–2'],
  );
  // The same books checked by hand with no listing of their volumes are left uncounted, not flagged.
  assert.deepEqual(
    healthProblems({
      volumes: [
        v(1, '9781'), v(2, '9782'), v(3, '9783'), v(4, '9784'),
        v(1, '9781616551162', { edition: 'omnibus', source: 'manual' }),
        v(2, '9781616551896', { edition: 'omnibus', source: 'manual' }),
      ],
      today: '2026-12-12',
    }),
    [],
  );
  // Naruto: one lone collector's book next to 72 singles is a one-off printing, not flagged.
  assert.deepEqual(
    healthProblems({
      volumes: [...Array.from({ length: 72 }, (_, i) => v(i + 1, `978142150${i}`)), v(1, '9781974700001', { edition: 'collector' })],
      today: '2026-12-12',
    }),
    [],
  );
  // Rozen Maiden: 7 Collector's Editions next to 8 singles are a separate, revised edition.
  const singles = [1, 2, 3, 4, 5, 6, 7, 8].map((n) => v(n, `97815981631${n}0`));
  const collectors = [1, 2, 3, 4, 5, 6, 7].map((n) => v(n, `97988916059${n}0`, { edition: 'collector' }));
  assert.deepEqual(healthProblems({ volumes: [...singles, ...collectors], today: '2026-12-12' }), []);
});

test('A to Z skips a leading "The"', async () => {
  const { compareTitles } = await import('../src/lib/collection.ts');
  const titles = ['The Cain Saga', 'Blue Lock', 'Theatre of Darkness', 'the Apothecary Diaries', 'Dandadan'];
  assert.deepEqual([...titles].sort(compareTitles), [
    'the Apothecary Diaries',
    'Blue Lock',
    'The Cain Saga',
    'Dandadan',
    'Theatre of Darkness',
  ]);
});

test('Complete and Caught up badges', async () => {
  const { seriesTotals } = await import('../src/lib/collection.ts');
  const vol = (number: number, owned: boolean, releaseDate = '2020-01-01') => ({
    number,
    edition: 'standard',
    releaseDate,
    coversFrom: null,
    coversTo: null,
    owned,
    read: false,
    wishlist: false,
    preordered: false,
  });
  const done = seriesTotals([vol(1, true), vol(2, true), vol(3, false, '2099-01-01')], '2026-12-13');
  assert.equal(done.missingCount, 0);
  assert.equal(done.ownedCount, done.releasedCount);
  const notYet = seriesTotals([vol(1, true), vol(2, false)], '2026-12-13');
  assert.notEqual(notYet.ownedCount, notYet.releasedCount);
  const { shelfBadge } = await import('../src/lib/collection.ts');
  const allOut = seriesTotals([vol(1, true), vol(2, true)], '2026-12-13');
  assert.equal(shelfBadge('FINISHED', allOut), 'complete');
  assert.equal(shelfBadge('RELEASING', allOut), 'caught-up');
  assert.equal(shelfBadge(null, allOut), 'caught-up'); // not known to have finished
  assert.equal(shelfBadge('FINISHED', done), 'caught-up'); // vol. 3 still to come in English
  assert.equal(shelfBadge('FINISHED', notYet), null);
});

test('the spreadsheet export has one row per volume with what you own', async () => {
  const { libraryCsv } = await import('../src/lib/export-csv.ts');
  const csv = libraryCsv(
    [
      {
        title: 'Zeta, "the" series',
        status: 'RELEASING',
        volumes: [
          { number: 1, owned: true, read: true, releaseDate: '2020-01-01', isbn: '9781111111111' },
          { number: 2, owned: false, read: false, releaseDate: '2020-02-01' },
          { number: 3, owned: true, read: false, releaseDate: '2020-03-01' },
          { number: 4, owned: false, read: false, releaseDate: '2099-01-01' },
          { number: 5, owned: false, read: false, releaseDate: '2020-05-01', isbn: '9782222222222', isbndbDate: true },
        ],
      },
      { title: 'Alpha', status: 'FINISHED', volumes: [{ number: 1, owned: false, read: false }] },
    ],
    '2026-12-13',
  );
  const lines = csv.replace(/^﻿/, '').trim().split('\r\n');
  assert.equal(lines[0], 'Series,Series status,Edition,Volume,Collects,Release date,Status,Read,ISBN');
  assert.equal(lines[1], 'Alpha,Finished,Standard,1,,,Missing,,');
  assert.equal(lines[2], '"Zeta, ""the"" series",Ongoing,Standard,1,,2020-01-01,Owned,Yes,9781111111111');
  assert.equal(lines[3], '"Zeta, ""the"" series",Ongoing,Standard,2,,2020-02-01,Missing,,');
  assert.equal(lines[5], '"Zeta, ""the"" series",Ongoing,Standard,4,,2099-01-01,Not out yet,,');
  // A date only ISBNdb has isn't handed out in a file.
  assert.equal(lines[6], '"Zeta, ""the"" series",Ongoing,Standard,5,,,Missing,,9782222222222');
});

test('Air Gear 15/16/17: one book among the singles, in place of vols. 15-17', async () => {
  const { withCombinedBooks } = await import('../src/lib/combined-books.ts');
  const v = (number: number, edition = 'standard', from: number | null = null, to: number | null = null) => ({
    number,
    edition,
    covers_from: from,
    covers_to: to,
    source: 'imported',
  });
  const out = withCombinedBooks(30074, [v(14), v(15), v(16), v(17), v(18), v(1, 'omnibus', 15, 17)]);
  assert.deepEqual(
    out.map((x) => [x.edition, x.number, x.covers_from]),
    [
      ['standard', 14, null],
      ['standard', 18, null],
      ['standard', 15, 15],
    ],
  );
  // The Wallflower 22-24 the same way.
  assert.deepEqual(
    withCombinedBooks(30422, [v(21), v(22), v(23), v(24), v(25), v(1, 'omnibus', 22, 24)]).map((x) => [
      x.number,
      x.covers_to,
    ]),
    [
      [21, null],
      [25, null],
      [22, 24],
    ],
  );
  // Don't Be Cruel: 2-in-1s for 1-2 and 3-4, then singles from 5, all filed as one line.
  assert.deepEqual(
    withCombinedBooks(31964, [
      v(1, 'omnibus', 1, 2),
      v(2, 'omnibus', 3, 4),
      v(3, 'omnibus', 5, 5),
      v(4, 'omnibus', 6, 6),
      v(9, 'omnibus', 11, 11),
    ]).map((x) => [x.edition, x.number, x.covers_to]),
    [
      ['standard', 1, 2],
      ['standard', 3, 4],
      ['standard', 5, 5],
      ['standard', 6, 6],
      ['standard', 11, 11],
    ],
  );
  // Any other series is left alone.
  assert.equal(withCombinedBooks(1, [v(15), v(1, 'omnibus', 15, 17)]).length, 2);
});

test('a fixed problem stops being shown right away', async () => {
  const { stillProblems } = await import('../supabase/functions/_shared/health.ts');
  const v = (number: number, isbn: string | null, extra: Record<string, unknown> = {}) => ({
    number,
    edition: 'standard',
    isbn,
    source: isbn ? 'imported' : 'inferred',
    release_date: '2020-01-01',
    cover_path: 'x.jpg',
    cover_checked_at: '2026-01-01',
    ...extra,
  });
  const stored = [
    'No book found for vol. 9, 11',
    'No cover found for vol. 3',
    'MangaUpdates lists 12 English volumes; books found up to vol. 10',
  ];
  // Vol. 9 found since; 11 still missing; the cover is in; MangaUpdates' 12 still not reached.
  const now = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
    .map((n) => v(n, `97810000000${n}`))
    .concat([v(11, null), v(12, '978100000012')]);
  assert.deepEqual(stillProblems(stored, { volumes: now, today: '2026-12-13' }), ['No book found for vol. 11']);
  // Nothing stored stays nothing, even if the volumes look wrong.
  assert.deepEqual(stillProblems([], { volumes: [v(1, null)], today: '2026-12-13' }), []);
});

test('collection stats: totals, backlog, closest to complete and upcoming by month', async () => {
  const { collectionStats } = await import('../src/lib/stats.ts');
  const vol = (number: number, owned: boolean, extra: Record<string, unknown> = {}) => ({
    number,
    releaseDate: '2020-01-01',
    owned,
    read: false,
    ...extra,
  });
  const s = collectionStats(
    [
      { id: 'a', title: 'Alpha', volumes: [vol(1, true, { read: true }), vol(2, true), vol(3, false)] },
      {
        id: 'b',
        title: 'Beta',
        volumes: [vol(1, false), vol(2, false), vol(3, false, { releaseDate: '2027-03-05', preordered: true })],
      },
    ],
    '2026-12-13',
  );
  assert.deepEqual([s.series, s.owned, s.missing, s.preordered, s.unread, s.unreadPercent], [2, 2, 3, 1, 1, 50]);
  assert.deepEqual(
    s.closest.map((c) => [c.title, c.missing]),
    [
      ['Alpha', 1],
      ['Beta', 2],
    ],
  );
  assert.deepEqual(
    s.biggestGaps.map((c) => c.title),
    ['Beta', 'Alpha'],
  );
  assert.deepEqual(
    s.upcomingByMonth.map((m) => [m.month, m.releases.map((r) => [r.title, r.number, r.preordered])]),
    [['2027-03', [['Beta', 3, true]]]],
  );
});

test('recommendations: agreed on by more of your series first, owned and untranslated left out', async () => {
  const { recommend, topGenres, becauseLine } = await import('../src/lib/recommend.ts');
  const m = (id: number, english: string | null, extra: Record<string, unknown> = {}) => ({
    id,
    title: { english, romaji: english ?? `Romaji ${id}`, native: null },
    synonyms: [],
    coverImage: { extraLarge: null, large: null, color: null },
    status: null,
    format: 'MANGA',
    countryOfOrigin: 'JP',
    volumes: null,
    startDate: null,
    externalLinks: [],
    ...extra,
  });
  const sources = [
    {
      id: 1,
      title: 'Chainsaw Man',
      genres: ['Action', 'Horror'],
      recommendations: [
        { rating: 3000, media: m(10, 'Jujutsu Kaisen') },
        { rating: 900, media: m(11, 'Dandadan') },
        { rating: 50, media: m(12, null) }, // not out in English
        { rating: 40, media: m(13, 'Adult One', { isAdult: true }) },
      ],
    },
    {
      id: 2,
      title: 'Dandadan',
      genres: ['Action', 'Comedy'],
      recommendations: [
        { rating: 60, media: m(10, 'Jujutsu Kaisen') },
        { rating: 30, media: m(14, 'Mob Psycho 100') },
      ],
    },
  ];
  const recs = recommend(sources, new Set([1]), { hideAdult: true, ownedTitles: ['Dandadan'] });
  assert.deepEqual(
    recs.map((r) => [r.media.title.english, r.because]),
    [
      ['Jujutsu Kaisen', ['Chainsaw Man', 'Dandadan']],
      ['Mob Psycho 100', ['Dandadan']],
    ],
  );
  assert.deepEqual(topGenres(sources, 2), ['Action', 'Comedy']);
  assert.equal(becauseLine(['A', 'B', 'C', 'D']), 'Because you have A, B and 2 more');
});

test('typeahead: titles starting with the typed text come before ones containing it', () => {
  // Incoming order is most popular first.
  const items = [
    { id: 'bloom', titles: ['Bloom Into You', 'Yagate Kimi ni Naru'], aliases: [] },
    { id: 'naruto', titles: ['Naruto', 'NARUTO'], aliases: [] },
    { id: 'kiss', titles: ['Nar Kiss'], aliases: ['Naru Kissu'] },
    { id: 'narutaru', titles: ['Narutaru'], aliases: [] },
  ];
  const ids = rankByQuery(
    items,
    (i) => i.titles,
    'Naru',
    (i) => i.aliases,
  ).map((r) => r.item.id);
  assert.deepEqual(ids, ['naruto', 'narutaru', 'bloom', 'kiss']);
});

test('typed text becomes a safe ilike pattern piece', () => {
  assert.equal(likeFragment("  Frieren: Beyond Journey's "), 'frieren_ beyond journey_s');
  assert.equal(likeFragment('a,b(c)%'), 'a_b_c__');
});

test('genre filter options: counts, matched by genre or tag, used ones first', async () => {
  const { genreOptions, hasGenre } = await import('../src/lib/genres.ts');
  const lib = [
    { series: { genres: ['Action'], tags: ['Shounen', 'Isekai'] } },
    { series: { genres: ['Romance'], tags: ['Shoujo'] } },
    { series: { genres: null, tags: null } },
  ];
  assert.equal(hasGenre(lib[0], 'Isekai'), true);
  assert.equal(hasGenre(lib[2], 'any'), true);
  assert.deepEqual(
    genreOptions(lib, ['Seinen', 'Shounen', 'Shoujo']).map((o) => o.label),
    ['Shounen (1)', 'Shoujo (1)', 'Seinen'],
  );
});

test('genre filter: any of the audiences, and any of the genres or themes', async () => {
  const { matchesGenres } = await import('../src/lib/genres.ts');
  const seinenAction = { series: { genres: ['Action'], tags: ['Seinen'] } };
  const shounenIsekai = { series: { genres: ['Fantasy'], tags: ['Shounen', 'Isekai'] } };
  assert.equal(matchesGenres(seinenAction, [], ['Horror', 'Action']), true);
  assert.equal(matchesGenres(shounenIsekai, [], ['Horror', 'Action']), false);
  assert.equal(matchesGenres(shounenIsekai, ['Seinen'], ['Isekai']), false);
  assert.equal(matchesGenres(shounenIsekai, ['Seinen', 'Shounen'], ['Isekai']), true);
  assert.equal(matchesGenres(seinenAction, [], []), true);
});

import { numberRanges, wishlistText } from '../src/lib/share-text.ts';

test('wishlist share text: ranges, notes and missing volumes', () => {
  assert.equal(numberRanges([7, 1, 2, 3, 5, 8]), '1–3, 5, 7–8');
  assert.equal(numberRanges([4]), '4');
  const text = wishlistText(
    [
      { title: 'Chainsaw Man', note: 'Viz editions', releasedCount: 21 },
      { title: 'Dandadan', note: '  ', releasedCount: 0 },
    ],
    [
      { title: 'My Hero Academia', numbers: [13, 14, 15, 20], word: 'Vol.' },
      { title: 'Berserk', numbers: [3], word: 'Omnibus' },
    ],
  );
  assert.equal(
    text,
    [
      '📚 My manga wishlist',
      '',
      'Series I want to start:',
      '• Chainsaw Man (21 volumes out, start at Vol. 1)',
      '   Note: Viz editions',
      '• Dandadan',
      '',
      'Missing from series I collect:',
      '• My Hero Academia: Vols. 13–15, 20',
      '• Berserk: Omnibus 3',
    ].join('\n'),
  );
});

test('volumes inside an owned omnibus count as owned, and as read once it is read (Tokyo Mew Mew)', () => {
  const vols: VolumeInput[] = [
    { number: 1, edition: 'standard', releaseDate: '2020-01-01', owned: false, read: false },
    { number: 2, edition: 'standard', releaseDate: '2020-02-01', owned: false, read: false },
    { number: 3, edition: 'standard', releaseDate: '2020-03-01', owned: false, read: false },
    { number: 4, edition: 'standard', releaseDate: '2020-04-01', owned: false, read: false },
    { number: 5, edition: 'standard', releaseDate: '2020-05-01', owned: true, read: true },
    { number: 1, edition: 'omnibus', releaseDate: '2021-01-01', coversFrom: 1, coversTo: 4, owned: true, read: false },
  ];
  const views = classifyVolumes(vols, '2026-12-13');
  const v2 = views.find((v) => v.edition === 'standard' && v.number === 2)!;
  assert.equal(v2.state, 'owned');
  assert.equal(v2.viaOmnibus, true);
  assert.equal(v2.omnibusLabel, 'Omnibus 1');
  assert.equal(v2.readViaOmnibus, false);
  let t = seriesTotals(vols, '2026-12-13');
  assert.equal(t.ownedCount, 5);
  assert.equal(t.readingOwnedCount, 5); // vols 1-4 through the omnibus, and vol 5
  assert.equal(t.ownedReadCount, 1);
  // Mark the omnibus read: vols 1-4 are read too.
  vols[5] = { ...vols[5], read: true };
  t = seriesTotals(vols, '2026-12-13');
  assert.equal(t.ownedReadCount, 5);
  assert.equal(t.allRead, true);
  assert.equal(t.nextToRead, null);
  assert.equal(classifyVolumes(vols, '2026-12-13').find((v) => v.number === 3)!.readViaOmnibus, true);
});

test('milestones: tiers reached and the next target', async () => {
  const { milestones, milestoneCount } = await import('../src/lib/milestones.ts');
  const stats = {
    owned: 121,
    series: 7,
    read: 102,
    fullyRead: 2,
    genreVariety: 15,
    longestRun: 27,
    shelfMetres: 2.2,
    shelfMix: { complete: 1, caughtUp: 2, missing: 4 },
  } as unknown as import('../src/lib/stats.ts').CollectionStats;
  const list = milestones(stats);
  const collector = list.find((m) => m.key === 'volumes')!;
  assert.deepEqual([collector.level, collector.next, collector.goal], [3, 250, 'Own 250 volumes']);
  assert.deepEqual(milestoneCount(list), { earned: 13, total: 37 });
});

test('a volume from another book with the same name is dropped (Perfect World, Roses and Champagne)', async () => {
  const { parseVolumes, strayIsbns } = await import('../supabase/functions/_shared/volume-parse.ts');
  const kodansha = (n: number) => ({
    title: `Perfect World ${n}`,
    isbn13: `97816465100${String(n).padStart(2, '0')}`,
    publishedDate: `2021-0${Math.min(n, 9)}-01`,
    thumbnail: `k${n}`,
  });
  const listings = [
    { title: 'Perfect World, Vol. 1', isbn13: '9781642121902', publishedDate: '2018-01-01', thumbnail: 'wrong' },
    kodansha(2),
    kodansha(3),
    kodansha(4),
  ];
  const vols = parseVolumes(listings, ['Perfect World']);
  const one = vols.find((v) => v.number === 1)!;
  assert.deepEqual([one.isbn, one.coverUrl, one.inferred], [null, null, true]);
  assert.equal(vols.find((v) => v.number === 2)!.isbn, '9781646510002');
  // Two publishers each with several volumes (a series that moved) are both kept.
  assert.deepEqual(
    [
      ...strayIsbns([
        { number: 1, isbn: '9781111111001' },
        { number: 2, isbn: '9781111111002' },
        { number: 3, isbn: '9782222222003' },
        { number: 4, isbn: '9782222222004' },
        { number: 5, isbn: '9782222222005' },
      ]),
    ],
    [],
  );
});

test('a spin-off does not take the volumes of the series it comes from (Death Note Short Stories)', async () => {
  const { wikiTitleMatches, singleVolume } = await import('../supabase/functions/_shared/volume-parse.ts');
  const names = ['Death Note Short Stories', 'DEATH NOTE Tanpenshuu', 'Death Note: Short Stories'];
  assert.equal(wikiTitleMatches('List of Death Note chapters', names), false);
  // A subtitle that isn't a spin-off still finds the main list.
  assert.equal(wikiTitleMatches('List of Frieren chapters', ["Frieren: Beyond Journey's End"]), true);
  const one = singleVolume(
    [
      { title: 'Death Note', isbn13: '9781421501680', publishedDate: '2005-10-10' },
      { title: 'Death Note Short Stories', isbn13: '9781974730735', publishedDate: '2022-10-04' },
    ],
    names,
    true,
  );
  assert.equal(one?.isbn, '9781974730735');
});

test('a volume out in the last 14 days and not owned is flagged as new', async () => {
  const { seriesTotals } = await import('../src/lib/collection.ts');
  const v = (number: number, releaseDate: string, owned = false) => ({
    number,
    edition: 'standard',
    releaseDate,
    owned,
    read: false,
    wishlist: false,
    preordered: false,
  });
  const today = '2026-12-13';
  const base = [v(1, '2026-01-01', true), v(2, '2026-06-01', true)];
  assert.deepEqual(seriesTotals([...base, v(3, '2026-12-09')], today).newRelease, {
    number: 3,
    releaseDate: '2026-12-09',
  });
  // Bought: no longer new.
  assert.equal(seriesTotals([...base, v(3, '2026-12-09', true)], today).newRelease, null);
  // Out more than 14 days ago, or not out yet: not new.
  assert.equal(seriesTotals([...base, v(3, '2026-11-20')], today).newRelease, null);
  assert.equal(seriesTotals([...base, v(3, '2026-12-20')], today).newRelease, null);
});

test("library rebinds (Turtleback, Paw Prints) are never taken for the publisher's book", async () => {
  const { isRebindIsbn } = await import('../supabase/functions/_shared/volume-parse.ts');
  assert.ok(isRebindIsbn('9781428709591'));
  assert.ok(!isRebindIsbn('9780345481436'));
  // Listings: the rebind is skipped, Del Rey's listing kept.
  const parsed = parseVolumes(
    [
      { title: 'Guru Guru Pon-Chan 6', isbn13: '9781428709591', language: 'en' },
      { title: 'Guru Guru Pon-Chan 6', isbn13: '9780345481436', language: 'en' },
    ],
    ['Guru Guru Pon-chan'],
  );
  assert.equal(parsed.find((v) => v.number === 6)?.isbn, '9780345481436');
  // With nothing else listed for a volume, the rebind is still used as a last resort.
  const only = parseVolumes(
    [{ title: 'Guru Guru Pon-Chan 9', isbn13: '9781435249400', language: 'en' }],
    ['Guru Guru Pon-chan'],
  );
  assert.equal(only.find((v) => v.number === 9)?.isbn, '9781435249400');
});

test("Google's printed pages aren't covers (+Anima 2, Tokyo Mew Mew 4, Dec 2026)", async () => {
  const { looksLikePrintedPage, isGoogleCover } = await import('../supabase/functions/_shared/cover-sources.ts');
  const fill = (pick: (i: number) => [number, number, number]) => {
    const px = new Uint8Array(300 * 450 * 4);
    for (let i = 0; i < 300 * 450; i++) px.set([...pick(i), 255], i * 4);
    return px;
  };
  // A contents page: white with thin black text lines.
  assert.ok(looksLikePrintedPage(fill((i) => (i % 300 < 200 && Math.floor(i / 300) % 15 === 0 ? [0, 0, 0] : [250, 250, 250]))));
  // A colour cover, and a black-and-white cover with a white background but large dark art.
  assert.ok(!looksLikePrintedPage(fill(() => [200, 40, 90])));
  assert.ok(!looksLikePrintedPage(fill((i) => (i % 300 < 150 ? [10, 10, 10] : [255, 255, 255]))));
  assert.ok(isGoogleCover('https://books.google.com/books/content?vid=ISBN1&img=1'));
  assert.ok(!isGoogleCover('https://m.media-amazon.com/images/P/1.jpg'));
});

test("Amazon's broken scans, cut off into flat grey, aren't covers (Demon Slayer 5, Dec 2026)", async () => {
  const { looksCutOff, amazonPreviewUrl } = await import('../supabase/functions/_shared/cover-sources.ts');
  const fill = (pick: (x: number, y: number) => [number, number, number]) => {
    const px = new Uint8Array(100 * 150 * 4);
    for (let y = 0; y < 150; y++) for (let x = 0; x < 100; x++) px.set([...pick(x, y), 255], (y * 100 + x) * 4);
    return px;
  };
  // Demon Slayer 5's 100-pixel copy: cover art for the top 64 rows, then grey.
  assert.ok(looksCutOff(fill((x, y) => (y < 64 ? [40 + x, 120, 60] : [128, 128, 128])), 100, 150));
  // A whole cover, and one with a dark band at the bottom that isn't the broken-scan grey.
  assert.ok(!looksCutOff(fill((x) => [200, 40 + x, 90]), 100, 150));
  assert.ok(!looksCutOff(fill((x, y) => (y < 100 ? [200, 40, 90] : [20, 20, 20])), 100, 150));
  // A grey bottom band with text or art across it is fine.
  assert.ok(!looksCutOff(fill((x, y) => (x === 50 ? [0, 0, 0] : y < 100 ? [200, 40, 90] : [128, 128, 128])), 100, 150));
  assert.equal(
    amazonPreviewUrl('https://m.media-amazon.com/images/P/1974700569.01._SCRMZZZZZZ_SX900_.jpg'),
    'https://m.media-amazon.com/images/P/1974700569.01._SCRMZZZZZZ_SX100_.jpg',
  );
  assert.equal(
    amazonPreviewUrl('https://m.media-amazon.com/images/P/1974700569.01._SCLZZZZZZZ_.jpg'),
    'https://m.media-amazon.com/images/P/1974700569.01._SCRMZZZZZZ_SX100_.jpg',
  );
  assert.equal(amazonPreviewUrl('https://images.penguinrandomhouse.com/cover/9781974700561'), null);
});

test('Karneval: volumes marked "Part of omnibus volume N" go in that 2-in-1 (Dec 2026)', async () => {
  const { wikiEditions } = await import('../supabase/functions/_shared/volume-parse.ts');
  const row = (n: number, rel: string, isbn: string) =>
    `{{Graphic novel list\n | VolumeNumber    = ${n}\n | OriginalISBN    = 978-4-7580-5341-9\n | LicensedRelDate = ${rel}\n | LicensedISBN    = ${isbn}\n | ChapterList     = \n* Score 1\n}}`;
  const text = [
    '====Volume list====',
    row(1, 'March 24, 2015<ref name=eng_vol1/>', '978-0-316-38309-7'),
    row(2, 'N/A (Part of omnibus volume 1)', ''),
    row(3, 'July 21, 2015', '978-0-316-26347-4'),
    row(4, 'N/A (Part of omnibus volume 2)', ''),
    row(5, 'November 17, 2015', '978-0-316-26348-1'),
    row(6, 'N/A (Part of omnibus volume 3)', ''),
  ].join('\n');
  const eds = wikiEditions(text, ['Karneval']);
  assert.equal(eds.volumes.length, 0);
  assert.deepEqual(
    eds.omnibuses.map((o) => [o.number, o.coversFrom, o.coversTo, o.isbn, o.releaseDate]),
    [
      [1, 1, 2, '9780316383097', '2015-03-24'],
      [2, 3, 4, '9780316263474', '2015-07-21'],
      [3, 5, 6, '9780316263481', '2015-11-17'],
    ],
  );
});

test('unused cover files: only old files no volume points to', async () => {
  const { unusedCoverFiles } = await import('../supabase/functions/_shared/cover-sources.ts');
  const now = Date.parse('2026-12-15T12:00:00Z');
  const old = '2026-12-10T00:00:00Z';
  const files = [
    { name: 'a-c4-1.jpg', id: '1', created_at: old },
    { name: 'b-c3-1.jpg', id: '2', created_at: old },
    { name: 'c-c4-2.jpg', id: '3', created_at: '2026-12-15T11:00:00Z' }, // saved an hour ago
    { name: 'folder', id: null, created_at: null },
  ];
  const out = unusedCoverFiles(files, new Set(['a-c4-1.jpg']), now).map((f) => f.name);
  assert.deepEqual(out, ['b-c3-1.jpg']);
});

test("Google's 128x184 'image not available' card is a placeholder", async () => {
  const { isPlaceholderCover } = await import('../supabase/functions/_shared/cover-sources.ts');
  assert.ok(isPlaceholderCover('https://books.google.com/books/content?vid=ISBN9781421543017&img=1', 128, 184));
});

test('collected gaps: a regular 3-in-1 line runs to the last single (Bleach, Dec 2026)', async () => {
  const { collectedGaps } = await import('../supabase/functions/_shared/volume-parse.ts');
  const single = (n: number) => ({ number: n, edition: 'standard', isbn: `9781421${n}`, release_date: '2012-01-01', covers_from: null, covers_to: null });
  const omni = (n: number, isbn: string | null, ranged = true) => ({
    number: n, edition: 'omnibus', isbn, release_date: null,
    covers_from: ranged ? (n - 1) * 3 + 1 : null, covers_to: ranged ? n * 3 : null,
  });
  const rows = [
    ...Array.from({ length: 74 }, (_, i) => single(i + 1)),
    ...Array.from({ length: 22 }, (_, i) => omni(i + 1, `97814215${i}`)).filter((o) => o.number !== 7),
    omni(7, null),
    { ...omni(9, '978142156465'), covers_from: null, covers_to: null },
  ].filter((r, i, all) => !(r.edition === 'omnibus' && r.number === 9 && r.covers_from != null && all.some((x) => x !== r && x.edition === 'omnibus' && x.number === 9)));
  const { size, gaps } = collectedGaps(rows, '2026-12-16');
  assert.equal(size, 3);
  assert.deepEqual(
    gaps.map((g) => [g.number, g.from, g.to, g.hasRow, g.hasIsbn]),
    [
      [7, 19, 21, true, false],
      [9, 25, 27, true, true],
      [23, 67, 69, false, false],
      [24, 70, 72, false, false],
      [25, 73, 74, false, false],
    ],
  );
  // An irregular line (book 2 doesn't start at vol. 4) is left alone.
  const odd = [single(1), single(2), single(3), single(4), { ...omni(1, 'a') }, { ...omni(2, 'b'), covers_from: 5, covers_to: 7 }];
  assert.equal(collectedGaps(odd, '2026-12-16').gaps.length, 0);
});

test('special printings: "20th Anniversary Edition, Vol. 1" is a special edition of vol. 1, not a single', async () => {
  const { parseOmnibuses, parseVolumes } = await import('../supabase/functions/_shared/volume-parse.ts');
  const listings = [
    { title: 'Bleach 20th Anniversary Edition, Vol. 1', isbn13: '9781974735983', publishedDate: '2022-08-02' },
    { title: 'Bleach, Vol. 1', isbn13: '9781591164418', publishedDate: '2004-07-06' },
  ];
  const special = parseOmnibuses(listings, ['Bleach']).filter((o) => o.line === 'special');
  assert.deepEqual(special.map((o) => [o.number, o.coversFrom, o.coversTo, o.isbn]), [[1, 1, 1, '9781974735983']]);
  const singles = parseVolumes(listings, ['Bleach']);
  assert.deepEqual(singles.map((v) => [v.number, v.isbn]), [[1, '9781591164418']]);
});

test("flat covers first: Amazon's angled photo with the spine loses to Penguin's flat cover (Bleach 48)", async () => {
  const { pickBestCover } = await import('../supabase/functions/_shared/cover-sources.ts');
  const amazon = (w: number, h: number) => ({ url: 'https://m.media-amazon.com/images/P/1421543013.01._SCRMZZZZZZ_SX900_.jpg', width: w, height: h, bytes: 1 });
  const prh = { url: 'https://images.penguinrandomhouse.com/cover/9781421543017', width: 267, height: 400, bytes: 1 };
  assert.equal(pickBestCover([amazon(900, 1328), prh], null)?.url, prh.url); // angled, spine showing
  assert.equal(pickBestCover([amazon(900, 1350), prh], null)?.url, amazon(900, 1350).url); // same flat cover, sharper
  assert.equal(pickBestCover([amazon(900, 1292), { ...prh, width: 279 }], null)?.width, 900); // Karneval's shape
  assert.equal(pickBestCover([amazon(900, 1328)], null)?.width, 900); // no Penguin picture to compare with
});

test('flat covers without Penguin: Google is never the yardstick, only the last resort (+Anima 2)', async () => {
  const { pickBestCover } = await import('../supabase/functions/_shared/cover-sources.ts');
  const amazon = (w: number, h: number) => ({ url: 'https://m.media-amazon.com/images/P/1.01._SCRMZZZZZZ_SX900_.jpg', width: w, height: h, bytes: 1 });
  const google = (w: number, h: number) => ({ url: 'https://books.google.com/books/content?vid=ISBN1&printsec=frontcover&img=1&zoom=1&fife=w800', width: w, height: h, bytes: 1 });
  assert.equal(pickBestCover([amazon(900, 1350), google(300, 450)], null)?.width, 900);
  // Google's crop of +Anima 2 is 2% taller than Amazon's sharp flat cover.
  assert.equal(pickBestCover([amazon(900, 1350), google(300, 459)], null)?.width, 900);
  assert.equal(pickBestCover([google(300, 459)], null)?.width, 300);
});

test('health: a single with another publisher\'s ISBN between two that agree is flagged', async () => {
  const { healthProblems } = await import('../supabase/functions/_shared/health.ts');
  const v = (number: number, isbn: string, source = 'imported') => ({
    number, edition: 'standard', isbn, source, release_date: '2012-01-01', cover_path: null, cover_checked_at: null,
  });
  // Vol. 3 picked up a library rebind's number.
  assert.deepEqual(
    healthProblems({ volumes: [v(1, '9781421500010'), v(2, '9781421500027'), v(3, '9780606000003'), v(4, '9781421500041')], today: '2026-12-16' }),
    ['ISBN from a different publisher than the volumes around it, for vol. 3'],
  );
  // A publisher-part change for a run of volumes (VIZ's 1-59116 to 1-4215) is fine, and so is a hand-set ISBN.
  assert.deepEqual(
    healthProblems({ volumes: [v(1, '9781591160001'), v(2, '9781591160002'), v(3, '9781421500003'), v(4, '9781421500004')], today: '2026-12-16' }),
    [],
  );
  assert.deepEqual(
    healthProblems({ volumes: [v(1, '9781421500010'), v(2, '9780606000003', 'manual'), v(3, '9781421500041')], today: '2026-12-16' }),
    [],
  );
});

import { maskPassword, nextPassword } from '../src/lib/password-mask.ts';

test('new-password field: last letter shows briefly, typing and deleting work on the dots', () => {
  assert.equal(maskPassword('', true), '');
  assert.equal(maskPassword('abc', true), '••c');
  assert.equal(maskPassword('abc', false), '•••');
  // Typing at the end, with the last letter still showing or already a dot.
  assert.equal(nextPassword('abc', '••c', '••cd'), 'abcd');
  assert.equal(nextPassword('abc', '•••', '•••d'), 'abcd');
  // Pasting several letters at once.
  assert.equal(nextPassword('ab', '••', '••xyz'), 'abxyz');
  // Deleting from the end.
  assert.equal(nextPassword('abcd', '•••d', '•••'), 'abc');
  assert.equal(nextPassword('abcd', '••••', '••'), 'ab');
  // Selecting everything and typing (or pasting) starts over.
  assert.equal(nextPassword('abcd', '••••', 'x'), 'x');
  assert.equal(nextPassword('abcd', '••••', 'hunter2'), 'hunter2');
  // Typing into an empty field.
  assert.equal(nextPassword('', '', 's'), 's');
});

test('covers bucket cap: 900 MB by default, or COVERS_STORAGE_LIMIT_MB', async () => {
  const { coverStorageLimit } = await import('../supabase/functions/_shared/cover-sources.ts');
  assert.equal(coverStorageLimit(undefined), 900e6);
  assert.equal(coverStorageLimit(''), 900e6);
  assert.equal(coverStorageLimit('abc'), 900e6);
  assert.equal(coverStorageLimit('0'), 900e6);
  assert.equal(coverStorageLimit('500'), 500e6);
});

test('the catalog sweep scores completeness and notices missing omnibus books', async () => {
  const { completeness, healthProblems } = await import('../supabase/functions/_shared/health.ts');
  const v = (number: number, isbn: string | null, extra: Record<string, unknown> = {}) => ({
    number,
    edition: 'standard',
    isbn,
    source: isbn ? 'openlibrary' : 'inferred',
    release_date: '2020-01-01',
    cover_path: isbn ? 'x.jpg' : null,
    cover_checked_at: '2026-01-01',
    ...extra,
  });
  const today = '2026-12-12';
  assert.deepEqual(completeness([v(1, '1'), v(2, '2')], today), { score: 100, expected: 2, books: 2, covers: 2 });
  // Vol. 2 has no book, vol. 3 no cover; vol. 5 isn't out yet and isn't counted.
  assert.deepEqual(
    completeness(
      [v(1, '1'), v(2, null), v(3, '3', { cover_path: null }), v(4, '4'), v(5, null, { release_date: '2027-03-01' })],
      today,
    ),
    { score: 62, expected: 4, books: 3, covers: 2 },
  );
  // A catalogue's cover link counts as a cover, as well as a stored copy.
  assert.equal(completeness([v(1, '1', { cover_path: null, cover_url: 'https://x/1.jpg' })], today).score, 100);
  assert.equal(completeness([v(1, '1', { cover_path: null, cover_link: 'https://x/1.jpg' })], today).score, 100);
  // A 3-in-1 line with books 1 and 3 known: book 2 is missing (counted), book 4 (vol. 10, not
  // a full three yet) isn't.
  const omni = (number: number) => ({
    ...v(number, `97813${number}`),
    edition: 'omnibus',
    covers_from: (number - 1) * 3 + 1,
    covers_to: number * 3,
  });
  const singles = Array.from({ length: 10 }, (_, i) => v(i + 1, `9784${i + 1}`));
  const line = [...singles, omni(1), omni(3)];
  assert.deepEqual(completeness(line, today), { score: 92, expected: 13, books: 12, covers: 12 });
  assert.deepEqual(healthProblems({ volumes: line, today }), ['Missing omnibus books for omnibus 2']);
});

test('the catalog sweep checks each series as often as it needs', async () => {
  const { sweepEveryDays, sweepDue, needsPerson } = await import('../supabase/functions/_shared/health.ts');
  const now = Date.parse('2026-12-17T12:00:00Z');
  const ago = (days: number) => new Date(now - days * 864e5).toISOString();
  assert.equal(sweepEveryDays({ health_checked_at: null }), 0);
  assert.equal(sweepEveryDays({ health_checked_at: ago(1), health_requested_at: ago(0) }), 0);
  assert.equal(sweepEveryDays({ health_checked_at: ago(1), health_problems: ['x'], health_misses: 1 }), 1);
  assert.equal(sweepEveryDays({ health_checked_at: ago(1), health_problems: ['x'], health_misses: 3 }), 7);
  assert.equal(sweepEveryDays({ health_checked_at: ago(1), health_problems: [], status: 'RELEASING' }), 7);
  assert.equal(sweepEveryDays({ health_checked_at: ago(1), health_problems: [], status: 'FINISHED' }), 30);
  assert.equal(needsPerson({ health_problems: ['x'], health_misses: 3 }), true);
  assert.equal(needsPerson({ health_problems: [], health_misses: 3 }), false);
  const series = [
    { id: 'finished-fine', status: 'FINISHED', health_problems: [], health_checked_at: ago(10) },
    { id: 'gap', health_problems: ['x'], health_misses: 1, health_checked_at: ago(1.5) },
    { id: 'releasing-fine', status: 'RELEASING', health_problems: [], health_checked_at: ago(8) },
    { id: 'new', health_checked_at: null },
    { id: 'reported', health_problems: [], health_checked_at: ago(0.1), health_requested_at: ago(0) },
    { id: 'gap-recent', health_problems: ['x'], health_misses: 0, health_checked_at: ago(0.5) },
    { id: 'given-up', health_problems: ['x'], health_misses: 4, health_checked_at: ago(3) },
  ];
  assert.deepEqual(
    sweepDue(series, now).map((s) => s.id),
    ['reported', 'new', 'gap', 'releasing-fine'],
  );
});

test('the catalog lane stores AniList entries the way the app does, and skips the rest', async () => {
  const { laneSeries } = await import('../supabase/functions/_shared/catalog-lane.ts');
  const m = {
    id: 30013,
    title: { romaji: 'ONE PIECE', english: 'One Piece', native: 'ONE PIECE' },
    synonyms: ['ワンピース'],
    coverImage: { extraLarge: 'https://s4.anilist.co/file/x.jpg', color: '#e4a15d' },
    status: 'RELEASING',
    format: 'MANGA',
    countryOfOrigin: 'JP',
    genres: ['Action', 'Adventure'],
    isAdult: false,
  };
  const entry = laneSeries(m)!;
  assert.equal(entry.row.title_display, 'One Piece');
  assert.equal(entry.row.anilist_id, 30013);
  assert.equal(entry.row.cover_url, 'https://s4.anilist.co/file/x.jpg');
  assert.equal(entry.row.status, 'RELEASING');
  assert.ok(entry.titles.some((t) => t.lang === 'synonym'));
  // A cover from anywhere but AniList, an odd colour or status, isn't stored.
  const odd = laneSeries({ ...m, coverImage: { extraLarge: 'https://evil.example/x.jpg', color: 'red' }, status: 'X' })!;
  assert.equal(odd.row.cover_url, null);
  assert.equal(odd.row.cover_color, null);
  assert.equal(odd.row.status, null);
  assert.equal(laneSeries({ ...m, format: 'NOVEL' }), null);
  assert.equal(laneSeries({ ...m, isAdult: true }), null);
  assert.equal(laneSeries({ ...m, title: {} }), null);
});

test('usage warnings email once per step and again after dropping back', async () => {
  const { usageStep, usageWarnings, usageEmail } = await import('../supabase/functions/_shared/usage-warning.ts');
  assert.equal(usageStep(100e6, 900e6), 0);
  assert.equal(usageStep(700e6, 900e6), 75);
  assert.equal(usageStep(820e6, 900e6), 90);
  assert.equal(usageStep(900e6, 900e6), 100);
  const covers = (used: number) => ({ key: 'covers', label: 'Cover storage', used, limit: 900e6 });
  let r = usageWarnings([covers(700e6)], {});
  assert.deepEqual(r.send.map((s) => s.step), [75]);
  r = usageWarnings([covers(710e6)], r.steps);
  assert.equal(r.send.length, 0); // already warned at 75%
  r = usageWarnings([covers(600e6)], r.steps);
  assert.equal(r.steps.covers, 0); // dropped back: will warn again
  r = usageWarnings([covers(905e6)], r.steps);
  assert.deepEqual(r.send.map((s) => s.step), [100]);
  const mail = usageEmail(r.send);
  assert.match(mail.subject, /limit is reached/);
  assert.match(mail.text, /905 MB of 900 MB/);
});

test('a missing book is found by the ISBNs of the books around it', async () => {
  const { isbn13CheckDigit, isbnsBetween, neighbourIsbns, listingFitsSlot } =
    await import('../supabase/functions/_shared/isbn-neighbours.ts');
  assert.equal(isbn13CheckDigit('978142155500'), '3');
  // One Piece 3-in-1s 8 and 10: no. 9 is one of the two ISBNs in between.
  assert.deepEqual(isbnsBetween('9781421555010', '9781421555041'), ['9781421555027', '9781421555034']);
  assert.deepEqual(isbnsBetween('9781421555010', '9781421599991'), []); // too far apart
  assert.deepEqual(isbnsBetween('9781421555010', '9781974555041'), []); // another publisher block
  const line = [
    { number: 7, isbn: '9781421555003' },
    { number: 8, isbn: '9781421555010' },
    { number: 9, isbn: null },
    { number: 10, isbn: '9781421555041' },
  ];
  assert.deepEqual(neighbourIsbns(line, 9, new Set(['9781421555027'])), ['9781421555034']);
  assert.deepEqual(neighbourIsbns(line, 11, new Set()), []); // no book above it
  // Open Library files it as a plain volume: it still fits slot 9, and only slot 9.
  const listing = {
    title: "One Piece, Vol. 9 (The 100 Million Berry Man / Adventure on Kami's Island / Overture)",
    subtitle: 'Skypiea',
    language: 'en',
    publishedDate: '2014',
    isbn13: '9781421555034',
  };
  assert.equal(listingFitsSlot(listing, ['One Piece'], 9, { from: 25, to: 27 })?.isbn, '9781421555034');
  assert.equal(listingFitsSlot(listing, ['One Piece'], 10, { from: 28, to: 30 }), null);
  assert.equal(listingFitsSlot({ ...listing, title: 'Naruto, Vol. 9' }, ['One Piece'], 9, null), null);
  // A collected book named with its range fits by the range.
  const range = {
    title: 'One Piece (Omnibus Edition), Vol. 9',
    subtitle: 'Includes vols. 25, 26 & 27',
    language: 'en',
    isbn13: '9781421555034',
  };
  assert.equal(listingFitsSlot(range, ['One Piece'], 9, { from: 25, to: 27 })?.isbn, '9781421555034');
});

test('catalog totals: counts read easily, and 100% means every last one', async () => {
  const { countText, percentText } = await import('../src/lib/stats.ts');
  assert.equal(countText(0), '0');
  assert.equal(countText(999), '999');
  assert.equal(countText(21372), '21,372');
  assert.equal(countText(1234567), '1,234,567');
  assert.equal(percentText(18911, 21372), '88%');
  assert.equal(percentText(21371, 21372), '99%');
  assert.equal(percentText(1, 21372), '1%');
  assert.equal(percentText(5, 5), '100%');
  assert.equal(percentText(0, 0), '0%');
});

test('health: a series whose printed singles ended is not short of MangaUpdates\' ebook count', async () => {
  const { healthProblems, stillProblems } = await import('../supabase/functions/_shared/health.ts');
  const volumes = Array.from({ length: 18 }, (_, i) => ({
    number: i + 1,
    edition: 'standard',
    isbn: `97807595${10000 + i}`,
    source: 'imported',
    release_date: '2010-01-01',
    cover_path: 'x.jpg',
    cover_checked_at: null,
  }));
  const flag = 'MangaUpdates lists 28 English volumes; books found up to vol. 18';
  const input = { volumes, englishVolumes: 28, today: '2026-12-25' };
  assert.deepEqual(healthProblems(input), [flag]);
  assert.deepEqual(healthProblems({ ...input, lineEnds: ['standard:18'] }), []);
  assert.deepEqual(healthProblems({ ...input, lineEnds: ['standard:20'] }), [flag]);
  assert.deepEqual(stillProblems([flag], { ...input, lineEnds: ['standard:18'] }), []);
  assert.deepEqual(stillProblems([flag], input), [flag]);
});

test('alerts: special and named editions are news too, under their own names', () => {
  const follow = { user_id: 'u', series_id: 's', alerts_enabled: true, alerts_baselined_at: '2026-12-01T00:00:00Z' };
  const vols = ['special', 'named:Grimoire Edition'].map((edition) => ({
    id: edition,
    series_id: 's',
    number: 4,
    edition,
    release_date: '2027-08-03',
  }));
  assert.deepEqual(
    alertEvents([follow], vols, new Set(), '2026-12-28').map((e) => [e.volume_id, e.kind, e.notify]),
    [
      ['special', 'announced', true],
      ['named:Grimoire Edition', 'announced', true],
    ],
  );
  const mail = digestEmail([
    {
      kind: 'announced',
      seriesTitle: 'Witch Hat Atelier',
      number: 4,
      edition: 'named:Grimoire Edition',
      releaseDate: '2027-08-03',
    },
  ]);
  assert.equal(mail.subject, 'Announced: Witch Hat Atelier, Grimoire Edition 4');
});

test('stats: a book marked owned before it is out never takes the total past 100%', async () => {
  const { collectionStats } = await import('../src/lib/stats.ts');
  const volumes = [
    { number: 1, owned: true, read: false, releaseDate: '2026-01-01' },
    { number: 2, owned: true, read: false, releaseDate: '2027-03-01' },
  ];
  const s = collectionStats([{ id: 'a', title: 'A', volumes }], '2026-12-28');
  assert.deepEqual([s.owned, s.ownedReleased, s.released, s.completionPercent], [2, 1, 1, 100]);
});

test('spreadsheet: a volume read in its omnibus is marked read', async () => {
  const { libraryCsv } = await import('../src/lib/export-csv.ts');
  const single = (number: number) => ({ number, owned: false, read: false, releaseDate: '2020-01-01' });
  const omnibus = (number: number, read: boolean) => ({
    number,
    edition: 'omnibus',
    owned: true,
    read,
    releaseDate: '2021-01-01',
    coversFrom: number * 2 - 1,
    coversTo: number * 2,
  });
  const csv = libraryCsv(
    [{ title: 'A', status: null, volumes: [1, 2, 3, 4].map(single).concat([omnibus(1, true), omnibus(2, false)] as never) }],
    '2026-12-28',
  );
  const read = csv.trim().split('\r\n').slice(1).filter((l) => l.includes(',Standard,'));
  assert.deepEqual(read.map((l) => l.split(',')[7]), ['Yes', 'Yes', '', '']);
});

test('needs attention: the same ISBN on two volumes is flagged', async () => {
  const { healthProblems } = await import('../supabase/functions/_shared/health.ts');
  const v = (number: number, isbn: string) => ({
    number,
    isbn,
    edition: 'standard',
    source: 'imported',
    release_date: '2020-01-01',
    cover_path: 'x',
    cover_checked_at: null,
  });
  const problems = (isbn: string) =>
    healthProblems({ volumes: [v(1, '9781974702657'), v(2, '9781974702664'), v(3, isbn)], today: '2026-12-28' });
  assert.deepEqual(problems('9781974702664'), ['Same ISBN saved on more than one book, for vol. 2–3']);
  assert.deepEqual(problems('9781974702671'), []);
});
