// Every cover a reader reported, replayed through the server's real cover checks with what each
// source actually sent (sizes and pixel checks measured at the time). If a later change to the
// cover rules would bring back a reported picture, this fails before the update ships.
// The database side of each fix (ISBNs, cover links, volume lists) is checked by
// scripts/ci/reported-books.sh. To add a report: add a case here and/or there.

import assert from 'node:assert/strict';
import { test } from 'node:test';

import {
  coverCandidates,
  pickBestCover,
  rejectCover,
} from '../supabase/functions/_shared/cover-sources.ts';

/** A cover from Penguin Random House (300 x 450), which only print books have (see printVerdict). */
function printCover(): Response {
  const png = new Uint8Array(32);
  png.set([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);
  new DataView(png.buffer).setUint32(16, 300);
  new DataView(png.buffer).setUint32(20, 450);
  return new Response(png);
}

type Sent = { width: number; height: number; bytes: number; printedPage?: boolean; cutOff?: boolean };
type Case = {
  book: string;
  volume: { isbn: string; cover_url?: string; source?: string };
  /** What each source sent, by a piece of its address; a source not listed sent nothing. */
  sent: Record<string, Sent>;
  /** A piece of the address of the picture that must be picked, or null for the numbered tile. */
  picks: string | null;
};

const AMAZON_BIG = '_SCRMZZZZZZ_SX900_';
const AMAZON_SMALL = '_SCLZZZZZZZ_';
const PRH = 'penguinrandomhouse';
const GOOGLE = 'books.google';

const CASES: Case[] = [
  {
    book: 'Bleach 48 (Amazon has an angled photo with the spine showing)',
    volume: { isbn: '9781421543017', cover_url: 'https://images.penguinrandomhouse.com/cover/9781421543017', source: 'manual' },
    sent: { [AMAZON_BIG]: { width: 900, height: 1328, bytes: 180000 }, [PRH]: { width: 267, height: 400, bytes: 40000 } },
    picks: PRH,
  },
  {
    book: 'Bleach 48, if the cover link were ever lost: the flat-cover rule still picks Penguin',
    volume: { isbn: '9781421543017' },
    sent: { [AMAZON_BIG]: { width: 900, height: 1328, bytes: 180000 }, [PRH]: { width: 267, height: 400, bytes: 40000 } },
    picks: PRH,
  },
  {
    book: 'Demon Slayer 5 (Amazon scan cut off into grey)',
    volume: { isbn: '9781974700561' },
    sent: {
      [AMAZON_BIG]: { width: 900, height: 1350, bytes: 106026, cutOff: true },
      [AMAZON_SMALL]: { width: 333, height: 500, bytes: 20964, cutOff: true },
      [PRH]: { width: 267, height: 400, bytes: 45000 },
      [GOOGLE]: { width: 300, height: 450, bytes: 30000 },
    },
    picks: PRH,
  },
  {
    book: '+Anima 2 under the wrong ISBN (Google sends a printed title page)',
    volume: { isbn: '9781427804426' },
    sent: { [GOOGLE]: { width: 300, height: 457, bytes: 8945, printedPage: true } },
    picks: null,
  },
  {
    book: '+Anima 2 under the right ISBN',
    volume: { isbn: '9781598163483', source: 'manual' },
    sent: {
      [AMAZON_BIG]: { width: 900, height: 1350, bytes: 120000 },
      [AMAZON_SMALL]: { width: 120, height: 180, bytes: 9000 },
      [GOOGLE]: { width: 300, height: 459, bytes: 30000 },
    },
    picks: 'images/P/1598163485',
  },
  {
    book: 'Tokyo Mew Mew 4 (Google sends a contents page)',
    volume: { isbn: '9781591822394' },
    sent: { [GOOGLE]: { width: 300, height: 450, bytes: 12000, printedPage: true } },
    picks: null,
  },
  {
    book: 'Othello 4 (Google "image not available" card, Penguin stand-in)',
    volume: { isbn: '9780345480002' },
    sent: { [PRH]: { width: 297, height: 449, bytes: 9000 }, [GOOGLE]: { width: 128, height: 184, bytes: 3000 } },
    picks: null,
  },
  {
    book: 'Sgt. Frog 21 (Amazon only has the "ART NOT FINAL" mock-up)',
    volume: {
      isbn: '9781427833358',
      cover_url: 'https://books.google.com/books/content?vid=ISBN9781427833358&printsec=frontcover&img=1&zoom=1&fife=w800',
      source: 'manual',
    },
    sent: { [AMAZON_SMALL]: { width: 333, height: 500, bytes: 30000 }, [PRH]: { width: 297, height: 449, bytes: 9000 }, [GOOGLE]: { width: 300, height: 450, bytes: 30000 } },
    picks: GOOGLE,
  },
  {
    book: "Majora's Mask (a small copy was kept instead of Amazon's sharp scan)",
    volume: {
      isbn: '9781421523293',
      cover_url: 'https://m.media-amazon.com/images/P/1421523299.01._SCRMZZZZZZ_SX900_.jpg',
      source: 'manual',
    },
    sent: {
      [AMAZON_BIG]: { width: 900, height: 1350, bytes: 200000 },
      [PRH]: { width: 267, height: 400, bytes: 40000 },
      [GOOGLE]: { width: 300, height: 450, bytes: 30000 },
    },
    picks: AMAZON_BIG,
  },
  {
    book: "Majora's Mask when Amazon doesn't answer: never Google's small copy over Penguin's",
    volume: { isbn: '9781421523293' },
    sent: { [PRH]: { width: 267, height: 400, bytes: 40000 }, [GOOGLE]: { width: 300, height: 450, bytes: 30000 } },
    picks: PRH,
  },
];

for (const c of CASES) {
  test(`reported: ${c.book}`, () => {
    const volume = { cover_url: c.volume.cover_url ?? null, isbn: c.volume.isbn, source: c.volume.source };
    const options = coverCandidates(volume).flatMap((url) => {
      const key = Object.keys(c.sent).find((k) => url.includes(k));
      const sent = key ? c.sent[key] : null;
      return sent && !rejectCover(url, sent) ? [{ url, ...sent }] : [];
    });
    const best = pickBestCover(options, volume.source === 'manual' ? volume.cover_url : null);
    if (c.picks === null) assert.equal(best, null, `should show the numbered tile, picked ${best?.url}`);
    else assert.ok(best?.url.includes(c.picks), `should pick ${c.picks}, picked ${best?.url ?? 'nothing'}`);
  });
}

// Search: only series with English volumes are offered (Dec 16: Bleach's Japanese-only
// spin-offs showed up with no volumes). AniList's answers for "bleach" and others, as recorded.
test('reported: search offers only series with English volumes (Bleach spin-offs, Dec 2026)', async () => {
  const { hasEnglishVolumes, oneShotToCheck, oneShotIsBook, englishBookNames, firstEnglishIsbn } = await import(
    '../supabase/functions/_shared/catalog-search.ts'
  );
  const link = (site: string) => ({ site, language: 'English' });
  const al = (id: number, format: string, english: string | null, romaji: string, links: string[] = []) => ({
    id,
    format,
    title: { english, romaji },
    externalLinks: links.map(link),
  });
  const realFetch = globalThis.fetch;
  // Open Library's English Bleach volumes, a Japanese art book, and Look Back filed under
  // Portuguese and German with VIZ's English ISBN among them.
  const docs: Record<string, unknown[]> = {
    bleach: [
      { title: 'Bleach, Vol. 1', language: ['eng'], isbn: ['9781591164418'] },
      { title: 'Bleach, Vol. 2', isbn: ['9781591164425'] },
      { title: 'Colorful Bleach', language: ['jpn'], isbn: ['9784088700000'] },
    ],
    'Look Back': [{ title: 'Look Back', language: ['por', 'ger'], isbn: ['9783755500933', '9781974734641'] }],
  };
  globalThis.fetch = (async (input: string | URL | Request) => {
    const url = new URL(String(input));
    const key = url.searchParams.get('q') ?? url.searchParams.get('title') ?? '';
    return Response.json({ docs: docs[key] ?? [] });
  }) as typeof fetch;
  try {
    const bookNames = await englishBookNames('bleach');
    const evidence = { withVolumes: new Set<number>(), bookNames };
    const show = (m: ReturnType<typeof al>) => hasEnglishVolumes(m, evidence);
    assert.ok(show(al(30012, 'MANGA', 'Bleach', 'BLEACH', ['MANGA Plus', 'VIZ'])));
    // Search shows the English volume 1 cover, found by its ISBN (Dec 16).
    assert.equal(firstEnglishIsbn(al(30012, 'MANGA', 'Bleach', 'BLEACH'), bookNames), '9781591164418');
    assert.equal(firstEnglishIsbn(al(2, 'MANGA', '+Anima', '+Anima'), bookNames), null);
    assert.ok(!show(al(104300, 'MANGA', 'Color Bleach+: The Bleach Official Bootleg', 'Tsurezure Nichijou Ekotoba Colourful Bleach')));
    assert.ok(!show(al(60541, 'MANGA', null, 'Bleach 4-koma: Komaburi')));
    assert.ok(!show(al(41330, 'ONE_SHOT', null, 'Bleach Short Story Edition')));
    // A chapter VIZ ran, but never printed in a book of its own.
    const special = al(137620, 'ONE_SHOT', 'Bleach: Special One-Shot', 'BLEACH Gokumeimeihen', ['VIZ', 'MANGA Plus']);
    assert.equal(oneShotToCheck(special), 'Bleach: Special One-Shot');
    assert.ok(!oneShotIsBook(special, await englishBookNames('Bleach: Special One-Shot', 'title')));
    assert.ok(!show(special));
    // A one-shot VIZ printed as a book.
    const lookBack = al(1, 'ONE_SHOT', 'Look Back', 'Look Back', ['VIZ']);
    assert.ok(oneShotIsBook(lookBack, await englishBookNames('Look Back', 'title')));
    assert.ok(hasEnglishVolumes(lookBack, { ...evidence, oneShotBooks: new Set([1]) }));
    // Older series AniList links no English publisher for (+Anima): shown once the app holds
    // its volumes, or when Open Library has its books.
    const anima = al(2, 'MANGA', '+Anima', '+Anima');
    assert.ok(!show(anima));
    assert.ok(hasEnglishVolumes(anima, { withVolumes: new Set([2]), bookNames }));
    // Open Library didn't answer: an English title will do.
    assert.ok(hasEnglishVolumes(anima, { withVolumes: new Set(), bookNames: null }));
    // Demon Slayer's side stories: VIZ ran Giyu's and Rengoku's stories as chapters, printed
    // only inside Stories of Water and Flame; AniList gives them no volume count (Dec 16).
    const side = { ...al(108817, 'MANGA', "Demon Slayer: Kimetsu no Yaiba - Giyu Tomioka's Story", 'Kimetsu no Yaiba: Tomioka Giyuu Gaiden', ['VIZ']), volumes: null, status: 'FINISHED' };
    assert.equal(oneShotToCheck(side), side.title.english);
    assert.ok(!show(side));
    const academy = { ...al(136382, 'MANGA', 'Demon Slayer: Kimetsu Academy', 'Kimetsu Gakuen!', ['VIZ']), volumes: 6, status: 'FINISHED' };
    assert.ok(show(academy));
    // Still running, no count yet: the publisher's page is enough.
    assert.ok(show({ ...al(3, 'MANGA', 'New Series', 'Shin Series', ['VIZ']), volumes: null, status: 'RELEASING' }));
  } finally {
    globalThis.fetch = realFetch;
  }
});

// Barrage (Dec 2026): Wikipedia's search for its volume list finds "Barrage (artillery)", never
// "Barrage (manga)", so only one volume with no ISBN was found and the series kept AniList's
// Japanese picture.
test('reported: Barrage is found under "Barrage (manga)" on Wikipedia', async () => {
  const { wikipediaVolumes } = await import('../supabase/functions/_shared/wikipedia.ts');
  const realFetch = globalThis.fetch;
  const page = `{{Graphic novel list/header
| Language        = Japanese
| WithTitle       = no
}}
{{Graphic novel list
| VolumeNumber    = 1
| OriginalRelDate = October 4, 2012<ref name="volume1">{{cite web|url=x|publisher=[[Shueisha]]}}</ref>
| OriginalISBN    = 978-4-08-870583-5
| LicensedRelDate = October 4, 2012 {{small|(Digital)}}<ref name="englishvolume1">{{cite web|url=https://www.viz.com/read/manga/barrage-volume-1/product/3189|title=Barrage 1|publisher=[[Viz Media]]}}</ref><br /> March 5, 2013 {{small|(Print)}}<ref name="englishvolume1"/> 
| LicensedISBN    = 978-1421552750
| ChapterList     = 
* 01. {{Nihongo|"The Piercer"|つらぬくもの|Tsuranuku Mono}}
| Summary =
}}
{{Graphic novel list
| VolumeNumber    = 2
| OriginalRelDate = November 2, 2012
| OriginalISBN    = 978-4-08-870584-2
| LicensedRelDate = November 13, 2012 {{small|(Digital)}}<ref name="englishvolume2">{{cite web|url=y|title=Barrage 2}}</ref><br /> April 2, 2013 {{small|(Print)}}<ref name="englishvolume2"/>
| LicensedISBN    = 978-1421555713
| ChapterList     = 
* 08. {{Nihongo|"Tiko"|ティコ|Tiko}}
| Summary =
}}
{{Graphic novel list/footer}}`;
  globalThis.fetch = (async (input: string | URL | Request) => {
    const url = new URL(String(input));
    const p = url.searchParams;
    if (p.get('list') === 'search') return Response.json({ query: { search: [{ title: 'Barrage (artillery)' }, { title: 'List of Mashle chapters' }] } });
    if (p.get('list') === 'allpages') return Response.json({ query: { allpages: [] } });
    if (p.get('action') === 'parse')
      return Response.json(p.get('page') === 'Barrage (manga)' ? { parse: { wikitext: page } } : { error: { code: 'missingtitle' } });
    return new Response('not found', { status: 404 });
  }) as typeof fetch;
  try {
    const eds = await wikipediaVolumes(['Barrage', 'Sensei no Barrage']);
    assert.deepEqual(
      eds.volumes.map((v) => [v.number, v.isbn]),
      [
        [1, '9781421552750'],
        [2, '9781421555713'],
      ],
    );
  } finally {
    globalThis.fetch = realFetch;
  }
});

// Moriarty the Patriot 17, 20 and 21, Tamon's B-Side, Sasaki and Miyano (Dec 29): their volumes are
// in the series' own article, which the search for a "List of ... chapters" doesn't turn up.
test('reported: a series is found in its own Wikipedia article when the search leaves it out', async () => {
  const { wikipediaVolumes } = await import('../supabase/functions/_shared/wikipedia.ts');
  const realFetch = globalThis.fetch;
  const list = (isbn: string) => `{{Graphic novel list/header
| Language = Japanese
}}
{{Graphic novel list
| VolumeNumber    = 1
| OriginalRelDate = November 4, 2016
| OriginalISBN    = 978-4-08-880827-7
| LicensedRelDate = October 6, 2020
| LicensedISBN    = ${isbn}
}}
{{Graphic novel list/footer}}`;
  // A redirect answers with the title of the article it leads to.
  const pages: Record<string, { title: string; wikitext: string }> = {
    'Moriarty the Patriot': { title: 'Moriarty the Patriot', wikitext: list('978-1-9747-1715-6') },
    'Alice in the Country of Clover': { title: 'Alice in the Country of Hearts', wikitext: list('978-1-4278-1769-3') },
    'Pluto (manga)': { title: 'Pluto: Urasawa x Tezuka', wikitext: list('978-1-4215-1918-0') },
  };
  globalThis.fetch = (async (input: string | URL | Request) => {
    const p = new URL(String(input)).searchParams;
    if (p.get('list') === 'search') return Response.json({ query: { search: [{ title: 'Professor Moriarty' }] } });
    if (p.get('list') === 'allpages') return Response.json({ query: { allpages: [] } });
    const page = pages[p.get('page') ?? ''];
    return Response.json(page ? { parse: page } : { error: { code: 'missingtitle' } });
  }) as typeof fetch;
  try {
    const isbns = async (name: string) => (await wikipediaVolumes([name])).volumes.map((v) => v.isbn);
    assert.deepEqual(await isbns('Moriarty the Patriot'), ['9781974717156']);
    // Leads to another series' article: its volumes aren't this one's.
    assert.deepEqual(await isbns('Alice in the Country of Clover'), []);
    assert.deepEqual(await isbns('Pluto'), ['9781421519180']);
  } finally {
    globalThis.fetch = realFetch;
  }
});

test('reported: a series with volumes but no book for any of them shows in Needs attention at once (Barrage)', async () => {
  const { immediateProblems, stillProblems } = await import('../supabase/functions/_shared/health.ts');
  const vol = (isbn: string | null, source = 'inferred') => ({
    number: 1, edition: 'standard', isbn, source, release_date: null, cover_path: null, cover_checked_at: null,
  });
  assert.deepEqual(immediateProblems([vol(null)]), ['No English volumes found']);
  assert.deepEqual(immediateProblems([vol('9781421552750')]), []);
  assert.deepEqual(immediateProblems([vol(null, 'manual')]), []);
  assert.deepEqual(immediateProblems([]), []);
  // It stays until a book is found, then clears.
  assert.deepEqual(stillProblems(['No English volumes found'], { volumes: [vol(null)], today: '2026-12-16' }), ['No English volumes found']);
  assert.deepEqual(stillProblems(['No English volumes found'], { volumes: [vol('9781421552750')], today: '2026-12-16' }), []);
});

test("reported: a spin-off isn't searched by its parent's name (Bleach Short Story Edition)", async () => {
  const { ownNames, parseVolumes } = await import('../supabase/functions/_shared/volume-parse.ts');
  // AniList: romaji "Bleach Short Story Edition", Japanese title "BLEACH", synonyms below.
  const titles = ['Bleach Short Story Edition'];
  const other = ['BLEACH', 'Bleach 0', 'Bleach Pilot', 'Bleach Official Character Book SoulS'];
  assert.deepEqual(ownNames(titles, other), ['Bleach Pilot']);
  const listings = [1, 2, 3].map((n) => ({
    title: `Bleach, Vol. ${n}`, language: 'en', publisher: 'VIZ Media', publishedDate: '2004', isbn13: `978142150${n}000`,
  }));
  assert.equal(parseVolumes(listings, [...titles, ...other]).length, 3); // how it went wrong
  assert.equal(parseVolumes(listings, [...titles, ...ownNames(titles, other)]).length, 0);
  // A series' own short names stay: "Demon Slayer" is not a spin-off word away from its title.
  assert.deepEqual(ownNames(['Demon Slayer: Kimetsu no Yaiba'], ['Demon Slayer']), ['Demon Slayer']);
  assert.deepEqual(ownNames(['Bleach', 'BLEACH'], ['BLEACH']), ['BLEACH']);
  // VIZ's character book (where the one-shot was printed) is no volume of it either.
  const { singleVolume } = await import('../supabase/functions/_shared/volume-parse.ts');
  const souls = [{ title: 'Bleach Official Character Book SoulS', language: 'en', publishedDate: '2008', isbn13: '9781421517742' }];
  assert.equal(singleVolume(souls, [...titles, ...ownNames(titles, other)], true), null);
});

test('reported: digital-only volumes are not listed (Beck 13-34)', async () => {
  const { wikiSections, shelfIsbn } = await import('../supabase/functions/_shared/volume-parse.ts');
  const { englishVolumes, englishComplete } = await import('../supabase/functions/_shared/mangaupdates.ts');
  const row = (n: number, rel: string, isbn = '') =>
    `{{Graphic novel list\n | VolumeNumber = ${n}\n | OriginalRelDate = 2002\n | LicensedRelDate = ${rel}\n | LicensedISBN = ${isbn}\n}}`;
  const text = `== Volumes ==\n{{Graphic novel list/header}}\n${[
    row(12, 'June 10, 2008 (Tokyopop)<br>July 5, 2018 (ComiXology)', '978-1-59532-781-9'),
    row(13, 'July 5, 2018 (ComiXology)'),
    row(34, 'February 27, 2019 (ComiXology)'),
  ].join('\n')}\n{{Graphic novel list/footer}}`;
  assert.deepEqual(wikiSections(text).flatMap((s) => s.volumes.map((v) => v.number)), [12]);
  // Only a digital ISBN: no printed book. A print one beside it wins.
  assert.equal(shelfIsbn('978-1-64212-515-3 (digital)', undefined), null);
  assert.equal(shelfIsbn('978-1-64212-515-3 (digital)<br>978-1-63858-571-8 (physical)', undefined), '9781638585718');
  // MangaUpdates: Kodansha's 34-volume digital edition doesn't count; Tokyopop's 12 do.
  const detail = {
    publishers: [
      { publisher_name: 'Tokyopop', type: 'English', notes: '12 Volumes (Discontinued)' },
      { publisher_name: 'Kodansha USA', type: 'English', notes: '34 Volumes (Complete) - Digital' },
    ],
  };
  assert.equal(englishVolumes(detail), 12);
  assert.equal(englishComplete(detail), false);
  // Digital Manga Publishing prints books.
  assert.equal(englishVolumes({ publishers: [{ publisher_name: 'Digital Manga Publishing', type: 'English', notes: '3 Volumes' }] }), 3);
});

test("reported: named editions aren't dropped (Death Note Black Edition, All-in-One)", async () => {
  const { parseOmnibuses, parseVolumes } = await import('../supabase/functions/_shared/volume-parse.ts');
  const book = (title: string, subtitle: string | null, isbn13: string, publishedDate: string) => ({
    title, subtitle, isbn13, publishedDate, language: 'en', publisher: 'VIZ Media',
  });
  // As Open Library lists them.
  const listings = [
    book('Death Note', 'Black Edition, Vol. 1', '9781421539645', '2010'),
    book('Death Note', 'Black Edition, Vol. 2', '9781421539652', '2011'),
    book('Death Note', 'Black Edition, Vol. 6', '9781421539690', '2011'),
    book('Death Note (All-In-One Edition)', null, '9781421597713', '2017'),
    book('Death Note, Vol. 1', null, '9781421501680', '2005'),
    book('Death Note, Vol. 2', null, '9781421501697', '2005'),
  ];
  const found = parseOmnibuses(listings, ['Death Note']);
  const black = found.filter((o) => o.line === 'black');
  assert.deepEqual(black.map((o) => [o.number, o.coversFrom, o.coversTo, o.isbn]), [
    [1, 1, 2, '9781421539645'],
    [2, 3, 4, '9781421539652'],
    [3, 5, 6, null],
    [4, 7, 8, null],
    [5, 9, 10, null],
    [6, 11, 12, '9781421539690'],
  ]);
  assert.deepEqual(found.filter((o) => o.line === 'allinone').map((o) => [o.number, o.isbn]), [[1, '9781421597713']]);
  // The singles stay the singles: no Black Edition ISBN on volume 1 or 2.
  assert.deepEqual(parseVolumes(listings, ['Death Note']).map((v) => [v.number, v.isbn]), [
    [1, '9781421501680'],
    [2, '9781421501697'],
  ]);
});

test('reported: editions named the publisher\'s own way get their own line (Dec 17)', async () => {
  const { parseOmnibuses, parseVolumes } = await import('../supabase/functions/_shared/volume-parse.ts');
  const book = (title: string, subtitle: string | null, isbn13: string) => ({
    title, subtitle, isbn13, publishedDate: '2019', language: 'en', publisher: 'VIZ Media',
  });
  const fma = [
    book('Fullmetal Alchemist: Fullmetal Edition, Vol. 1', null, '9781421599809'),
    book('Fullmetal Alchemist: Fullmetal Edition, Vol. 2', null, '9781421599816'),
    book('Fullmetal Alchemist, Vol. 1', null, '9781591169208'),
  ];
  const found = parseOmnibuses(fma, ['Fullmetal Alchemist']);
  assert.deepEqual(found.map((o) => [o.line, o.number, o.isbn]), [
    ['named:Fullmetal Edition', 1, '9781421599809'],
    ['named:Fullmetal Edition', 2, '9781421599816'],
  ]);
  assert.deepEqual(parseVolumes(fma, ['Fullmetal Alchemist']).map((v) => [v.number, v.isbn]), [[1, '9781591169208']]);
  const vagabond = parseOmnibuses([book('Vagabond (VIZBIG Edition), Vol. 1', null, '9781421522845')], ['Vagabond']);
  assert.deepEqual(vagabond.map((o) => [o.line, o.number]), [['named:VIZBIG Edition', 1]]);
  // Not lines of their own: Death Note's Library Edition (ignored, Dec 13), a publisher's name.
  const other = parseOmnibuses(
    [
      book('Death Note Library Edition, Vol. 1', null, '9781421584256'),
      book('Death Note, Vol. 3 (VIZ Media Edition)', null, '9781421501703'),
    ],
    ['Death Note'],
  );
  assert.deepEqual(other, []);
});

test('reported: a special edition of a volume already read is not a second unread book (Dec 17)', async () => {
  const { classifyVolumes, seriesTotals } = await import('../src/lib/collection.ts');
  const today = '2026-12-17';
  const singles = [1, 2, 3].map((number) => ({ number, owned: true, read: number === 1 }));
  const special = { number: 1, edition: 'special', owned: true, read: false, coversFrom: 1, coversTo: 1 };
  const views = classifyVolumes([...singles, special], today);
  assert.equal(views.find((v) => v.edition === 'special')!.readViaVolumes, true);
  const t = seriesTotals([...singles, special], today);
  assert.deepEqual([t.ownedReadCount, t.readingOwnedCount], [1, 3]);
  // Reading the special edition reads volume 1 (as an omnibus reads its volumes).
  const t2 = seriesTotals([...singles.map((v) => ({ ...v, read: false })), { ...special, read: true }], today);
  assert.deepEqual([t2.ownedReadCount, t2.readingOwnedCount], [1, 3]);
  // An omnibus whose volumes are all read shows as read too.
  const omni = { number: 1, edition: 'omnibus', owned: true, read: false, coversFrom: 1, coversTo: 2 };
  const v2 = classifyVolumes([...singles.map((v) => ({ ...v, read: v.number <= 2 })), omni], today);
  assert.equal(v2.find((v) => v.edition === 'omnibus')!.readViaVolumes, true);
});

test("reported: a collector's edition isn't offered as its own series (Fruits Basket)", async () => {
  const { searchCatalog } = await import('../supabase/functions/_shared/catalog-search.ts');
  const realFetch = globalThis.fetch;
  const doc = (title: string, isbn: string) => ({ title, language: ['eng'], isbn: [isbn] });
  globalThis.fetch = (async () =>
    Response.json({
      docs: [
        doc("Fruits Basket Collector's Edition, Vol. 1", '9780316360166'),
        doc("Fruits Basket Collector's Edition, Vol. 2", '9780316360173'),
        doc('Fruits Basket, Vol. 1', '9781591826033'),
        doc('Fruits Basket, Vol. 2', '9781591826040'),
        // The French edition, with no language given (Frieren Tome 1, Dec 16).
        { title: 'Fruits Basket Tome 1', isbn: ['9782505000001'] },
        { title: 'Fruits Basket Tome 2', isbn: ['9782505000002'] },
      ],
    })) as typeof fetch;
  try {
    assert.deepEqual((await searchCatalog('fruits basket')).map((c) => c.name), ['Fruits Basket']);
  } finally {
    globalThis.fetch = realFetch;
  }
});

// Alice in the Country of Hearts: My Fanatic Rabbit (Dec 17): AniList calls it "Alice in the
// Country of the Heart: My Fanatic Rabbit" and links no English publisher, while Yen Press's
// books (as Open Library lists them) say "of Hearts". The names never matched, so search hid it.
test('reported: search shows a series whose main name AniList writes differently (My Fanatic Rabbit, Dec 2026)', async () => {
  const { hasEnglishVolumes, englishBookNames } = await import('../supabase/functions/_shared/catalog-search.ts');
  const realFetch = globalThis.fetch;
  globalThis.fetch = (async () =>
    Response.json({
      docs: [
        { title: 'Alice in the Country of Hearts: My Fanatic Rabbit, Vol. 2', isbn: ['9780316234924'] },
        { title: 'Alice in the Country of Hearts - My Fanatic Rabbit', isbn: ['9780316244336'] },
        { title: 'Alice in the Country of Hearts, Vol. 1', isbn: ['9780316228916'] },
      ],
    })) as typeof fetch;
  try {
    const bookNames = await englishBookNames('my fanatic rabbit');
    const show = (english: string | null, romaji: string) =>
      hasEnglishVolumes(
        { id: 53816, format: 'MANGA', volumes: 2, status: 'FINISHED', title: { english, romaji }, externalLinks: [] },
        { withVolumes: new Set(), bookNames },
      );
    assert.ok(show('Alice in the Country of the Heart: My Fanatic Rabbit', 'Heart no Kuni no Alice: My Fanatic Rabbit'));
    // Same subtitle, but nothing of the main name in the book: a different series.
    assert.ok(!show('Peter in Neverland: My Fanatic Rabbit', 'Neverland no Peter: My Fanatic Rabbit'));
    // Short subtitles don't count on their own.
    assert.ok(!show('Alice in Heartland: Side Story', 'Alice Gaiden: Side Story'));
  } finally {
    globalThis.fetch = realFetch;
  }
});

// Smoking Behind the Supermarket with You (Dec 17): typing "Smoking" offered AniList's "Smoking",
// a Japanese-only manga, because Open Library has an English children's book called "Smoking"
// (What Do You Know About...). Adding it brought in that book's cover. A series AniList knows
// nothing English about now needs a numbered English book by its name.
test('reported: search hides a Japanese-only series named like an unrelated book (Smoking, Dec 2026)', async () => {
  const { hasEnglishVolumes, englishBookNames } = await import('../supabase/functions/_shared/catalog-search.ts');
  const realFetch = globalThis.fetch;
  globalThis.fetch = (async () =>
    Response.json({
      docs: [
        { title: 'Smoking', language: ['eng'], isbn: ['9780761305361'] },
        { title: 'Smoking Behind the Supermarket with You, Vol. 1', isbn: ['9781646092864'] },
        { title: 'Tobacco Road 2', isbn: ['9780000000002'] },
        { title: 'Tobacco Road 3', isbn: ['9780000000003'] },
      ],
    })) as typeof fetch;
  try {
    const bookNames = await englishBookNames('smoking');
    const show = (english: string | null, romaji: string, links: string[] = []) =>
      hasEnglishVolumes(
        {
          id: 1,
          format: 'MANGA',
          status: 'RELEASING',
          title: { english, romaji },
          externalLinks: links.map((site) => ({ site, language: 'English' })),
        },
        { withVolumes: new Set(), bookNames },
      );
    // AniList's "Smoking": no English title, no English link, and the only "Smoking" book is unnumbered.
    assert.ok(!show(null, 'Smoking'));
    // The series that was wanted still shows.
    assert.ok(show('Smoking Behind the Supermarket with You', 'Super no Ura de Yani Suu Futari', ['Manga UP!']));
    // A series with only a romaji name still shows when Open Library has its numbered volumes.
    assert.ok(show(null, 'Tobacco Road'));
    // And a plain book title still counts when AniList shows an English release.
    assert.ok(show('Smoking', 'Smoking'));
  } finally {
    globalThis.fetch = realFetch;
  }
});

// Added from search (Dec 17), My Fanatic Rabbit found no volumes: the volume lookup matched
// books by AniList's "of the Heart" name only. Books with the same subtitle now count.
test('reported: volume lookup takes the books\' spelling of the main name (My Fanatic Rabbit, Dec 2026)', async () => {
  const { subtitleTwins, parseVolumes } = await import('../supabase/functions/_shared/volume-parse.ts');
  const titles = ['Alice in the Country of the Heart: My Fanatic Rabbit', 'Heart no Kuni no Alice: My Fanatic Rabbit'];
  const listings = [
    { title: 'Alice in the Country of Hearts: My Fanatic Rabbit, Vol. 1', isbn13: '9780316244336', language: 'en' },
    { title: 'Alice in the Country of Hearts: My Fanatic Rabbit, Vol. 2', isbn13: '9780316234924', language: 'en' },
    { title: 'Alice in the Country of Hearts, Vol. 2', isbn13: '9780316228923', language: 'en' },
    { title: 'Peter Pan: My Fanatic Rabbit, Vol. 1', isbn13: '9780000000001', language: 'en' },
  ];
  const twins = subtitleTwins(listings, titles);
  assert.deepEqual(twins, ['Alice in the Country of Hearts: My Fanatic Rabbit']);
  assert.deepEqual(parseVolumes(listings, titles).length, 0);
  assert.deepEqual(
    parseVolumes(listings, [...titles, ...twins]).map((v) => [v.number, v.isbn]),
    [
      [1, '9780316244336'],
      [2, '9780316234924'],
    ],
  );
  // No subtitle: nothing to compare.
  assert.deepEqual(subtitleTwins(listings, ['Alice in the Country of Hearts']), []);
});

// Ebook ISBNs (Dec 17): Open Library listed My Fanatic Rabbit 1 under its ebook ISBN too
// (9780316244336, "Orbit"), which Penguin Random House has no cover for. When a volume has
// another ISBN to choose from and only that one has a PRH cover, the other one is taken.
test('reported: the lookup prefers the ISBN with a print cover over a likely ebook (Dec 2026)', async () => {
  const { findEnglishVolumes } = await import('../supabase/functions/_shared/volume-lookup.ts');
  const realFetch = globalThis.fetch;
  // A 400x600 "cover" and PRH's 297x449 stand-in, as JPEG headers.
  const jpeg = (w: number, h: number) =>
    new Uint8Array([0xff, 0xd8, 0xff, 0xc0, 0, 17, 8, h >> 8, h & 255, w >> 8, w & 255, 3, ...new Array(40).fill(0)]);
  const printCovers = new Set(['9780316229203', '9780316234924']);
  globalThis.fetch = (async (input: string | URL | Request) => {
    const url = new URL(String(input));
    if (url.hostname === 'images.penguinrandomhouse.com') {
      const isbn = url.pathname.split('/').pop()!;
      return new Response(printCovers.has(isbn) ? jpeg(400, 600) : jpeg(297, 449));
    }
    if (url.hostname === 'openlibrary.org')
      return Response.json({
        docs: [
          { title: 'Fanatic Rabbit, Vol. 1', isbn: ['9780316244336'], language: ['eng'] },
          { title: 'Fanatic Rabbit, Vol. 1', isbn: ['9780316229203'], language: ['eng'] },
          { title: 'Fanatic Rabbit, Vol. 2', isbn: ['9780316234924'], language: ['eng'] },
          // A new book with one ISBN and no PRH picture yet keeps it.
          { title: 'Fanatic Rabbit, Vol. 3', isbn: ['9780316999999'], language: ['eng'] },
        ],
      });
    return Response.json({});
  }) as typeof fetch;
  try {
    const series = { title_english: 'Fanatic Rabbit', title_display: 'Fanatic Rabbit', title_romaji: null, publisher_en: 'Yen Press' };
    const isbns = async (printCheck?: boolean) =>
      (await findEnglishVolumes(series as never, [], { google: false, printCheck })).volumes.map((v) => [v.number, v.isbn]);
    assert.deepEqual(await isbns(false), [
      [1, '9780316244336'],
      [2, '9780316234924'],
      [3, '9780316999999'],
    ]);
    assert.deepEqual(await isbns(), [
      [1, '9780316229203'],
      [2, '9780316234924'],
      [3, '9780316999999'],
    ]);
  } finally {
    globalThis.fetch = realFetch;
  }
});

// One Piece omnibus (Dec 17): VIZ lists "One Piece (Omnibus Edition), Vol. 1" with the range
// only in its subtitle ("Includes vols. 1, 2 & 3"). The title alone was read first, so no book
// got a range, the line's size (3) was never learned and the missing books were never looked up.
test('reported: omnibus ranges come from the subtitle, and missing books are searched as "Omnibus N" (One Piece, Dec 2026)', async () => {
  const { parseOmnibuses } = await import('../supabase/functions/_shared/volume-parse.ts');
  const { fillCollectedBooks } = await import('../supabase/functions/_shared/volume-lookup.ts');
  const L = (title: string, subtitle: string | null, isbn13: string) => ({ title, subtitle, isbn13, language: 'en' });
  const books = parseOmnibuses(
    [
      L('One Piece (Omnibus Edition), Vol. 1', 'Includes vols. 1, 2 & 3', '9781421536255'),
      L('One Piece (Omnibus Edition), Vol. 1', null, '9781421536255'),
      L('One Piece (Omnibus Edition), Vol. 2', 'Includes vols. 4, 5 & 6', '9781421536262'),
    ],
    ['One Piece'],
  );
  assert.deepEqual(
    books.map((o) => [o.number, o.isbn, o.coversFrom, o.coversTo]),
    [
      [1, '9781421536255', 1, 3],
      [2, '9781421536262', 4, 6],
    ],
  );

  // Saved: books 1 and 2 with ranges, book 3 without an ISBN, singles 1-9.
  const rows = [
    { id: 'o1', number: 1, edition: 'omnibus', isbn: '9781421536255', release_date: null, covers_from: 1, covers_to: 3, source: 'imported' },
    { id: 'o2', number: 2, edition: 'omnibus', isbn: '9781421536262', release_date: null, covers_from: 4, covers_to: 6, source: 'imported' },
    { id: 'o3', number: 3, edition: 'omnibus', isbn: null, release_date: null, covers_from: null, covers_to: null, source: 'inferred' },
    ...Array.from({ length: 9 }, (_, i) => ({
      id: `s${i + 1}`, number: i + 1, edition: 'standard', isbn: `97814215${String(i).padStart(5, '0')}`,
      release_date: '2010-01-01', covers_from: null, covers_to: null, source: 'imported',
    })),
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
    if (url.hostname === 'images.penguinrandomhouse.com') return printCover();
    const q = url.searchParams.get('q') ?? '';
    searched.push(q);
    // Open Library only knows the book as "One Piece Omnibus 3".
    const docs = q === 'One Piece Omnibus 3' ? [{ title: 'One Piece Omnibus 3', language: ['eng'], isbn: ['9781421536279'] }] : [];
    return new Response(JSON.stringify(url.hostname === 'openlibrary.org' ? { docs } : { totalItems: 0, items: [] }));
  }) as typeof fetch;
  try {
    const n = await fillCollectedBooks(db as never, 's', ['One Piece'], '', false);
    assert.equal(n, 1);
    assert.deepEqual(updates, [['o3', { isbn: '9781421536279', covers_from: 7, covers_to: 9 }]]);
    assert.ok(searched.includes('One Piece 3-in-1 Edition 3'));
  } finally {
    globalThis.fetch = realFetch;
  }
});

test('reported: VIZBIG books are one line of 3-in-1s, however the listing spells it (Dec 18)', async () => {
  const { parseOmnibuses } = await import('../supabase/functions/_shared/volume-parse.ts');
  const book = (title: string, isbn13: string) => ({
    title, subtitle: null, isbn13, publishedDate: '2009', language: 'en', publisher: 'VIZ Media',
  });
  const found = parseOmnibuses(
    [
      book('Rurouni Kenshin (VIZBIG Edition), Vol. 1', '9781421520735'),
      book('Rurouni Kenshin: Kenshin Vizbig Edition, Vol. 2', '9781421520742'),
      book('Rurouni Kenshin (VizBig Edition), Vol. 4', '9781421520766'),
    ],
    ['Rurouni Kenshin'],
  );
  assert.deepEqual(found.map((o) => [o.line, o.number, o.coversFrom, o.coversTo, o.isbn]), [
    ['named:VIZBIG Edition', 1, 1, 3, '9781421520735'],
    ['named:VIZBIG Edition', 2, 4, 6, '9781421520742'],
    ['named:VIZBIG Edition', 3, 7, 9, null],
    ['named:VIZBIG Edition', 4, 10, 12, '9781421520766'],
  ]);
});

test('reported: one omnibus missing between two known ones holds the volumes in between (Dec 18)', async () => {
  const { parseOmnibuses } = await import('../supabase/functions/_shared/volume-parse.ts');
  const book = (title: string, isbn13: string) => ({
    title, subtitle: null, isbn13, publishedDate: '2022', language: 'en', publisher: 'Kodansha',
  });
  // Shaman King's omnibuses are 3-in-1 until the last two, which are 2-in-1.
  const found = parseOmnibuses(
    [
      book('Shaman King Omnibus 8 (Vol. 22-24)', '9781646513888'),
      book('Shaman King Omnibus 10 (Vol. 28-30)', '9781646514779'),
      book('Shaman King Omnibus 11 (Vol. 31-32)', '9781646514786'),
    ],
    ['Shaman King'],
  );
  const nine = found.find((o) => o.number === 9);
  assert.deepEqual([nine?.coversFrom, nine?.coversTo, nine?.inferred], [25, 27, true]);
  // A gap that matches neither neighbour stays unknown.
  const odd = parseOmnibuses(
    [book('Shaman King Omnibus 1 (Vol. 1-3)', '9781646512003'), book('Shaman King Omnibus 3 (Vol. 9-11)', '9781646512065')],
    ['Shaman King'],
  );
  assert.equal(odd.find((o) => o.number === 2)?.coversFrom, null);
});

test('reported: the volumes a listing says a book holds beat "N-in-1" math (Rurouni Kenshin 9, Dec 18)', async () => {
  const { parseOmnibuses } = await import('../supabase/functions/_shared/volume-parse.ts');
  const book = (title: string, subtitle: string | null, isbn13: string) => ({
    title, subtitle, isbn13, publishedDate: '2018', language: 'en', publisher: 'VIZ Media',
  });
  const books = [
    book('Rurouni Kenshin (3-in-1 Edition), Vol. 8', 'Includes vols. 22, 23 & 24', '9781421592527'),
    // One store calls the last book a 4-in-1, which would make it vols. 33-36.
    book('Rurouni Kenshin (4-in-1 Edition), Vol. 9', null, '9781421592534'),
    book('Rurouni Kenshin , Vol. 9', 'Includes Vols. 25, 26, 27 And 28', '9781421592534'),
  ];
  // Either order: the stated range wins.
  for (const listings of [books, [...books].reverse()]) {
    const nine = parseOmnibuses(listings, ['Rurouni Kenshin']).find((o) => o.number === 9);
    assert.deepEqual([nine?.coversFrom, nine?.coversTo, nine?.isbn], [25, 28, '9781421592534']);
  }
});

test('reported: Dragon Ball Z VIZBIG books are their own line inside Dragon Ball (Dec 18)', async () => {
  const { parseOmnibuses } = await import('../supabase/functions/_shared/volume-parse.ts');
  const book = (title: string, isbn13: string) => ({
    title, subtitle: null, isbn13, publishedDate: '2008', language: 'en', publisher: 'VIZ Media',
  });
  const found = parseOmnibuses(
    [
      book('Dragon Ball (VIZBIG Edition), Vol. 1', '9781421520599'),
      book('Dragon Ball (VIZBIG Edition), Vol. 2', '9781421520605'),
      book('Dragon Ball Z (VIZBIG Edition), Vol. 1', '9781421520643'),
      book('Dragon Ball Z (VIZBIG Edition), Vol. 2', '9781421520650'),
      // A VIZBIG book also sold as "3-in-1": not a book of the plain 3-in-1 line too.
      book('Dragonball 3-in-1 Edition 2', '9781421520605'),
      book('Dragon Ball (3-in-1 Edition), Vol. 1', '9781421555645'),
    ],
    ['Dragon Ball', 'Dragon Ball Z', 'Dragonball'],
  );
  assert.deepEqual(found.map((o) => [o.line, o.number, o.isbn, o.coversFrom]), [
    ['omnibus', 1, '9781421555645', 1],
    ['named:VIZBIG Edition', 1, '9781421520599', 1],
    ['named:VIZBIG Edition', 2, '9781421520605', 4],
    ['named:Dragon Ball Z VIZBIG Edition', 1, '9781421520643', null],
    ['named:Dragon Ball Z VIZBIG Edition', 2, '9781421520650', null],
  ]);
  // The same books listed under two of the series' names stay one line.
  const same = parseOmnibuses(
    [book('Rurouni Kenshin (VIZBIG Edition), Vol. 1', '9781421520735'), book('Rurouni Kenshin Meiji Swordsman Romantic Story (VIZBIG Edition), Vol. 1', '9781421520735')],
    ['Rurouni Kenshin', 'Rurouni Kenshin Meiji Swordsman Romantic Story'],
  );
  assert.deepEqual(same.map((o) => [o.line, o.number]), [['named:VIZBIG Edition', 1]]);
});

test('reported: a book that includes several volumes is not a single (Rurouni Kenshin 9, Dec 18)', async () => {
  const { parseVolumes } = await import('../supabase/functions/_shared/volume-parse.ts');
  const listing = { title: 'Rurouni Kenshin , Vol. 9', subtitle: 'Includes Vols. 25, 26, 27 And 28', isbn13: '9781421592534', publishedDate: '2018', language: 'en' };
  assert.deepEqual(parseVolumes([listing], ['Rurouni Kenshin']), []);
});

// Every kind of collected book (Dec 18): the one-by-one search and Needs attention only knew
// the plain omnibus line, so a Deluxe, Collector's or VIZBIG book the series-wide search missed
// was never looked for again.
test('reported: missing books of any collected line are found and searched (Blade of the Immortal Deluxe, Dec 2026)', async () => {
  const { lineGaps } = await import('../supabase/functions/_shared/volume-parse.ts');
  const { fillCollectedBooks } = await import('../supabase/functions/_shared/volume-lookup.ts');
  const { healthProblems } = await import('../supabase/functions/_shared/health.ts');
  const book = (id: string, number: number, edition: string, isbn: string | null, from: number | null, to: number | null) => ({
    id, number, edition, isbn, release_date: null, covers_from: from, covers_to: to, source: 'imported',
  });
  // Deluxe 1-4, 6, 7 and 10 known; 6 holds four singles, so the line isn't a regular 3-in-1.
  const rows = [
    ...Array.from({ length: 31 }, (_, i) => book(`s${i + 1}`, i + 1, 'standard', `97815697${String(i).padStart(5, '0')}`, null, null)),
    book('d1', 1, 'deluxe', '9781506701981', 1, 3),
    book('d2', 2, 'deluxe', '9781506702292', 4, 6),
    book('d3', 3, 'deluxe', '9781506703084', 7, 9),
    book('d4', 4, 'deluxe', '9781506703909', 10, 12),
    book('d6', 6, 'deluxe', '9781506705491', 16, 19),
    book('d7', 7, 'deluxe', '9781506705507', 20, 22),
    book('d10', 10, 'deluxe', '9781506705538', 29, 31),
    // A lone collector's printing and a special edition aren't numbered runs.
    book('c3', 3, 'collector', '9781111111111', null, null),
    book('x2', 2, 'special', '9782222222222', null, null),
  ];
  assert.deepEqual(
    lineGaps(rows, '2026-12-18').map((g) => [g.edition, g.number, g.hasRow]),
    [
      ['deluxe', 5, false],
      ['deluxe', 8, false],
      ['deluxe', 9, false],
    ],
  );
  assert.ok(
    healthProblems({ volumes: rows.map((r) => ({ ...r, cover_path: 'x' })), today: '2026-12-18' }).includes(
      'Missing Deluxe Edition books for Deluxe Edition 5, 8–9',
    ),
  );

  const inserts: Record<string, unknown>[] = [];
  const db = {
    from: () => ({
      select: () => ({ eq: async () => ({ data: rows, error: null }) }),
      insert: async (row: Record<string, unknown>) => (inserts.push(row), { error: null }),
    }),
  };
  const searched: string[] = [];
  const realFetch = globalThis.fetch;
  globalThis.fetch = (async (input: string | URL) => {
    const url = new URL(String(input));
    if (url.hostname === 'images.penguinrandomhouse.com') return printCover();
    const q = url.searchParams.get('q') ?? '';
    searched.push(q);
    const docs =
      q === 'Blade of the Immortal Deluxe Edition 5'
        ? [{ title: 'Blade of the Immortal Deluxe Edition 5', language: ['eng'], isbn: ['9781506704555'] }]
        : [];
    return new Response(JSON.stringify(url.hostname === 'openlibrary.org' ? { docs } : { totalItems: 0, items: [] }));
  }) as typeof fetch;
  try {
    const n = await fillCollectedBooks(db as never, 's', ['Blade of the Immortal'], '', false);
    assert.equal(n, 1);
    // Not a regular line, and the listing doesn't say which volumes it holds: no range guessed.
    assert.deepEqual(inserts, [
      { series_id: 's', number: 5, edition: 'deluxe', source: 'imported', isbn: '9781506704555' },
    ]);
  } finally {
    globalThis.fetch = realFetch;
  }
});

// Initial D (Dec 18): Wikipedia gives 34-48 a plain date whose footnote cites comiXology, with
// no ISBN. Footnotes were stripped before the digital check, so each became an empty single.
test('reported: a release date whose footnote cites a digital store is digital only (Initial D 34-48)', async () => {
  const { wikiSections } = await import('../supabase/functions/_shared/volume-parse.ts');
  const ref = (url: string, title: string) => `<ref name="r">{{cite web|url=${url}|title=${title}}}</ref>`;
  const row = (n: number, rel: string, isbn = '') =>
    `{{Graphic novel list\n | VolumeNumber = ${n}\n | OriginalRelDate = 2002\n | LicensedRelDate = ${rel}\n | LicensedISBN = ${isbn}\n}}`;
  const text = `== Volumes ==\n{{Graphic novel list/header}}\n${[
    row(33, `January 13, 2009${ref('http://www.tokyopop.com/product/1040/InitialD/33', 'Tokyopop - Initial D, Vol. 33')}`, '978-1-4278-0772-4'),
    row(34, `April 17, 2019${ref('https://www.comixology.com/Initial-D-Vol-34/digital-comic/767909', 'Initial D (comiXology Originals) Vol. 34')}`),
    // A print ISBN wins, whatever the footnote cites.
    row(35, `April 17, 2019${ref('https://www.comixology.com/x', 'Vol. 35')}`, '978-1-4278-0773-1'),
    // A footnote that names no digital store changes nothing.
    row(36, `May 1, 2019${ref('https://example.com/news', 'Volume 36 out now')}`),
  ].join('\n')}\n{{Graphic novel list/footer}}`;
  assert.deepEqual(wikiSections(text).flatMap((s) => s.volumes.map((v) => v.number)), [33, 35, 36]);
  // Remembered as ebook-only, so a store's ebook listing for it is left out too.
  const { wikiEditions } = await import('../supabase/functions/_shared/volume-parse.ts');
  assert.deepEqual(wikiEditions(text, ['Initial D']).digital, [34]);
});

// Series stuck at vol. 1 (Dec 18): with no listing naming a volume, the oldest one titled with
// the series' name was taken for vol. 1, so GIRL FRIENDS got a 1986 book (the manga began in
// 2006) and Kurozakuro an unnumbered VIZ book that could be any of its seven.
test('reported: no volume is guessed from unnumbered listings of a multi-volume series, nor from a book older than it (Dec 2026)', async () => {
  const { findEnglishVolumes } = await import('../supabase/functions/_shared/volume-lookup.ts');
  const realFetch = globalThis.fetch;
  let docs: Record<string, unknown>[] = [];
  globalThis.fetch = (async (input: string | URL | Request) => {
    const url = new URL(String(input));
    if (url.hostname === 'openlibrary.org') return Response.json({ docs });
    return Response.json({});
  }) as typeof fetch;
  const series = (name: string) => ({ title_english: name, title_display: name, title_romaji: null, publisher_en: 'VIZ Media' });
  const find = async (name: string, options: Record<string, unknown>) =>
    (await findEnglishVolumes(series(name) as never, [], { google: false, printCheck: false, ...options })).volumes.map(
      (v) => [v.number, v.isbn],
    );
  try {
    docs = [
      { title: 'Kurozakuro', isbn: ['9781421536644'], language: ['eng'], publish_date: ['2011'] },
      { title: 'Kuro zakuro', isbn: ['9781421536590'], language: ['eng'], publish_date: ['2010'] },
    ];
    assert.deepEqual(await find('Kurozakuro', { multiVolume: true }), []);
    // A one-book series is still found under its name alone.
    assert.deepEqual(await find('Kurozakuro', {}), [[1, '9781421536590']]);
    // A book published before the series began is another book with the same name.
    docs = [
      { title: 'Girl Friends', isbn: ['9780517446089'], language: ['eng'], publish_date: ['1986'] },
      { title: 'Girl Friends, Vol. 1', isbn: ['9781934496657'], language: ['eng'], publish_date: ['2008'] },
    ];
    assert.deepEqual(await find('Girl Friends', { startYear: 1990 }), [[1, '9781934496657']]);
    docs = [{ title: 'Girl Friends', isbn: ['9780517446089'], language: ['eng'], publish_date: ['1986'] }];
    assert.deepEqual(await find('Girl Friends', { startYear: 2006 }), []);
  } finally {
    globalThis.fetch = realFetch;
  }
});

// Fairy Tail Side Stories (Dec 18): AniList has an entry per book (Twin Dragons of Saber Tooth,
// Rhodonite, Lightning Gods), so search listed three series for Kodansha's one.
test('reported: a series AniList splits into an entry per book shows as one result (Fairy Tail Side Stories)', async () => {
  const { oneSeriesResults, mainAniListId } = await import('../supabase/functions/_shared/catalog-search.ts');
  const entry = (id: number, english: string, romaji: string) => ({ id, title: { english, romaji, native: null }, synonyms: [] });
  const results = oneSeriesResults([
    entry(30598, 'Fairy Tail', 'FAIRY TAIL'),
    entry(87306, 'Fairy Tail: Lightning Gods', 'FAIRY TAIL Gaiden: Raigo Issen'),
    entry(86649, 'Fairy Tail: Rhodonite', 'FAIRY TAIL Gaiden: Road Knight'),
    entry(86437, 'Fairy Tail: Twin Dragons of Saber Tooth', 'FAIRY TAIL Gaiden: Kengami no Souryuu'),
  ]);
  assert.deepEqual(
    results.map((r) => [r.id, r.title.english]),
    [
      [30598, 'Fairy Tail'],
      [86649, 'Fairy Tail Side Stories'],
    ],
  );
  // Each book's name still finds it.
  assert.ok(results[1].synonyms?.includes('Fairy Tail: Rhodonite'));
  assert.ok(results[1].synonyms?.includes('Fairy Tail: Twin Dragons of Saber Tooth'));
  assert.equal(mainAniListId(87306), 86649);
  assert.equal(mainAniListId(30598), 30598);
});

// Digital only (Dec 21): the app tracks printed books only. Kodansha's digital imprint ISBNs
// (DAYS, Yozakura Quartet 6-26, Nodame Cantabile 17-25) are never taken from any source, a
// Wikipedia note saying a list's ISBNs are the digital release's (Perfect World) keeps the
// volume but not that ISBN, digital-only publishers don't count on MangaUpdates, and a collected
// book that only came out as an ebook (Negima! Omnibus 10-12) is never reported missing.
test('reported: digital-only books are never listed or warned about (Dec 2026)', async () => {
  const { isDigitalIsbn, openLibraryListings, wikiEditions, printedPublisher, lineGaps } = await import(
    '../supabase/functions/_shared/volume-parse.ts'
  );
  const { englishVolumes } = await import('../supabase/functions/_shared/mangaupdates.ts');
  const { healthProblems } = await import('../supabase/functions/_shared/health.ts');

  for (const isbn of ['9781682336847', '978-1-64212-008-0', '9781646590001']) assert.equal(isDigitalIsbn(isbn), true);
  for (const isbn of ['9781646516544', '9781632364999', '9798888778470', null]) assert.equal(isDigitalIsbn(isbn), false);

  // Open Library: an ebook-only record is dropped; a record with both keeps the print ISBN.
  const listings = openLibraryListings([
    { title: 'Days 1', language: ['eng'], isbn: ['9781682336847'] },
    { title: 'Blue Lock 1', language: ['eng'], isbn: ['9781646590018', '9781646516544'] },
  ] as never);
  assert.deepEqual(
    listings.map((l) => [l.title, l.isbn13]),
    [['Blue Lock 1', '9781646516544']],
  );

  // Perfect World: the note says the dates and ISBNs are the digital release's.
  const row = (n: number, note: string, isbn: string) =>
    `{{Graphic novel list\n|VolumeNumber = ${n}\n|LicensedRelDate = May 15, 2018<ref>{{cite web|url=https://kodansha.us/volume/perfect-world-${n}/}}</ref>${note}\n|LicensedISBN = ${isbn}\n}}\n`;
  const text =
    '==Volume list==\n' +
    row(1, '{{efn|name=digital|English release dates and ISBN numbers represent the digital release}}', '978-1-64-212190-2') +
    row(2, '{{efn|name=digital}}', '978-1-64-212238-1') +
    row(3, '', '978-1-64651-111-1');
  const { volumes, digital } = wikiEditions(text, ['Perfect World']);
  assert.deepEqual(
    volumes.map((v) => [v.number, v.isbn, v.releaseDate]),
    [
      [1, null, null],
      [2, null, null],
      [3, '9781646511111', '2018-05-15'],
    ],
  );
  assert.deepEqual(digital, []);

  // MangaUpdates: a digital-only publisher's count doesn't count, even with no "Digital" note.
  assert.equal(printedPublisher({ publisher_name: 'Comikey', notes: '40 Volumes' }), false);
  // Azuki also has its books printed, through partner publishers: not digital only.
  assert.equal(printedPublisher({ publisher_name: 'Azuki', notes: '6 Volumes' }), true);
  assert.equal(printedPublisher({ publisher_name: 'Yen Press', notes: 'Print & Digital' }), true);
  assert.equal(
    englishVolumes({
      publishers: [
        { publisher_name: 'Kodansha USA', type: 'English', notes: '12 Volumes' },
        { publisher_name: 'Comikey', type: 'English', notes: '40 Volumes' },
      ],
    }),
    12,
  );

  // Negima!: 3-in-1 omnibuses printed up to 9, 10-12 only as ebooks.
  const vol = (edition: string, number: number, isbn: string | null, from?: number) => ({
    number,
    edition,
    isbn,
    source: 'imported',
    release_date: '2015-01-01',
    cover_path: 'x',
    cover_checked_at: null,
    covers_from: from ?? null,
    covers_to: from ? from + 2 : null,
  });
  const volumes2 = [
    ...Array.from({ length: 36 }, (_, i) => vol('standard', i + 1, `97816123${String(i).padStart(5, '0')}`)),
    ...Array.from({ length: 9 }, (_, i) => vol('omnibus', i + 1, `97816124${String(i).padStart(5, '0')}`, i * 3 + 1)),
  ];
  assert.deepEqual(
    lineGaps(volumes2, '2026-12-21').map((g) => g.number),
    [10, 11, 12],
  );
  const digitalOnly = ['omnibus:10', 'omnibus:11', 'omnibus:12'];
  assert.deepEqual(lineGaps(volumes2, '2026-12-21', digitalOnly), []);
  // Health goes only by books that exist or are announced, so 10-12 aren't warned about anyway.
  assert.deepEqual(healthProblems({ volumes: volumes2, today: '2026-12-21' }), []);
  assert.deepEqual(healthProblems({ volumes: volumes2, today: '2026-12-21', digitalOnly }), []);
  // A line that ended (Fairy Tail's omnibus stopped at 3): nothing past it is missing.
  assert.deepEqual(lineGaps(volumes2, '2026-12-21', [], ['omnibus:9']), []);
  assert.deepEqual(
    lineGaps(volumes2, '2026-12-21', [], ['omnibus:11']).map((g) => g.number),
    [10, 11],
  );
  assert.deepEqual(healthProblems({ volumes: volumes2, today: '2026-12-21', lineEnds: ['omnibus:9'] }), []);
});

// New series arrived with no books because Open Library files them under a slightly different name.
test('books listed without the leading "The" or the English subtitle are found (Dec 2026)', async () => {
  const { findEnglishVolumes } = await import('../supabase/functions/_shared/volume-lookup.ts');
  const { shortNames } = await import('../supabase/functions/_shared/volume-parse.ts');
  const realFetch = globalThis.fetch;
  const doc = (title: string, isbn: string, publisher: string) => ({ title, isbn: [isbn], language: ['eng'], publisher: [publisher] });
  let answers: Record<string, Record<string, unknown>[]> = {};
  globalThis.fetch = (async (input: string | URL | Request) => {
    const url = new URL(String(input));
    if (url.hostname === 'openlibrary.org') return Response.json({ docs: answers[url.searchParams.get('q') ?? ''] ?? [] });
    return Response.json({});
  }) as typeof fetch;
  const find = async (name: string, options: Record<string, unknown> = {}) =>
    (
      await findEnglishVolumes({ title_english: name, title_display: name, title_romaji: null } as never, [], {
        google: false,
        printCheck: false,
        multiVolume: true,
        ...options,
      })
    ).volumes
      .filter((v) => v.isbn)
      .map((v) => [v.number, v.isbn]);
  try {
    answers = { 'Great Jahy Will Not Be Defeated!': [doc('Great Jahy Will Not Be Defeated! 03', '9781646090785', 'Square Enix')] };
    assert.deepEqual(await find('The Great Jahy Will Not Be Defeated!'), [[3, '9781646090785']]);
    // Another publisher's book with the shorter name isn't taken.
    answers = { Shadowman: [doc('Shadowman, Volume 1', '9781682152393', 'Valiant Entertainment')] };
    assert.deepEqual(await find('The Shadowman', { publishers: ['JManga'] }), []);

    const higehiro = 'Higehiro: After Being Rejected, I Shaved and Took In a High School Runaway';
    answers = {
      Higehiro: [
        doc('Higehiro Volume 1', '9781642731446', 'One Peace Books'),
        doc('Higehiro Volume 2', '9781642731453', 'Some Novel House'),
      ],
    };
    // Only from a publisher that fits, and only when the sync found the short name free.
    assert.deepEqual(await find(higehiro, { shortNames: ['Higehiro'], publishers: ['One Peace Books'] }), [[1, '9781642731446']]);
    assert.deepEqual(await find(higehiro), []);
  } finally {
    globalThis.fetch = realFetch;
  }
  assert.deepEqual(shortNames(['Higehiro: After Being Rejected', 'Hige o Soru (Manga)']), ['Higehiro']);
  // The other name has the subtitle too: the part before it is the series it comes from.
  assert.deepEqual(shortNames(['Solo Leveling: Ragnarok', 'Na Honjaman Level Up: Ragnarok']), []);
});

test('Google Books is asked once, only when no other source has a book, and its limit is no outage (Dec 2026)', async () => {
  const { findEnglishVolumes } = await import('../supabase/functions/_shared/volume-lookup.ts');
  const realFetch = globalThis.fetch;
  let asked = 0;
  let library: Record<string, unknown>[] = [];
  let limit = false;
  const book = (title: string, isbn: string, publisher: string) => ({
    volumeInfo: { title, publisher, language: 'en', industryIdentifiers: [{ type: 'ISBN_13', identifier: isbn }] },
  });
  globalThis.fetch = (async (input: string | URL | Request) => {
    const url = new URL(String(input));
    if (url.hostname === 'openlibrary.org') return Response.json({ docs: library });
    if (url.hostname === 'www.googleapis.com') {
      asked++;
      if (limit) return Response.json({ error: { message: 'Quota exceeded' } }, { status: 429 });
      return Response.json({
        totalItems: 2,
        items: [
          book('A Kiss with a Cat 1', '9781632360001', 'Kodansha USA'),
          book('A Kiss with a Cat 2', '9781632360002', 'Some Novel House'),
        ],
      });
    }
    return Response.json({});
  }) as typeof fetch;
  const name = 'A Kiss with a Cat';
  const find = () =>
    findEnglishVolumes({ title_english: name, title_display: name, title_romaji: null } as never, [], {
      google: false,
      googleIfEmpty: 'key',
      printCheck: false,
      multiVolume: true,
    });
  try {
    assert.deepEqual((await find()).volumes.map((v) => [v.number, v.isbn]), [[1, '9781632360001']]);
    assert.equal(asked, 1);
    library = [{ title: 'A Kiss with a Cat 1', isbn: ['9781632360001'], language: ['eng'], publisher: ['Kodansha USA'] }];
    assert.equal((await find()).volumes.length, 1);
    assert.equal(asked, 1);
    library = [];
    limit = true;
    const out = await find();
    assert.deepEqual([out.volumes.length, out.problems], [0, []]);
  } finally {
    globalThis.fetch = realFetch;
  }
});
