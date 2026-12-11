// Fetches the English volumes released so far for a series and saves them.
// Sources: Google Books API (needs a free API key in EXPO_PUBLIC_GOOGLE_BOOKS_API_KEY)
// and Open Library search (no key). Listings from both are merged, so a volume missing
// from one is usually found in the other.

import type { Series } from './data';
import { supabase } from './supabase';
import { openLibraryListings, parseVolumes, searchNames, type BookListing, type ParsedVolume } from './volume-parse';

const API = 'https://www.googleapis.com/books/v1/volumes';
const PAGE = 40;
const MAX_PAGES = 10; // up to 400 listings: long series have print, ebook and reprint entries per volume
const VARIANT_PAGES = 2; // other spellings of the name: enough to catch volumes listed only under that spelling
const STALE_AFTER_DAYS = 7;
// Lists checked before the matching rules last improved are refreshed on next open.
const RULES_UPDATED_AT = Date.parse('2026-12-11T23:00:00Z');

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

async function fetchListings(title: string, maxPages = MAX_PAGES): Promise<BookListing[]> {
  const out: BookListing[] = [];
  for (let page = 0; page < maxPages; page++) {
    const params = new URLSearchParams({
      q: `intitle:"${title.replace(/"/g, '')}"`,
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
    fields: 'title,subtitle,publish_date,isbn,language',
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
export async function findEnglishVolumes(
  series: Pick<Series, 'title_english' | 'title_display' | 'title_romaji'>,
  otherNames: string[] = [],
): Promise<ParsedVolume[]> {
  const allNames = [series.title_english, series.title_display, series.title_romaji, ...otherNames].filter(
    Boolean,
  ) as string[];
  const queries = searchNames(allNames);
  if (!queries.length) return [];

  const google = (async () => {
    const out: BookListing[] = [];
    for (const [i, q] of queries.entries()) out.push(...(await fetchListings(q, i === 0 ? MAX_PAGES : VARIANT_PAGES)));
    return out;
  })();
  const openLibrary = (async () => {
    const requests: ['title' | 'q', string][] = [
      ['title', queries[0]],
      ...queries.map((q) => ['q', q] as ['q', string]),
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

  const [g, o] = await Promise.all([google, openLibrary]);
  return parseVolumes([...g, ...o], allNames);
}

export function needsVolumeSync(series: Series & { volumes_synced_at?: string | null }): boolean {
  if (!googleBooksKey) return false;
  if (!series.volumes_synced_at) return true;
  if (Date.parse(series.volumes_synced_at) < RULES_UPDATED_AT) return true;
  const age = Date.now() - Date.parse(series.volumes_synced_at);
  return age > STALE_AFTER_DAYS * 24 * 60 * 60 * 1000;
}

export type SyncResult = { found: number; added: number; updated: number };

/**
 * Saves the found volumes. Volumes entered by hand keep their values; only empty
 * fields are filled in. Imported volumes are refreshed with the latest dates.
 */
export async function syncEnglishVolumes(series: Series, otherNames: string[] = []): Promise<SyncResult> {
  if (!googleBooksKey) throw new Error('Add EXPO_PUBLIC_GOOGLE_BOOKS_API_KEY to .env.local to fetch volume lists.');
  const found = await findEnglishVolumes(series, otherNames);

  const existingRes = await supabase
    .from('volumes')
    .select('id, number, source, release_date, isbn, cover_url')
    .eq('series_id', series.id)
    .eq('edition', 'standard');
  if (existingRes.error) throw new Error(existingRes.error.message);
  const existing = new Map(
    (
      existingRes.data as {
        id: string;
        number: number;
        source: string;
        release_date: string | null;
        isbn: string | null;
        cover_url: string | null;
      }[]
    ).map((v) => [v.number, v]),
  );

  let added = 0;
  let updated = 0;
  const inserts = [];
  for (const v of found) {
    const source = v.inferred ? 'inferred' : 'google_books';
    const row = existing.get(v.number);
    if (!row) {
      inserts.push({
        series_id: series.id,
        number: v.number,
        edition: 'standard',
        release_date: v.releaseDate,
        date_approximate: v.approximateDate,
        isbn: v.isbn,
        cover_url: v.coverUrl,
        source,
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
      if (v.isbn && !row.isbn) patch.isbn = v.isbn;
      if (v.coverUrl && !row.cover_url) patch.cover_url = v.coverUrl;
      if (row.source === 'inferred') patch.source = 'google_books';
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
    added = inserts.length;
  }

  const note = found.length ? null : 'No English volumes found on Google Books. It may not be licensed in English yet.';
  await supabase
    .from('series')
    .update({ volumes_synced_at: new Date().toISOString(), volumes_sync_note: note })
    .eq('id', series.id);
  return { found: found.length, added, updated };
}
