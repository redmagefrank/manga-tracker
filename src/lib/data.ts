// Data access for the app. All reads and writes go through Supabase with row-level security,
// so per-person rows are scoped to the signed-in user by the database.

import type { AniListManga } from './anilist';
import { displayTitle, genresAndTags } from './anilist';
import { buildTitleEntries, likeFragment, titleKeys } from './titles';
import { withCombinedBooks } from './combined-books';
import { supabase } from './supabase';
import { logUsage } from './usage';
import { immediateProblems, stillProblems } from '@shared/health.ts';
import { titleCase } from '@shared/volume-parse.ts';

export type Series = {
  id: string;
  anilist_id: number | null;
  mangadex_id: string | null;
  mangaupdates_id: number | null;
  title_display: string;
  title_romaji: string | null;
  title_english: string | null;
  title_native: string | null;
  cover_url: string | null;
  cover_color: string | null;
  volumes_synced_at: string | null;
  volumes_sync_note: string | null;
  status: string | null;
  format: string | null;
  country: string | null;
  publisher_en?: string | null;
  /** AniList genres, for the genre filter (filled in by the server for older series). */
  genres?: string[] | null;
  /** AniList's main tags for it: audience (Shounen, ...) and themes (Isekai, ...). */
  tags?: string[] | null;
  /** What the weekly health check couldn't fix ("No book found for vol. 3"); [] when fine. */
  health_problems?: string[] | null;
  health_requested_at?: string | null;
};

export const READING_STATUSES = ['reading', 'caught_up', 'planning', 'paused', 'completed', 'dropped'] as const;
export type ReadingStatus = (typeof READING_STATUSES)[number];

export const READ_SOURCES = [
  'Physical',
  'MANGA Plus',
  'VIZ Shonen Jump',
  'K Manga',
  'Azuki',
  'MangaDex',
  'Other',
] as const;

export type UserSeries = {
  series_id: string;
  reading_status: ReadingStatus;
  read_source: string | null;
  read_url: string | null;
  current_chapter: number | null;
  collects_physical: boolean;
  alerts_enabled: boolean;
  notes: string | null;
  /** On the wishlist: wanted, not collected yet. Kept out of My Manga, Missing volumes and stats. */
  wishlist: boolean;
  added_at?: string;
};

export type UserVolume = { owned: boolean; read: boolean; wishlist: boolean; preordered: boolean };

export type Volume = {
  id: string;
  series_id: string;
  number: number;
  edition: string;
  isbn: string | null;
  release_date: string | null;
  date_approximate: boolean;
  cover_url: string | null;
  source: string;
  first_chapter: number | null;
  last_chapter: number | null;
  covers_from: number | null;
  covers_to: number | null;
  /** The cover copied into Supabase Storage by the alert job (null until it has run). */
  cover_path?: string | null;
  cover_checked_at?: string | null;
  user_volumes: UserVolume[];
};

export type LibraryEntry = UserSeries & { series: Series; volumes: Volume[] };

const VOLUME_COLUMNS =
  'id, series_id, number, edition, isbn, release_date, date_approximate, cover_url, source, first_chapter, last_chapter, covers_from, covers_to, cover_path, cover_checked_at, user_volumes(owned, read, wishlist, preordered)';
// Before the cover and omnibus migrations have been run, those columns don't exist yet.
const VOLUME_COLUMNS_V2 = VOLUME_COLUMNS.replace(', cover_path, cover_checked_at', '');
const VOLUME_COLUMNS_V1 = VOLUME_COLUMNS_V2.replace(', covers_from, covers_to', '');

/** Loads volumes, still working on a database without the newer columns. */
async function selectVolumes(
  build: (columns: string) => PromiseLike<{ data: unknown; error: { message: string } | null }>,
) {
  const res = await build(VOLUME_COLUMNS);
  if (!res.error || !/cover_path|covers_(from|to)/.test(res.error.message)) return res;
  const v2 = await build(VOLUME_COLUMNS_V2);
  if (!v2.error || !/covers_(from|to)/.test(v2.error.message)) return v2;
  const old = await build(VOLUME_COLUMNS_V1);
  const rows = check(old) as Volume[] | null;
  return { data: (rows ?? []).map((v) => ({ ...v, covers_from: null, covers_to: null })), error: null };
}

/**
 * Drops placeholder singles: ones past the last English volume, and ones that only stand
 * for the contents of a collected edition: for a
 * series published in English only as 2-in-1s (Vinland Saga), the 2-in-1s are the books on
 * the shelf, and these rows have no ISBN or cover of their own. Rows you entered by hand or
 * have marked (owned, read, wishlist, preordered) are kept.
 */
export function withoutHollowSingles(volumes: Volume[]): Volume[] {
  const books = volumes.filter((v) => v.edition !== 'standard' && v.covers_from != null);
  // The newest single with real English details. Empty singles after it are Japanese volumes
  // not published in English yet (e.g. Shield Hero 28–30), picked up from stray listings.
  const lastReal = Math.max(
    0,
    ...volumes
      .filter((v) => v.edition === 'standard' && (v.isbn || v.release_date || v.source === 'manual'))
      .map((v) => v.number),
  );
  return volumes.filter((v) => {
    if (v.edition !== 'standard' || v.source === 'manual' || v.isbn || v.cover_url) return true;
    const marked = v.user_volumes?.some((u) => u.owned || u.read || u.wishlist || u.preordered);
    if (marked) return true;
    if (v.number > lastReal && !v.release_date) return false;
    return !books.some((b) => b.covers_from! <= v.number && v.number <= (b.covers_to ?? b.covers_from!));
  });
}

function check<T>(res: { data: T; error: { message: string } | null }): T {
  if (res.error) throw new Error(res.error.message);
  return res.data;
}

export function userVolume(v: Volume): UserVolume {
  return v.user_volumes[0] ?? { owned: false, read: false, wishlist: false, preordered: false };
}

// ---------------------------------------------------------------------------
// Adding series without duplicates
// ---------------------------------------------------------------------------

export type AddResult = { seriesId: string; matchedExisting: 'anilist' | 'title' | null; alreadyFollowed: boolean };

/**
 * Adds an AniList entry to the person's library.
 * Reuses an existing series when the AniList ID matches, or when any stored name
 * (English, romaji, Japanese or a synonym) normalizes to the same key.
 */
export async function addSeriesFromAniList(
  m: AniListManga,
  { wishlist = false }: { wishlist?: boolean } = {},
): Promise<AddResult> {
  let seriesId: string | null = null;
  let matchedExisting: AddResult['matchedExisting'] = null;

  const byId = check(await supabase.from('series').select('id').eq('anilist_id', m.id).maybeSingle());
  if (byId) {
    seriesId = byId.id;
    matchedExisting = 'anilist';
  }

  const entries = buildTitleEntries({
    romaji: m.title.romaji,
    english: m.title.english,
    native: m.title.native,
    synonyms: m.synonyms,
  });

  if (!seriesId) {
    const matches = check(
      await supabase.rpc('find_series_by_titles', { candidates: entries.map((e) => e.normalized) }),
    ) as Series[];
    // A title match on a series already tied to a different AniList entry is a different work
    // (for example the light novel versus the manga), so only reuse unlinked or same-ID rows.
    const match = matches.find((s) => s.anilist_id === null || s.anilist_id === m.id);
    if (match) {
      seriesId = match.id;
      matchedExisting = 'title';
      await supabase.from('series').update({ anilist_id: m.id }).eq('id', match.id).is('anilist_id', null);
    }
  }

  if (!seriesId) {
    const created = check(
      await supabase
        .from('series')
        .insert({
          anilist_id: m.id,
          title_display: displayTitle(m),
          title_romaji: m.title.romaji,
          title_english: m.title.english,
          title_native: m.title.native,
          cover_url: m.coverImage.extraLarge ?? m.coverImage.large,
          cover_color: m.coverImage.color,
          status: m.status,
          format: m.format,
          country: m.countryOfOrigin,
          genres: m.genres ?? null,
        })
        .select('id')
        .single(),
    );
    if (!created) throw new Error('Could not create the series');
    seriesId = created.id as string;
  }

  if (entries.length) {
    await supabase.from('series_titles').upsert(
      entries.map((e) => ({ series_id: seriesId, ...e })),
      { onConflict: 'series_id,normalized', ignoreDuplicates: true },
    );
  }

  return { seriesId, matchedExisting, ...(await follow(seriesId, wishlist)) };
}

/**
 * Follows a series: in the library, or on the wishlist. Adding a wishlisted series to the
 * library moves it over (Start collecting); wishlisting one already collected changes nothing.
 */
async function follow(seriesId: string, wishlist: boolean): Promise<{ alreadyFollowed: boolean }> {
  const existing = check(
    await supabase.from('user_series').select('series_id, wishlist').eq('series_id', seriesId).maybeSingle(),
  ) as { wishlist?: boolean } | null;
  if (!existing) {
    const alerts = wishlist ? await wishlistAlertsOn() : true;
    check(await supabase.from('user_series').insert({ series_id: seriesId, wishlist, alerts_enabled: alerts }));
    if (!wishlist) logUsage('series_added');
    return { alreadyFollowed: false };
  }
  if (existing.wishlist && !wishlist) await startCollecting(seriesId);
  return { alreadyFollowed: !existing.wishlist || wishlist };
}

async function wishlistAlertsOn(): Promise<boolean> {
  const { data } = await supabase.from('user_settings').select('wishlist_alerts').maybeSingle();
  return (data as { wishlist_alerts?: boolean } | null)?.wishlist_alerts !== false;
}

/** Moves a series from the wishlist into My Manga, with its alerts on. */
export async function startCollecting(seriesId: string) {
  check(
    await supabase
      .from('user_series')
      .update({ wishlist: false, alerts_enabled: true, updated_at: new Date().toISOString() })
      .eq('series_id', seriesId),
  );
  logUsage('series_added');
}

/** Turns new-volume alerts for every wishlisted series on or off (Account settings). */
export async function setWishlistAlerts(on: boolean) {
  check(await supabase.from('user_series').update({ alerts_enabled: on }).eq('wishlist', true));
}

/**
 * Adds a series by its name alone, for one AniList doesn't have (for example an
 * American manga like Devil's Candy). Its volumes are then looked up by that name.
 */
export async function addSeriesByName(name: string, coverUrl: string | null = null): Promise<AddResult> {
  // "devil's candy" typed in lowercase is saved as "Devil's Candy".
  const title = titleCase(name.trim());
  const entries = buildTitleEntries({ romaji: null, english: title, native: null, synonyms: [] });
  const matches = check(
    await supabase.rpc('find_series_by_titles', { candidates: entries.map((e) => e.normalized) }),
  ) as Series[];
  // Only reuse a series that was also added by name: one linked to AniList is the main entry
  // of a work, while a name can mean another edition (Pretty Guardian Sailor Moon).
  let seriesId = matches.find((s) => s.anilist_id === null)?.id as string | undefined;
  const matchedExisting: AddResult['matchedExisting'] = seriesId ? 'title' : null;
  if (seriesId) {
    // Added earlier under a lowercase name or without a picture: tidy it up.
    const old = matches.find((s) => s.id === seriesId);
    const patch: Record<string, unknown> = {};
    if (old && old.title_display === old.title_display.toLowerCase())
      patch.title_display = titleCase(old.title_display);
    if (old && !old.cover_url && coverUrl) patch.cover_url = coverUrl;
    if (Object.keys(patch).length) await supabase.from('series').update(patch).eq('id', seriesId);
  }
  if (!seriesId) {
    const created = check(
      await supabase
        .from('series')
        .insert({ title_display: title, title_english: title, format: 'MANGA', cover_url: coverUrl })
        .select('id')
        .single(),
    );
    if (!created) throw new Error('Could not create the series');
    seriesId = created.id as string;
    if (entries.length)
      await supabase.from('series_titles').upsert(
        entries.map((e) => ({ series_id: seriesId, ...e })),
        { onConflict: 'series_id,normalized', ignoreDuplicates: true },
      );
  }
  return { seriesId, matchedExisting, ...(await follow(seriesId, false)) };
}

/**
 * For a series added by name: the title printed on the books (searched as well as the name)
 * and, for one edition of a work printed more than once, the English publisher to keep to.
 */
export async function saveLookupSettings(seriesId: string, booksTitle: string, publisher: string) {
  check(
    await supabase
      .from('series')
      .update({ publisher_en: publisher.trim() || null })
      .eq('id', seriesId),
  );
  const entries = booksTitle.trim()
    ? buildTitleEntries({ romaji: null, english: booksTitle.trim(), native: null, synonyms: [] })
    : [];
  if (entries.length)
    check(
      await supabase.from('series_titles').upsert(
        entries.map((e) => ({ series_id: seriesId, ...e })),
        { onConflict: 'series_id,normalized', ignoreDuplicates: true },
      ),
    );
}

/**
 * Replaces a series' single volumes with a list of ISBNs, numbered in order from 1. For an
 * edition the sources can't tell apart from another (Kodansha's 12-volume Sailor Moon). The
 * series is then left alone by automatic lookups; covers come from the ISBNs.
 */
export async function setVolumeIsbns(seriesId: string, isbns: string[]) {
  check(await supabase.from('series').update({ format: 'ISBN_LIST' }).eq('id', seriesId));
  // Volumes past the end of the list (found earlier by name) become empty placeholders,
  // which the app hides.
  check(
    await supabase
      .from('volumes')
      .update({ isbn: null, cover_url: null, release_date: null, source: 'inferred' })
      .eq('series_id', seriesId)
      .eq('edition', 'standard')
      .gt('number', isbns.length),
  );
  check(
    await supabase.from('volumes').upsert(
      isbns.map((isbn, i) => ({
        series_id: seriesId,
        number: i + 1,
        edition: 'standard',
        isbn,
        cover_url: null,
        source: 'manual',
      })),
      { onConflict: 'series_id,number,edition' },
    ),
  );
}

/** Adds a built-in English edition (see catalog-search.ts) with its volumes' ISBNs. */
export async function addKnownEdition(e: {
  title: string;
  publisher: string;
  isbns: string[];
  status: string;
}): Promise<AddResult> {
  const result = await addSeriesByName(e.title);
  check(
    await supabase.from('series').update({ publisher_en: e.publisher, status: e.status }).eq('id', result.seriesId),
  );
  await setVolumeIsbns(result.seriesId, e.isbns);
  return result;
}

/** Finds library series whose names match a typed query, so search can say "already in your library". */
/** A volume's cover details, enough for its cover sources (see seriesCoverSources). */
export type CoverVolume = Pick<Volume, 'number' | 'edition' | 'isbn' | 'cover_url' | 'cover_path' | 'cover_checked_at' | 'source'>;

/**
 * Of these AniList ids, the series the app already holds English volumes (with an ISBN) for,
 * each with its first few such volumes (for an English cover in search).
 */
export async function seriesWithEnglishVolumes(anilistIds: number[]): Promise<Map<number, CoverVolume[]>> {
  if (!anilistIds.length) return new Map();
  const { data } = await supabase
    .from('series')
    .select('anilist_id, volumes!inner(number, edition, isbn, cover_url, cover_path, cover_checked_at, source)')
    .in('anilist_id', anilistIds.slice(0, 200))
    .not('volumes.isbn', 'is', null)
    .order('number', { referencedTable: 'volumes' })
    .limit(6, { referencedTable: 'volumes' });
  return new Map(
    ((data ?? []) as unknown as { anilist_id: number; volumes: CoverVolume[] }[]).map((r) => [r.anilist_id, r.volumes]),
  );
}

/**
 * Of these AniList ids, the search index's English volume 1 ISBNs, looked up ahead of time by
 * the server (null: looked up, none found). Ids not looked up yet are left out.
 */
export async function indexedFirstIsbns(anilistIds: number[]): Promise<Map<number, string | null>> {
  if (!anilistIds.length) return new Map();
  const ids = anilistIds.slice(0, 200);
  const [indexed, found] = await Promise.all([
    supabase.from('title_index').select('anilist_id, english_isbn').in('anilist_id', ids).not('cover_checked_at', 'is', null),
    supabase.from('found_covers').select('anilist_id, english_isbn').in('anilist_id', ids),
  ]);
  const out = new Map<number, string | null>(
    ((indexed.data ?? []) as { anilist_id: number; english_isbn: string | null }[]).map((r) => [
      r.anilist_id,
      r.english_isbn,
    ]),
  );
  // A cover a phone found (see saveFoundCovers) fills in where the server's lookup has none.
  for (const r of (found.data ?? []) as { anilist_id: number; english_isbn: string }[]) {
    if (!out.get(r.anilist_id)) out.set(r.anilist_id, r.english_isbn);
  }
  return out;
}

/** Saves English covers found in search for everyone's later searches. Never changes a known one. */
export async function saveFoundCovers(isbns: Map<number, string>): Promise<void> {
  await Promise.all(
    [...isbns].map(([id, isbn]) => supabase.rpc('save_found_cover', { p_anilist_id: id, p_isbn: isbn })),
  );
}

/**
 * How far the server's English-cover lookup for the title list has got (see the volume-alerts
 * 'cover-index' mode). Null when it can't be read or there's no title list yet.
 */
export async function coverIndexProgress(): Promise<{ done: number; total: number } | null> {
  const [all, left] = await Promise.all([
    supabase.from('title_index').select('anilist_id', { count: 'exact', head: true }),
    supabase.from('title_index').select('anilist_id', { count: 'exact', head: true }).is('cover_checked_at', null),
  ]);
  if (all.error || left.error || !all.count) return null;
  return { done: all.count - (left.count ?? 0), total: all.count };
}

export function libraryMatches(library: LibraryEntry[], m: AniListManga): LibraryEntry | undefined {
  const keys = new Set(
    buildTitleEntries({
      romaji: m.title.romaji,
      english: m.title.english,
      native: m.title.native,
      synonyms: m.synonyms,
    }).map((e) => e.normalized),
  );
  return library.find((entry) => {
    if (entry.series.anilist_id === m.id) return true;
    const names = [entry.series.title_romaji, entry.series.title_english, entry.series.title_native];
    return names.some((n) => n && titleKeys(n).some((k) => keys.has(k)));
  });
}

// ---------------------------------------------------------------------------
// Reads
// ---------------------------------------------------------------------------

const VOLUME_PAGE = 1000;

const FOLLOW_COLUMNS =
  'series_id, reading_status, read_source, read_url, current_chapter, collects_physical, alerts_enabled, notes, wishlist, added_at';

/** The series being collected (My Manga). */
export function loadLibrary(): Promise<LibraryEntry[]> {
  return loadFollows(false);
}

/** How many series are on the wishlist (for the button on My Manga). */
export async function wishlistCount(): Promise<number> {
  const { count } = await supabase
    .from('user_series')
    .select('series_id', { count: 'exact', head: true })
    .eq('wishlist', true);
  return count ?? 0;
}

/** The series on the wishlist. */
export function loadWishlist(): Promise<LibraryEntry[]> {
  return loadFollows(true);
}

async function loadFollows(wishlist: boolean): Promise<LibraryEntry[]> {
  const follows = check(
    await supabase
      .from('user_series')
      .select(`${FOLLOW_COLUMNS}, series(*)`)
      .eq('wishlist', wishlist)
      .order('updated_at', { ascending: false }),
  ) as unknown as (UserSeries & { series: Series })[];

  if (!follows.length) return [];
  await fillGenres(follows.map((f) => f.series));
  // Supabase sends at most 1,000 rows per request, and a library easily has more volumes than
  // that: read them a page at a time, or the last series lose volumes (and their counts go wrong).
  const ids = follows.map((f) => f.series_id);
  const volumes: Volume[] = [];
  for (let from = 0; ; from += VOLUME_PAGE) {
    const page = check(
      await selectVolumes((c) =>
        supabase
          .from('volumes')
          .select(c)
          .in('series_id', ids)
          .order('series_id')
          .order('number')
          .order('id')
          .range(from, from + VOLUME_PAGE - 1),
      ),
    ) as unknown as Volume[];
    volumes.push(...page);
    if (page.length < VOLUME_PAGE) break;
  }

  return follows.map((f) => {
    const own = withCombinedBooks(
      f.series.anilist_id,
      withoutHollowSingles(volumes.filter((v) => v.series_id === f.series_id)),
    );
    return { ...f, series: withCurrentProblems(f.series, own), volumes: own };
  });
}

/**
 * Series added before genres and tags were saved get them from AniList here, the first time
 * they're shown, so the genre filter works at once (the server also fills them in, slowly).
 * Saved for everyone, and changed in place so this load already has them.
 */
async function fillGenres(series: Series[]) {
  const missing = series.filter((s) => s.anilist_id && s.tags == null);
  if (!missing.length) return;
  const found = await genresAndTags([...new Set(missing.map((s) => s.anilist_id!))]).catch(() => null);
  if (!found) return;
  await Promise.all(
    missing.map(async (s) => {
      const g = found.get(s.anilist_id!);
      if (!g) return;
      s.genres = g.genres;
      s.tags = g.tags;
      await supabase.from('series').update({ genres: g.genres, tags: g.tags }).eq('id', s.id);
    }),
  );
}

/**
 * Drops warnings from the weekly health check whose cause has since been fixed (a book or
 * cover found, a fix shipped), adds the ones that need no check (immediateProblems), and
 * saves the list, so Needs attention is right as soon as a series is opened.
 */
function withCurrentProblems(series: Series, volumes: Volume[]): Series {
  const saved = series.health_problems ?? [];
  // A problem that shows on its own (no book found for any volume) is added right away.
  const stored = [...new Set([...saved, ...immediateProblems(volumes)])];
  if (!stored.length) return series;
  const today = new Date().toISOString().slice(0, 10);
  const current = stillProblems(stored, {
    today,
    volumes: volumes.map((v) => ({
      number: v.number,
      edition: v.edition,
      isbn: v.isbn,
      source: v.source,
      release_date: v.release_date,
      cover_path: v.cover_path ?? null,
      cover_checked_at: v.cover_checked_at ?? null,
      covers_from: v.covers_from,
      covers_to: v.covers_to,
    })),
  });
  if (current.join('\n') === saved.join('\n')) return series;
  void supabase
    .from('series')
    .update({ health_problems: current })
    .eq('id', series.id)
    .then(() => undefined);
  return { ...series, health_problems: current };
}

export type SeriesDetail = { series: Series; follow: UserSeries | null; volumes: Volume[]; titles: string[] };

export async function loadSeries(seriesId: string): Promise<SeriesDetail> {
  const [series, follow, volumes, titles] = await Promise.all([
    supabase.from('series').select('*').eq('id', seriesId).single(),
    supabase.from('user_series').select(FOLLOW_COLUMNS).eq('series_id', seriesId).maybeSingle(),
    selectVolumes((c) => supabase.from('volumes').select(c).eq('series_id', seriesId).order('number')),
    supabase.from('series_titles').select('title').eq('series_id', seriesId),
  ]);
  const own = withCombinedBooks(
    (check(series) as Series).anilist_id,
    withoutHollowSingles(check(volumes) as unknown as Volume[]),
  );
  return {
    series: withCurrentProblems(check(series) as Series, own),
    follow: check(follow) as UserSeries | null,
    volumes: own,
    titles: [...new Set((check(titles) as { title: string }[]).map((t) => t.title))],
  };
}

// ---------------------------------------------------------------------------
// Writes
// ---------------------------------------------------------------------------

export async function updateFollow(seriesId: string, patch: Partial<Omit<UserSeries, 'series_id'>>) {
  check(
    await supabase
      .from('user_series')
      .update({ ...patch, updated_at: new Date().toISOString() })
      .eq('series_id', seriesId),
  );
}

export async function removeFromLibrary(seriesId: string) {
  check(await supabase.from('user_series').delete().eq('series_id', seriesId));
}

/** Adds standard-edition volumes by number; numbers that already exist are left alone. */
export async function addVolumes(seriesId: string, numbers: number[], releaseDate: string | null = null) {
  if (!numbers.length) return;
  check(
    await supabase.from('volumes').upsert(
      numbers.map((number) => ({ series_id: seriesId, number, edition: 'standard', release_date: releaseDate })),
      { onConflict: 'series_id,number,edition', ignoreDuplicates: true },
    ),
  );
}

/**
 * Sets a volume's ISBN and/or cover image link by hand. The volume is then treated as
 * entered by hand, so automatic refreshes keep these values. The server saves a copy of the
 * new cover on its next hourly run; the app shows the new sources right away.
 */
export async function fixVolumeCover(volumeId: string, isbn: string | null, coverUrl: string | null) {
  const patch: Record<string, unknown> = { source: 'manual' };
  if (isbn) patch.isbn = isbn;
  if (coverUrl) patch.cover_url = coverUrl;
  check(await supabase.from('volumes').update(patch).eq('id', volumeId));
}

export async function updateVolume(
  volumeId: string,
  patch: Partial<Pick<Volume, 'release_date' | 'isbn' | 'first_chapter' | 'last_chapter'>>,
) {
  check(await supabase.from('volumes').update(patch).eq('id', volumeId));
}

/** Sets Owned / Read / Wishlist / Preordered on one or more volumes for the signed-in person. */
export async function setVolumeFlags(volumes: Volume[], patch: Partial<UserVolume>) {
  if (!volumes.length) return;
  const rows = volumes.map((v) => ({
    volume_id: v.id,
    ...userVolume(v),
    ...patch,
    // Owning a volume clears wishlist and preorder.
    ...(patch.owned ? { wishlist: false, preordered: false } : {}),
    updated_at: new Date().toISOString(),
  }));
  check(await supabase.from('user_volumes').upsert(rows, { onConflict: 'user_id,volume_id' }));
  if (patch.owned) logUsage('volumes_marked', volumes.filter((v) => !userVolume(v).owned).length);
}

/**
 * Records chapters as read up to `upTo`, and moves the reading counter forward.
 * Chapters are stored on their own, so chapters read online before a volume
 * collects them are kept and can be linked to that volume later.
 */
export async function markChaptersRead(seriesId: string, from: number, upTo: number) {
  const numbers: number[] = [];
  for (let n = Math.max(1, Math.floor(from)); n <= upTo; n++) numbers.push(n);
  if (!Number.isInteger(upTo)) numbers.push(upTo); // e.g. chapter 45.5
  if (numbers.length) {
    const chapters = check(
      await supabase
        .from('chapters')
        .upsert(
          numbers.map((number) => ({ series_id: seriesId, number, source: 'manual' })),
          { onConflict: 'series_id,number', ignoreDuplicates: false },
        )
        .select('id'),
    ) as { id: string }[];
    check(
      await supabase.from('user_chapters').upsert(
        chapters.map((c) => ({ chapter_id: c.id })),
        { onConflict: 'user_id,chapter_id', ignoreDuplicates: true },
      ),
    );
  }
  await updateFollow(seriesId, { current_chapter: upTo });
}

/**
 * "Report a problem": asks the server's health check to look this series over again on its
 * next hourly run (the app also looks it up again right away).
 */
export async function reportSeriesProblem(seriesId: string) {
  check(await supabase.from('series').update({ health_requested_at: new Date().toISOString() }).eq('id', seriesId));
}

/**
 * English volumes already known for series in the shared catalogue, by AniList id (series
 * someone has added before). Released books only. Series nobody has added aren't included.
 */
export async function knownEnglishVolumes(anilistIds: number[]): Promise<Map<number, number>> {
  const out = new Map<number, number>();
  if (!anilistIds.length) return out;
  const series = check(await supabase.from('series').select('id, anilist_id').in('anilist_id', anilistIds)) as {
    id: string;
    anilist_id: number;
  }[];
  if (!series.length) return out;
  const anilistOf = new Map(series.map((s) => [s.id, s.anilist_id]));
  const today = new Date().toISOString().slice(0, 10);
  const vols = check(
    await supabase
      .from('volumes')
      .select('series_id, release_date')
      .in('series_id', [...anilistOf.keys()])
      .eq('edition', 'standard')
      .not('isbn', 'is', null)
      .range(0, 999),
  ) as { series_id: string; release_date: string | null }[];
  for (const v of vols) {
    if (v.release_date && v.release_date > today) continue;
    const id = anilistOf.get(v.series_id)!;
    out.set(id, (out.get(id) ?? 0) + 1);
  }
  return out;
}

export type TitleIndexEntry = {
  anilist_id: number;
  title_english: string | null;
  title_romaji: string | null;
  popularity: number;
  is_adult: boolean;
};

/**
 * Popular manga whose English or romaji title starts with the typed text, then ones that
 * contain it anywhere, most popular first. Lets "Naru" suggest Naruto before the word is
 * finished, which AniList's own search doesn't. Empty until the server has built the list.
 */
export async function titleIndexMatches(query: string): Promise<TitleIndexEntry[]> {
  const q = likeFragment(query);
  if (q.length < 2) return [];
  const cols = 'anilist_id, title_english, title_romaji, popularity, is_adult';
  const pick = (pattern: string, limit: number) =>
    supabase
      .from('title_index')
      .select(cols)
      .or(`title_english.ilike."${pattern}",title_romaji.ilike."${pattern}"`)
      .order('popularity', { ascending: false })
      .limit(limit);
  const [starts, contains] = await Promise.all([pick(`${q}%`, 20), pick(`%${q}%`, 30)]);
  const seen = new Set<number>();
  const out: TitleIndexEntry[] = [];
  for (const r of [...(starts.data ?? []), ...(contains.data ?? [])] as TitleIndexEntry[]) {
    if (seen.has(r.anilist_id)) continue;
    seen.add(r.anilist_id);
    out.push(r);
  }
  return out;
}
