// The check every ISBN passes before it is saved: is it this volume of this series? The wrong books
// here were all in the catalogue on Dec 29, 2026.
import assert from 'node:assert/strict';
import { test } from 'node:test';

import { bookIdentity, seriesIdentity, settleByNeighbours } from '../supabase/functions/_shared/book-identity.ts';
import { aniListCreators, type Creators } from '../supabase/functions/_shared/creators.ts';
import { isbnGate, isbnRecords, novelOrManga } from '../supabase/functions/_shared/isbn-gate.ts';
import { identityDoubt } from '../supabase/functions/_shared/isbndb.ts';

const by = (story: string, art = story, extra: Partial<Creators> = {}): Creators => ({
  ...aniListCreators({
    id: 1,
    staff: {
      edges: [
        { role: 'Story', node: { name: { full: story } } },
        { role: 'Art', node: { name: { full: art } } },
      ],
    },
  }),
  ...extra,
});
const check = (
  series: { names: string[]; creators: Creators | null; publishers?: string[] },
  number: number,
  title: string,
  authors: string[],
  publisher = '',
  isbn = '9780000000002',
  edition = 'standard',
) => {
  const id = seriesIdentity([series.names[0]], series.names.slice(1), series.creators, series.publishers ?? []);
  const r = bookIdentity({ title, authors, publisher, isbn }, { edition, number }, id);
  return r.why ? `${r.verdict}: ${r.why}` : r.verdict;
};

test('a book of the same name by someone else is refused', () => {
  const corpse = { names: ['Living Corpse'], creators: by('Hino'), publishers: ['Dark Horse'] };
  assert.equal(check(corpse, 1, 'The Living Corpse', ['Leo Tolstoy'], 'Kessinger'), 'refused: another book');
  const potion = { names: ['Love Potion'], creators: by('Yoshihara'), publishers: ['June'] };
  assert.equal(check(potion, 1, 'Love Potion', ['Sandra Hill'], 'HarperCollins'), 'refused: another book');
  // Another manga of the name, by neither its author nor its publisher.
  const bastard = { names: ['Bastard'], creators: by('Kim', 'Hwang'), publishers: ['Seven Seas'] };
  assert.equal(check(bastard, 5, 'Bastard!!, Vol. 5', ['Kazushi Hagiwara'], 'VIZ Media LLC'), 'refused: another book');
  assert.equal(check(bastard, 5, 'Bastard, Vol. 5', ['Carnby Kim', 'Youngchan Hwang'], 'Seven Seas'), 'confirmed');
});

test("the parent series' books are refused, whatever other names were saved", () => {
  const g = { names: ['GANTZ:G', 'Gantz', 'Gantz G'], creators: by('Oku', 'Iizuka', { parents: ['Gantz'] }), publishers: ['Dark Horse'] };
  assert.equal(check(g, 4, 'Gantz, Vol. 4', ['Hiroya Oku'], 'Dark Horse'), "refused: another series' book");
  assert.equal(check(g, 2, 'Gantz G Volume 2', ['Hiroya Oku', 'Keita Iizuka'], 'Dark Horse'), 'confirmed');
});

test('a light novel is refused, and the manga of the same name is not', () => {
  const s = { names: ['Strike the Blood'], creators: by('Mikumo', 'Tate', { novel: true }), publishers: ['Yen Press'] };
  assert.equal(check(s, 10, 'Strike the Blood, Vol. 10', ['Gakuto Mikumo'], 'Yen On'), 'refused: a novel');
  assert.equal(check(s, 10, 'Strike the Blood, Vol. 10 (light novel)', ['Gakuto Mikumo'], 'Yen Press'), 'refused: a novel');
  assert.equal(check(s, 10, 'Strike the Blood, Vol. 10 (manga)', ['Gakuto Mikumo', 'TATE'], 'Yen Press'), 'confirmed');
  // J-Novel Club prints a few manga.
  const own = { names: ['Animeta!'], creators: by('Hanamura'), publishers: ['J-Novel'] };
  assert.equal(check(own, 1, 'Animeta! Volume 1', ['Yaso Hanamura'], 'J-Novel Club'), 'confirmed');
});

test("a record that leaves out the manga's artist, or names the novel's illustrator, may be the novel's", () => {
  const creators = aniListCreators({
    id: 1,
    source: 'LIGHT_NOVEL',
    staff: {
      edges: [
        { role: 'Original Story', node: { name: { full: 'Yuu Miyazaki', last: 'Miyazaki' } } },
        { role: 'Story & Art', node: { name: { full: 'Ningen', last: null } } },
        { role: 'Character Design', node: { name: { full: 'okiura', last: null } } },
      ],
    },
  });
  const s = { names: ['The Asterisk War'], creators, publishers: ['Yen Press'] };
  const title = 'The Asterisk War, Vol. 2';
  const novel = 'unconfirmed: may be the novel';
  assert.equal(check(s, 2, title, ['Yuu Miyazaki'], 'Yen Press'), novel);
  assert.equal(check(s, 2, title, ['Yuu Miyazaki', 'okiura'], 'Yen Press LLC'), novel);
  assert.equal(check(s, 2, title, ['Yuu Miyazaki', 'Ningen', 'okiura'], 'Yen Press LLC'), novel);
  assert.equal(check(s, 2, title, [], 'Yen Press'), novel);
  assert.equal(check(s, 2, title, ['Yuu Miyazaki', 'Ningen'], 'Yen Press'), 'confirmed');
  assert.equal(check(s, 2, `${title} (manga)`, ['Yuu Miyazaki'], 'Yen Press'), 'confirmed');
  // Ize Press prints only webtoons.
  assert.equal(check(s, 2, title, ['Yuu Miyazaki'], 'Ize Press'), 'confirmed');
  assert.equal(check({ ...s, creators: { ...creators, novel: false } }, 2, title, ['Yuu Miyazaki'], 'Yen Press'), 'confirmed');
});

test('a reprint of the old novel is refused, and a bare title is held', () => {
  const s = { names: ['The Count of Monte Cristo'], creators: by('Shirakaba', 'Moriyama'), publishers: ['Seven Seas'] };
  assert.equal(check(s, 1, 'The Count of Monte Cristo, Vol. 1 (Classic Reprint)', [], '', '9781397729323'), 'refused: another book');
  assert.equal(check(s, 1, 'The Count of Monte Cristo, Vol. 1', ['Alexandre Dumas'], 'Forgotten Books'), 'refused: another book');
  const bare = 'unconfirmed: only the title is known';
  assert.equal(check(s, 1, 'The Count of Monte Cristo, Vol. 1', []), bare);
  // Neither a manga publisher's ISBN nor a title that says it's the manga is bare.
  assert.equal(check(s, 1, 'The Count of Monte Cristo, Vol. 1', [], '', '9781626920002'), 'confirmed');
  assert.equal(check(s, 1, 'The Count of Monte Cristo (Manga) Vol. 1', []), 'unconfirmed: no author or publisher given');
});

test('J-Novel Club prints novels and manga under one name', () => {
  const s = { names: ['I Shall Survive Using Potions!'], creators: by('FUNA', 'Sukima', { novel: true }), publishers: ['Kodansha'] };
  const at = (title: string, authors: string[]) => check(s, 1, title, authors, 'J-Novel Club', '9781718372306');
  assert.equal(at('I Shall Survive Using Potions (Manga) Volume 1', ['FUNA', 'Sukima']), 'confirmed');
  // The record doesn't say which it is: Google Books is asked.
  assert.equal(at('I Shall Survive Using Potions Volume 1', ['FUNA', 'Sukima']), 'unconfirmed: may be the novel');
  assert.equal(at('I Shall Survive Using Potions Volume 1', ['FUNA']), 'unconfirmed: may be the novel');
  assert.equal(at('I Shall Survive Using Potions Volume 1 (light novel)', ['FUNA']), 'refused: a novel');
});

test("a shop's set of several books is not a volume", () => {
  const s = { names: ['BLAME!'], creators: by('Nihei'), publishers: ['Vertical'] };
  const title = 'BLAME! Manga Vol 1-6 Complete Master Edition 6-Book Set by Tsutomu Nihei';
  assert.equal(check(s, 1, title, ['Tsutomu Nihei'], 'Generic', '9798897225583', 'named:Complete Master Edition'), 'refused: another book');
});

test('Google Books tells a novel from the manga', () => {
  const comics = ['Comics & Graphic Novels / East Asian Style / Manga / Fantasy'];
  assert.equal(novelOrManga({ title: 'The Asterisk War, Vol. 2 (light novel)', categories: comics }, 'standard'), 'novel');
  assert.equal(novelOrManga({ title: 'Only the Ring Finger Knows (Yaoi Novel)', categories: comics }, 'standard'), 'novel');
  assert.equal(novelOrManga({ title: 'Failure Frame (Manga) Vol. 2', pageCount: 300 }, 'standard'), 'manga');
  assert.equal(novelOrManga({ title: 'Who Killed the Hero?, Vol. 1', categories: ['Comics & Graphic Novels / Light Novel', 'Fiction / Fantasy'] }, 'standard'), 'novel');
  assert.equal(novelOrManga({ title: 'Kamikaze Girls', categories: ['Fiction / Women'] }, 'standard'), 'novel');
  assert.equal(novelOrManga({ title: 'Black Bullet, Vol. 1', categories: comics, pageCount: 190 }, 'standard'), 'manga');
  // As long as a novel, filed under manga: Seven Seas does that with its novels.
  assert.equal(novelOrManga({ title: 'Secrets of the Silent Witch, Vol. 8', categories: comics, pageCount: 260 }, 'standard'), null);
  assert.equal(novelOrManga({ title: 'Black Bullet Omnibus', categories: comics, pageCount: 560 }, 'omnibus'), 'manga');
  assert.equal(novelOrManga({ title: 'Black Bullet, Vol. 1' }, 'standard'), null);
});

test('a book that may be the novel is looked up in Google Books, and not saved when that is down', async () => {
  const real = globalThis.fetch;
  const id = seriesIdentity(['Black Bullet'], [], by('Kanzaki', 'Morinohon', { novel: true }), ['Yen Press']);
  const book = { isbn: '9780316344982', edition: 'standard', number: 4 };
  let up = false;
  let title = 'Black Bullet, Vol. 4 (light novel)';
  globalThis.fetch = (async (input: string | URL | Request) => {
    const url = new URL(String(input));
    if (url.hostname === 'openlibrary.org') {
      const b = { title: 'Black Bullet, Vol. 4', authors: [{ name: 'Shiden Kanzaki' }], publishers: ['Yen Press'] };
      return Response.json({ [`ISBN:${book.isbn}`]: url.searchParams.get('jscmd') === 'details' ? { details: b } : b });
    }
    if (!up) return new Response('', { status: 429 });
    return url.pathname.endsWith('/volumes')
      ? Response.json({ items: [{ id: 'x', volumeInfo: { industryIdentifiers: [{ identifier: book.isbn }] } }] })
      : Response.json({ volumeInfo: { title } });
  }) as typeof fetch;
  try {
    const down = isbnGate(checksTable(), 's', id, { googleKey: 'k' });
    assert.equal((await down.check([book])).size, 0);
    assert.equal(down.unchecked.size, 1);
    up = true;
    const db = checksTable();
    assert.equal((await isbnGate(db, 's', id, { googleKey: 'k' }).check([book])).get(book.isbn), 'refused');
    assert.equal(db.rows[0].checked_by, 'google books');
    title = 'Black Bullet, Vol. 4 (manga)';
    assert.equal((await isbnGate(checksTable(), 's', id, { googleKey: 'k' }).check([book])).get(book.isbn), 'confirmed');
    // Without a key it is held for a second look.
    assert.equal((await isbnGate(checksTable(), 's', id).check([book])).get(book.isbn), 'held');
  } finally {
    globalThis.fetch = real;
  }
});

test('titles and names as catalogues write them are the same book', () => {
  const ok = (names: string[], who: string, pub: string, n: number, title: string, author: string) =>
    assert.equal(check({ names, creators: by(who), publishers: [pub] }, n, title, [author], pub), 'confirmed', title);
  ok(['Trinity Seven: The Seven Magicians'], 'Saito', 'Yen Press', 18, 'Trinity Seven, Vol. 18 : The Seven Magicians', 'Kenji Saito');
  ok(['Haikyu!!'], 'Furudate', 'VIZ Media', 20, 'Haikyu!! 20: Particular', 'Haruichi Furudate');
  ok(['Monster'], 'Urasawa', 'VIZ Media', 12, "Naoki Urasawa's Monster, Vol. 12", 'Naoki Urasawa');
  ok(['Peach Girl'], 'Ueda', 'Tokyopop', 6, 'Peach Girl #6', 'Miwa Ueda');
  ok(['Eyeshield 21'], 'Inagaki', 'VIZ Media', 32, 'Eyeshield 21 32', 'Riichiro Inagaki');
  ok(['A White Rose in Bloom'], 'Nakamura', 'Seven Seas', 1, 'White Rose in Bloom Vol. 1', 'Asumiko Nakamura');
  ok(['Samurai Deeper Kyo'], 'Kamijo', 'Tokyopop', 24, 'Samurai Deeper Kyo Volume 24', 'Akimine Kamijyo');
  // A record without the number doesn't contradict the source that gave it.
  ok(['Banana Fish'], 'Yoshida', 'VIZ Media', 12, 'Banana fish.', 'Akimi Yoshida');
});

test('what nothing proves is unconfirmed, not refused', () => {
  const s = { names: ['Rainbows After Storms'], creators: by('Kobachi'), publishers: ['VIZ Media'] };
  // A distributor says nothing about the publisher; the ISBN's block does.
  assert.equal(check(s, 9, 'Rainbows After Storms, Vol. 9', [], 'Arotahi Agency', '9780473000001'), 'unconfirmed: no author or publisher given');
  assert.equal(check(s, 9, 'Rainbows After Storms, Vol. 9', [], 'Arotahi Agency', '9781974750001'), 'confirmed');
  assert.equal(check(s, 9, 'Rainbows After Storms, Vol. 9', ['A Translator'], 'VIZ Media'), 'unconfirmed: another author');
  assert.equal(check(s, 9, 'Rainbows After Storms, Vol. 8', ['Luka Kobachi'], 'VIZ Media'), 'unconfirmed: another volume number');
  // Nothing known about the series: no reason to refuse a book either.
  assert.equal(check({ names: ['Model'], creators: null }, 1, 'Model 1', ['So-Young Lee'], 'Small Press'), 'unconfirmed: no author or publisher given');
});

test("a series' confirmed books settle the ones around them, and another series' never do", () => {
  const book = (isbn: string, verdict: 'confirmed' | 'unconfirmed', why?: 'another author' | 'another title') => ({
    isbn,
    identity: { verdict, why },
  });
  const verdicts = (b: ReturnType<typeof book>[]) => settleByNeighbours(b).map((x) => x.identity.verdict);
  const two = [book('9781974750001', 'confirmed'), book('9781974750018', 'confirmed')];
  assert.deepEqual(verdicts([...two, book('9781974750025', 'unconfirmed', 'another author')]).at(-1), 'confirmed');
  assert.deepEqual(verdicts([...two, book('9781974750025', 'unconfirmed', 'another title')]).at(-1), 'unconfirmed');
  assert.deepEqual(verdicts([...two, book('9781421500025', 'unconfirmed', 'another author')]).at(-1), 'unconfirmed');
  // Loveless: every book by the other Loveless's author.
  assert.deepEqual(verdicts([1, 2, 3].map((n) => book(`978142150002${n}`, 'unconfirmed', 'another author'))), ['unconfirmed', 'unconfirmed', 'unconfirmed']);
});

/** isbn_checks alone. */
function checksTable(rows: Record<string, unknown>[] = []) {
  return {
    rows,
    from: () => ({
      select: () => ({ eq: async () => ({ data: rows }) }),
      upsert: async (more: Record<string, unknown>[]) => {
        for (const m of more) {
          const i = rows.findIndex((r) => r.isbn === m.isbn);
          if (i < 0) rows.push(m);
          else rows[i] = m;
        }
        return { error: null };
      },
    }),
  };
}

test('the check reads the ISBN\'s own record, remembers it, and lets nothing through in an outage', async () => {
  const real = globalThis.fetch;
  const id = seriesIdentity(['Gente'], [], by('Ono'), ['VIZ Media']);
  const good = { isbn: '9781421532547', edition: 'standard', number: 1 };
  const bad = { isbn: '9780131944138', edition: 'standard', number: 2 };
  let asked = 0;
  let up = false;
  globalThis.fetch = (async (input: string | URL | Request) => {
    asked++;
    if (!up) return new Response('', { status: 503 });
    const view = new URL(String(input)).searchParams.get('jscmd');
    const book = (title: string, author: string, publisher: string) => {
      const b = { title, authors: [{ name: author }], publishers: [publisher] };
      return view === 'details' ? { details: b } : b;
    };
    return Response.json({
      [`ISBN:${good.isbn}`]: book('Gente, Vol. 1', 'Natsume Ono', 'VIZ Media'),
      [`ISBN:${bad.isbn}`]: book('Gente', 'Maria Jose de la Fuente', 'Prentice Hall'),
    });
  }) as typeof fetch;
  try {
    const db = checksTable();
    const down = isbnGate(db, 's', id);
    assert.deepEqual([...(await down.check([good, bad]))], []);
    assert.equal(down.unchecked.size, 2);
    assert.equal(db.rows.length, 0);
    up = true;
    assert.deepEqual([...(await isbnGate(db, 's', id).check([good, bad]))], [
      [good.isbn, 'confirmed'],
      [bad.isbn, 'refused'],
    ]);
    assert.equal(db.rows.find((r) => r.isbn === bad.isbn)?.book, 'Gente | Maria Jose de la Fuente | Prentice Hall');
    const before = asked;
    assert.equal((await isbnGate(db, 's', id).check([bad])).get(bad.isbn), 'refused');
    assert.equal(asked, before, 'asked again about a book already checked');
    // Something speaks against it: held back, not saved as unconfirmed.
    db.rows.find((r) => r.isbn === bad.isbn)!.verdict = 'unconfirmed';
    db.rows.find((r) => r.isbn === bad.isbn)!.why = 'another author';
    assert.equal((await isbnGate(db, 's', id).check([bad])).get(bad.isbn), 'held');
    // A person's word stands.
    db.rows.find((r) => r.isbn === bad.isbn)!.checked_by = 'person';
    db.rows.find((r) => r.isbn === bad.isbn)!.verdict = 'confirmed';
    assert.equal((await isbnGate(db, 's', id).check([bad])).get(bad.isbn), 'confirmed');
  } finally {
    globalThis.fetch = real;
  }
});

test("a book that names a related series after its number is that series'", () => {
  const alita = seriesIdentity(
    ['Battle Angel Alita'],
    ['GUNNM'],
    by('Kishiro', 'Kishiro', {
      spinOffs: ['Battle Angel Alita: Last Order', 'Battle Angel Alita: Holy Night & Other Stories'],
      lengths: { 'Battle Angel Alita: Last Order': 19 },
    }),
    ['VIZ Media'],
  );
  const ask = (title: string, number: number, subtitle?: string) =>
    bookIdentity(
      { title, subtitle, authors: ['Yukito Kishiro'], publisher: 'Viz Media', isbn: '9781421529189' },
      { edition: 'standard', number },
      alita,
    ).verdict;
  assert.equal(ask('Battle Angel Alita 11: Last Order', 11), 'unconfirmed');
  assert.equal(ask('Battle Angel Alita, Vol. 12', 12, 'last order : Angel redux'), 'unconfirmed');
  assert.equal(ask('Battle Angel Alita, Vol. 3', 3, 'Killing Angel'), 'confirmed');
  // The main series' last volumes, which carry its one-volume sequel's name.
  const masamune = seriesIdentity(
    ["Masamune-kun's Revenge"],
    [],
    by('Takeoka', 'Tiv', {
      spinOffs: ["Masamune-kun's Revenge: After School"],
      lengths: { "Masamune-kun's Revenge: After School": 1 },
    }),
    ['Seven Seas'],
  );
  const last = { title: "Masamune-kun's Revenge Vol. 11 - After School", authors: ['Takeoka Hazuki', 'Tiv'], publisher: 'Seven Seas', isbn: '9781645054931' };
  assert.equal(bookIdentity(last, { edition: 'standard', number: 11 }, masamune).verdict, 'confirmed');
});

test("a number in the subtitle is the book's number", () => {
  const pokemon = seriesIdentity(
    ['Pokémon Adventures'],
    [],
    by('Kusaka', 'Yamamoto', { spinOffs: ['Pokémon Adventures: Black & White'] }),
    ['VIZ Media'],
  );
  const book = { title: 'Pokémon Adventures', subtitle: 'Black & White, Vol. 2', authors: ['Hidenori Kusaka'], publisher: 'VIZ Media', isbn: '9781421558998' };
  assert.equal(bookIdentity(book, { edition: 'standard', number: 44 }, pokemon).verdict, 'unconfirmed');
  assert.equal(bookIdentity(book, { edition: 'standard', number: 2 }, pokemon).verdict, 'unconfirmed');
  const splatoon = seriesIdentity(['Splatoon'], [], by('Hinodeya'), ['VIZ Media']);
  const five = { title: 'Splatoon 3', subtitle: 'Splatlands, Vol. 5', authors: ['Sankichi Hinodeya'], publisher: 'VIZ Media', isbn: '9781974749249' };
  assert.equal(bookIdentity(five, { edition: 'standard', number: 3 }, splatoon).verdict, 'unconfirmed');
});

test("a second opinion that leaves the number out doesn't answer a record that gives another", () => {
  const s = { names: ['Yu-Gi-Oh!', 'Yu-Gi-Oh! Duelist'], parents: [], spinOffs: [], creators: by('Takahashi'), publishers: ['VIZ Media'] };
  const nine = { edition: 'standard', number: 9 };
  const book = (title: string) => ({ title, authors: ['Kazuki Takahashi'], publisher: 'VIZ Media LLC', isbn: '9781591167167' });
  const first = bookIdentity(book('Yu-Gi-Oh! Duelist, Vol. 2'), nine, s);
  assert.equal(first.why, 'another volume number');
  assert.equal(bookIdentity(book('Yu-Gi-Oh! Duelist'), nine, s, first.why).verdict, 'unconfirmed');
  assert.equal(bookIdentity(book('Yu-Gi-Oh!, Vol. 9'), nine, s, first.why).verdict, 'confirmed');
  assert.equal(bookIdentity(book('Yu-Gi-Oh!'), nine, s, 'another author').verdict, 'confirmed');
});

test("a record of the ebook doesn't pass for the printed book", async () => {
  const mari = seriesIdentity(['Inside Mari'], [], by('Shuzo Oshimi'), ['Denpa']);
  const book = { title: 'Inside Mari 8', authors: ['Shuzo Oshimi'], publisher: 'DENPA', isbn: '9781634429153' };
  const volume = { edition: 'standard', number: 8 };
  assert.deepEqual(bookIdentity(book, volume, mari), { verdict: 'confirmed' });
  assert.deepEqual(bookIdentity({ ...book, ebook: true }, volume, mari), { verdict: 'unconfirmed', why: 'an ebook' });
  // A second source that doesn't say so doesn't answer it.
  assert.deepEqual(bookIdentity(book, volume, mari, 'an ebook'), { verdict: 'unconfirmed', why: 'an ebook' });
  assert.equal(identityDoubt({ ...book, ebook: true }, volume, mari), 'ebook');

  const real = globalThis.fetch;
  globalThis.fetch = (async (url: string) => {
    const row = (format: string) => ({ title: 'Inside Mari 8', details: { title: 'Inside Mari 8', physical_format: format } });
    return new Response(JSON.stringify(String(url).includes('openlibrary') ? { 'ISBN:1': row('eBook'), 'ISBN:2': row('Paperback') } : {}));
  }) as typeof fetch;
  try {
    const records = await isbnRecords(['1', '2']);
    assert.equal(records.get('1')?.ebook, true);
    assert.equal(records.get('2')?.ebook, undefined);
  } finally {
    globalThis.fetch = real;
  }
});
