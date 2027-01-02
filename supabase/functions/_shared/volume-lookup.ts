// Finds the English volumes and collected editions of a series and saves them.
// Shared by the app and the server job that sends new-volume alerts, so it only uses
// fetch and a Supabase client passed in.
// Sources: Wikipedia volume lists (English dates and ISBNs, including upcoming volumes),
// Google Books (optional API key), Open Library search and, for the catalogue job, the Library of
// Congress (no key).

import { aniListInfo } from './anilist-info.ts';
import { notTheSeries, seriesIdentity, type BookFacts, type SeriesIdentity } from './book-identity.ts';
import { creatorsOf } from './creators.ts';
import { imageSize, isPlaceholderCover, toIsbn10 } from './cover-sources.ts';
import { oneShotOfSeries } from './english-index.ts';
import {
  edgeIsbns,
  type LineBook,
  listingFitsSlot,
  neighbourIsbns,
  plainFirstVolume,
  renamedVolume,
} from './isbn-neighbours.ts';
import { exactContents } from './exact-contents.ts';
import { betterDate, isbnGate, mayBeSaved, mayReplace, openGate, type IsbnGate } from './isbn-gate.ts';
import { fetchLibraryOfCongress } from './library-of-congress.ts';
import { mangaUpdatesInfo } from './mangaupdates.ts';
import { normalizeTitle } from './titles.ts';
import { wikipediaVolumes } from './wikipedia.ts';
import {
  isDigitalIsbn,
  mangaPublisherFits,
  matchKey,
  mergeOmnibuses,
  notMangaBook,
  oddPublisherIsbn,
  ownNames,
  shortenedNames,
  shortNames,
  OPEN_LIBRARY_FIELDS,
  openLibraryListings,
  parseOmnibuses,
  lineGaps,
  lineSearchName,
  type ShelfRow,
  isRebindIsbn,
  parseVolumes,
  publisherGroup,
  searchNames,
  singleVolume,
  strayIsbns,
  subtitleTwins,
  titleCase,
  type BookListing,
  type CollectedEdition,
  type ParsedOmnibus,
  type ParsedVolume,
} from './volume-parse.ts';

export const ISBN_LIST = 'ISBN_LIST';

export type SeriesNames = {
  title_english: string | null;
  title_display: string;
  title_romaji: string | null;
  /**
   * Set for a series that is one English edition of a work printed more than once (Pretty
   * Guardian Sailor Moon, Kodansha's reprint): only that publisher's books are looked up, and
   * Wikipedia, whose list covers another edition, is skipped.
   */
  publisher_en?: string | null;
  /** 'ISBN_LIST': the volumes were entered as a list of ISBNs, so nothing is looked up. */
  format?: string | null;
  /** Set for a series linked to AniList: its writers and artists are looked up there. */
  anilist_id?: number | null;
};

/** The bits of a Supabase client this module uses (supabase-js in the app, npm:@supabase/supabase-js on the server). */
// eslint-disable-next-line @typescript-eslint/no-explicit-any
export type Db = { from: (table: string) => any; rpc?: (name: string, args: Record<string, unknown>) => any };

const API = 'https://www.googleapis.com/books/v1/volumes';
const PAGE = 40;
const MAX_PAGES = 4; // up to 160 listings; Wikipedia and Open Library cover the rest
// Set once Google says the daily limit is used up: the rest of this run carries on without it.
let googleOutUntil = 0;
const googleOut = () => Date.now() < googleOutUntil;
// Sources that turned requests away during the current lookup, reported to the person.
let trouble = new Set<string>();
// What the searches said about each ISBN they turned up, for the check before it is saved.
const seenListings = new Map<string, { facts: BookFacts | null; source: string }>();
/** Remembers what a source said about its books. */
function note(source: string, listings: BookListing[]): BookListing[] {
  if (seenListings.size > 20000) seenListings.clear();
  for (const l of listings)
    if (l.isbn13 && !seenListings.has(l.isbn13))
      seenListings.set(l.isbn13, {
        facts: { title: l.title, subtitle: l.subtitle, authors: l.authors, publisher: l.publisher },
        source,
      });
  return listings;
}
// "edition" catches named lines (collector's, Black Edition, All-in-One, anniversary).
const COLLECTED_QUERIES = ['omnibus', 'deluxe', '"in-1"', 'edition'];
const VARIANT_PAGES = 2; // other spellings of the name: enough to catch volumes listed only under that spelling

type GoogleItem = {
  saleInfo?: { isEbook?: boolean };
  volumeInfo?: {
    title?: string;
    subtitle?: string;
    language?: string;
    publisher?: string;
    authors?: string[];
    publishedDate?: string;
    industryIdentifiers?: { type: string; identifier: string }[];
    imageLinks?: { thumbnail?: string; smallThumbnail?: string };
  };
};

async function fetchListings(
  key: string,
  title: string,
  maxPages = MAX_PAGES,
  extra = '',
  pageSize = PAGE,
): Promise<BookListing[]> {
  const out: BookListing[] = [];
  for (let page = 0; page < maxPages; page++) {
    if (googleOut()) {
      trouble.add('Google Books has reached its daily limit (it resets at midnight Pacific time)');
      break;
    }
    const params = new URLSearchParams({
      q: `intitle:"${title.replace(/"/g, '')}"${extra ? ` ${extra}` : ''}`,
      printType: 'books',
      langRestrict: 'en',
      maxResults: String(pageSize),
      startIndex: String(page * pageSize),
      fields:
        'totalItems,items(saleInfo(isEbook),volumeInfo(title,subtitle,authors,language,publisher,publishedDate,industryIdentifiers,imageLinks))',
    });
    if (key) params.set('key', key); // without a key Google still answers, with a lower daily limit
    const res = await fetch(`${API}?${params}`);
    const json = await res.json();
    if (!res.ok) {
      const msg: string = json?.error?.message ?? `Google Books request failed (${res.status})`;
      if (res.status === 429) {
        // Daily limit used up: Google is an extra source, so carry on without it for an hour.
        googleOutUntil = Date.now() + 3600e3;
        trouble.add('Google Books has reached its daily limit (it resets at midnight Pacific time)');
        break;
      }
      if (res.status === 400 || res.status === 403)
        throw new Error(`Google Books refused the request: ${msg}. Check the API key.`);
      throw new Error(msg);
    }
    const items: GoogleItem[] = json.items ?? [];
    for (const it of items) {
      const v = it.volumeInfo;
      if (!v?.title) continue;
      // An ebook edition has its own ISBN, which no shelf copy carries (and cover sites rarely have).
      if (it.saleInfo?.isEbook) continue;
      const isbn13 = v.industryIdentifiers?.find((i) => i.type === 'ISBN_13')?.identifier ?? null;
      // Google doesn't always mark an ebook as one; its ISBN does (see isDigitalIsbn).
      if (isDigitalIsbn(isbn13)) continue;
      // A light novel or audiobook with the manga's name (Yen On's "Overlord, Vol. 5").
      if (notMangaBook({ publisher: v.publisher })) continue;
      out.push({
        title: v.title,
        subtitle: v.subtitle,
        language: v.language,
        publisher: v.publisher,
        ...(v.authors?.length ? { authors: v.authors } : {}),
        publishedDate: v.publishedDate,
        isbn13,
        thumbnail:
          (v.imageLinks?.thumbnail ?? v.imageLinks?.smallThumbnail ?? null)?.replace(/^http:/, 'https:') ?? null,
      });
    }
    if (items.length < pageSize || (page + 1) * pageSize >= (json.totalItems ?? 0)) break;
  }
  return note('google books', out);
}

const OPEN_LIBRARY = 'https://openlibrary.org/search.json';

/**
 * Whether Penguin Random House has a real cover for this ISBN (it distributes most English
 * manga in print): true for a cover, false for its "Cover Coming Soon" stand-in, null when it
 * couldn't be asked. The stand-in often means an ebook ISBN, but also a book PRH doesn't carry
 * (Tokyopop) or one too new for a picture, so it's only a hint.
 */
export async function hasPrintCover(isbn: string): Promise<boolean | null> {
  const url = `https://images.penguinrandomhouse.com/cover/${isbn}`;
  // A plain timer, not AbortSignal.timeout: the phone's JavaScript engine may not have it.
  const abort = new AbortController();
  const timer = setTimeout(() => abort.abort(), 8000);
  try {
    const res = await fetch(url, { signal: abort.signal });
    if (!res.ok) {
      await res.body?.cancel();
      return res.status === 404 ? false : null;
    }
    const size = imageSize(new Uint8Array(await res.arrayBuffer()));
    return size ? !isPlaceholderCover(url, size.width, size.height) : null;
  } catch {
    return null;
  } finally {
    clearTimeout(timer);
  }
}

/** Books out before this rarely had an ebook of their own, and old ones often have no picture. */
const EBOOK_ERA = '2012-01-01';
/** ISBN blocks first used in 2017 or later: an earlier date on one is the paperback's, not its own. */
const EBOOK_ERA_ISBN = /^(?:979|978197[45])/;

/** Whether Amazon has a picture under this ISBN-10; null when it couldn't be asked. */
async function hasAmazonCover(isbn: string): Promise<boolean | null> {
  const abort = new AbortController();
  const timer = setTimeout(() => abort.abort(), 8000);
  try {
    const url = `https://m.media-amazon.com/images/P/${toIsbn10(isbn)}.01._SCLZZZZZZZ_.jpg`;
    const res = await fetch(url, { signal: abort.signal });
    if (!res.ok) {
      await res.body?.cancel();
      return null;
    }
    const size = imageSize(new Uint8Array(await res.arrayBuffer()));
    return size ? !isPlaceholderCover(url, size.width, size.height) : null;
  } catch {
    return null;
  } finally {
    clearTimeout(timer);
  }
}

/**
 * Tokyopop's last ISBN block. It gave numbers, and catalogues made records, for volumes it never
 * printed (Rave Master 35, Future Diary 11: it closed in 2011). None of those has a picture, and of
 * its 984 saved on Jan 2, 2027 only 30 had none. Wikipedia lists the few real ones among them.
 */
const TOKYOPOP_LAST = '97814278';
const maybeNeverPrinted = (isbn: string) =>
  isbn.startsWith(TOKYOPOP_LAST) && seenListings.get(isbn)?.source !== 'wikipedia';

/** 'unsure': it can't be told for now: a cover site didn't answer, or the book may never have come out. */
export type PrintVerdict = 'print' | 'ebook' | 'unsure';

/**
 * Whether an ISBN is a printed book's or an ebook's. Seven Seas, Yen Press, VIZ and Kodansha
 * number their ebooks like their print books, so the number alone can't tell (isDigitalIsbn
 * knows only the blocks that never hold print). The cover sites can: Penguin Random House and
 * Amazon's ISBN-10 pictures carry print books, and have none for an ebook (No Longer Heroine 1:
 * a picture for the paperback 978-1-9753-4648-5, none for the ebook 978-1-9753-4649-2). On
 * Dec 26, 2026 all 19,385 saved ISBNs were checked this way: of 913 with no picture, Google
 * Books sold 607 as ebooks, against 1 of about 170 checked that had one.
 *
 * Without a picture, a book counts as print only when that proves nothing: it isn't out yet (or
 * barely), or it's from before publishers sold ebooks. An undated one is held back until it has
 * a date or a picture.
 */
export async function printVerdict(isbn: string, releaseDate: string | null): Promise<PrintVerdict> {
  if (isDigitalIsbn(isbn)) return 'ebook';
  const settled = new Date(Date.now() - 60 * 864e5).toISOString().slice(0, 10);
  if (releaseDate && releaseDate > settled) return 'print';
  if (releaseDate && releaseDate < EBOOK_ERA && !EBOOK_ERA_ISBN.test(isbn))
    return maybeNeverPrinted(isbn) && !(await hasAmazonCover(isbn)) ? 'unsure' : 'print';
  const prh = await hasPrintCover(isbn);
  if (prh) return 'print';
  // Amazon has no ISBN-10 for 979-8 books: Penguin Random House's answer decides.
  const amazon = isbn.startsWith('978') ? await hasAmazonCover(isbn) : false;
  if (amazon) return 'print';
  return prh === null || amazon === null ? 'unsure' : 'ebook';
}

/** Whether an ISBN is most likely an ebook's (see printVerdict). */
export async function likelyEbook(isbn: string, releaseDate: string | null): Promise<boolean> {
  return (await printVerdict(isbn, releaseDate)) === 'ebook';
}

/** At most this many new ISBNs are checked per saved line; the rest wait for the next lookup. */
const MAX_SAVE_CHECKS = 120;

/**
 * The last check before saving, for every source (Wikipedia's lists too, which often give
 * Kodansha's ebook ISBNs): a book whose ISBN isn't clearly print is saved without it, and
 * without the cover that came with it. `saved`: the ISBN each number has now, not checked again.
 * One that may never have been printed isn't listed at all when it would be the series' last.
 */
export async function printIsbnsOnly<T extends ParsedVolume>(
  found: T[],
  saved: ReadonlyMap<number, string | null> = new Map(),
): Promise<T[]> {
  const fresh = found.filter((v) => v.isbn && saved.get(v.number) !== v.isbn);
  const ok = new Set<string>();
  const queue = fresh.slice(0, MAX_SAVE_CHECKS);
  const worker = async () => {
    for (let v = queue.shift(); v; v = queue.shift())
      if ((await printVerdict(v.isbn!, v.releaseDate)) === 'print') ok.add(v.isbn!);
  };
  await Promise.all([worker(), worker(), worker(), worker(), worker(), worker()]);
  const held = new Set(fresh.filter((v) => !ok.has(v.isbn!)));
  if (!held.size) return found;
  const last = Math.max(0, ...saved.keys(), ...found.filter((v) => !held.has(v)).map((v) => v.number));
  return found.flatMap((v) => {
    if (!held.has(v)) return [v];
    return v.number > last && maybeNeverPrinted(v.isbn!) ? [] : [{ ...v, isbn: null, coverUrl: null }];
  });
}

/** At most this many books get the ebook check per lookup. */
const MAX_EBOOK_CHECKS = 40;

/** Volumes with a likely ebook's ISBN lose it (and its cover), so the print one is looked for. */
async function withoutEbooks(volumes: ParsedVolume[], trusted: ParsedVolume[]): Promise<ParsedVolume[]> {
  const sure = new Set(trusted.map((v) => v.isbn).filter(Boolean));
  const queue = volumes.filter((v) => v.isbn && !sure.has(v.isbn)).slice(0, MAX_EBOOK_CHECKS);
  const ebooks = new Set<string>();
  const worker = async () => {
    for (let v = queue.shift(); v; v = queue.shift())
      if (await likelyEbook(v.isbn!, v.releaseDate)) ebooks.add(v.isbn!);
  };
  await Promise.all([worker(), worker(), worker(), worker()]);
  return ebooks.size
    ? volumes.map((v) => (v.isbn && ebooks.has(v.isbn) ? { ...v, isbn: null, coverUrl: null } : v))
    : volumes;
}

/** Whether any saved single of the series has a print cover at Penguin Random House. */
async function anySinglePrinted(db: Db, seriesId: string): Promise<boolean> {
  const { data } = await db
    .from('volumes')
    .select('isbn')
    .eq('series_id', seriesId)
    .eq('edition', 'standard')
    .not('isbn', 'is', null)
    .limit(MAX_PRINT_CHECKS);
  const isbns = ((data ?? []) as { isbn: string }[]).map((r) => r.isbn);
  const printed = await Promise.all(isbns.map((isbn) => hasPrintCover(isbn)));
  return printed.some((p) => p === true);
}

/** At most this many volumes get the print check per lookup, to stay quick and polite. */
const MAX_PRINT_CHECKS = 12;

/**
 * Catalogues list a volume's ebook and print book with their own ISBNs, and either can be
 * picked. Where a volume had another ISBN to choose from, the picked one is checked at Penguin
 * Random House: when it has no cover there and the other one does, the other one (most likely
 * the print book) is taken instead. Otherwise nothing changes, so a new print book that has no
 * picture yet, or a publisher PRH doesn't carry, keeps its ISBN. Volumes from Wikipedia's list
 * are left alone (it names the print ISBN).
 */
async function preferPrintIsbns(
  volumes: ParsedVolume[],
  listings: BookListing[],
  names: string[],
  wiki: ParsedVolume[],
  finishedCount?: number | null,
): Promise<ParsedVolume[]> {
  const chosen = new Set(volumes.map((v) => v.isbn).filter(Boolean));
  if (!chosen.size) return volumes;
  const fromWiki = new Set(wiki.filter((v) => v.isbn).map((v) => v.number));
  // The same search without the picked ISBNs: what each volume would have been otherwise.
  const others = new Map(
    parseVolumes(
      listings.filter((l) => !l.isbn13 || !chosen.has(l.isbn13)),
      names,
      [],
      finishedCount,
    )
      .filter((v) => v.isbn)
      .map((v) => [v.number, v]),
  );
  const todo = volumes
    .filter((v) => v.isbn && !fromWiki.has(v.number) && others.has(v.number))
    .slice(0, MAX_PRINT_CHECKS);
  if (!todo.length) return volumes;
  const swaps = new Map<number, ParsedVolume>();
  await Promise.all(
    todo.map(async (v) => {
      if ((await hasPrintCover(v.isbn!)) !== false) return;
      const other = others.get(v.number)!;
      if ((await hasPrintCover(other.isbn!)) === true) swaps.set(v.number, other);
    }),
  );
  if (!swaps.size) return volumes;
  return volumes.map((v) => {
    const o = swaps.get(v.number);
    return o ? { ...v, isbn: o.isbn, coverUrl: o.coverUrl } : v;
  });
}

/** Open Library only searches for 3 characters or more (letters and digits, not spaces). */
export function openLibraryQueryOk(value: string): boolean {
  return value.replace(/[\s\p{P}]/gu, '').length >= 3;
}

/**
 * A name as an Open Library q search takes it: * and ? are wildcards there, and one before a word
 * makes it time out every time ("(*but with Zero Likability)", an other name of Re-Living My Life
 * with a Boyfriend Who Doesn't Remember Me), which read as an outage on every lookup.
 */
export function openLibraryQuery(value: string): string {
  return value.replace(/[*?]+/g, ' ').replace(/\s+/g, ' ').trim();
}

/** Whether an Open Library answer means it was down or limiting (try later), not a bad query. */
export function openLibraryOutage(status: number | undefined): boolean {
  return status === undefined || status === 429 || status >= 500;
}

/** Publishers of printed manga, as Open Library's catalogue spells them, for narrowing a search. */
const SEARCHED_PUBLISHERS = [
  'viz', 'tokyopop', 'seven seas', 'yen', 'kodansha', 'dark horse', 'vertical', 'square enix', 'digital manga', 'del rey',
  'sublime', 'one peace', 'udon', 'titan', 'ghost ship', 'denpa', 'drawn & quarterly', 'fantagraphics', 'cmx', 'adv manga',
  'media blasters', 'aurora', 'go comi', 'netcomics', 'ize', 'tapas', 'webtoon', 'inklore', 'abrams', 'penguin', 'random house',
];

/**
 * A search narrowed to publishers of manga and the series' own. Open Library gives up after about
 * ten seconds, and a name of common words ("Heart on Fire") matches so many books that it always
 * does: the series was tried again every day, and never got further.
 */
export function narrowedQuery(value: string, publishers: readonly string[] = []): string {
  const own = publishers.map((p) => p.replace(/[^\p{L}\p{N}&' ]+/gu, ' ').trim().toLowerCase()).filter((p) => p.length >= 3);
  const names = [...new Set([...SEARCHED_PUBLISHERS, ...own])];
  return `${value} publisher:(${names.map((n) => `"${n}"`).join(' OR ')})`;
}

/** Open Library search: `title` matches the title field, `q` also matches other spellings it has on file. */
async function fetchOpenLibrary(
  field: 'title' | 'q',
  value: string,
  publisher = '',
  author = '',
  own: readonly string[] = [],
): Promise<BookListing[]> {
  const params = new URLSearchParams({
    [field]: openLibraryQuery(value),
    ...(publisher ? { publisher } : {}),
    ...(author ? { author } : {}),
    fields: OPEN_LIBRARY_FIELDS,
    limit: '200',
  });
  // Open Library turns away a q search shorter than 3 characters (422) every time, so a short
  // name ("X", "MV", "K2") read as an outage on every lookup and the health check never saved
  // (X, Mixed Vegetables and Kill Me, Kiss Me): it isn't sent. A title search of "X" works.
  if (field === 'q' && !openLibraryQueryOk(value)) return [];
  if (!openLibraryQuery(value)) return [];
  let res = await fetch(`${OPEN_LIBRARY}?${params}`).catch(() => null);
  // Not after a 429: that asks for fewer requests. An ISBN's search can't be narrowed.
  if (openLibraryOutage(res?.status) && res?.status !== 429 && !publisher && !author && !value.startsWith('isbn:')) {
    await res?.body?.cancel();
    params.delete(field);
    params.set('q', narrowedQuery(openLibraryQuery(value), own));
    res = await fetch(`${OPEN_LIBRARY}?${params}`).catch(() => null);
  }
  if (!res?.ok) {
    // Any other refusal of the request itself (4xx but 429) is an answer, not an outage.
    if (!openLibraryOutage(res?.status)) {
      await res?.body?.cancel();
      return [];
    }
    trouble.add(
      res?.status === 429 ? 'Open Library is limiting requests right now' : "Open Library couldn't be reached",
    );
    await res?.body?.cancel();
    return [];
  }
  const json = await res.json();
  return note('open library', openLibraryListings(json.docs ?? []));
}

/**
 * Finds English volumes from Google Books and Open Library, matching any of the series' names.
 * Both catalogues are searched with every Latin-script name (English, romaji, synonyms) and
 * with respaced spellings ("YuYu Hakusho"), because a catalogue often files later volumes
 * under a different spelling from earlier ones. The English name gets the deepest search.
 */
/**
 * When the matching rules last improved: lists checked before then are read again, on the
 * series' next open in the app and by the hourly job (oldest first), so a fix reaches every
 * series without opening each one.
 */
export const LIST_RULES_UPDATED_AT = Date.parse('2026-12-21T01:00:00Z');

export type EnglishEditions = {
  volumes: ParsedVolume[];
  omnibuses: ParsedOmnibus[];
  /** Wikipedia, the most reliable source, couldn't be reached this time. */
  wikipediaFailed?: boolean;
  /** Sources that were limited or unreachable, in words for the person. */
  problems?: string[];
  /** The list came from Wikipedia (so its shape, e.g. 2-in-1s only, can be trusted). */
  fromWikipedia?: boolean;
  /** Volumes Wikipedia says came out in English only as ebooks. */
  digital?: number[];
  /** The series' name as the books write it, when it differs from AniList's (see subtitleTwins). */
  bookNames?: string[];
  /** The same volumes from another publisher (see otherPrintings). */
  printings?: Printing[];
};

/** A volume printed again by another publisher, under an ISBN of its own. */
export type Printing = {
  number: number;
  isbn: string;
  publisher: string;
  releaseDate: string | null;
  approximateDate: boolean;
};

/**
 * Volumes that came out in English from more than one publisher (Tokyopop, then Kodansha): the
 * list keeps one book per volume, and the others are kept as printings of it. Only where both
 * books name a known manga publisher and the two differ, since a second ISBN from the same
 * publisher is most often the ebook.
 */
export function otherPrintings(volumes: ParsedVolume[], listings: BookListing[], names: string[]): Printing[] {
  const group = new Map(listings.filter((l) => l.isbn13).map((l) => [l.isbn13!, publisherGroup(l.publisher)]));
  const chosen = new Map(volumes.filter((v) => v.isbn).map((v) => [v.number, v.isbn!]));
  const out = new Map<string, Printing>();
  for (const g of new Set(group.values())) {
    if (!g) continue;
    // Read a publisher's books on their own: the full list picks one book per number.
    const own = parseVolumes(
      listings.filter((l) => l.isbn13 && group.get(l.isbn13) === g),
      names,
    );
    for (const v of own) {
      const main = chosen.get(v.number);
      const mainGroup = main ? group.get(main) : null;
      if (!v.isbn || v.inferred || !mainGroup || mainGroup === g || isDigitalIsbn(v.isbn)) continue;
      out.set(v.isbn, {
        number: v.number,
        isbn: v.isbn,
        publisher: g,
        releaseDate: v.releaseDate,
        approximateDate: v.approximateDate,
      });
    }
  }
  return [...out.values()];
}

export type LookupOptions = {
  /** Google Books API key; without one, Google Books is skipped. */
  googleKey?: string;
  /** Pages of Google results for the main name (40 listings each). */
  googlePages?: number;
  /** false: don't use Google at all (the background job leaves its daily limit to the app). */
  google?: boolean;
  /**
   * Google Books key for one search, made only when the other sources have no book at all (with
   * google: false): the catalogue job's share of the daily limit.
   */
  googleIfEmpty?: string;
  /**
   * One Library of Congress search when no book found has an ISBN. Only for the catalogue job,
   * which looks series up slowly enough for the Library's limit (see LIBRARY_GAP_MS).
   */
  libraryIfEmpty?: boolean;
  /** Volumes out in English by MangaUpdates' count: the Library also lists ones still to come. */
  releasedCount?: number | null;
  /** Also ask MangaUpdates for other names and the English volume count (server only). */
  mangaUpdates?: boolean;
  /** false: skip the Penguin Random House check that prefers print ISBNs over ebook ones. */
  printCheck?: boolean;
  /**
   * Family names of the writer and artist: Open Library is also searched by name and author,
   * which finds books whose name is a common word ("Model") buried under unrelated books.
   */
  authors?: string[];
  /** The series is one book: a listing titled with its name minus the subtitle also counts. */
  oneVolume?: boolean;
  /** The series is finished at this many volumes: higher numbers are a sequel's. */
  finishedCount?: number | null;
  /**
   * The series is known to have more than one volume: a listing that doesn't say which volume
   * it is can't be taken for volume 1 (it may be another book with the same name).
   */
  multiVolume?: boolean;
  /** Publishers of the printed English edition, from MangaUpdates (see mangaPublisherFits). */
  publishers?: string[];
  /**
   * The name without its English subtitle ("Higehiro"), when no other series goes by it: looked
   * for only when nothing is found under the full name.
   */
  shortNames?: string[];
  /** Year the series began: a book published before it is another book with the same name. */
  startYear?: number | null;
  /**
   * When to stop looking missing books up one by one (a Date.now() time). What was found is kept
   * and the rest is left for the next lookup. For jobs cut off at a time limit.
   */
  searchUntil?: number;
  /** Who the series is (see book-identity.ts): books that are clearly another's are left out. */
  identity?: SeriesIdentity;
};

export async function findEnglishVolumes(
  series: SeriesNames,
  otherNames: string[] = [],
  options: LookupOptions = {},
): Promise<EnglishEditions> {
  trouble = new Set();
  otherNames = ownNames([series.title_english, series.title_display, series.title_romaji], otherNames);
  const publisher = series.publisher_en?.trim() ?? '';
  const onlyPublisher = publisher ? ` inpublisher:"${publisher.replace(/"/g, '')}"` : '';
  const googleKey = options.googleKey ?? '';
  const allNames = [series.title_english, series.title_display, series.title_romaji, ...otherNames].filter(
    Boolean,
  ) as string[];
  const queries = searchNames(allNames);
  if (!queries.length) return { volumes: [], omnibuses: [] };

  const { identity } = options;
  const own = (found: BookListing[]) =>
    identity ? found.filter((l) => !notTheSeries({ ...l, isbn: l.isbn13 }, identity)) : found;

  const google = (async () => {
    const out: BookListing[] = [];
    if (!googleKey || options.google === false) return out; // optional: Wikipedia and Open Library work without it
    try {
      for (const [i, q] of queries.entries())
        out.push(
          ...(await fetchListings(
            googleKey,
            q,
            i === 0 ? (options.googlePages ?? MAX_PAGES) : VARIANT_PAGES,
            onlyPublisher.trim(),
          )),
        );
      // Collected editions are easily buried under the singles' many listings: ask for them directly.
      for (const kind of COLLECTED_QUERIES)
        out.push(...(await fetchListings(googleKey, queries[0], 1, `${kind}${onlyPublisher}`)));
    } catch (e) {
      // Google is an extra source: Wikipedia and Open Library still give the list.
      trouble.add(`Google Books didn't answer (${e instanceof Error ? e.message : e})`);
    }
    return out;
  })();
  // Books that name a publisher the series could be from, for searches by a shorter name.
  const fitting = (found: BookListing[]) =>
    found.filter((l) => l.publisher && mangaPublisherFits(l.publisher, options.publishers ?? []));
  const openLibrary = (async () => {
    const requests: ['title' | 'q', string, string?][] = [
      ['title', queries[0]],
      ...queries.map((q) => ['q', q] as ['q', string]),
      ...COLLECTED_QUERIES.map((kind) => ['q', `${queries[0]} ${kind}`] as ['q', string]),
      ...(options.authors ?? []).slice(0, 2).map((a) => ['title', queries[0], a] as ['title', string, string]),
    ];
    const out: BookListing[] = [];
    // A few at a time, to stay polite to Open Library.
    for (let i = 0; i < requests.length; i += 3) {
      const batch = await Promise.all(
        requests
          .slice(i, i + 3)
          .map(([f, v, a]) => fetchOpenLibrary(f, v, publisher, a, options.publishers).catch(() => [] as BookListing[])),
      );
      out.push(...batch.flat());
    }
    // Open Library files some books without the leading "The" ("Great Jahy Will Not Be
    // Defeated! 03"), and a search has to match every word. The name is less telling without
    // it (Valiant's comic Shadowman for The Shadowman), so the publisher has to fit.
    for (const q of queries.filter((n) => /^the\s+\S/i.test(n)).slice(0, 2))
      out.push(...fitting(await fetchOpenLibrary('q', q.replace(/^the\s+/i, ''), publisher).catch(() => [])));
    return out;
  })();

  const [g, o, wikiFound] = await Promise.all([
    google,
    openLibrary,
    publisher
      ? Promise.resolve({ volumes: [], omnibuses: [] } as Awaited<ReturnType<typeof wikipediaVolumes>>)
      : wikipediaVolumes(allNames),
  ]);
  // A one-book series never has a numbered Wikipedia list of its own: a list with several
  // volumes is the series it spun off from (Death Note for Death Note Short Stories).
  for (const v of [...wikiFound.volumes, ...wikiFound.omnibuses])
    if (v.isbn) seenListings.set(v.isbn, { facts: seenListings.get(v.isbn)?.facts ?? null, source: 'wikipedia' });
  const wiki =
    options.oneVolume && wikiFound.volumes.length > 1 ? { ...wikiFound, volumes: [], omnibuses: [] } : wikiFound;
  // A book older than the series is another book with the same name (a 1966 "Pokémon" title).
  const startYear = options.startYear ?? 0;
  const listings = own([...g, ...o]).filter(
    (l) => !startYear || !l.publishedDate || Number(l.publishedDate.slice(0, 4)) >= startYear,
  );
  // The books may write the main name differently from AniList ("Alice in the Country of
  // Hearts: My Fanatic Rabbit" for AniList's "...of the Heart: ..."): same subtitle, same series.
  const bookNames = subtitleTwins(listings, allNames);
  allNames.push(...bookNames);
  let omnibuses = mergeOmnibuses(wiki.omnibuses, parseOmnibuses(listings, allNames));
  // Wikipedia shows the English release is omnibus-only: don't guess singles from stray listings.
  const omnibusOnly = wiki.omnibuses.length > 0 && wiki.volumes.length === 0;
  if (wiki.failed) trouble.add("Wikipedia couldn't be reached, so the list may be incomplete");
  let volumes = omnibusOnly ? [] : parseVolumes(listings, allNames, wiki.volumes, options.finishedCount);
  // Volumes Wikipedia says came out in English only as ebooks have no printed single, though a
  // store may list the ebook with an ISBN (Initial D 48, whose listing also filled 34-47 in as
  // empty slots): left out.
  const digital = new Set(wiki.digital ?? []);
  if (digital.size) volumes = volumes.filter((v) => !digital.has(v.number));
  if (options.printCheck !== false)
    volumes = await preferPrintIsbns(volumes, listings, allNames, wiki.volumes, options.finishedCount);
  // Nothing found: the books may be listed under the name without its subtitle ("Higehiro
  // Volume 1"). Only numbered books from a publisher that fits count, as the name is shorter.
  if (!volumes.length && !omnibuses.length && !wiki.failed)
    for (const short of options.shortNames ?? []) {
      const found = own(fitting(await fetchOpenLibrary('q', short, publisher).catch(() => []))).filter(
        (l) => !startYear || !l.publishedDate || Number(l.publishedDate.slice(0, 4)) >= startYear,
      );
      volumes = parseVolumes(found, [...allNames, short], [], options.finishedCount);
      if (!volumes.length) continue;
      listings.push(...found);
      allNames.push(short);
      bookNames.push(short);
      break;
    }
  // No ISBN from any of them: one search at the Library of Congress. Wikipedia may have listed the
  // volumes without ISBNs, so its answer is read together with what was found.
  if (options.libraryIfEmpty && ![...volumes, ...omnibuses].some((v) => v.isbn)) {
    const found = own(
      note(
        'library of congress',
        await fetchLibraryOfCongress(queries[0], {
          publishers: options.publishers,
          startYear,
          releasedCount: options.releasedCount,
        }),
      ),
    );
    if (found.length) {
      listings.push(...found);
      omnibuses = mergeOmnibuses(wiki.omnibuses, parseOmnibuses(listings, allNames));
      if (!omnibusOnly)
        volumes = parseVolumes(listings, allNames, wiki.volumes, options.finishedCount).filter(
          (v) => !digital.has(v.number),
        );
    }
  }
  // Still nothing: one search at Google Books, which lists many English books Open Library
  // doesn't. It's an extra, so its daily limit running out isn't reported as an outage.
  if (options.googleIfEmpty && !volumes.length && !omnibuses.length && !googleOut()) {
    const reported = new Set(trouble);
    const found = own(fitting(await fetchListings(options.googleIfEmpty, queries[0], 1).catch(() => []))).filter(
      (l) => !startYear || !l.publishedDate || Number(l.publishedDate.slice(0, 4)) >= startYear,
    );
    trouble = reported;
    listings.push(...found);
    omnibuses = parseOmnibuses(found, allNames);
    volumes = parseVolumes(found, allNames, [], options.finishedCount).filter((v) => !digital.has(v.number));
  }
  // Nothing numbered: a series printed as one book is listed under its name alone. A series
  // known to have several volumes isn't: an unnumbered listing could be any of them, or another
  // book with the same name, so no volume is guessed from it.
  if (!volumes.length && !omnibuses.length && !options.multiVolume) {
    // Only the name says it's this series, so its publisher has to fit too: the romance novel a
    // manga was adapted from has the same title.
    const likely = listings.filter((l) => mangaPublisherFits(l.publisher, options.publishers ?? []));
    const one = singleVolume(likely, allNames, options.oneVolume);
    if (one) volumes = [one];
  }
  if (options.printCheck !== false) volumes = await withoutEbooks(volumes, wiki.volumes);
  return {
    volumes,
    omnibuses,
    wikipediaFailed: wiki.failed,
    fromWikipedia: wiki.volumes.length + wiki.omnibuses.length > 0,
    digital: [...digital],
    problems: [...trouble],
    bookNames,
    printings: otherPrintings(volumes, listings, allNames),
  };
}

export type SyncResult = {
  found: number;
  added: number;
  updated: number;
  wikipediaFailed?: boolean;
  /** Missing ISBNs found by looking each volume up on its own. */
  isbnsFound?: number;
  /** What MangaUpdates gave: the English volume count, 'no count', or 'failed'. */
  mangaUpdates?: number | string;
  /** Sources that were limited or unreachable, in words for the person. */
  problems?: string[];
};

type ExistingRow = {
  id: string;
  number: number;
  source: string;
  release_date: string | null;
  date_approximate: boolean;
  isbn: string | null;
  cover_url: string | null;
  covers_from: number | null;
  covers_to: number | null;
};

/**
 * The found books without the ones that are another series' or another book (see isbn-gate.ts). A
 * book not confirmed doesn't take the place of a saved one, unless that one is known to be wrong.
 */
export async function ownBooksOnly<T extends ParsedVolume>(
  found: T[],
  existing: ReadonlyMap<number, { isbn: string | null }>,
  edition: string,
  gate: IsbnGate,
): Promise<T[]> {
  const book = (number: number, isbn: string | null) => (isbn ? [{ isbn, edition, number }] : []);
  // The saved ones first: a book found under two numbers keeps the one it has.
  const verdicts = await gate.check([
    ...found.flatMap((v) => book(v.number, v.isbn)),
    ...[...existing].flatMap(([number, row]) => book(number, row.isbn)),
  ]);
  const fits = (v: T) => {
    if (!v.isbn) return true;
    const saved = existing.get(v.number)?.isbn;
    if (saved === v.isbn) return true; // already there: what is wrong among the saved ones is put right on its own
    // A library binding is the same book and passes the check too, but it isn't the one shops sell.
    if (saved && isRebindIsbn(v.isbn) && !isRebindIsbn(saved) && verdicts.get(saved) !== 'refused') return false;
    return mayReplace(
      verdicts.get(v.isbn),
      saved ? { verdict: verdicts.get(saved), settled: gate.settled.has(saved) } : null,
    );
  };
  const last = Math.max(0, ...found.filter(fits).map((v) => v.number));
  return found.flatMap((v) => {
    if (fits(v)) return [v];
    // Only the wrong book named this volume: past the last real one there is no sign it exists.
    if (!existing.has(v.number) && v.number > last && verdicts.get(v.isbn!) === 'refused') return [];
    return [{ ...v, isbn: null, coverUrl: null, releaseDate: null, approximateDate: false, inferred: true }];
  });
}

/** Saves one edition's list (single volumes or omnibuses). */
/**
 * Collected lines whose books another series already holds ("Fruits Basket Collector's
 * Edition", followed as a series of its own): not saved again here, so the same books aren't
 * listed, and marked, in two places. One book of the line found elsewhere is enough, since a
 * line's other books can carry a reprint's ISBN.
 */
export async function linesHeldElsewhere(
  db: Db,
  seriesId: string,
  omnibuses: { line: string; isbn: string | null }[],
): Promise<Set<string>> {
  const isbns = [...new Set(omnibuses.map((o) => o.isbn).filter(Boolean) as string[])];
  if (!isbns.length) return new Set();
  const { data, error } = await db.from('volumes').select('isbn').in('isbn', isbns).neq('series_id', seriesId);
  if (error || !data?.length) return new Set();
  const taken = new Set((data as { isbn: string }[]).map((r) => r.isbn));
  return new Set(omnibuses.filter((o) => o.isbn && taken.has(o.isbn)).map((o) => o.line));
}

/** A series' saved books, by line and number, for the checks below. */
export type SavedBook = { edition: string; number: number; isbn: string | null };

/**
 * Collected lines found again under another line's books: a line the series doesn't have yet
 * whose books carry ISBNs already saved in another line of the same series. Negima! got a
 * second omnibus line ("Negima Magister Negi Magi Omnibus") from listings that spell the name
 * out in full: the same books, so the copy was removed by hand (Dec 19) and the next sweep
 * added it straight back. Classmates' 2-in-1s are its volumes 5 and 6, already saved as singles.
 */
export function repeatedLines(
  saved: readonly SavedBook[],
  found: readonly { line: string; isbn: string | null }[],
): Set<string> {
  const haveLine = new Set(saved.map((b) => b.edition));
  const out = new Set<string>();
  for (const o of found) {
    if (!o.isbn || haveLine.has(o.line)) continue;
    if (saved.some((b) => b.isbn === o.isbn && b.edition !== o.line)) out.add(o.line);
  }
  return out;
}

/** Whether `isbn` is already saved on another book of the series than `edition` no. `number`. */
export function isbnSavedElsewhere(
  saved: readonly SavedBook[],
  edition: string,
  number: number,
  isbn: string | null,
): boolean {
  return Boolean(isbn) && saved.some((b) => b.isbn === isbn && (b.edition !== edition || b.number !== number));
}

/** One book of a line, as saved now or as just found. */
type LineIsbn = { number: number; isbn: string | null; source?: string | null };

/**
 * Settles ISBNs that would end up on two books of one line. Wikipedia's lists repeat one by
 * mistake now and then (Ao Haru Ride 4 was given volume 3's, Black Butler 28 volume 27's), and the
 * second book then showed the first one's ISBN and cover.
 * - `drop`: numbers whose found ISBN isn't to be used. One that already saved the same ISBN is in
 *   `clear` too, so its own can be looked up.
 * - `shared`: the ISBNs concerned, which no other book of the line may take afterwards.
 * An ISBN on three books or more is a collected book's (Genshiken 1-3), so none of them keeps it.
 * Of two, the book it belongs to is the one entered by hand, else the one whose place between its
 * neighbours fits the number best, else the one that has it saved, else the first.
 */
export function settleRepeatedIsbns(
  saved: readonly LineIsbn[],
  found: readonly LineIsbn[],
  fillOnly = false,
): { drop: Set<number>; clear: Set<number>; shared: Set<string> } {
  const drop = new Set<number>();
  const clear = new Set<number>();
  const shared = new Set<string>();
  const rowOf = new Map(saved.map((r) => [r.number, r]));
  const foundOf = new Map(found.map((v) => [v.number, v]));
  const manual = (n: number) => rowOf.get(n)?.source === 'manual' && Boolean(rowOf.get(n)?.isbn);
  /** The ISBN a book has once this list is saved. */
  const after = (n: number): string | null => {
    const row = rowOf.get(n);
    const own = clear.has(n) ? null : (row?.isbn ?? null);
    if (own && (fillOnly || row?.source === 'manual')) return own;
    return (drop.has(n) ? null : foundOf.get(n)?.isbn) || own;
  };
  const numbers = [...new Set([...rowOf.keys(), ...foundOf.keys()])].sort((a, b) => a - b);
  // Refusing a found ISBN can bring back a saved one that is itself repeated: looked at again.
  for (let round = 0; round < 5; round++) {
    const holders = new Map<string, number[]>();
    for (const n of numbers) {
      const isbn = after(n);
      if (isbn) holders.set(isbn, [...(holders.get(isbn) ?? []), n]);
    }
    const repeated = [...holders].filter(([, ns]) => ns.length > 1);
    if (!repeated.length) break;
    const doubtful = new Set(repeated.flatMap(([, ns]) => ns));
    const sure = numbers.flatMap((n) => {
      const isbn = after(n);
      return isbn && !doubtful.has(n) ? [{ number: n, isbn }] : [];
    });
    for (const [isbn, ns] of repeated) {
      shared.add(isbn);
      const byHand = ns.filter(manual);
      let keep: number[] = byHand;
      if (!byHand.length && ns.length === 2) {
        const off = ns.map((n) => distanceFromRun(sure, n, isbn));
        const holds = ns.filter((n) => rowOf.get(n)?.isbn === isbn);
        if (off[0] !== off[1]) keep = [off[0] < off[1] ? ns[0] : ns[1]];
        else keep = [holds.length === 1 ? holds[0] : ns[0]];
      }
      for (const n of ns) {
        if (keep.includes(n)) continue;
        if (foundOf.get(n)?.isbn === isbn) drop.add(n);
        if (rowOf.get(n)?.isbn === isbn) clear.add(n);
      }
    }
  }
  return { drop, clear, shared };
}

/**
 * How far an ISBN is from where book `number` of a run would have it, going by the nearest books
 * on each side (publishers number a run in order, some leaving one between for the ebook).
 * Infinity when neither neighbour is close enough to be of the same run.
 */
function distanceFromRun(line: readonly { number: number; isbn: string }[], number: number, isbn: string): number {
  const at = (i: string) => Number(i.slice(0, 12));
  const below = line.filter((b) => b.number < number).at(-1);
  const above = line.find((b) => b.number > number);
  if (below && above && at(above.isbn) > at(below.isbn) && at(above.isbn) - at(below.isbn) <= 40) {
    const step = (at(above.isbn) - at(below.isbn)) / (above.number - below.number);
    return Math.abs(at(below.isbn) + step * (number - below.number) - at(isbn));
  }
  const off = [below, above].flatMap((b) => {
    if (!b || Math.abs(at(isbn) - at(b.isbn)) > 12) return [];
    return [Math.abs(at(isbn) - at(b.isbn) - (number - b.number))];
  });
  return Math.min(Infinity, ...off);
}

/** Lines that ended ("omnibus:3", series.line_ends): the last book of `edition`, if it ended. */
export function lineEnd(lineEnds: readonly string[] | null | undefined, edition: string): number | null {
  for (const e of lineEnds ?? []) {
    const at = e.lastIndexOf(':');
    if (e.slice(0, at) === edition && Number(e.slice(at + 1)) > 0) return Number(e.slice(at + 1));
  }
  return null;
}

async function saveEdition(
  db: Db,
  seriesId: string,
  edition: string,
  found: (ParsedVolume & { coversFrom?: number | null; coversTo?: number | null })[],
  /** Only add and fill in: used when Wikipedia was unreachable, so weaker sources can't overwrite. */
  fillOnly = false,
  /**
   * The series' books before this sync. No new book is added with an ISBN another book of the
   * series already has (Classmates' vol. 7 found again as "9" from Wikipedia's Japanese count),
   * nor past the end of a line that ended.
   */
  saved: readonly SavedBook[] = [],
  endsAt: number | null = null,
  gate: IsbnGate = openGate,
): Promise<{ added: number; updated: number; shared?: Set<string> }> {
  if (!found.length) return { added: 0, updated: 0 };
  const columns =
    edition !== 'standard'
      ? 'id, number, source, release_date, date_approximate, isbn, cover_url, covers_from, covers_to'
      : 'id, number, source, release_date, date_approximate, isbn, cover_url';
  const existingRes = await db.from('volumes').select(columns).eq('series_id', seriesId).eq('edition', edition);
  if (existingRes.error) {
    if (edition !== 'standard' && /covers_(from|to)/.test(existingRes.error.message)) {
      throw new Error('Run the omnibus database migration (see README) to track omnibus editions.');
    }
    throw new Error(existingRes.error.message);
  }
  const existing = new Map((existingRes.data as unknown as ExistingRow[]).map((v) => [v.number, v]));
  // Printed books only: an ebook's ISBN (and the cover that came with it) is never saved.
  found = await printIsbnsOnly(found, new Map([...existing].map(([n, r]) => [n, r.isbn])));
  found = await ownBooksOnly(found, existing, edition, gate);
  // One ISBN is one book: never saved on two of the line.
  const { drop, clear, shared } = settleRepeatedIsbns([...existing.values()], found, fillOnly);
  if (drop.size) found = found.map((v) => (drop.has(v.number) ? { ...v, isbn: null, coverUrl: null } : v));

  const otherLines = new Set(saved.filter((b) => b.edition !== edition && b.isbn).map((b) => b.isbn));
  let updated = 0;
  for (const n of clear) {
    const row = existing.get(n)!;
    // The cover goes with the ISBN. A reader's marks stay: the volume itself is right.
    const { error } = await db.from('volumes').update({ isbn: null, cover_url: null }).eq('id', row.id);
    if (error) throw new Error(error.message);
    Object.assign(row, { isbn: null, cover_url: null });
    updated++;
  }
  const inserts = [];
  for (const v of found) {
    const source = v.inferred ? 'inferred' : 'imported';
    const range = edition !== 'standard' ? { covers_from: v.coversFrom ?? null, covers_to: v.coversTo ?? null } : {};
    const row = existing.get(v.number);
    if (!row) {
      if (endsAt !== null && v.number > endsAt) continue;
      if (isbnSavedElsewhere(saved, edition, v.number, v.isbn)) continue;
      inserts.push({
        series_id: seriesId,
        number: v.number,
        edition,
        release_date: v.releaseDate,
        date_approximate: v.approximateDate,
        isbn: v.isbn,
        cover_url: v.coverUrl,
        source,
        ...range,
      });
      continue;
    }
    const patch: Record<string, unknown> = {};
    if (row.source === 'manual' || fillOnly) {
      if (!row.release_date && v.releaseDate)
        Object.assign(patch, { release_date: v.releaseDate, date_approximate: v.approximateDate });
      if (!row.isbn && v.isbn && !otherLines.has(v.isbn)) patch.isbn = v.isbn;
      // Never the cover link: on a hand-entered volume that link is treated as one a person chose,
      // and a listing's thumbnail (an Open Library upload, a guide book) must not pass for one.
    } else if (!v.inferred) {
      // A source that doesn't know the date never clears a known one: a book still to come would
      // then count as released. Nor does one that knows only the year blur an exact one.
      // A corrected ISBN brings its own cover.
      // Not one another line of the series already has (an omnibus listed under a single's number).
      const taken = v.isbn !== row.isbn && otherLines.has(v.isbn);
      const newBook = Boolean(row.isbn && v.isbn && v.isbn !== row.isbn && !taken);
      if (
        betterDate(
          { date: row.release_date, approximate: row.date_approximate },
          { date: v.releaseDate, approximate: v.approximateDate },
          newBook,
        )
      )
        Object.assign(patch, { release_date: v.releaseDate, date_approximate: v.approximateDate });
      if (v.isbn && v.isbn !== row.isbn && !taken) Object.assign(patch, { isbn: v.isbn, cover_url: v.coverUrl });
      if (v.coverUrl && !row.cover_url && !taken) patch.cover_url = v.coverUrl;
      if (row.source === 'inferred') patch.source = 'imported';
    }
    // The volumes a hand-entered book holds were set by a person: kept.
    if (
      edition !== 'standard' &&
      row.source !== 'manual' &&
      v.coversFrom != null &&
      (row.covers_from !== v.coversFrom || row.covers_to !== v.coversTo)
    ) {
      Object.assign(patch, range);
    }
    if (Object.keys(patch).length) {
      const { error } = await db.from('volumes').update(patch).eq('id', row.id);
      if (error) throw new Error(error.message);
      updated++;
    }
  }
  if (inserts.length) {
    const { error } = await db
      .from('volumes')
      .upsert(inserts, { onConflict: 'series_id,number,edition', ignoreDuplicates: true });
    if (error) throw new Error(error.message);
  }
  return { added: inserts.length, updated, shared };
}

/**
 * Turns singles back into placeholders when the series came out in print only as collected
 * books: only the singles a collected book exactly holds (see exact-contents). A single that no
 * such book holds, one entered by hand, and one a reader has marked keep their book, so a later
 * run can't take back a single that a guessed or mismatched range seemed to cover (Ranma ½'s
 * 2-in-1s follow the Japanese count; Fullmetal Edition books don't say what they hold).
 */
async function unlistCoveredSingles(db: Db, seriesId: string) {
  const { data, error } = await db
    .from('volumes')
    .select('id, number, edition, isbn, source, covers_from, covers_to')
    .eq('series_id', seriesId);
  if (error || !data) return;
  type Row = {
    id: string;
    number: number;
    edition: string;
    isbn: string | null;
    source: string | null;
    covers_from: number | null;
    covers_to: number | null;
  };
  const rows = data as Row[];
  const exact = exactContents(rows);
  const held = (n: number) => rows.some((r) => exact(r) && r.covers_from! <= n && n <= r.covers_to!);
  const ids = rows
    .filter((r) => r.edition === 'standard' && r.isbn && r.source !== 'manual' && held(r.number))
    .map((r) => r.id);
  if (!ids.length) return;
  const { data: marked } = await db.from('user_volumes').select('volume_id').in('volume_id', ids);
  const keep = new Set(((marked ?? []) as { volume_id: string }[]).map((r) => r.volume_id));
  const clear = ids.filter((id) => !keep.has(id));
  if (clear.length)
    await db.from('volumes').update({ isbn: null, cover_url: null, source: 'inferred' }).in('id', clear);
}

/** Removes singles past `last` that have no book, unless entered by hand or marked by a reader. */
async function dropPastEnd(db: Db, seriesId: string, last: number) {
  const { data } = await db
    .from('volumes')
    .select('id')
    .eq('series_id', seriesId)
    .eq('edition', 'standard')
    .gt('number', last)
    .is('isbn', null)
    .neq('source', 'manual');
  await deleteUnmarked(db, ((data ?? []) as { id: string }[]).map((r) => r.id));
}

/** Deletes volumes, except any a reader marked: the marks would go with them. */
async function deleteUnmarked(db: Db, ids: string[]) {
  if (!ids.length) return;
  const { data: marked, error } = await db.from('user_volumes').select('volume_id').in('volume_id', ids);
  if (error) return;
  const keep = new Set(((marked ?? []) as { volume_id: string }[]).map((r) => r.volume_id));
  const drop = ids.filter((id) => !keep.has(id));
  if (drop.length) await db.from('volumes').delete().in('id', drop);
}

async function dropDigitalSingles(db: Db, seriesId: string, numbers: number[]) {
  const { data } = await db
    .from('volumes')
    .select('id')
    .eq('series_id', seriesId)
    .eq('edition', 'standard')
    .in('number', numbers)
    .neq('source', 'manual');
  await deleteUnmarked(db, ((data ?? []) as { id: string }[]).map((r) => r.id));
}

/**
 * Books saved under an ebook's ISBN (see isDigitalIsbn) before such ISBNs were left out. Past
 * the last printed book of its line, the row goes (a digital-only run, Yozakura Quartet 6-26).
 * Below it, the volume was most likely printed under another ISBN: only the ebook's ISBN and
 * cover are cleared, so the volume is looked up again. Rows entered by hand stay, and so do
 * rows a reader marked, whose mark would go with them: those are left for a person to decide.
 */
async function dropDigitalIsbns(db: Db, seriesId: string) {
  const { data } = await db.from('volumes').select('id, number, edition, isbn, source').eq('series_id', seriesId);
  const rows = (data ?? []) as { id: string; number: number; edition: string; isbn: string | null; source: string }[];
  const digital = rows.filter((r) => r.source !== 'manual' && isDigitalIsbn(r.isbn));
  if (!digital.length) return;
  const { data: marked } = await db
    .from('user_volumes')
    .select('volume_id')
    .in(
      'volume_id',
      digital.map((r) => r.id),
    );
  const keep = new Set(((marked ?? []) as { volume_id: string }[]).map((r) => r.volume_id));
  const lastPrinted = (edition: string) =>
    Math.max(
      0,
      ...rows
        .filter((r) => r.edition === edition && (r.source === 'manual' || (r.isbn && !isDigitalIsbn(r.isbn))))
        .map((r) => r.number),
    );
  const todo = digital.filter((r) => !keep.has(r.id));
  const drop = todo.filter((r) => r.number > lastPrinted(r.edition)).map((r) => r.id);
  const clear = todo.filter((r) => r.number < lastPrinted(r.edition)).map((r) => r.id);
  if (drop.length) await db.from('volumes').delete().in('id', drop);
  if (clear.length)
    await db
      .from('volumes')
      .update({ isbn: null, cover_url: null, cover_path: null, cover_checked_at: null, source: 'inferred' })
      .in('id', clear);
}

/** Books out since this rule began are checked once they've been out long enough to judge. */
const EBOOK_RECHECK_SINCE = '2026-10-27';

/**
 * A book saved before it came out couldn't be checked then (a new book has no picture yet). Two
 * months after its release it can: if it turns out to be an ebook, its ISBN and cover are
 * cleared and the volume, with any marks on it, stays to be looked up again.
 */
async function dropSettledEbooks(db: Db, seriesId: string) {
  const { data } = await db
    .from('volumes')
    .select('id, isbn, release_date')
    .eq('series_id', seriesId)
    .neq('source', 'manual')
    .not('isbn', 'is', null)
    .gte('release_date', EBOOK_RECHECK_SINCE);
  const ids: string[] = [];
  for (const r of ((data ?? []) as { id: string; isbn: string; release_date: string }[]).slice(0, MAX_EBOOK_CHECKS))
    if (await likelyEbook(r.isbn, r.release_date)) ids.push(r.id);
  if (ids.length)
    await db
      .from('volumes')
      .update({ isbn: null, cover_url: null, cover_path: null, cover_checked_at: null, source: 'inferred' })
      .in('id', ids);
}

async function dropStrayIsbns(db: Db, seriesId: string) {
  const { data } = await db
    .from('volumes')
    .select('id, number, isbn, source, release_date')
    .eq('series_id', seriesId)
    .eq('edition', 'standard');
  const rows = (data ?? []) as {
    id: string;
    number: number;
    isbn: string | null;
    source: string;
    release_date: string | null;
  }[];
  const stray = strayIsbns(rows.map((r) => ({ number: r.number, isbn: r.isbn, releaseDate: r.release_date })));
  const ids = rows.filter((r) => stray.has(r.number) && r.source !== 'manual').map((r) => r.id);
  if (!ids.length) return;
  await db
    .from('volumes')
    .update({
      isbn: null,
      cover_url: null,
      cover_path: null,
      cover_checked_at: null,
      release_date: null,
      date_approximate: false,
      source: 'inferred',
    })
    .in('id', ids);
}

/**
 * Saves the other publishers' printings of volumes the series has (volume_printings). One that
 * is a book of its own somewhere in the catalogue (a reprint followed as its own series, like
 * Kodansha's Sailor Moon) or likely an ebook is left out.
 */
async function savePrintings(db: Db, seriesId: string, found: Printing[], gate: IsbnGate): Promise<number> {
  const isbns = found.map((p) => p.isbn);
  const [vols, books, known] = await Promise.all([
    db.from('volumes').select('id, number').eq('series_id', seriesId).eq('edition', 'standard'),
    db.from('volumes').select('isbn').in('isbn', isbns),
    db.from('volume_printings').select('isbn').in('isbn', isbns),
  ]);
  if (vols.error || books.error || known.error) return 0; // before the migration that adds the table
  const have = new Set([...(books.data ?? []), ...(known.data ?? [])].map((r: { isbn: string }) => r.isbn));
  const idOf = new Map(((vols.data ?? []) as { id: string; number: number }[]).map((v) => [v.number, v.id]));
  const rows = [];
  for (const p of found.filter((x) => !have.has(x.isbn) && idOf.has(x.number)).slice(0, MAX_EBOOK_CHECKS)) {
    if ((await printVerdict(p.isbn, p.releaseDate)) !== 'print') continue;
    const checked = await gate.check([{ isbn: p.isbn, edition: 'standard', number: p.number }]);
    if (checked.get(p.isbn) !== 'confirmed') continue;
    rows.push({
      volume_id: idOf.get(p.number),
      isbn: p.isbn,
      publisher: p.publisher,
      release_date: p.releaseDate,
      date_approximate: p.approximateDate,
    });
  }
  if (!rows.length) return 0;
  await db.from('volume_printings').upsert(rows, { onConflict: 'isbn', ignoreDuplicates: true });
  return rows.length;
}

const MAX_ISBN_SEARCHES = 15; // per series per sync: keeps a sync quick and within Google's daily limit
const MAX_NEIGHBOUR_LOOKUPS = 24; // ISBN lookups per series per sync for books found by their neighbours

/**
 * Book `slot` found by its neighbours' ISBNs (see isbn-neighbours.ts): each ISBN between the
 * known books around it is looked up on Open Library, and taken only when exactly one of them
 * is titled with the series and that number. `budget.left` caps the lookups per sync.
 */
async function findByNeighbours(
  line: LineBook[],
  slot: number,
  used: ReadonlySet<string | null>,
  names: string[],
  collected: { from: number; to: number } | null,
  budget: { left: number; until: number },
  authors: readonly string[] = [],
): Promise<ParsedVolume | null> {
  const fits: ParsedVolume[] = [];
  // Before the first known book or after the last: the ISBNs the run points to.
  if (!collected)
    for (const isbn of edgeIsbns(line, slot, used)) {
      if (budget.left <= 0 || Date.now() > budget.until) return null;
      budget.left--;
      const listings = await fetchOpenLibrary('q', `isbn:${isbn}`).catch(() => [] as BookListing[]);
      for (const l of listings.map((x) => ({ ...x, isbn13: isbn }))) {
        const fit = listingFitsSlot(l, names, slot, null) ?? renamedVolume(l, slot, authors);
        if (fit) return fit;
      }
    }
  for (const isbn of neighbourIsbns(line, slot, used)) {
    if (budget.left <= 0 || Date.now() > budget.until) return null; // not every ISBN was looked at: a single fit isn't proof
    budget.left--;
    const listings = await fetchOpenLibrary('q', `isbn:${isbn}`).catch(() => [] as BookListing[]);
    const fit = listings.map((l) => listingFitsSlot({ ...l, isbn13: isbn }, names, slot, collected)).find(Boolean);
    if (fit) fits.push(fit);
  }
  return fits.length === 1 ? fits[0] : null;
}

/**
 * Looks up the ISBN of each released single volume that still has none, one volume at a time.
 * The series-wide search above returns at most a few hundred listings, so in a long series
 * (or one whose later volumes are filed under another spelling) some volumes never show up
 * in it, though searching for that exact volume finds them straight away.
 */
export async function fillMissingIsbns(
  db: Db,
  seriesId: string,
  names: string[],
  googleKey = '',
  useGoogle = true,
  publisher = '',
  /** Volumes the English edition is known to have (from MangaUpdates): searched up to here too. */
  knownCount = 0,
  /** Family names of the writer and artist, for books filed under an earlier title. */
  authors: string[] = [],
  searchUntil = Infinity,
  /** ISBNs found on more than one volume (see settleRepeatedIsbns): never given to another. */
  refused: ReadonlySet<string> = new Set(),
  /**
   * ISBNs only ISBNdb gave so far (see isbndbOnly): looked for as if missing, without being used
   * themselves. Found again they are added to `confirmed`; another ISBN found replaces them.
   */
  theirs: ReadonlySet<string> = new Set(),
  confirmed: FoundIsbn[] = [],
  gate: IsbnGate = openGate,
): Promise<number> {
  const { data, error } = await db
    .from('volumes')
    .select('id, number, edition, isbn, release_date, covers_from, covers_to, source')
    .eq('series_id', seriesId);
  if (error || !data) return 0;
  type Row = {
    id: string;
    number: number;
    edition: string;
    isbn: string | null;
    release_date: string | null;
    covers_from: number | null;
    covers_to: number | null;
    source: string | null;
  };
  const was = new Map<string, string>();
  const rows = (data as Row[]).map((r) => {
    if (!r.isbn || !theirs.has(r.isbn)) return r;
    was.set(r.id, r.isbn);
    return { ...r, isbn: null };
  });
  const today = new Date().toISOString().slice(0, 10);
  const singles = rows.filter((r) => r.edition === 'standard');
  // Only volumes up to the last one known to be out in English: later numbers are often
  // Japanese-only and have no English ISBN to find.
  const lastOut = Math.max(
    0,
    knownCount,
    ...singles.filter((r) => r.isbn || was.has(r.id) || (r.release_date && r.release_date <= today)).map((r) => r.number),
  );
  // In a series printed in English only as collected books (2-in-1-only series) a single's
  // number is read in that book, and a search for it would turn up the collected book. Once
  // any single has an ISBN, singles exist too (Blade of the Immortal: 31 singles and a Deluxe
  // reprint), so every missing one is searched; a hit that is a collected book's ISBN is
  // still refused below (used).
  const hasSingles = singles.some((r) => r.isbn || was.has(r.id));
  // Only a book whose volume list is exact stands for a single (see exact-contents): a guessed
  // or differently numbered range must not stop the search for the single.
  const exact = exactContents(rows);
  const covered = (n: number) => !hasSingles && rows.some((r) => exact(r) && r.covers_from! <= n && n <= r.covers_to!);
  const used = new Set([...rows.map((r) => r.isbn).filter(Boolean), ...refused]);
  // A hit that looks like another book with the same name (see strayIsbns) is skipped.
  const stray = (hit: { number: number; isbn: string | null; releaseDate: string | null }) =>
    strayIsbns([
      ...singles
        .filter((s) => s.number !== hit.number)
        .map((s) => ({ number: s.number, isbn: s.isbn, releaseDate: s.release_date })),
      hit,
    ]).has(hit.number);
  // Or one from another publisher than the volumes on both sides (see oddPublisherIsbn).
  const wrongBook = (hit: { number: number; isbn: string | null; releaseDate: string | null }) =>
    stray(hit) || (hit.isbn !== null && oddPublisherIsbn(singles, hit.number, hit.isbn));
  const missing = singles.filter((r) => !r.isbn && r.number <= lastOut && !covered(r.number));
  // Books with no ISBN at all first, then a few of ISBNdb's, different ones each time.
  const later = missing.filter((r) => was.has(r.id)).sort(() => Math.random() - 0.5);
  const todo = [...missing.filter((r) => !was.has(r.id)), ...later].slice(0, MAX_ISBN_SEARCHES);
  if (!todo.length) return 0;
  const [name, otherName] = searchNames(names);
  if (!name) return 0;

  let filled = 0;
  const budget = { left: MAX_NEIGHBOUR_LOOKUPS, until: searchUntil };
  // Books not clearly in print (see printVerdict) are passed over, and the next search tried.
  // So are other series' books, and any that can't be checked now.
  const print = async (hit: ParsedVolume | null | undefined) => {
    if (!hit?.isbn || (await printVerdict(hit.isbn, hit.releaseDate)) !== 'print') return null;
    const verdict = (await gate.check([{ isbn: hit.isbn, edition: 'standard', number: hit.number }])).get(hit.isbn);
    return mayBeSaved(verdict) ? hit : null;
  };
  const queue = [...todo];
  const worker = async () => {
    for (let r = queue.shift(); r; r = queue.shift()) {
      if (Date.now() > searchUntil) return;
      // Open Library first; Google only when it has nothing, to save Google's daily limit.
      const pick = (listings: BookListing[]) =>
        parseVolumes(listings, names).find(
          (v) => v.number === r.number && v.isbn && !used.has(v.isbn) && !wrongBook(v),
        );
      let hit = await print(
        pick(await fetchOpenLibrary('q', `${name} ${r.number}`, publisher).catch(() => [] as BookListing[])),
      );
      // Some publishers number "Tokyo Aliens 09", which a search for "9" doesn't find.
      if (!hit && r.number < 10)
        hit = await print(
          pick(await fetchOpenLibrary('q', `${name} 0${r.number}`, publisher).catch(() => [] as BookListing[])),
        );
      // Filed under another of its names (an earlier English title, the romaji).
      if (!hit && otherName)
        hit = await print(
          pick(await fetchOpenLibrary('q', `${otherName} ${r.number}`, publisher).catch(() => [] as BookListing[])),
        );
      // Volume 1 filed with no number at all.
      if (!hit && r.number === 1) {
        const plain = plainFirstVolume(
          await fetchOpenLibrary('title', name, publisher).catch(() => [] as BookListing[]),
          names,
          singles,
          used,
        );
        if (plain && !wrongBook(plain)) hit = await print(plain);
      }
      // Filed under another name: found by the ISBNs of the volumes around it.
      if (!hit) {
        const near = await findByNeighbours(singles, r.number, used, names, null, budget, authors);
        if (near && !wrongBook(near)) hit = await print(near);
      }
      if (!hit && useGoogle)
        hit = await print(
          pick(
            await fetchListings(
              googleKey,
              name,
              1,
              `intitle:${r.number}${publisher ? ` inpublisher:"${publisher.replace(/"/g, '')}"` : ''}`,
              20,
            ).catch(() => [] as BookListing[]),
          ),
        );
      if (!hit?.isbn) continue;
      const old = was.get(r.id);
      if (hit.isbn === old) {
        used.add(hit.isbn);
        confirmed.push({ number: r.number, edition: 'standard', isbn: hit.isbn });
        continue;
      }
      // ISBNdb gave it to another volume of the series: never saved on two.
      if (theirs.has(hit.isbn)) continue;
      used.add(hit.isbn);
      const patch: Record<string, unknown> = { isbn: hit.isbn };
      if (old) patch.cover_url = null; // the old ISBN's cover goes with it
      if (!r.release_date && hit.releaseDate)
        Object.assign(patch, { release_date: hit.releaseDate, date_approximate: hit.approximateDate });
      if (hit.coverUrl) patch.cover_url = hit.coverUrl;
      const row = db.from('volumes').update(patch).eq('id', r.id);
      const { error: upErr } = await (old ? row.eq('isbn', old) : row.is('isbn', null));
      if (!upErr) filled++;
    }
  };
  await Promise.all([worker(), worker(), worker()]); // a few at a time, to stay polite
  return filled;
}

/**
 * Fills in every numbered line of collected books (see lineGaps): omnibus, Deluxe,
 * Collector's, named lines. Books the series-wide search missed are looked up one by one
 * ("Bleach 3-in-1 Edition 23", "Berserk Deluxe Edition 5"), and books of a regular N-in-1 line
 * saved without the volumes they hold get their range. Volumes entered by hand are left alone.
 */
export async function fillCollectedBooks(
  db: Db,
  seriesId: string,
  names: string[],
  googleKey = '',
  useGoogle = true,
  publisher = '',
  searchUntil = Infinity,
  /** ISBNs only ISBNdb gave so far: never used to work out another book's. */
  theirs: ReadonlySet<string> = new Set(),
  gate: IsbnGate = openGate,
): Promise<number> {
  const { data, error } = await db
    .from('volumes')
    .select('id, number, edition, isbn, release_date, covers_from, covers_to, source')
    .eq('series_id', seriesId);
  if (error || !data) return 0;
  const rows = data as (ShelfRow & { id: string; source: string })[];
  // Collected books that came out only as ebooks, or past the end of a line, aren't searched for.
  const { data: own } = await db.from('series').select('digital_only_books, line_ends').eq('id', seriesId);
  const ownRow = ((own ?? []) as { digital_only_books?: string[] | null; line_ends?: string[] | null }[])[0];
  const gaps = lineGaps(
    rows,
    new Date().toISOString().slice(0, 10),
    ownRow?.digital_only_books ?? [],
    ownRow?.line_ends ?? [],
  );
  if (!gaps.length) return 0;
  const name = searchNames(names)[0];
  if (!name) return 0;
  const used = new Set(rows.map((r) => r.isbn).filter(Boolean));
  const budget = { left: MAX_NEIGHBOUR_LOOKUPS, until: searchUntil };
  let filled = 0;
  for (const g of gaps.slice(0, MAX_ISBN_SEARCHES)) {
    if (Date.now() > searchUntil) break;
    const row = rows.find((r) => r.edition === g.edition && r.number === g.number);
    if (row?.source === 'manual' && row.isbn) continue;
    if (g.hasIsbn) {
      // Known book, only its range was missing.
      const { error: e } = await db.from('volumes').update({ covers_from: g.from, covers_to: g.to }).eq('id', row!.id);
      if (!e) filled++;
      continue;
    }
    const pick = (listings: BookListing[]) =>
      parseOmnibuses(listings, names).find(
        (o) => o.line === g.edition && o.number === g.number && o.isbn && !used.has(o.isbn),
      );
    const search = (q: string) => fetchOpenLibrary('q', q, publisher).catch(() => [] as BookListing[]);
    const label = lineSearchName(g.edition);
    let hit: ParsedOmnibus | undefined;
    // Publishers name an omnibus line either way: "Bleach 3-in-1 Edition 23", "One Piece Omnibus 34".
    if (g.edition === 'omnibus' && g.size) hit = pick(await search(`${name} ${g.size}-in-1 Edition ${g.number}`));
    if (!hit) hit = pick(await search(`${name} ${label} ${g.number}`));
    // Filed under a plain name ("One Piece, Vol. 9" for 3-in-1 no. 9): found by the ISBNs of the
    // books around it in the line.
    if (!hit) {
      const line = rows
        .filter((r) => r.edition === g.edition)
        .map((r) => (r.isbn && theirs.has(r.isbn) ? { ...r, isbn: null } : r));
      const range = g.from != null && g.to != null ? { from: g.from, to: g.to } : null;
      const near = range ? await findByNeighbours(line, g.number, used, names, range, budget) : null;
      if (near?.isbn)
        hit = {
          line: g.edition as CollectedEdition,
          number: g.number,
          coversFrom: g.from,
          coversTo: g.to,
          releaseDate: near.releaseDate,
          approximateDate: near.approximateDate,
          isbn: near.isbn,
          coverUrl: near.coverUrl,
          inferred: false,
        };
    }
    if (!hit && useGoogle && g.edition === 'omnibus' && g.size)
      hit = pick(
        await fetchListings(googleKey, `${name} ${g.size}-in-1`, 1, `intitle:${g.number}`, 20).catch(
          () => [] as BookListing[],
        ),
      );
    if (!hit && useGoogle)
      hit = pick(
        await fetchListings(
          googleKey,
          `${name} ${label}`,
          1,
          `${g.edition === 'omnibus' ? 'intitle:omnibus ' : ''}intitle:${g.number}`,
          20,
        ).catch(() => [] as BookListing[]),
      );
    if (!hit?.isbn) continue;
    used.add(hit.isbn);
    if ((await printVerdict(hit.isbn, hit.releaseDate)) !== 'print') continue;
    const verdict = (await gate.check([{ isbn: hit.isbn, edition: g.edition, number: g.number }])).get(hit.isbn);
    if (!mayBeSaved(verdict)) continue;
    // A regular line's range comes from its pattern; an irregular line's only from a listing
    // that states it (never worked out from "N-in-1").
    const from = g.size ? g.from : hit.derivedRange ? null : hit.coversFrom;
    const to = g.size ? g.to : hit.derivedRange ? null : hit.coversTo;
    const patch: Record<string, unknown> = { isbn: hit.isbn };
    if (from != null && to != null) Object.assign(patch, { covers_from: from, covers_to: to });
    if (hit.releaseDate) Object.assign(patch, { release_date: hit.releaseDate, date_approximate: hit.approximateDate });
    if (hit.coverUrl) patch.cover_url = hit.coverUrl;
    const { error: e } = row
      ? await db.from('volumes').update(patch).eq('id', row.id).is('isbn', null)
      : await db
          .from('volumes')
          .insert({ series_id: seriesId, number: g.number, edition: g.edition, source: 'imported', ...patch });
    if (!e) filled++;
  }
  return filled;
}

/**
 * Drops the other names that are this series' name cut short (see shortenedNames) when another
 * series in the catalogue goes by that name: it is the parent series, whose books a search for
 * it would bring in ("Negima!?", a MangaUpdates name of Negima!? Neo, is the Negima! row's name).
 */
export async function withoutParentNames(
  db: Db,
  seriesId: string,
  mainTitles: (string | null | undefined)[],
  otherNames: string[],
): Promise<string[]> {
  const short = shortenedNames(mainTitles, otherNames);
  if (!short.length) return otherNames;
  const key = (n: string) => normalizeTitle(n);
  const keys = [...new Set(short.map(key))];
  const { data, error } = await db.from('series_titles').select('series_id, normalized').in('normalized', keys);
  if (error || !data) return otherNames;
  const taken = new Set(
    (data as { series_id: string; normalized: string }[])
      .filter((r) => r.series_id !== seriesId)
      .map((r) => r.normalized),
  );
  return otherNames.filter((n) => !short.includes(n) || !taken.has(key(n)));
}

/**
 * This series' names without their English subtitle (see shortNames) that no other series in the
 * catalogue goes by: another series' name would bring that series' books.
 */
async function unsharedShortNames(
  db: Db,
  seriesId: string,
  mainTitles: (string | null | undefined)[],
  otherNames: string[],
): Promise<string[]> {
  const mains = mainTitles.filter((n): n is string => Boolean(n));
  // Its other names only tell whether the subtitle is its own; many are translations.
  const short = shortNames([...mains, ...otherNames]).filter(
    (n) => matchKey(n).length >= 5 && mains.some((m) => m.startsWith(n)),
  );
  if (!short.length) return [];
  const { data, error } = await db
    .from('series_titles')
    .select('series_id, normalized')
    .in('normalized', short.map(normalizeTitle));
  if (error || !data) return [];
  const taken = new Set(
    (data as { series_id: string; normalized: string }[])
      .filter((r) => r.series_id !== seriesId)
      .map((r) => r.normalized),
  );
  return short.filter((n) => !taken.has(normalizeTitle(n))).slice(0, 2);
}

type FoundIsbn = { number: number; edition: string; isbn: string };

/**
 * The series' ISBNs that so far only ISBNdb gave (admin.isbndb_isbns, docs/isbndb.md). Each lookup
 * tries to find them in the other sources too, so that less would go if ISBNdb asked us to stop.
 */
async function isbndbOnly(db: Db, seriesId: string): Promise<Set<string>> {
  try {
    const { data } = (await db.rpc?.('isbndb_only', { p_series_id: seriesId })) ?? {};
    return new Set(Array.isArray(data) ? (data as string[]) : []);
  } catch {
    return new Set();
  }
}

/** The series' books as saved before this sync, and the lines that ended. */
async function savedBooks(db: Db, seriesId: string): Promise<{ saved: SavedBook[]; lineEnds: string[] }> {
  const [books, own] = await Promise.all([
    db.from('volumes').select('edition, number, isbn').eq('series_id', seriesId),
    db.from('series').select('line_ends').eq('id', seriesId),
  ]);
  const ownRow = ((own.data ?? []) as { line_ends?: string[] | null }[])[0];
  return { saved: (books.data ?? []) as SavedBook[], lineEnds: ownRow?.line_ends ?? [] };
}

/**
 * Saves the found single volumes and omnibus editions. Volumes entered by hand keep
 * their values; only empty fields are filled in. Imported volumes are refreshed.
 */
export async function syncEnglishVolumes(
  db: Db,
  series: SeriesNames & { id: string },
  otherNames: string[] = [],
  options: LookupOptions = {},
): Promise<SyncResult> {
  // Volumes entered as a list of ISBNs (one edition the sources can't tell apart): keep them.
  // The list is kept by hand, so there's nothing to read again: it's stamped as read, or the
  // hourly re-read would pick it first every run and never count it as done (Sailor Moon,
  // All You Need Is Kill and BECK took 3 of its 8 places an hour this way).
  if (series.format === ISBN_LIST) {
    await db.from('series').update({ volumes_synced_at: new Date().toISOString() }).eq('id', series.id);
    return { found: 0, added: 0, updated: 0 };
  }
  const mainTitles = [series.title_english, series.title_display, series.title_romaji];
  otherNames = ownNames(mainTitles, otherNames);
  const savedNames = otherNames;
  let mu = options.mangaUpdates
    ? await mangaUpdatesInfo(
        [series.title_english, series.title_display, series.title_romaji, ...otherNames].filter(Boolean) as string[],
      )
    : null;
  if (mu?.names.length) otherNames = ownNames(mainTitles, [...otherNames, ...mu.names]);
  otherNames = await withoutParentNames(db, series.id, mainTitles, otherNames);
  // A series added by name in lowercase (before names were tidied): show it properly.
  if (!series.anilist_id && series.title_display && series.title_display === series.title_display.toLowerCase()) {
    const name = titleCase(series.title_display);
    if (name !== series.title_display) {
      await db
        .from('series')
        .update({
          title_display: name,
          ...(series.title_english?.toLowerCase() === series.title_display ? { title_english: name } : {}),
        })
        .eq('id', series.id);
      series = { ...series, title_display: name };
    }
  }
  const al = await aniListInfo(series.anilist_id);
  if (oneShotOfSeries(al?.format ?? series.format, mu?.englishVolumes)) {
    // MangaUpdates answered with the full series this one-shot became: its volumes, names and
    // publishers aren't this entry's (Komi's one-shot was given all 37 volumes).
    otherNames = await withoutParentNames(db, series.id, mainTitles, savedNames);
    mu = null;
  }
  // Keep the publishing status current (a series can finish after it was added), so the
  // Complete badge is right. Series AniList doesn't have go by MangaUpdates' English edition.
  const status = al?.status ?? (mu?.englishComplete ? 'FINISHED' : null);
  if (status && status !== (series as { status?: string | null }).status)
    await db.from('series').update({ status }).eq('id', series.id);
  // Who made it: a book has to be theirs, or its own publisher's, before its ISBN is saved.
  const muId = (series as { mangaupdates_id?: number | null }).mangaupdates_id ?? null;
  const creators =
    (await creatorsOf([{ id: series.id, anilist_id: series.anilist_id ?? null, mu_id: muId }])).get(series.id) ?? null;
  const identity = seriesIdentity(mainTitles, otherNames, creators, [
    ...(options.publishers ?? mu?.englishPublishers ?? []),
    ...(series.publisher_en ? [series.publisher_en] : []),
  ]);
  // Its parent series' name isn't searched for either: "Gantz" finds all of Gantz for GANTZ:G.
  otherNames = otherNames.filter((n) => identity.names.includes(n) || !identity.parents.some((p) => matchKey(p) === matchKey(n)));
  const { volumes, omnibuses, wikipediaFailed, problems, fromWikipedia, digital, bookNames, printings } =
    await findEnglishVolumes(series, otherNames, {
      ...options,
      authors: options.authors ?? al?.authors,
      publishers: options.publishers ?? mu?.englishPublishers,
      releasedCount: options.releasedCount ?? mu?.englishVolumes,
      oneVolume: options.oneVolume ?? (al?.volumes === 1 || al?.format === 'ONE_SHOT' || mu?.englishVolumes === 1),
      // The English edition's count wins: I Want to Eat Your Pancreas is two books in Japan, one here.
      multiVolume: options.multiVolume ?? (mu?.englishVolumes ?? al?.volumes ?? 0) > 1,
      shortNames: options.shortNames ?? (await unsharedShortNames(db, series.id, mainTitles, otherNames)),
      startYear: options.startYear ?? al?.startYear,
      finishedCount:
        options.finishedCount ??
        // MangaUpdates' count is the English edition's. AniList's is the Japanese one, so it
        // only trims what runs past Wikipedia's English list (parseVolumes never cuts below it).
        (mu?.englishComplete && mu.englishVolumes ? mu.englishVolumes : status === 'FINISHED' ? al?.volumes : null),
      identity,
    });
  // The name the books themselves use is theirs too ("Alice in the Country of Hearts: ...").
  identity.names.push(...(bookNames ?? []));
  const gate = isbnGate(db, series.id, identity, {
    listingOf: (isbn) => seenListings.get(isbn),
    known: Boolean(creators) || !(series.anilist_id || muId),
  });
  // What these searches found owes nothing to ISBNdb: they go by title alone.
  const theirs = await isbndbOnly(db, series.id);
  const confirmed: FoundIsbn[] = theirs.size
    ? [
        ...volumes.map((v) => ({ number: v.number, edition: 'standard', isbn: v.isbn })),
        ...omnibuses.map((o) => ({ number: o.number, edition: String(o.line), isbn: o.isbn })),
      ].filter((v): v is FoundIsbn => Boolean(v.isbn && theirs.has(v.isbn)))
    : [];
  for (const c of confirmed) theirs.delete(c.isbn);
  // MangaUpdates knows the English edition has more volumes than were found: add the missing
  // numbers as placeholders, so each is looked up on its own below. That includes a series
  // where none was found: its listings didn't name their volume, so no number was guessed.
  const highest = Math.max(0, ...volumes.map((v) => v.number));
  if (
    mu?.englishVolumes &&
    mu.englishVolumes > 1 &&
    !omnibuses.length &&
    mu.englishVolumes > highest &&
    !series.publisher_en
  )
    for (let n = highest + 1; n <= Math.min(mu.englishVolumes, highest + 60); n++) {
      // Not one Wikipedia says came out in English only as an ebook.
      if (digital?.includes(n)) continue;
      volumes.push({
        number: n,
        releaseDate: null,
        approximateDate: false,
        isbn: null,
        coverUrl: null,
        inferred: true,
      });
    }
  const fillOnly = Boolean(wikipediaFailed);
  const { saved, lineEnds } = await savedBooks(db, series.id);
  const elsewhere = await linesHeldElsewhere(db, series.id, omnibuses);
  const repeated = repeatedLines(saved, omnibuses);
  // A collected book's ISBN is that book's, not also the single's with its number (Twinkle Stars'
  // omnibus 1 was listed as volume 1 too).
  const collected = new Set(
    omnibuses
      .filter((o) => o.isbn && o.coversFrom != null && o.coversTo! > o.coversFrom)
      .filter((o) => !elsewhere.has(o.line) && !repeated.has(o.line))
      .map((o) => o.isbn),
  );
  const singles = volumes.map((v) => (v.isbn && collected.has(v.isbn) ? { ...v, isbn: null, coverUrl: null } : v));
  const a = await saveEdition(db, series.id, 'standard', singles, fillOnly, saved, lineEnd(lineEnds, 'standard'), gate);
  // Wikipedia's list ends here: numbers past it with no book (digital-only volumes, like
  // Beck 13-34, saved before those were left out) are removed. Books entered by hand stay, and
  // so do ones a reader marked.
  if (fromWikipedia && !wikipediaFailed && volumes.length)
    await dropPastEnd(db, series.id, Math.max(...volumes.map((v) => v.number)));
  // Singles Wikipedia says came out in English only as ebooks, saved before that was read
  // (Initial D 34-48, one with the ebook's ISBN): removed, unless entered by hand or marked by
  // a reader, whose mark would go with it.
  if (digital?.length && !wikipediaFailed) await dropDigitalSingles(db, series.id, digital);
  // Books saved earlier under an ebook's ISBN, from any source (see dropDigitalIsbns).
  await dropDigitalIsbns(db, series.id);
  await dropSettledEbooks(db, series.id);
  let b = { added: 0, updated: 0 };
  let omnibusError: Error | null = null;
  try {
    // With the singles just saved, so no book is added under an ISBN one of them now has.
    const { saved: savedNow } = await savedBooks(db, series.id);
    for (const line of new Set(omnibuses.map((o) => o.line))) {
      if (elsewhere.has(line) || repeated.has(line)) continue;
      const r = await saveEdition(
        db,
        series.id,
        line,
        omnibuses.filter((o) => o.line === line),
        fillOnly,
        savedNow,
        lineEnd(lineEnds, line),
        gate,
      );
      b = { added: b.added + r.added, updated: b.updated + r.updated };
    }
  } catch (e) {
    omnibusError = e instanceof Error ? e : new Error(String(e));
  }
  // Wikipedia shows the English print run is collected books only (e.g. 2-in-1s): single
  // volumes saved earlier from digital listings are dropped back to placeholders, so the
  // collected books become the shelf. Volumes entered by hand are left alone, and so is every
  // single when any of them is a print book at Penguin Random House: then the article only
  // lists a reprint, and the singles were printed too.
  if (fromWikipedia && !volumes.length && omnibuses.length && !(await anySinglePrinted(db, series.id)))
    await unlistCoveredSingles(db, series.id);
  // ISBNs saved earlier that belong to another book with the same name: cleared, so the
  // volume is looked up again below (and its wrong cover fetched afresh).
  await dropStrayIsbns(db, series.id);
  // Each volume is looked up by the first name given: the books' own spelling, when it differs
  // from AniList's, finds them (a search for "...of the Heart: My Fanatic Rabbit 1" doesn't).
  const lookupNames = [
    ...(bookNames ?? []),
    series.title_english,
    series.title_display,
    series.title_romaji,
    ...otherNames,
  ].filter(Boolean) as string[];
  // Volumes the series-wide search didn't turn up: look each one up on its own.
  const isbnsFound = await fillMissingIsbns(
    db,
    series.id,
    lookupNames,
    options.googleKey,
    options.google !== false,
    series.publisher_en?.trim() ?? '',
    series.publisher_en ? 0 : (mu?.englishVolumes ?? 0),
    options.authors ?? al?.authors,
    options.searchUntil,
    a.shared,
    theirs,
    confirmed,
    gate,
  ).catch(() => 0);
  if (confirmed.length)
    await db.rpc?.('isbndb_confirm', { p_series_id: series.id, p_found: confirmed }).then(
      () => {},
      () => {}, // Found again by the next lookup.
    );
  if (printings?.length && !series.publisher_en) await savePrintings(db, series.id, printings, gate).catch(() => 0);
  // A regular 3-in-1 (etc.) line with books missing or without the volumes they hold.
  const collectedFound = await fillCollectedBooks(
    db,
    series.id,
    lookupNames,
    options.googleKey,
    options.google !== false,
    series.publisher_en?.trim() ?? '',
    options.searchUntil,
    theirs,
    gate,
  ).catch(() => 0);
  const found = volumes.length + omnibuses.length;
  const note = found ? null : 'No English volumes found. It may not be licensed in English yet.';
  // Without Wikipedia the list may be incomplete: leave it due, so the next refresh tries again.
  if (!wikipediaFailed) {
    await db
      .from('series')
      .update({ volumes_synced_at: new Date().toISOString(), volumes_sync_note: note })
      .eq('id', series.id);
  }
  if (omnibusError) throw omnibusError;
  return {
    found,
    added: a.added + b.added,
    updated: a.updated + b.updated + isbnsFound + collectedFound,
    wikipediaFailed,
    isbnsFound,
    mangaUpdates: mu ? (mu.failed ? 'failed' : (mu.englishVolumes ?? 'no count')) : undefined,
    problems: [
      ...new Set([
        ...(problems ?? []),
        ...trouble,
        ...(gate.unchecked.size ? ['Some books could not be checked right now, so they were not added'] : []),
      ]),
    ],
  };
}
