// Fetches the English volumes released so far for a series and saves them.
// Source: Google Books API (needs a free API key in EXPO_PUBLIC_GOOGLE_BOOKS_API_KEY).

import type { Series } from './data';
import { supabase } from './supabase';
import { parseVolumes, type BookListing, type ParsedVolume } from './volume-parse';

const API = 'https://www.googleapis.com/books/v1/volumes';
const PAGE = 40;
const MAX_PAGES = 5; // up to 200 listings, enough for long series with print and ebook editions
const STALE_AFTER_DAYS = 7;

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

async function fetchListings(title: string): Promise<BookListing[]> {
  const out: BookListing[] = [];
  for (let page = 0; page < MAX_PAGES; page++) {
    const params = new URLSearchParams({
      q: `intitle:"${title.replace(/"/g, '')}"`,
      printType: 'books',
      langRestrict: 'en',
      maxResults: String(PAGE),
      startIndex: String(page * PAGE),
      fields: 'totalItems,items(volumeInfo(title,subtitle,language,publisher,publishedDate,industryIdentifiers,imageLinks))',
      key: googleBooksKey,
    });
    const res = await fetch(`${API}?${params}`);
    const json = await res.json();
    if (!res.ok) {
      const msg: string = json?.error?.message ?? `Google Books request failed (${res.status})`;
      if (res.status === 429) throw new Error('Google Books daily limit reached. Try again tomorrow.');
      if (res.status === 400 || res.status === 403) throw new Error(`Google Books refused the request: ${msg}. Check the API key.`);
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
        thumbnail: (v.imageLinks?.thumbnail ?? v.imageLinks?.smallThumbnail ?? null)?.replace(/^http:/, 'https:') ?? null,
      });
    }
    if (items.length < PAGE) break;
  }
  return out;
}

/** Finds English volumes by trying the English title first, then the other names. */
export async function findEnglishVolumes(series: Pick<Series, 'title_english' | 'title_display' | 'title_romaji'>): Promise<ParsedVolume[]> {
  const names = [...new Set([series.title_english, series.title_display, series.title_romaji].filter(Boolean) as string[])];
  for (const name of names) {
    const volumes = parseVolumes(await fetchListings(name), names);
    if (volumes.length) return volumes;
  }
  return [];
}

export function needsVolumeSync(series: Series & { volumes_synced_at?: string | null }): boolean {
  if (!googleBooksKey) return false;
  if (!series.volumes_synced_at) return true;
  const age = Date.now() - Date.parse(series.volumes_synced_at);
  return age > STALE_AFTER_DAYS * 24 * 60 * 60 * 1000;
}

export type SyncResult = { found: number; added: number; updated: number };

/**
 * Saves the found volumes. Volumes entered by hand keep their values; only empty
 * fields are filled in. Imported volumes are refreshed with the latest dates.
 */
export async function syncEnglishVolumes(series: Series): Promise<SyncResult> {
  if (!googleBooksKey) throw new Error('Add EXPO_PUBLIC_GOOGLE_BOOKS_API_KEY to .env.local to fetch volume lists.');
  const found = await findEnglishVolumes(series);

  const existingRes = await supabase
    .from('volumes')
    .select('id, number, source, release_date, isbn, cover_url')
    .eq('series_id', series.id)
    .eq('edition', 'standard');
  if (existingRes.error) throw new Error(existingRes.error.message);
  const existing = new Map(
    (existingRes.data as { id: string; number: number; source: string; release_date: string | null; isbn: string | null; cover_url: string | null }[]).map(
      (v) => [v.number, v],
    ),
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
      if (!row.release_date && v.releaseDate) Object.assign(patch, { release_date: v.releaseDate, date_approximate: v.approximateDate });
      if (!row.isbn && v.isbn) patch.isbn = v.isbn;
      if (!row.cover_url && v.coverUrl) patch.cover_url = v.coverUrl;
    } else if (!v.inferred) {
      if (v.releaseDate !== row.release_date) Object.assign(patch, { release_date: v.releaseDate, date_approximate: v.approximateDate });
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
  await supabase.from('series').update({ volumes_synced_at: new Date().toISOString(), volumes_sync_note: note }).eq('id', series.id);
  return { found: found.length, added, updated };
}
