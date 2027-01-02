// The last check before an ISBN is saved, whichever source gave it: is it this volume of this
// series? (see book-identity.ts). What each check found is kept in isbn_checks, so a book isn't
// asked about on every lookup, and the ones nothing proves can be looked at. Server only.

import {
  bookIdentity,
  IDENTITY_RULES,
  settleByNeighbours,
  SPEAKS_AGAINST,
  type BookFacts,
  type Identity,
  type Reason,
  type SeriesIdentity,
} from './book-identity.ts';

type Db = { from: (table: string) => any };

export type CheckedBook = { isbn: string; edition: string; number: number };
/** One row of isbn_checks. */
export type IsbnCheck = CheckedBook & {
  verdict: Identity['verdict'];
  why: Reason | null;
  /** Who gave the ISBN, when known. */
  source: string | null;
  /** Whose description of the book settled it. A person's word is never changed. */
  checked_by: 'open library' | 'listing' | 'isbndb' | 'google books' | 'neighbours' | 'person' | null;
  /** What the ISBN is, in that description's words. */
  book: string | null;
  rules: number;
};

const API = 'https://openlibrary.org/api/books';
const PER_REQUEST = 50;

type Named = string | { name?: string };
type OpenLibraryEdition = {
  title?: string;
  subtitle?: string;
  authors?: Named[];
  contributions?: Named[];
  publishers?: Named[];
  physical_format?: string;
};
const list = (v: Named[] | undefined): string[] =>
  (Array.isArray(v) ? v : []).map((x) => (typeof x === 'string' ? x : x?.name)).filter((x): x is string => Boolean(x));

/** Open Library's own record of each ISBN; null for one it has none of. Missing when it didn't answer. */
export async function isbnRecords(isbns: readonly string[]): Promise<Map<string, BookFacts | null>> {
  const out = new Map<string, BookFacts | null>();
  const get = async (part: string[], view: string) => {
    try {
      const abort = new AbortController();
      const timer = setTimeout(() => abort.abort(), 20000);
      const res = await fetch(`${API}?bibkeys=${part.map((i) => `ISBN:${i}`).join(',')}&jscmd=${view}&format=json`, {
        signal: abort.signal,
      }).finally(() => clearTimeout(timer));
      if (res.ok) return (await res.json()) as Record<string, OpenLibraryEdition & { details?: OpenLibraryEdition }>;
      await res.body?.cancel();
    } catch {
      // Not answered: asked again by the next lookup.
    }
    return null;
  };
  const all = [...new Set(isbns)];
  for (let i = 0; i < all.length; i += PER_REQUEST) {
    const part = all.slice(i, i + PER_REQUEST);
    // The edition's own record, and the authors its work names.
    const [details, data] = await Promise.all([get(part, 'details'), get(part, 'data')]);
    if (!details || !data) continue;
    for (const isbn of part) {
      const d = details[`ISBN:${isbn}`]?.details;
      const w = data[`ISBN:${isbn}`];
      const title = d?.title ?? w?.title;
      out.set(
        isbn,
        title
          ? {
              title,
              subtitle: d?.subtitle ?? w?.subtitle ?? null,
              authors: [...new Set([...list(d?.authors), ...list(w?.authors), ...list(d?.contributions)])],
              publisher: [...new Set([...list(d?.publishers), ...list(w?.publishers)])].join('; ') || null,
              isbn,
              ...(/\be-?book\b/i.test(d?.physical_format ?? '') ? { ebook: true } : {}),
            }
          : null,
      );
    }
  }
  return out;
}

const GOOGLE = 'https://www.googleapis.com/books/v1/volumes';
const NOVEL_LENGTH = 215; // pages: a volume of manga has 160 to 200, a light novel 200 to 400
export type GoogleBook = { title?: string; subtitle?: string; categories?: string[]; pageCount?: number };

/**
 * Whether Google Books has a book as the light novel or as the manga; null when it doesn't tell.
 * Publishers' own titles there say "(light novel)" or "(manga)", and their categories are full ones
 * ("Comics & Graphic Novels / Light Novel"). Seven Seas files its novels under manga too, so a long
 * book needs the word. Tried on Dec 29, 2026 on 758 books whose record left it open.
 */
export function novelOrManga(b: GoogleBook, edition: string): 'novel' | 'manga' | null {
  const title = [b.title, b.subtitle].filter(Boolean).join(' ');
  if (/\blight novel\b|\((?:\w+ )?novel\)/i.test(title)) return 'novel';
  if (/\bmanga\b|\bcomics?\b|\bgraphic novel\b/i.test(title)) return 'manga';
  const kinds = (b.categories ?? []).join(' | ');
  if (!kinds) return null;
  const drawn = /\bmanga\b|\bmanhwa\b|\bmanhua\b/i.test(kinds);
  if (/light novel/i.test(kinds)) return drawn ? null : 'novel';
  if (!drawn && !/comics|graphic novel/i.test(kinds)) return /fiction/i.test(kinds) ? 'novel' : null;
  return edition === 'standard' && (b.pageCount ?? 0) >= NOVEL_LENGTH ? null : 'manga';
}

const googleKeyOf = () =>
  (globalThis as { Deno?: { env: { get: (name: string) => string | undefined } } }).Deno?.env.get('GOOGLE_BOOKS_API_KEY') ?? '';

/** Google Books' own entry for an ISBN; null when it has none, undefined when it didn't answer. */
export async function googleBook(isbn: string, key: string): Promise<GoogleBook | null | undefined> {
  const get = async (url: string) => {
    const res = await fetch(url, { signal: AbortSignal.timeout(10000) }).catch(() => null);
    if (res?.ok) return res.json().catch(() => undefined);
    await res?.body?.cancel();
    return undefined;
  };
  const found = await get(`${GOOGLE}?q=isbn:${isbn}&fields=items(id,volumeInfo(industryIdentifiers))&key=${key}`);
  if (!found) return undefined;
  type Item = { id: string; volumeInfo?: { industryIdentifiers?: { identifier: string }[] } };
  const id = ((found.items ?? []) as Item[]).find((x) => x.volumeInfo?.industryIdentifiers?.some((i) => i.identifier === isbn))?.id;
  if (!id) return null;
  // Only a book's own page has its full categories.
  const page = await get(`${GOOGLE}/${id}?fields=volumeInfo(title,subtitle,categories,pageCount)&key=${key}`);
  return page ? (page.volumeInfo ?? null) : undefined;
}

/** novelOrManga for one ISBN, each asked about once. */
export function googleKind(key = googleKeyOf()) {
  const asked = new Map<string, Promise<'novel' | 'manga' | null>>();
  return (isbn: string, edition: string) => {
    if (!key) return Promise.resolve(null);
    const known = asked.get(isbn) ?? googleBook(isbn, key).then((b) => (b ? novelOrManga(b, edition) : null));
    asked.set(isbn, known);
    return known;
  };
}

const inWords = (b: BookFacts) =>
  [[b.title, b.subtitle].filter(Boolean).join(': '), (b.authors ?? []).slice(0, 4).join(', '), b.publisher ?? '']
    .filter(Boolean)
    .join(' | ')
    .slice(0, 300);

/**
 * What the record and the search result that turned the ISBN up say about it. The record is about
 * this very ISBN, so it comes first; the search result fills in an author or publisher it lacks.
 */
export function judgeIsbn(
  book: CheckedBook,
  record: BookFacts | null,
  listing: BookFacts | null,
  series: SeriesIdentity,
): Pick<IsbnCheck, 'verdict' | 'why' | 'checked_by' | 'book'> {
  const facts = record ?? listing;
  if (!facts) return { verdict: 'unconfirmed', why: 'no record of the book', checked_by: null, book: null };
  const full: BookFacts = record
    ? {
        ...record,
        authors: record.authors?.length ? record.authors : listing?.authors,
        publisher: record.publisher || listing?.publisher,
      }
    : facts;
  const { verdict, why } = bookIdentity({ ...full, isbn: book.isbn }, book, series);
  return { verdict, why: why ?? null, checked_by: record ? 'open library' : 'listing', book: inWords(full) };
}

/**
 * held: unconfirmed, and something speaks against it. It isn't saved until another source confirms
 * it, or a person does; isbn_checks has it with the reason.
 */
export type GateVerdict = Identity['verdict'] | 'held';

export type IsbnGate = {
  /**
   * Whether each book is the series'. An ISBN missing from the answer couldn't be checked now (a
   * source was down): it isn't saved, and the next lookup finds it again.
   */
  check: (books: readonly CheckedBook[]) => Promise<Map<string, GateVerdict>>;
  /** ISBNs that couldn't be checked. */
  unchecked: Set<string>;
  /** ISBNs a person, or the publisher's own page, settled as the series' book (known once `check` has run). */
  settled: Set<string>;
};

/** Whether an ISBN with this verdict may be saved on a volume that has none. */
export const mayBeSaved = (v: GateVerdict | undefined) => v === 'confirmed' || v === 'unconfirmed';

/**
 * Whether a found book may take the place of the saved one. Never of one a person settled: a
 * search finds the ebook or another printing of it, and that one passes the check as well.
 */
export function mayReplace(
  found: GateVerdict | undefined,
  saved: { verdict: GateVerdict | undefined; settled: boolean } | null,
): boolean {
  if (!mayBeSaved(found)) return false;
  if (!saved) return true;
  return !saved.settled && (found === 'confirmed' || saved.verdict === 'refused');
}

/**
 * Whether a found date may take the place of the saved one. A source that gives only the year or
 * month never blurs an exact date, unless the book itself is being replaced.
 */
export function betterDate(
  saved: { date: string | null; approximate: boolean },
  found: { date: string | null; approximate: boolean },
  newBook: boolean,
): boolean {
  if (!found.date || found.date === saved.date) return false;
  return !saved.date || saved.approximate || !found.approximate || newBook;
}

/** Lets everything through: for a series whose books are all entered by hand. */
export const openGate: IsbnGate = {
  check: async (books) => new Map(books.map((b) => [b.isbn, 'confirmed'])),
  unchecked: new Set(),
  settled: new Set(),
};

export function isbnGate(
  db: Db,
  seriesId: string,
  series: SeriesIdentity,
  opts: {
    /** What the searches said about an ISBN, and which source it was. */
    listingOf?: (isbn: string) => { facts: BookFacts | null; source: string } | undefined;
    /** false: the series' authors couldn't be read, so only what is confirmed all the same passes. */
    known?: boolean;
    /** Records already asked for (see isbnRecords), for a run over many series. */
    records?: ReadonlyMap<string, BookFacts | null>;
    /** Google Books' key, to tell a manga from the novel it was made from. */
    googleKey?: string;
  } = {},
): IsbnGate {
  const { listingOf, known = true, googleKey = googleKeyOf() } = opts;
  const checks = new Map<string, IsbnCheck>();
  const unchecked = new Set<string>();
  const settledByPerson = new Set<string>();
  let loaded = false;
  const load = async () => {
    loaded = true;
    const { data } = await db
      .from('isbn_checks')
      .select('isbn, edition, number, verdict, why, source, checked_by, book, rules')
      .eq('series_id', seriesId);
    for (const c of (data ?? []) as IsbnCheck[]) {
      if (!c.isbn) continue;
      checks.set(c.isbn, c);
      if (c.checked_by === 'person' && c.verdict === 'confirmed') settledByPerson.add(c.isbn);
    }
  };
  const current = (b: CheckedBook) => {
    const c = checks.get(b.isbn);
    if (!c) return false;
    return c.checked_by === 'person' || (c.rules === IDENTITY_RULES && c.edition === b.edition && c.number === b.number);
  };

  const check: IsbnGate['check'] = async (books) => {
    if (!loaded) await load();
    const todo = [...new Map(books.filter((b) => !current(b)).map((b) => [b.isbn, b])).values()];
    const missing = todo.map((b) => b.isbn).filter((i) => !opts.records?.has(i));
    const records = new Map([...(opts.records ?? []), ...(missing.length ? await isbnRecords(missing) : [])]);
    const changed = new Set<string>();
    for (const b of todo) {
      const listing = listingOf?.(b.isbn);
      const record = records.get(b.isbn);
      if (record === undefined && !listing?.facts) {
        unchecked.add(b.isbn);
        continue;
      }
      const found = judgeIsbn(b, record ?? null, listing?.facts ?? null, series);
      // Without the record, or without the series' authors, only a clear yes is one.
      if ((record === undefined || !known) && found.verdict !== 'confirmed') {
        unchecked.add(b.isbn);
        continue;
      }
      if (found.why === 'may be the novel' && googleKey) {
        const said = await googleBook(b.isbn, googleKey);
        if (said === undefined) {
          unchecked.add(b.isbn);
          continue;
        }
        const kind = said && novelOrManga(said, b.edition);
        if (kind) {
          found.verdict = kind === 'novel' ? 'refused' : 'confirmed';
          found.why = kind === 'novel' ? 'a novel' : null;
          found.checked_by = 'google books';
        }
      }
      unchecked.delete(b.isbn);
      checks.set(b.isbn, {
        isbn: b.isbn,
        edition: b.edition,
        number: b.number,
        ...found,
        source: listing?.source ?? checks.get(b.isbn)?.source ?? null,
        rules: IDENTITY_RULES,
      });
      changed.add(b.isbn);
    }
    // The books around one can settle it, also one checked before they were found.
    const all = [...checks.values()].filter((c) => c.checked_by !== 'person');
    const settled = settleByNeighbours(
      all.map((c) => ({ isbn: c.isbn, identity: { verdict: c.verdict, why: c.why ?? undefined } as Identity })),
    );
    for (const [i, s] of settled.entries()) {
      const c = all[i];
      if (s.identity.verdict === c.verdict) continue;
      checks.set(c.isbn, { ...c, verdict: s.identity.verdict, why: null, checked_by: 'neighbours' });
      changed.add(c.isbn);
    }
    if (changed.size) {
      const checked_at = new Date().toISOString();
      // Not saved (before the table is there): asked again by the next lookup.
      await db.from('isbn_checks').upsert(
        [...changed].map((isbn) => ({ series_id: seriesId, ...checks.get(isbn)!, checked_at })),
        { onConflict: 'series_id,isbn' },
      );
    }
    const out = new Map<string, GateVerdict>();
    for (const b of books) {
      const c = checks.get(b.isbn);
      if (c && !unchecked.has(b.isbn))
        out.set(b.isbn, c.verdict === 'unconfirmed' && c.why && SPEAKS_AGAINST.has(c.why) ? 'held' : c.verdict);
    }
    return out;
  };
  return { check, unchecked, settled: settledByPerson };
}
