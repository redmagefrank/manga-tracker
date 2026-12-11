// Fetches the English volumes released so far for a series and saves them.
// Sources: Wikipedia volume lists (English dates and ISBNs, including upcoming volumes),
// Google Books API (needs a free API key in EXPO_PUBLIC_GOOGLE_BOOKS_API_KEY)
// and Open Library search (no key). Listings from both are merged, so a volume missing
// from one is usually found in the other.

import type { Series } from './data';
import { supabase } from './supabase';
import { wikipediaVolumes } from './wikipedia';
import {
  openLibraryListings,
  mergeOmnibuses,
  parseOmnibuses,
  parseVolumes,
  searchNames,
  type BookListing,
  type ParsedOmnibus,
  type ParsedVolume,
} from './volume-parse';

const API = 'https://www.googleapis.com/books/v1/volumes';
const PAGE = 40;
const MAX_PAGES = 10; // up to 400 listings: long series have print, ebook and reprint entries per volume
const COLLECTED_QUERIES = ['omnibus', 'deluxe', '"in-1"'];
const VARIANT_PAGES = 2; // other spellings of the name: enough to catch volumes listed only under that spelling
const STALE_AFTER_DAYS = 7;
// Lists checked before the matching rules last improved are refreshed on next open.
const RULES_UPDATED_AT = Date.parse('2026-12-12T04:00:00Z');

export const googleBooksKey = process.env.EXPO_PUBLIC_GOOGLE_BOOKS_API_KEY ?? '';

type GoogleItem = {
  volumeInfo?: {
    title?: string;
    subtitle?: string;
    language?: string;
    publisher?: string;
    publishedDate?: string;
    industryIdentifiers?: { type: string; identifier: string }[];
    imageLinks?: { thumbnail?: string; smallThumbnail?: string };
  };
};

async function fetchListings(title: string, maxPages = MAX_PAGES, extra = ''): Promise<BookListing[]> {
  const out: BookListing[] = [];
  for (let page = 0; page < maxPages; page++) {
    const params = new URLSearchParams({
      q: `intitle:"${title.replace(/"/g, '')}"${extra ? ` ${extra}` : ''}`,
      printType: 'books',
      langRestrict: 'en',
      maxResults: String(PAGE),
      startIndex: String(page * PAGE),
      fields:
        'totalItems,items(volumeInfo(title,subtitle,language,publisher,publishedDate,industryIdentifiers,imageLinks))',
      key: googleBooksKey,
    });
    const res = await fetch(`${API}?${params}`);
    const json = await res.json();
    if (!res.ok) {
      const msg: string = json?.error?.message ?? `Google Books request failed (${res.status})`;
      if (res.status === 429) throw new Error('Google Books daily limit reached. Try again tomorrow.');
      if (res.status === 400 || res.status === 403)
        throw new Error(`Google Books refused the request: ${msg}. Check the API key.`);
      throw new Error(msg);
    }
    const items: GoogleItem[] = json.items ?? [];
    for (const it of items) {
      const v = it.volumeInfo;
      if (!v?.title) continue;
      out.push({
        title: v.title,
        subtitle: v.subtitle,
        language: v.language,
        publisher: v.publisher,
        publishedDate: v.publishedDate,
        isbn13: v.industryIdentifiers?.find((i) => i.type === 'ISBN_13')?.identifier ?? null,
        thumbnail:
          (v.imageLinks?.thumbnail ?? v.imageLinks?.smallThumbnail ?? null)?.replace(/^http:/, 'https:') ?? null,
      });
    }
    if (items.length < PAGE || (page + 1) * PAGE >= (json.totalItems ?? 0)) break;
  }
  return out;
}

const OPEN_LIBRARY = 'https://openlibrary.org/search.json';

/** Open Library search: `title` matches the title field, `q` also matches other spellings it has on file. */
async function fetchOpenLibrary(field: 'title' | 'q', value: string): Promise<BookListing[]> {
  const params = new URLSearchParams({
    [field]: value,
    fields: 'title,subtitle,publish_date,isbn,language,cover_i',
    limit: '200',
  });
  const res = await fetch(`${OPEN_LIBRARY}?${params}`);
  if (!res.ok) return [];
  const json = await res.json();
  return openLibraryListings(json.docs ?? []);
}

/**
 * Finds English volumes from Google Books and Open Library, matching any of the series' names.
 * Both catalogues are searched with every Latin-script name (English, romaji, synonyms) and
 * with respaced spellings ("YuYu Hakusho"), because a catalogue often files later volumes
 * under a different spelling from earlier ones. The English name gets the deepest search.
 */
export type EnglishEditions = { volumes: ParsedVolume[]; omnibuses: ParsedOmnibus[] };

export async function findEnglishVolumes(
  series: Pick<Series, 'title_english' | 'title_display' | 'title_romaji'>,
  otherNames: string[] = [],
): Promise<EnglishEditions> {
  const allNames = [series.title_english, series.title_display, series.title_romaji, ...otherNames].filter(
    Boolean,
  ) as string[];
  const queries = searchNames(allNames);
  if (!queries.length) return { volumes: [], omnibuses: [] };

  const google = (async () => {
    const out: BookListing[] = [];
    if (!googleBooksKey) return out; // optional: Wikipedia and Open Library work without a key
    for (const [i, q] of queries.entries()) out.push(...(await fetchListings(q, i === 0 ? MAX_PAGES : VARIANT_PAGES)));
    // Collected editions are easily buried under the singles' many listings: ask for them directly.
    for (const kind of COLLECTED_QUERIES) out.push(...(await fetchListings(queries[0], 1, kind)));
    return out;
  })();
  const openLibrary = (async () => {
    const requests: ['title' | 'q', string][] = [
      ['title', queries[0]],
      ...queries.map((q) => ['q', q] as ['q', string]),
      ...COLLECTED_QUERIES.map((kind) => ['q', `${queries[0]} ${kind}`] as ['q', string]),
    ];
    const out: BookListing[] = [];
    // A few at a time, to stay polite to Open Library.
    for (let i = 0; i < requests.length; i += 3) {
      const batch = await Promise.all(
        requests.slice(i, i + 3).map(([f, v]) => fetchOpenLibrary(f, v).catch(() => [] as BookListing[])),
      );
      out.push(...batch.flat());
    }
    return out;
  })();

  const [g, o, wiki] = await Promise.all([google, openLibrary, wikipediaVolumes(allNames)]);
  const listings = [...g, ...o];
  const omnibuses = mergeOmnibuses(wiki.omnibuses, parseOmnibuses(listings, allNames));
  // Wikipedia shows the English release is omnibus-only: don't guess singles from stray listings.
  const omnibusOnly = wiki.omnibuses.length > 0 && wiki.volumes.length === 0;
  return { volumes: omnibusOnly ? [] : parseVolumes(listings, allNames, wiki.volumes), omnibuses };
}

export function needsVolumeSync(series: Series & { volumes_synced_at?: string | null }): boolean {
  if (!series.volumes_synced_at) return true;
  if (Date.parse(series.volumes_synced_at) < RULES_UPDATED_AT) return true;
  const age = Date.now() - Date.parse(series.volumes_synced_at);
  return age > STALE_AFTER_DAYS * 24 * 60 * 60 * 1000;
}

export type SyncResult = { found: number; added: number; updated: number };

type ExistingRow = {
  id: string;
  number: number;
  source: string;
  release_date: string | null;
  isbn: string | null;
  cover_url: string | null;
  covers_from: number | null;
  covers_to: number | null;
};

/** Saves one edition's list (single volumes or omnibuses). */
async function saveEdition(
  seriesId: string,
  edition: string,
  found: (ParsedVolume & { coversFrom?: number | null; coversTo?: number | null })[],
): Promise<{ added: number; updated: number }> {
  if (!found.length) return { added: 0, updated: 0 };
  const columns =
    edition !== 'standard'
      ? 'id, number, source, release_date, isbn, cover_url, covers_from, covers_to'
      : 'id, number, source, release_date, isbn, cover_url';
  const existingRes = await supabase.from('volumes').select(columns).eq('series_id', seriesId).eq('edition', edition);
  if (existingRes.error) {
    if (edition !== 'standard' && /covers_(from|to)/.test(existingRes.error.message)) {
      throw new Error('Run the omnibus database migration (see README) to track omnibus editions.');
    }
    throw new Error(existingRes.error.message);
  }
  const existing = new Map((existingRes.data as unknown as ExistingRow[]).map((v) => [v.number, v]));

  let updated = 0;
  const inserts = [];
  for (const v of found) {
    const source = v.inferred ? 'inferred' : 'imported';
    const range = edition !== 'standard' ? { covers_from: v.coversFrom ?? null, covers_to: v.coversTo ?? null } : {};
    const row = existing.get(v.number);
    if (!row) {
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
    if (row.source === 'manual') {
      if (!row.release_date && v.releaseDate)
        Object.assign(patch, { release_date: v.releaseDate, date_approximate: v.approximateDate });
      if (!row.isbn && v.isbn) patch.isbn = v.isbn;
      if (!row.cover_url && v.coverUrl) patch.cover_url = v.coverUrl;
    } else if (!v.inferred) {
      if (v.releaseDate !== row.release_date)
        Object.assign(patch, { release_date: v.releaseDate, date_approximate: v.approximateDate });
      // A corrected ISBN brings its own cover.
      if (v.isbn && v.isbn !== row.isbn) Object.assign(patch, { isbn: v.isbn, cover_url: v.coverUrl });
      if (v.coverUrl && !row.cover_url) patch.cover_url = v.coverUrl;
      if (row.source === 'inferred') patch.source = 'imported';
    }
    if (
      edition !== 'standard' &&
      v.coversFrom != null &&
      (row.covers_from !== v.coversFrom || row.covers_to !== v.coversTo)
    ) {
      Object.assign(patch, range);
    }
    if (Object.keys(patch).length) {
      const { error } = await supabase.from('volumes').update(patch).eq('id', row.id);
      if (error) throw new Error(error.message);
      updated++;
    }
  }
  if (inserts.length) {
    const { error } = await supabase
      .from('volumes')
      .upsert(inserts, { onConflict: 'series_id,number,edition', ignoreDuplicates: true });
    if (error) throw new Error(error.message);
  }
  return { added: inserts.length, updated };
}

/**
 * Saves the found single volumes and omnibus editions. Volumes entered by hand keep
 * their values; only empty fields are filled in. Imported volumes are refreshed.
 */
export async function syncEnglishVolumes(series: Series, otherNames: string[] = []): Promise<SyncResult> {
  const { volumes, omnibuses } = await findEnglishVolumes(series, otherNames);
  const a = await saveEdition(series.id, 'standard', volumes);
  let b = { added: 0, updated: 0 };
  let omnibusError: Error | null = null;
  try {
    for (const line of new Set(omnibuses.map((o) => o.line))) {
      const r = await saveEdition(
        series.id,
        line,
        omnibuses.filter((o) => o.line === line),
      );
      b = { added: b.added + r.added, updated: b.updated + r.updated };
    }
  } catch (e) {
    omnibusError = e instanceof Error ? e : new Error(String(e));
  }
  const found = volumes.length + omnibuses.length;
  const note = found ? null : 'No English volumes found. It may not be licensed in English yet.';
  await supabase
    .from('series')
    .update({ volumes_synced_at: new Date().toISOString(), volumes_sync_note: note })
    .eq('id', series.id);
  if (omnibusError) throw omnibusError;
  return { found, added: a.added + b.added, updated: a.updated + b.updated };
}
