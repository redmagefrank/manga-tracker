// Search beyond AniList: English editions built into the app (ones the catalogues can't tell
// apart from another edition), and series found in Open Library's book catalogue (for ones
// AniList doesn't have, like the American manga Devil's Candy).

import {
  ENGLISH_ISBN,
  matchKey,
  sameSubtitle,
  OPEN_LIBRARY_FIELDS,
  type OpenLibraryDoc,
  openLibraryListings,
  splitVolume,
  titleCase,
} from './volume-parse.ts';

export type KnownEdition = {
  key: string;
  title: string;
  note: string;
  publisher: string;
  /** Names it's searched by. */
  names: string[];
  /** Volume ISBNs in order, volume 1 first. */
  isbns: string[];
  /** 'FINISHED' when the edition is complete (no more volumes coming). */
  status: string;
};

export const KNOWN_EDITIONS: KnownEdition[] = [
  {
    key: 'pretty-guardian-sailor-moon-kodansha',
    title: 'Pretty Guardian Sailor Moon',
    note: 'Kodansha edition, 12 volumes (2011–2013)',
    publisher: 'Kodansha',
    status: 'FINISHED',
    names: ['Pretty Guardian Sailor Moon', 'Sailor Moon', 'Bishoujo Senshi Sailor Moon', 'Pretty Soldier Sailor Moon'],
    isbns: [
      '9781935429746',
      '9781935429753',
      '9781935429760',
      '9781612620008',
      '9781612620015',
      '9781612620022',
      '9781612620039',
      '9781612620046',
      '9781612620053',
      '9781612620060',
      '9781612620077',
      '9781612620084',
    ],
  },
];

/**
 * Series that AniList splits into an entry per book, though they're one English series. Each
 * entry's id maps to the one the app keeps (`main`), shown under the series' English name.
 * Fairy Tail Side Stories (Kodansha): 1 Twin Dragons of Saber Tooth, 2 Rhodonite, 3 Lightning Gods.
 */
export const ONE_SERIES_ON_ANILIST: { name: string; main: number; parts: number[] }[] = [
  { name: 'Fairy Tail Side Stories', main: 86649, parts: [86437, 86649, 87306] },
];

/** The AniList id the app keeps for this entry (the series' main entry for a book of one). */
export function mainAniListId(id: number): number {
  return ONE_SERIES_ON_ANILIST.find((g) => g.parts.includes(id))?.main ?? id;
}

type AniListEntry = {
  id: number;
  title: { english: string | null; romaji: string | null; native: string | null };
  synonyms?: string[] | null;
};

/**
 * Search results with one entry per book of such a series become one result for the series:
 * the first (most relevant) entry, under the series' name and the main entry's id. The books'
 * own names stay searchable as synonyms ("Rhodonite" still finds it).
 */
export function oneSeriesResults<T extends AniListEntry>(results: T[]): T[] {
  const out: T[] = [];
  const seen = new Set<number>();
  for (const m of results) {
    const group = ONE_SERIES_ON_ANILIST.find((g) => g.parts.includes(m.id));
    if (!group) {
      out.push(m);
      continue;
    }
    if (seen.has(group.main)) continue;
    seen.add(group.main);
    const names = results
      .filter((r) => group.parts.includes(r.id))
      .flatMap((r) => [r.title.english, r.title.romaji, ...(r.synonyms ?? [])])
      .filter((n): n is string => Boolean(n) && n !== group.name);
    out.push({
      ...m,
      id: group.main,
      title: { ...m.title, english: group.name },
      synonyms: [...new Set(names)],
    });
  }
  return out;
}

/** Built-in editions whose names contain what was typed (or the other way round). */
export function knownEditions(query: string): KnownEdition[] {
  const q = matchKey(query);
  if (q.length < 4) return [];
  return KNOWN_EDITIONS.filter((e) => e.names.some((n) => matchKey(n).includes(q) || q.includes(matchKey(n))));
}

export type CatalogSeries = { name: string; volumes: number; coverUrl: string | null };

/** Mixed case beats all-lowercase or all-capitals; then the most common spelling. */
const casingScore = (n: string) => (/[A-Z]/.test(n) && /[a-z]/.test(n) ? 2 : 0);

/** Words that name an edition of a series rather than a series. */
const EDITION_NAME =
  /\b(?:collector'?s|deluxe|omnibus|perfect edition|complete edition|special edition|black edition|all[- ]in[- ]one|[2-9][- ]in[- ]1|anniversary|limited edition|box ?set|hard ?cover|kanzenban|vizbig|library edition|ultimate edition)\b/i;

/**
 * A Japanese name Open Library writes after the English one, between dashes: "BLEACH―ブリーチ―"
 * (Shueisha's own spelling, under which Open Library files every edition, VIZ's included).
 */
const JAPANESE_SUFFIX = /\s*[―‐–—~〜-]+\s*[\p{Script=Hiragana}\p{Script=Katakana}\p{Script=Han}ー・\s]+[―‐–—~〜-]*\s*$/u;

/**
 * A book's series name without a Japanese name after the English one, so "BLEACH―ブリーチ―" is
 * Bleach: search then sees it is already listed (an AniList result) and doesn't offer it again
 * as a series of its own, which added an empty copy of Bleach.
 */
export function withoutJapaneseSuffix(name: string): string {
  const stripped = name.replace(JAPANESE_SUFFIX, '').trim();
  return stripped || name;
}

/**
 * One Open Library search, shared: the English check and the catalogue suggestions ask the
 * same question while someone types, so it is asked once. The last few answers are kept.
 */
const openLibraryAnswers = new Map<string, Promise<{ docs?: unknown[] } | null>>();
export function openLibrarySearch(by: 'q' | 'title', query: string): Promise<{ docs?: unknown[] } | null> {
  const key = `${by}:${query.trim().toLowerCase()}`;
  let answer = openLibraryAnswers.get(key);
  if (!answer) {
    const params = new URLSearchParams({ [by]: query, fields: OPEN_LIBRARY_FIELDS, limit: '100' });
    answer = fetch(`https://openlibrary.org/search.json?${params}`)
      .then((res) => (res.ok ? res.json() : null))
      .catch(() => null);
    openLibraryAnswers.set(key, answer);
    // A failed answer isn't kept, so the next keystroke asks again.
    void answer.then((a) => (a ? null : openLibraryAnswers.delete(key)));
    if (openLibraryAnswers.size > 30) openLibraryAnswers.delete(openLibraryAnswers.keys().next().value!);
  }
  return answer;
}

/** Series with numbered English volumes in Open Library whose name matches the search. */
export async function searchCatalog(query: string): Promise<CatalogSeries[]> {
  const json = (await openLibrarySearch('q', query)) as { docs?: OpenLibraryDoc[] } | null;
  if (!json) return [];
  const q = matchKey(query);
  const groups = new Map<
    string,
    { names: Map<string, number>; numbers: Map<number, { isbn: string | null; thumb: string | null }> }
  >();
  for (const l of openLibraryListings(json.docs ?? [])) {
    if (l.language && l.language !== 'en') continue;
    // English books only: Open Library often leaves the language out ("Frieren Tome 1", the
    // French edition with a 979-10 ISBN), so the ISBN must be an English-language one too.
    if (!l.isbn13 || !ENGLISH_ISBN.test(l.isbn13)) continue;
    const split = splitVolume(l.title);
    if (!split) continue;
    const name = withoutJapaneseSuffix(split.base).replace(/[\s,:;-]+$/, '').trim();
    // A collected or special edition ("Fruits Basket Collector's Edition") is a line of books
    // in its series, found when the series is added: never a series of its own.
    if (EDITION_NAME.test(name)) continue;
    const key = matchKey(name);
    if (key.length < 3 || !(key.includes(q) || q.includes(key))) continue;
    const g = groups.get(key) ?? { names: new Map(), numbers: new Map() };
    g.names.set(name, (g.names.get(name) ?? 0) + 1);
    const prev = g.numbers.get(split.number);
    if (!prev || (!prev.thumb && l.thumbnail))
      g.numbers.set(split.number, { isbn: prev?.isbn ?? l.isbn13, thumb: l.thumbnail });
    groups.set(key, g);
  }
  return [...groups.values()]
    .filter((g) => g.numbers.size >= 2) // a lone "2" is usually a novel sequel, not a manga series
    .map((g) => {
      const first = [...g.numbers.entries()].sort((a, b) => a[0] - b[0]).map(([, v]) => v);
      const withThumb = first.find((v) => v.thumb);
      const withIsbn = first.find((v) => v.isbn);
      return {
        name: titleCase(
          [...g.names.entries()].sort((a, b) => casingScore(b[0]) - casingScore(a[0]) || b[1] - a[1])[0][0],
        ),
        volumes: Math.max(...g.numbers.keys()),
        // Open Library's own picture when it has one, else the distributor's cover by ISBN.
        coverUrl:
          withThumb?.thumb ?? (withIsbn?.isbn ? `https://images.penguinrandomhouse.com/cover/${withIsbn.isbn}` : null),
      };
    })
    .sort((a, b) => b.volumes - a.volumes)
    .slice(0, 8);
}

/**
 * English book names (matchKey keys), each with its volume 1's English ISBN when one was seen.
 * `volumes` holds the names seen on a numbered book ("Smoking Behind the Supermarket with You
 * 1"), which look like a manga series; a plain title ("Smoking") may be any book at all.
 */
export type BookNames = Map<string, string | null> & { volumes?: ReadonlySet<string> };

/**
 * Names of English books in Open Library that match the search (each book's series name,
 * without its volume number), as matchKey keys; null when Open Library didn't answer. An
 * English book is one listed in English or with an English-language ISBN (978-0, 978-1, 979-8).
 * Each name keeps volume 1's English ISBN when it was among them, for an English cover in
 * search. Searches all fields, or only titles (for one book's own title).
 */
export async function englishBookNames(query: string, by: 'q' | 'title' = 'q'): Promise<BookNames | null> {
  const json = (await openLibrarySearch(by, query)) as { docs?: OpenLibraryDoc[] } | null;
  if (!json) return null;
  const volumes = new Set<string>();
  const out: BookNames = Object.assign(new Map<string, string | null>(), { volumes });
  for (const l of openLibraryListings(json.docs ?? [])) {
    // Open Library merges a book's editions in several languages (Look Back is filed as
    // Portuguese and German, with VIZ's English ISBN among them), so an English ISBN counts.
    const english = l.language === 'en' || (l.isbn13 != null && ENGLISH_ISBN.test(l.isbn13));
    if (!english) continue;
    const split = splitVolume(l.title);
    const base = split?.base.replace(/[\s,:;-]+$/, '').trim() ?? l.title;
    const firstIsbn = split?.number === 1 && l.isbn13 && ENGLISH_ISBN.test(l.isbn13) ? l.isbn13 : null;
    for (const name of [base, l.title, l.subtitle ? `${l.title} ${l.subtitle}` : null]) {
      if (!name || matchKey(name).length < 3) continue;
      const k = matchKey(name);
      if (!out.get(k)) out.set(k, firstIsbn);
      if (split && name === base) volumes.add(k);
    }
  }
  return out;
}

/** English print publishers, as AniList names them in a series' links. */
const PRINT_PUBLISHERS =
  /^(viz|yen press|kodansha( usa| comics)?|seven seas( entertainment)?|dark horse( comics| manga)?|tokyopop|del rey( manga)?|square enix( manga( & books)?)?|vertical( comics)?|ghost ship|udon( entertainment)?|denpa|one peace books|titan( manga| comics)?|ize press|sublime|digital manga( publishing)?|j-novel club|airship|cmx|go! comi|aurora|netcomics|yaoi press|juné|june|kaiten books|azuki)$/i;

export type EnglishEvidence = {
  /** AniList ids of series that already have volumes with an ISBN in the app. */
  withVolumes: ReadonlySet<number> | ReadonlyMap<number, unknown>;
  /** englishBookNames' answer for the search; null when Open Library didn't answer. */
  bookNames: BookNames | null;
  /** One-shots found as an English book when searched by their own title (see oneShotToCheck). */
  oneShotBooks?: Set<number>;
};

type SearchResult = {
  id: number;
  format: string | null;
  volumes?: number | null;
  status?: string | null;
  title: { english: string | null; romaji: string | null };
  externalLinks?: { site?: string | null; language: string | null }[] | null;
};

const printPublisherLink = (m: SearchResult) =>
  (m.externalLinks ?? []).some(
    (l) => l.language === 'English' && l.site != null && PRINT_PUBLISHERS.test(l.site.trim()),
  );

/** AniList gives the series an English title or links an English-language site. */
const englishOnAniList = (m: SearchResult) =>
  Boolean(m.title.english) || (m.externalLinks ?? []).some((l) => l.language === 'English');

/**
 * True when Open Library has an English book by one of the series' names. A series AniList
 * knows nothing English about needs a numbered book by that name: a plain title can be any
 * book, and the Japanese manga "Smoking" isn't the children's book "Smoking" (What Do You
 * Know About...). Without that rule it showed up when someone typed "Smoking" while looking
 * for Smoking Behind the Supermarket with You.
 */
const namedIn = (m: SearchResult, names: BookNames | null | undefined, anyBook = englishOnAniList(m)) => {
  if (!names) return false;
  const titles = [m.title.english, m.title.romaji].filter((n): n is string => Boolean(n));
  const keys = anyBook || !names.volumes ? [...names.keys()] : [...names.volumes];
  const known = new Set(keys);
  return titles.some((n) => known.has(matchKey(n))) || titles.some((n) => keys.some((k) => sameSubtitle(n, k)));
};

/**
 * A one-shot, or a finished story AniList gives no volume count (a side story told in a few
 * chapters, like Demon Slayer's Giyu Tomioka's Story): such works were often only printed
 * inside another book, so they need an English book of their own.
 */
const shortWork = (m: SearchResult) =>
  m.format === 'ONE_SHOT' ||
  (m.volumes == null && m.status != null && m.status !== 'RELEASING' && m.status !== 'NOT_YET_RELEASED');

/**
 * A one-shot (or short work, see shortWork) with an English publisher's page: some are printed as a book (Look Back), others
 * only ran as a chapter (Bleach's special one-shot). Its own title is searched in Open Library
 * to tell which; returns that title, or null when no check is needed.
 */
export function oneShotToCheck(m: SearchResult): string | null {
  return shortWork(m) && printPublisherLink(m) ? (m.title.english ?? m.title.romaji) : null;
}

/** True when englishBookNames' answer for a one-shot's own title has it as an English book. */
export function oneShotIsBook(m: SearchResult, names: BookNames | null): boolean {
  // A one-shot's book has no volume number, and it only gets here with an English publisher.
  return namedIn(m, names, true);
}

/**
 * True when a search result is known to have English volumes: the app already holds some for
 * it, Open Library has an English book by its name, or (for a series) AniList links an
 * English print publisher. A one-shot needs both a publisher and a book. AniList alone isn't
 * enough: it gives English titles to Japanese-only books (Color Bleach+) and links VIZ for
 * chapters printed in no book (Bleach's special one-shot, Demon Slayer's Giyu Tomioka's Story). Without Open Library's answer, an
 * English title will do.
 */
export function hasEnglishVolumes(m: SearchResult, evidence: EnglishEvidence): boolean {
  if (evidence.withVolumes.has(m.id)) return true;
  if (shortWork(m))
    return printPublisherLink(m) && (namedIn(m, evidence.bookNames, true) || Boolean(evidence.oneShotBooks?.has(m.id)));
  if (namedIn(m, evidence.bookNames) || printPublisherLink(m)) return true;
  return evidence.bookNames === null && Boolean(m.title.english);
}

/** Volume 1's English ISBN for a search result, from englishBookNames' answer, if it had one. */
export function firstEnglishIsbn(m: SearchResult, names: BookNames | null): string | null {
  for (const n of [m.title.english, m.title.romaji]) {
    const isbn = n ? names?.get(matchKey(n)) : null;
    if (isbn) return isbn;
  }
  return null;
}

/** Volume 1's English ISBN among book listings (title + ISBN), matched to one of the names. */
function pickFirstVolume(listings: { title: string; isbn13?: string | null }[], names: string[]): string | null {
  const wanted = new Set(names.map(matchKey));
  let fallback: string | null = null;
  for (const l of listings) {
    const split = splitVolume(l.title);
    if (split?.number !== 1 || !l.isbn13 || !ENGLISH_ISBN.test(l.isbn13)) continue;
    if (wanted.has(matchKey(split.base.replace(/[\s,:;-]+$/, '')))) return l.isbn13;
    if (!fallback && !/[a-z]/i.test(split.base)) fallback = l.isbn13;
  }
  return fallback;
}

async function openLibraryFirstVolume(query: string, names: string[]): Promise<string | null> {
  const params = new URLSearchParams({ q: query, fields: OPEN_LIBRARY_FIELDS, limit: '20' });
  const res = await fetch(`https://openlibrary.org/search.json?${params}`).catch(() => null);
  if (!res?.ok) return null;
  const json = await res.json().catch(() => null);
  return pickFirstVolume(openLibraryListings(json?.docs ?? []), names);
}

/** Thrown when Google Books says its daily limit is used up, so the caller can stop asking. */
export class GoogleBooksLimit extends Error {}

/** "VIZ Media LLC" and "Viz Media" are one publisher: the first word of the name decides. */
const publisherWord = (p: string) => p.toLowerCase().match(/[a-z0-9]+/)?.[0] ?? '';

async function googleFirstVolume(name: string, key: string, publishers: string[] = []): Promise<string | null> {
  const params = new URLSearchParams({
    q: `intitle:"${name.replace(/"/g, '')}" vol 1`,
    printType: 'books',
    langRestrict: 'en',
    maxResults: '20',
    key,
  });
  const res = await fetch(`https://www.googleapis.com/books/v1/volumes?${params}`).catch(() => null);
  if (res?.status === 429 || res?.status === 403) throw new GoogleBooksLimit('Google Books limit reached');
  if (!res?.ok) return null;
  const json = await res.json().catch(() => null);
  type Item = {
    volumeInfo?: {
      title?: string;
      subtitle?: string;
      publisher?: string;
      industryIdentifiers?: { type: string; identifier: string }[];
    };
  };
  const known = new Set(publishers.map(publisherWord).filter(Boolean));
  const listings = ((json?.items ?? []) as Item[]).flatMap((it) => {
    const v = it.volumeInfo;
    // The English publisher is known (MangaUpdates): a book from another one is another edition.
    if (known.size && v?.publisher && !known.has(publisherWord(v.publisher))) return [];
    const isbn13 = v?.industryIdentifiers?.find((x) => x.type === 'ISBN_13')?.identifier;
    if (!v?.title || !isbn13) return [];
    // "Naruto" + "Vol. 1" come apart in Google's answer: put them back together.
    return [{ title: v.title, isbn13 }, ...(v.subtitle ? [{ title: `${v.title}, ${v.subtitle}`, isbn13 }] : [])];
  });
  return pickFirstVolume(listings, [name]);
}

/**
 * The English volume 1 ISBN of a series, from a book catalogue search by its names (English
 * name first, then romaji). Open Library is asked with each name ("<name> vol 1", then
 * "<name> volume 1"); with `googleKey`, Google Books is asked last. Null when none is found.
 */
export async function firstVolumeIsbn(
  titles: string | (string | null | undefined)[],
  /**
   * `onGoogle` is called once when Google Books is asked (Open Library found nothing).
   * `publishers`: the English publishers, when known; Google Books answers from others are skipped.
   */
  opts: { googleKey?: string; onGoogle?: () => void; publishers?: string[]; googleOnly?: boolean } = {},
): Promise<string | null> {
  const names = [
    ...new Map(
      (Array.isArray(titles) ? titles : [titles])
        .filter((t): t is string => Boolean(t?.trim()))
        .map((t) => [matchKey(t), t.trim()] as const),
    ).values(),
  ].slice(0, 3);
  for (const name of opts.googleOnly ? [] : names) {
    const isbn =
      (await openLibraryFirstVolume(`${name} vol 1`, names)) ??
      (await openLibraryFirstVolume(`${name} volume 1`, names));
    if (isbn) return isbn;
  }
  if (opts.googleKey && names.length) {
    opts.onGoogle?.();
    for (const name of names) {
      const isbn = await googleFirstVolume(name, opts.googleKey, opts.publishers);
      if (isbn) return isbn;
    }
  }
  return null;
}
