// Whether a book is the series' own, and not another one with the same name. Every source is
// searched by title, and a title alone doesn't tell: on Dec 29, 2026 about 500 of 21,640 saved ISBNs
// were another book's (a Tolstoy play under Living Corpse, all of Gantz under GANTZ:G). So before an
// ISBN is saved, whichever source gave it, who made the book has to fit as well.

import { nameWords, type Creators, type Person } from './creators.ts';
import {
  editionFilter,
  isRebindIsbn,
  matchKey,
  notMangaBook,
  parseOmnibuses,
  parseVolumes,
  publisherGroup,
  singleVolume,
  splitVolume,
  wantedKeys,
} from './volume-parse.ts';

/** Raised when the rules change, so that books checked under older ones are checked again. */
export const IDENTITY_RULES = 2;

/** What a source says about one book. */
export type BookFacts = {
  title: string;
  subtitle?: string | null;
  authors?: readonly string[];
  publisher?: string | null;
  subjects?: readonly string[];
  isbn?: string | null;
  /** The record says it's the ebook: its number isn't the printed book's. */
  ebook?: boolean;
};

export type SeriesIdentity = {
  /** The names its books go by (see identityNames). */
  names: string[];
  /** Names of the series it comes from, which its own books don't carry. */
  parents: string[];
  /** Names of series that come from it. */
  spinOffs: string[];
  /** How many volumes those related series have, by name, where it's known. */
  lengths?: Record<string, number>;
  creators: Creators | null;
  /** Its own English publishers. */
  publishers: readonly string[];
};

export type Reason =
  // Refused: another book.
  | 'a novel'
  | "another series' book"
  | 'another book'
  // Unconfirmed: nothing proves it either way.
  | 'no record of the book'
  | 'another title'
  | 'another volume number'
  | 'no volume number given'
  | 'another author'
  | 'another publisher'
  | 'no author or publisher given'
  | 'only the title is known'
  | 'may be the novel'
  | 'an ebook';
/** Unconfirmed because something about the book speaks against it, not just for lack of proof. */
export const SPEAKS_AGAINST: ReadonlySet<Reason> = new Set<Reason>([
  'another title',
  'another volume number',
  'another author',
  'another publisher',
  'only the title is known',
  'may be the novel',
  'an ebook',
]);
export type Identity = { verdict: 'confirmed' | 'unconfirmed' | 'refused'; why?: Reason };

const NOVEL_TITLE = /\b(?:light )?novel\b/i;
/** Publishers of light novels only, beside the imprints notMangaBook knows. */
const NOVEL_HOUSE = /^cross infinite world\b/i;
/** J-Novel Club prints light novels and the manga made from them, under one name. */
const BOTH_KINDS = /^j-novel (?:club|heart)\b/i;
/** Imprints that print only comics, by name or by their ISBNs: Ize Press' webtoons are as long as novels. */
const COMICS_ONLY = /^ize press\b/i;
const COMICS_ONLY_ISBN = /^9798400/;
/** Print-on-demand copies of old books: Forgotten Books adds the words to every title. */
const REPRINT = /\(classic reprint\)/i;
const REPRINTER = /^forgotten books\b/i;
/** Several books a shop wrapped up and sells as one: "BLAME! 6-Book Set", published by "Generic". */
const BUNDLE = /\b\d+[- ]books? (?:set|bundle|collection)\b|\b(?:set|bundle|collection) of \d+ books\b/i;
const COMIC = /\bmanga\b|\bmanhwa\b|\bmanhua\b|\bcomics?\b|\bgraphic novels?\b/i;

/** Companies that only bring a publisher's books to a country, a library or a shop: they say nothing about who published one. */
const DISTRIBUTOR =
  /\barotahi\b|\baotearoa\b|\bnew zealand\b|\bNZ\b|\bdistribut|^unknown$|\bturtleback\b|\bpaw prints\b|\bsan val\b|\bperma-?bound\b|^random house(?: publishing group| worlds)?$|^penguin random house(?: llc)?$|^simon (?:&|and) schuster(?:,? (?:inc(?:orporated)?|limited))?$|^diamond\b|^orbit$|^little,? brown|^ballantine books$|^lerner\b/i;

/**
 * ISBN blocks that belong to one manga publisher. Going by the publishers Open Library names for
 * the 21,237 ISBNs saved on Dec 29, 2026. Blocks shared with a house that also prints other books
 * (Little, Brown's 978-0-316, Ballantine's 978-0-345) are left out.
 */
const ISBN_BLOCKS: [string, string[]][] = [
  ['viz', ['9781421', '9781974', '97815911', '97815693']],
  ['yen', ['9781975', '9798855', '9798400']],
  [
    'kodansha',
    ['97816465', '97988887', '9781632', '9781612', '9781647', '97819354', '97819471', '97819356', '9781949', '9781945', '9781942', '9781939'],
  ],
  [
    'seven seas',
    ['97988884', '9781626', '9781638', '9781648', '9798891', '9781645', '9781685', '9798893', '9798895', '978164275', '97819331', '97819348', '97819478', '97819359', '9781937'],
  ],
  ['square enix', ['97816460']],
  ['tokyopop', ['97815918', '9781427', '97815953', '97815981', '9781931', '9781892']],
  ['digital manga', ['978156970', '97819341']],
  ['dark horse', ['978156971', '97815958', '9781593', '9781506', '9781616']],
  ['one peace', ['978164273', '97819355']],
];
const LONGEST_FIRST = ISBN_BLOCKS.flatMap(([g, blocks]) => blocks.map((b) => [b, g] as const)).sort(
  (a, b) => b[0].length - a[0].length,
);

/** The manga publisher an ISBN's block belongs to; null when the block tells nothing. */
export function isbnGroup(isbn: string | null | undefined): string | null {
  return LONGEST_FIRST.find(([b]) => isbn?.startsWith(b))?.[1] ?? null;
}

/**
 * A series' names without those that are really its parent series' ("Gantz", saved as another name
 * of GANTZ:G). Its own main titles always stay.
 */
export function identityNames(
  mainTitles: readonly (string | null | undefined)[],
  otherNames: readonly string[],
  parentTitles: readonly string[],
): { names: string[]; parents: string[] } {
  const mains = mainTitles.filter((t): t is string => Boolean(t));
  const own = wantedKeys(mains);
  const parents = parentTitles.filter((t) => matchKey(t) && !own.has(matchKey(t)));
  const theirs = wantedKeys(parents);
  return { names: [...new Set([...mains, ...otherNames.filter((n) => !theirs.has(matchKey(n)))])], parents };
}

const COUNT = ['one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten'];
type Fit = { edition: string; number: number; unnumbered?: boolean };

/** "Naruto, Vol. 2: Subtitle" as its name, number and the words after them. */
const afterNumber = (whole: string) =>
  whole.match(/^(.+?)[\s,:]+(?:vol(?:ume)?\.?|book|#)\s*0*(\d{1,3})\s*[:;,–—-]\s*(.+)$/i) ??
  whole.match(/^(.+?)[\s,:]+0*(\d{1,3})\s*[:;–—-]\s*(.+)$/);

/**
 * Whether the words after a book's number are the rest of a related series' name: "Battle Angel
 * Alita 11: Last Order" is volume 11 of Last Order, which has the same author and publisher. A number
 * past the related series' last volume is this series' own, whose books go on into the sequel
 * ("Masamune-kun's Revenge Vol. 11 - After School", with After School one volume long).
 */
function namesRelated(
  book: BookFacts,
  names: readonly string[],
  related: readonly string[],
  lengths: Record<string, number> = {},
): boolean {
  const title = book.title.normalize('NFKC').replace(/\s+/g, ' ').trim().replace(/\s*\([^()]*\)\s*$/, '');
  const m = afterNumber([title, book.subtitle].filter(Boolean).join(' : '));
  if (!m) return false;
  const [front, rest] = [matchKey(m[1]), matchKey(m[3])];
  const own = names.map(matchKey).filter((n) => n.length >= 4);
  return related.some((title) => {
    const r = matchKey(title);
    if (Number(m[2]) > (lengths[title] ?? Infinity)) return false;
    if (own.includes(r) || !r.startsWith(front)) return false;
    const ending = r.slice(front.length);
    return own.includes(front) && ending.length >= 4 && rest.startsWith(ending);
  });
}

/** "Naruto 2: Subtitle", "Naruto, Vol. 2 : Subtitle (Naruto)": the name and number without the rest. */
function titleForms(book: BookFacts): { title: string; subtitle?: string | null }[] {
  const t = book.title.normalize('NFKC').replace(/\s+/g, ' ').trim();
  const out: { title: string; subtitle?: string | null }[] = [{ title: t, subtitle: book.subtitle }];
  const bare = t.replace(/\s*\([^()]*\)\s*$/, '');
  if (bare !== t) out.push({ title: bare, subtitle: book.subtitle });
  const whole = [bare, book.subtitle].filter(Boolean).join(' : ');
  // "Peach Girl #6", "Vampire Knight, No 9", "Vinland Saga, Book One", "Kaiju No. 8 8".
  const plain = whole.replace(/\b(book|volume|vol\.?) (one|two|three|four|five|six|seven|eight|nine|ten)\b/i, (_, k, n) => `${k} ${COUNT.indexOf(n.toLowerCase()) + 1}`);
  const odd = plain.match(/^(.+?)[\s,:]+(?:#|no\.?\s|book\s|volume\s)\s*0*(\d{1,3})\s*$/i) ?? plain.match(/^(.*\d)\s+0*(\d{1,3})\s*$/);
  if (odd) out.push({ title: `${odd[1]}, Vol. ${odd[2]}` });
  const m = afterNumber(whole);
  // The words after the number are the end of the series' name ("Trinity Seven, Vol. 18: The Seven
  // Magicians") or the volume's own title.
  if (m) out.push({ title: `${m[1]}: ${m[3]}, Vol. ${m[2]}` }, { title: `${m[1]}, Vol. ${m[2]}` });
  return out;
}

const FAKE_ISBN = '9780000000002'; // the parsers want one
/** Which volumes a title names, read by the same rules as a search's results. */
function volumesNamed(book: BookFacts, names: string[]): Fit[] {
  const out: Fit[] = [];
  for (const form of titleForms(book)) {
    const listing = [{ ...form, isbn13: FAKE_ISBN, language: 'en' }];
    for (const v of parseVolumes(listing, names))
      if (!v.inferred) out.push({ edition: 'standard', number: v.number });
    for (const v of parseOmnibuses(listing, names))
      if (!v.inferred) out.push({ edition: String(v.line), number: v.number });
    if (!out.length && singleVolume(listing, names)) out.push({ edition: 'standard', number: 1, unnumbered: true });
  }
  return out.some((f) => !f.unnumbered) ? out.filter((f) => !f.unnumbered) : out;
}

/** Whether a publisher is one the series is known to have. */
export function ownPublisher(publisher: string | null | undefined, publishers: readonly string[]): boolean {
  const key = matchKey(publisher ?? ''); // "Net Comics" and "NETCOMICS"
  if (key.length < 3) return false;
  const group = publisherGroup(publisher);
  return publishers.some((p) => {
    const k = matchKey(p).replace(/(?:comics|manga|books|press|media|usa|us)$/, '');
    return (group && publisherGroup(p) === group) || (k.length >= 3 && (key.includes(k) || k.includes(key)));
  });
}

/** At most one letter apart: Kamijyo and Kamijo, Robiko and Robico. */
function nearly(a: string, b: string): boolean {
  if (a === b) return true;
  if (Math.min(a.length, b.length) < 6 || Math.abs(a.length - b.length) > 1) return false;
  let i = 0;
  while (i < a.length && a[i] === b[i]) i++;
  const rest = (s: string, n: number) => s.slice(n);
  return rest(a, i + 1) === rest(b, i + 1) || rest(a, i) === rest(b, i + 1) || rest(a, i + 1) === rest(b, i);
}
const KOREAN: Record<string, string> = { yi: 'lee', rhee: 'lee', pak: 'park', bak: 'park', gim: 'kim' };
const fold = (w: string) => KOREAN[w] ?? w.replace(/([jc]h?)y(?=[aou])/g, '$1');

/** Whether a book's authors include one of these people, allowing for the spellings catalogues use. */
export function creditsOne(authors: readonly string[], people: readonly Person[]): boolean {
  const given = authors.map((a) => {
    const w = nameWords(a.replace(/\([^()]*\)/g, ' ')).map(fold);
    return [...w, w.join(''), [...w].reverse().join('')];
  });
  return people.some((p) => p.some((name) => given.some((a) => name.every((w) => a.some((x) => nearly(x, fold(w)))))));
}

/**
 * Whether the book a source describes is this volume of this series.
 *
 * Confirmed: its title names the series and doesn't name another volume, and its author or
 * publisher is the series'. Refused: it is clearly something else. Unconfirmed: it may well be
 * right (catalogues misspell authors and leave publishers out), but this source doesn't prove it.
 */
export function bookIdentity(
  book: BookFacts,
  volume: { edition: string; number: number },
  series: SeriesIdentity,
  /** What another source already has against the book, when this one is a second opinion. */
  doubt?: Reason | null,
): Identity {
  const refused = (why: Reason): Identity => ({ verdict: 'refused', why });
  const unsure = (why: Reason): Identity => ({ verdict: 'unconfirmed', why });
  const confirmed: Identity = { verdict: 'confirmed' };
  // Denpa's and ComicsOne's ebooks have the paperback's title, writer and cover everywhere (Jan 2, 2027).
  if (book.ebook || doubt === 'an ebook') return unsure('an ebook');
  const { parents, spinOffs, creators, publishers } = series;
  // Catalogues drop a leading "A", and don't have the words AniList adds in brackets.
  const names = [
    ...new Set(
      series.names.flatMap((n) => [n, n.replace(/\s*\([^()]*\)\s*$/, '')]).flatMap((n) => [n, n.replace(/^an?\s+/i, '')]),
    ),
  ].filter(Boolean);
  book = { ...book, title: book.title.replace(/^an?\s+(?=\S+\s+\S)/i, '') };
  const title = [book.title, book.subtitle].filter(Boolean).join(': ');
  const authors = (book.authors ?? []).filter((a) => a.trim());
  const artist = creditsOne(authors, creators?.artists ?? []);
  const maker = artist || creditsOne(authors, creators?.all ?? []);
  const stranger = authors.length > 0 && Boolean(creators?.all.length) && !maker;

  // Who published it: what the record says, distributors aside, and whose block its ISBN is from.
  const imprints = (book.publisher ?? '').split(';').map((p) => p.trim()).filter((p) => p && !DISTRIBUTOR.test(p));
  const block = isbnGroup(book.isbn);
  const comic = COMIC.test([title, ...(book.subjects ?? [])].join(' | '));
  const manga = Boolean(block) || imprints.some((p) => publisherGroup(p) || (comic && BOTH_KINDS.test(p)));
  const listed =
    imprints.some((p) => ownPublisher(p, publishers)) || (block !== null && publishers.some((p) => publisherGroup(p) === block));
  const outside = imprints.length > 0 && !manga && !listed && !isRebindIsbn(book.isbn);

  if (editionFilter(NOVEL_TITLE, names)(title.replace(/graphic novels?/gi, ''))) return refused('a novel');
  // An imprint that prints only novels, unless it is the series' own (J-Novel Club prints a few
  // manga) or the title says it's the manga.
  const novels = imprints.filter((p) => notMangaBook({ publisher: p }) || NOVEL_HOUSE.test(p));
  if (novels.length && !comic && !novels.some((p) => publishers.some((q) => matchKey(q).length >= 3 && matchKey(p).includes(matchKey(q))))) {
    const both = novels.some((p) => BOTH_KINDS.test(p));
    if (novels.length === imprints.length && !(both && maker)) return refused('a novel');
    if (both || !artist) return unsure('may be the novel');
  }
  if (notMangaBook({ subject: [...(book.subjects ?? [])] }) && !artist && !comic) return refused('a novel');

  if (REPRINT.test(title) || imprints.some((p) => REPRINTER.test(p))) return refused('another book');
  if (BUNDLE.test(title) || imprints.some((p) => /^generic$/i.test(p))) return refused('another book');

  // Seven Seas' and Yen's novels are often catalogued without their imprint or the words "light
  // novel", so with the manga's title, writer and publisher (The Asterisk War 5-17, found Dec 29,
  // 2026). Such a record doesn't name the manga's artist, or names the novel's illustrator too.
  const maybeNovel =
    Boolean(creators?.novel) &&
    !comic &&
    !imprints.some((p) => COMICS_ONLY.test(p)) &&
    !COMICS_ONLY_ISBN.test(book.isbn ?? '') &&
    (!artist || creditsOne(authors, creators?.designers ?? []));

  const fits = volumesNamed(book, names);
  // A record often leaves out that a book is an omnibus: its number is what has to fit.
  const same = fits.some(
    (f) => f.number === volume.number && (f.edition === volume.edition || f.edition === 'standard') && !f.unnumbered,
  );
  const unnumbered = fits.length > 0 && fits.every((f) => f.unnumbered);
  const key = matchKey(title);
  const named = names.some((n) => matchKey(n).length >= 4 && key.includes(matchKey(n)));
  if (!fits.length && parents.length && volumesNamed(book, parents).length)
    return named ? unsure('another title') : refused("another series' book");
  if (!fits.length && spinOffs.length && volumesNamed(book, spinOffs).length)
    return named ? unsure('another title') : refused("another series' book");

  // Not refused: a few series go on under a new name with the same numbering.
  if (namesRelated(book, names, [...parents, ...spinOffs], series.lengths)) return unsure('another title');

  // "Pokémon Adventures" with the subtitle "Black & White, Vol. 2": the number is in the subtitle,
  // and so may be the related series' name. "Splatoon 3: Splatlands, Vol. 5" is a volume 5.
  const whole = [book.title, book.subtitle].filter(Boolean).join(': ').replace(/\s+/g, ' ');
  const stated = [...whole.matchAll(/\bvol(?:ume)?s?\.?\s*0*(\d{1,3})(?!\d)/gi)].map((m) => Number(m[1]));
  if (unnumbered && stated.length) {
    const joined = volumesNamed({ ...book, title: whole, subtitle: null }, [...parents, ...spinOffs]);
    if (joined.some((f) => !f.unnumbered)) return unsure('another title');
  }
  if (fits.length && volume.edition === 'standard' && stated.length && !stated.some((n) => n === volume.number || n === 0))
    return maker || listed ? unsure('another volume number') : refused('another book');

  const theirs = (): Identity => {
    if (maker) {
      // A novel has the same title as the manga made from it, and names its writer only.
      if (outside && !artist) return refused('another book');
      if (manga && !listed && publishers.length && !artist) return unsure('another publisher');
      return maybeNovel ? unsure('may be the novel') : confirmed;
    }
    // Neither its author nor its publisher is the series': Bastard!! (VIZ) for the webtoon Bastard.
    if (stranger) return outside || (manga && !listed && publishers.length) ? refused('another book') : unsure('another author');
    if (listed) return maybeNovel ? unsure('may be the novel') : confirmed;
    // Dumas' novel has the name of the manga made from it: nothing here says which one this is.
    if (!authors.length && !book.publisher?.trim() && !block && !comic) return unsure('only the title is known');
    // Nothing is known about who made the series: no reason to refuse a book either.
    if (!creators?.all.length && !publishers.length) return unsure('no author or publisher given');
    return outside ? refused('another book') : unsure('no author or publisher given');
  };
  // A record with no number at all doesn't contradict the source that gave one: not one that
  // agrees with the volume, nor one that says it's another ("Yu-Gi-Oh! Duelist, Vol. 2" for vol. 9).
  if (!same && unnumbered && (doubt === 'another volume number' || doubt === 'another title')) return unsure(doubt);
  if (same || unnumbered) return theirs();
  if (fits.length) return maker || listed ? unsure('another volume number') : refused('another book');

  // "Naoki Urasawa's Monster, Vol. 12": the author's name in front.
  const possessive = title.match(/^(.{3,40}?)['’]s\s+(.+)$/);
  if (possessive && maker && creditsOne([possessive[1]], creators?.all ?? []))
    return bookIdentity({ ...book, title: possessive[2], subtitle: null }, volume, series, doubt);
  // A novel's name without its subtitle ("The Wallflower, Volume 3"), or a longer one.
  const at = titleForms(book).map((f) => splitVolume(f.title)).find((x) => x?.number === volume.number);
  const heads = names.map((n) => n.split(/\s*[:\u2013\u2014]\s*|\s+-\s+/)[0]).filter((h) => matchKey(h).length >= 4);
  if (at && volume.edition === 'standard' && artist && heads.some((h) => matchKey(h) === matchKey(at.base))) return theirs();
  // "Nura: Rise of the Yokai Clan: Kusozu": the volume's own title in place of its number.
  if (artist && !/\d/.test(title) && names.some((n) => matchKey(n).length >= 4 && key.startsWith(matchKey(n))))
    return unsure('no volume number given');
  return maker || listed || (named && manga) ? unsure('another title') : refused('another book');
}

/** What a book's volumes around it can settle: its author is misspelt or missing, or no source describes it. */
const NEIGHBOURS_SETTLE: ReadonlySet<Reason> = new Set<Reason>([
  'another author',
  'no author or publisher given',
  'only the title is known',
  'no record of the book',
  'no volume number given',
]);

/**
 * Settles what the volumes around a book can: with two or more of the series' books confirmed from
 * the same ISBN block, one whose author is misspelt (or is its translator) is theirs too. A series
 * filled with another one's books has none confirmed, so none of them passes.
 */
export function settleByNeighbours<T extends { isbn: string; identity: Identity }>(books: readonly T[]): T[] {
  const block = (isbn: string) => isbn.slice(0, 8);
  const count = new Map<string, number>();
  for (const b of books)
    if (b.identity.verdict === 'confirmed') count.set(block(b.isbn), (count.get(block(b.isbn)) ?? 0) + 1);
  return books.map((b) =>
    b.identity.why && NEIGHBOURS_SETTLE.has(b.identity.why) && (count.get(block(b.isbn)) ?? 0) >= 2
      ? { ...b, identity: { verdict: 'confirmed' as const } }
      : b,
  );
}

/**
 * Whether a search result is clearly another book, so that it isn't read as one of the series'
 * volumes at all. One that names no volume of the series is left to the parsers, which skip it.
 */
export function notTheSeries(book: BookFacts, series: SeriesIdentity): boolean {
  const named = volumesNamed(book, [...series.names, ...series.parents])[0];
  if (!named) return false;
  return bookIdentity(book, named, series).verdict === 'refused';
}

/** Who a series is, from its names, its creators and its English publishers. */
export function seriesIdentity(
  mainTitles: readonly (string | null | undefined)[],
  otherNames: readonly string[],
  creators: Creators | null,
  publishers: readonly string[],
): SeriesIdentity {
  return {
    ...identityNames(mainTitles, otherNames, creators?.parents ?? []),
    spinOffs: creators?.spinOffs ?? [],
    lengths: creators?.lengths,
    creators,
    publishers: publishers.filter(Boolean),
  };
}
