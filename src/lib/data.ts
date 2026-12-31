// Data access for the app. All reads and writes go through Supabase with row-level security,
// so per-person rows are scoped to the signed-in user by the database.

import type { AniListManga } from './anilist';
import { displayTitle, genresAndTags } from './anilist';
import { buildTitleEntries, likeFragment, titleKeys } from './titles';
import { withCombinedBooks } from './combined-books';
import { exactContents } from './exact-contents';
import { supabase } from './supabase';
import { isNoAnswer, NoSignalError } from './connection';
import { SHELVES, type Shelf } from './saved-copy';
import { shelfCopy } from './shelf-copy';
import { logUsage } from './usage';
import type { CalendarBook } from './calendar';
import { immediateProblems, stillProblems } from '@shared/health.ts';
import { releaseStates } from '@shared/release.ts';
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
  /** Collected books that came out in English only as ebooks ("omnibus:10"): never shown as missing. */
  digital_only_books?: string[] | null;
  /** Collected lines that ended at a given book ("omnibus:3"): no book past it is shown as missing. */
  line_ends?: string[] | null;
  health_requested_at?: string | null;
  /** Books and covers found, 0-100, from the catalog sweep; null before its first check. */
  completeness?: number | null;
  /** Checks in a row that still found something wrong (3+: left for a person). */
  health_misses?: number | null;
  /** Its books changed since its problems were worked out. */
  health_stale?: boolean | null;
};

export const READING_STATUSES = ['reading', 'caught_up', 'planning', 'paused', 'completed', 'dropped'] as const;
export type ReadingStatus = (typeof READING_STATUSES)[number];

export type UserSeries = {
  series_id: string;
  reading_status: ReadingStatus;
  collects_physical: boolean;
  alerts_enabled: boolean;
  /** Alerts were turned on or off for this series itself, so the wishlist setting leaves them be. */
  alerts_chosen?: boolean;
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
  covers_from: number | null;
  covers_to: number | null;
  /** The cover copied into Supabase Storage by the alert job (null until it has run). */
  cover_path?: string | null;
  cover_checked_at?: string | null;
  /** A cover link the server checked works (for volumes whose cover isn't copied). */
  cover_link?: string | null;
  /** The cover's copy in Cloudflare R2 (see _shared/cover-copies.ts). */
  cover_copy?: string | null;
  /** Only from ISBNdb, kept apart and shown where nothing else is known (see isbndbRows). */
  isbndb_cover?: string | null;
  description?: string | null;
  user_volumes: UserVolume[];
};

export type LibraryEntry = UserSeries & { series: Series; volumes: Volume[] };

const VOLUME_COLUMNS =
  'id, series_id, number, edition, isbn, release_date, date_approximate, cover_url, source, covers_from, covers_to, cover_path, cover_checked_at, cover_link, cover_copy, user_volumes(owned, read, wishlist, preordered)';
// Before the cover and omnibus migrations have been run, those columns don't exist yet.
const VOLUME_COLUMNS_V3 = VOLUME_COLUMNS.replace(', cover_copy', '');
const VOLUME_COLUMNS_V2 = VOLUME_COLUMNS_V3.replace(', cover_path, cover_checked_at, cover_link', '');
const VOLUME_COLUMNS_V1 = VOLUME_COLUMNS_V2.replace(', covers_from, covers_to', '');

/** Loads volumes, still working on a database without the newer columns. */
async function selectVolumes(
  build: (columns: string) => PromiseLike<{ data: unknown; error: { message: string } | null }>,
) {
  const res = await build(VOLUME_COLUMNS);
  if (!res.error || !/cover_copy|cover_path|covers_(from|to)/.test(res.error.message)) return res;
  const v3 = await build(VOLUME_COLUMNS_V3);
  if (!v3.error || !/cover_path|covers_(from|to)/.test(v3.error.message)) return v3;
  const v2 = await build(VOLUME_COLUMNS_V2);
  if (!v2.error || !/covers_(from|to)/.test(v2.error.message)) return v2;
  const old = await build(VOLUME_COLUMNS_V1);
  const rows = check(old) as Volume[] | null;
  return { data: (rows ?? []).map((v) => ({ ...v, covers_from: null, covers_to: null })), error: null };
}

type IsbndbRow = Pick<Volume, 'release_date' | 'date_approximate'> & {
  isbn: string;
  description?: string | null;
  cover_path: string | null;
};

const lacksCover = (v: Volume) => !v.cover_path && !v.cover_link && !v.cover_copy;

/**
 * What ISBNdb's separate store has for volumes missing a date or cover, or with `descriptions`
 * for all of them, by ISBN. Only used for showing, never saved. Empty without the store (removed, or not there yet)
 * or an answer: the volumes then show as they are.
 */
async function isbndbRows(volumes: Volume[], descriptions = false): Promise<Map<string | null, IsbndbRow>> {
  const wanted = volumes.filter((v) => v.isbn && (descriptions || !v.release_date || lacksCover(v)));
  const isbns = [...new Set(wanted.map((v) => v.isbn!))];
  const chunks = Array.from({ length: Math.ceil(isbns.length / 200) }, (_, i) => isbns.slice(i * 200, i * 200 + 200));
  const answers = await Promise.all(
    chunks.map((c) =>
      supabase
        .from('isbndb_books')
        .select(`isbn, release_date, date_approximate, cover_path${descriptions ? ', description' : ''}`)
        .in('isbn', c),
    ),
  ).catch(() => []);
  return new Map(answers.flatMap((a) => (a.data ?? []) as unknown as IsbndbRow[]).map((r) => [r.isbn, r]));
}

/** ISBNdb's date and cover only where the volume has none from anywhere else. */
export function fillFromIsbndb(v: Volume, r: IsbndbRow | undefined): Volume {
  if (!r) return v;
  return {
    ...v,
    ...(!v.release_date && r.release_date ? { release_date: r.release_date, date_approximate: r.date_approximate } : {}),
    isbndb_cover: lacksCover(v) ? r.cover_path : null,
    description: r.description ?? null,
  };
}

/**
 * Drops placeholder singles: ones past the last English volume, and ones that only stand
 * for the contents of a collected edition: for a
 * series published in English only as 2-in-1s (Vinland Saga), the 2-in-1s are the books on
 * the shelf, and these rows have no ISBN or cover of their own. Rows you entered by hand or
 * have marked (owned, read, wishlist, preordered) are kept. Only a collected book whose volume
 * list is exact (see exact-contents) hides a single: one whose range was worked out, or that is
 * numbered another way (Ranma ½'s 2-in-1s), leaves the singles showing.
 */
export function withoutHollowSingles(volumes: Volume[]): Volume[] {
  const exact = exactContents(volumes);
  const books = volumes.filter(exact);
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
  if (res.error) throw isNoAnswer(res.error.message) ? new NoSignalError() : new Error(res.error.message);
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
  const entries = buildTitleEntries({
    romaji: m.title.romaji,
    english: m.title.english,
    native: m.title.native,
    synonyms: m.synonyms,
  });
  // Checked by the database (add_series_from_anilist): it reuses the series with this AniList id
  // or a matching name, and only creates one when there's none.
  const added = check(
    await supabase.rpc('add_series_from_anilist', {
      p_anilist_id: m.id,
      p_title_display: displayTitle(m),
      p_title_romaji: m.title.romaji,
      p_title_english: m.title.english,
      p_title_native: m.title.native,
      p_cover_url: m.coverImage.extraLarge ?? m.coverImage.large,
      p_cover_color: m.coverImage.color,
      p_status: m.status,
      p_format: m.format,
      p_country: m.countryOfOrigin,
      p_genres: m.genres ?? null,
      p_titles: entries,
    }),
  ) as { seriesId: string; matchedExisting: AddResult['matchedExisting'] } | null;
  if (!added) throw new Error('Could not add the series');
  const { seriesId, matchedExisting } = added;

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
    // The phone's saved copy gets the new series too.
    void loadFollows(wishlist).catch(() => {});
    return { alreadyFollowed: false };
  }
  if (existing.wishlist && !wishlist) await startCollecting(seriesId);
  return { alreadyFollowed: !existing.wishlist || wishlist };
}

/** Adds a series already in the catalogue to My Manga (or moves it there from the wishlist). */
export async function addToLibrary(seriesId: string) {
  await follow(seriesId, false);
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
      .update({ wishlist: false, alerts_enabled: true, alerts_chosen: false, updated_at: new Date().toISOString() })
      .eq('series_id', seriesId),
  );
  await shelfCopy.setFollow(seriesId, { wishlist: false, alerts_enabled: true, alerts_chosen: false });
  logUsage('series_added');
}

/**
 * Turns new-volume alerts for the wishlisted series on or off (Account settings), except those
 * where they were switched on the series' own page.
 */
export async function setWishlistAlerts(on: boolean) {
  check(await supabase.from('user_series').update({ alerts_enabled: on }).eq('wishlist', true).eq('alerts_chosen', false));
}

/**
 * Adds a series by its name alone, for one AniList doesn't have (for example an
 * American manga like Devil's Candy). Its volumes are then looked up by that name.
 */
export async function addSeriesByName(
  name: string,
  { coverUrl = null, wishlist = false }: { coverUrl?: string | null; wishlist?: boolean } = {},
): Promise<AddResult> {
  // "devil's candy" typed in lowercase is saved as "Devil's Candy".
  const title = titleCase(name.trim());
  const entries = buildTitleEntries({ romaji: null, english: title, native: null, synonyms: [] });
  // Checked by the database (add_series_by_name): only a series also added by name is reused
  // (one linked to AniList is the main entry of a work, while a name can mean another edition,
  // like Pretty Guardian Sailor Moon). A reused one added in lowercase or without a picture is
  // tidied up.
  const added = check(
    await supabase.rpc('add_series_by_name', { p_title: title, p_cover_url: coverUrl, p_titles: entries }),
  ) as { seriesId: string; matchedExisting: AddResult['matchedExisting'] } | null;
  if (!added) throw new Error('Could not add the series');
  const { seriesId, matchedExisting } = added;
  return { seriesId, matchedExisting, ...(await follow(seriesId, wishlist)) };
}

/**
 * For a series added by name: the title printed on the books (searched as well as the name)
 * and, for one edition of a work printed more than once, the English publisher to keep to.
 */
export async function saveLookupSettings(seriesId: string, booksTitle: string, publisher: string) {
  const entries = booksTitle.trim()
    ? buildTitleEntries({ romaji: null, english: booksTitle.trim(), native: null, synonyms: [] })
    : [];
  check(
    await supabase.rpc('set_lookup_settings', { p_series_id: seriesId, p_publisher: publisher, p_titles: entries }),
  );
}

/**
 * Replaces a series' single volumes with a list of ISBNs, numbered in order from 1. For an
 * edition the sources can't tell apart from another (Kodansha's 12-volume Sailor Moon). The
 * series is then left alone by automatic lookups; covers come from the ISBNs.
 */
export async function setVolumeIsbns(seriesId: string, isbns: string[]) {
  check(await supabase.rpc('set_volume_isbns', { p_series_id: seriesId, p_isbns: isbns }));
}

/** Adds a built-in English edition (see catalog-search.ts) with its volumes' ISBNs. */
export async function addKnownEdition(
  e: { title: string; publisher: string; isbns: string[]; status: string },
  { wishlist = false }: { wishlist?: boolean } = {},
): Promise<AddResult> {
  const result = await addSeriesByName(e.title, { wishlist });
  check(
    await supabase.rpc('set_known_edition', {
      p_series_id: result.seriesId,
      p_publisher: e.publisher,
      p_status: e.status,
      p_isbns: e.isbns,
    }),
  );
  return result;
}

/** Finds library series whose names match a typed query, so search can say "already in your library". */
/** A volume's cover details, enough for its cover sources (see seriesCoverSources). */
export type CoverVolume = Pick<Volume, 'number' | 'edition' | 'isbn' | 'cover_url' | 'cover_path' | 'cover_checked_at' | 'cover_link' | 'cover_copy' | 'source'>;

/**
 * Of these AniList ids, the series the app already holds English volumes (with an ISBN) for,
 * each with its first few such volumes (for an English cover in search).
 */
export async function seriesWithEnglishVolumes(anilistIds: number[]): Promise<Map<number, CoverVolume[]>> {
  if (!anilistIds.length) return new Map();
  const { data } = await supabase
    .from('series')
    .select('anilist_id, volumes!inner(number, edition, isbn, cover_url, cover_path, cover_checked_at, cover_link, cover_copy, source)')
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

/**
 * The entry added by this name alone, if any. Like add_series_by_name, it skips series linked to
 * AniList: a name can mean another edition of one (Pretty Guardian Sailor Moon).
 */
export function nameMatches(entries: LibraryEntry[], name: string): LibraryEntry | undefined {
  const keys = new Set(titleKeys(name));
  return entries.find(
    ({ series }) =>
      series.anilist_id === null &&
      [series.title_display, series.title_english].some((n) => n && titleKeys(n).some((k) => keys.has(k))),
  );
}

// ---------------------------------------------------------------------------
// Reads
// ---------------------------------------------------------------------------

const VOLUME_PAGE = 1000;

const FOLLOW_COLUMNS =
  'series_id, reading_status, collects_physical, alerts_enabled, notes, wishlist, added_at';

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

/**
 * The signed-in person's id. Without a working sign-in (it couldn't be renewed for lack of signal)
 * the server would answer as if you followed nothing, so this throws instead.
 */
async function signedInId(): Promise<string> {
  const { data } = await supabase.auth.getSession();
  if (!data.session) throw new NoSignalError();
  return data.session.user.id;
}

/** Loads a list whole, and keeps it as the phone's saved copy. */
async function loadFollows(wishlist: boolean): Promise<LibraryEntry[]> {
  const shelf: Shelf = wishlist ? 'wishlist' : 'library';
  const changes = shelfCopy.changeCount();
  const userId = await signedInId();
  const entries = await fetchFollows(wishlist);
  void shelfCopy.save(shelf, userId, entries, changes);
  return entries;
}

async function fetchFollows(wishlist: boolean): Promise<LibraryEntry[]> {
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

  const isbndb = await isbndbRows(volumes);
  return follows.map((f) => {
    const own = withCombinedBooks(
      f.series.anilist_id,
      withoutHollowSingles(volumes.filter((v) => v.series_id === f.series_id)),
    );
    // Problems go by what our own sources have.
    return { ...f, series: withCurrentProblems(f.series, own), volumes: own.map((v) => fillFromIsbndb(v, isbndb.get(v.isbn))) };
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
      await supabase.rpc('fill_series_genres', { p_series_id: s.id, p_genres: g.genres, p_tags: g.tags });
    }),
  );
}

/**
 * Drops warnings from the weekly health check whose cause has since been fixed (a book or
 * cover found, a fix shipped), adds the ones that need no check (immediateProblems), and
 * saves the list, so Needs attention is right as soon as a series is opened.
 */
function withCurrentProblems<T extends AttentionSeries>(series: T, volumes: Volume[]): T {
  const saved = series.health_problems ?? [];
  // A problem that shows on its own (no book found for any volume) is added right away.
  const stored = [...new Set([...saved, ...immediateProblems(volumes)])];
  if (!stored.length) return series;
  const today = new Date().toISOString().slice(0, 10);
  const current = stillProblems(stored, {
    today,
    digitalOnly: series.digital_only_books ?? [],
    lineEnds: series.line_ends ?? [],
    volumes: volumes.map((v) => ({
      number: v.number,
      edition: v.edition,
      isbn: v.isbn,
      source: v.source,
      release_date: v.release_date,
      cover_path: v.cover_path ?? null,
      cover_checked_at: v.cover_checked_at ?? null,
      cover_link: v.cover_link ?? null,
      covers_from: v.covers_from,
      covers_to: v.covers_to,
    })),
  });
  if (current.join('\n') === saved.join('\n')) return series;
  void supabase
    .rpc('set_health_problems', { p_series_id: series.id, p_problems: current })
    .then(() => undefined);
  return { ...series, health_problems: current };
}

/** A book on the release calendar, with what its cover needs. */
export type ReleaseBook = CalendarBook & { volume: Volume; color: string | null };

type ReleaseSeries = Pick<
  Series,
  'id' | 'title_display' | 'title_english' | 'title_romaji' | 'title_native' | 'cover_color'
>;
const RELEASE_COLUMNS = `${VOLUME_COLUMNS}, series!inner(id, title_display, title_english, title_romaji, title_native, cover_color)`;

function releaseBook(v: Volume, s: ReleaseSeries, follow: CalendarBook['follow']): ReleaseBook | [] {
  if (!v.release_date) return [];
  return {
    id: v.id,
    seriesId: s.id,
    title: s.title_display,
    names: [s.title_display, s.title_english, s.title_romaji, s.title_native].filter((n): n is string => Boolean(n)),
    number: v.number,
    edition: v.edition,
    coversFrom: v.covers_from,
    coversTo: v.covers_to,
    isbn: v.isbn,
    date: v.release_date,
    approximate: v.date_approximate,
    follow,
    owned: userVolume(v).owned,
    preordered: userVolume(v).preordered,
    volume: v,
    color: s.cover_color,
  };
}

/** The dated books of a library already loaded, as the calendar has them. */
export const libraryReleases = (library: LibraryEntry[]): ReleaseBook[] =>
  library.flatMap((e) => e.volumes.flatMap((v) => releaseBook(v, e.series, 'library')));

/**
 * Every book in the catalogue dated from the start of this month on, or only to this year (see
 * calendarBooks), with whether you follow its series and your marks on it.
 */
export async function loadReleases(today: string): Promise<ReleaseBook[]> {
  type Row = Volume & { series: ReleaseSeries };
  const dated = `release_date.gte.${today.slice(0, 7)}-01,and(date_approximate.is.true,release_date.eq.${today.slice(0, 4)}-01-01)`;
  const pages = async (build: () => ReturnType<typeof releaseQuery>) => {
    const rows: Row[] = [];
    for (let from = 0; ; from += VOLUME_PAGE) {
      const page = check(await build().range(from, from + VOLUME_PAGE - 1)) as unknown as Row[];
      rows.push(...page);
      if (page.length < VOLUME_PAGE) return rows;
    }
  };
  const releaseQuery = () => supabase.from('volumes').select(RELEASE_COLUMNS).order('id');
  const [rows, follows] = await Promise.all([
    pages(() => releaseQuery().or(dated)),
    supabase.from('user_series').select('series_id, wishlist').then(check),
  ]);
  const followed = new Map((follows as { series_id: string; wishlist: boolean }[]).map((f) => [f.series_id, f.wishlist]));
  // Books of your series that only ISBNdb has a date for show here as they do on their own page.
  if (followed.size)
    rows.push(
      ...(await pages(() =>
        releaseQuery()
          .in('series_id', [...followed.keys()])
          .is('release_date', null)
          .not('isbn', 'is', null),
      )),
    );
  const isbndb = await isbndbRows(rows);
  return rows.flatMap((row) => {
    const v = fillFromIsbndb(row, isbndb.get(row.isbn));
    const wishlist = followed.get(row.series.id);
    return releaseBook(v, row.series, wishlist === undefined ? null : wishlist ? 'wishlist' : 'library');
  });
}

export type SeriesDetail = { series: Series; follow: UserSeries | null; volumes: Volume[]; titles: string[] };

/** A followed series from the phone's saved copy, and when that copy is from. */
export async function savedSeries(
  seriesId: string,
  userId: string,
): Promise<{ detail: SeriesDetail; at: string } | null> {
  for (const shelf of SHELVES) {
    const saved = await shelfCopy.read(shelf, userId);
    const entry = saved?.entries.find((e) => e.series_id === seriesId);
    if (entry) {
      const { series, volumes, ...follow } = entry;
      return { detail: { series, follow, volumes, titles: [] }, at: saved!.at };
    }
  }
  return null;
}

export async function loadSeries(seriesId: string): Promise<SeriesDetail> {
  await signedInId();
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
  const isbndb = await isbndbRows(own, true);
  return {
    series: withCurrentProblems(check(series) as Series, own),
    follow: check(follow) as UserSeries | null,
    volumes: own.map((v) => fillFromIsbndb(v, isbndb.get(v.isbn))),
    titles: [...new Set((check(titles) as { title: string }[]).map((t) => t.title))],
  };
}

// ---------------------------------------------------------------------------
// Writes
// ---------------------------------------------------------------------------

export type AttentionSeries = Pick<
  Series,
  | 'id'
  | 'title_display'
  | 'health_problems'
  | 'completeness'
  | 'health_misses'
  | 'health_stale'
  | 'digital_only_books'
  | 'line_ends'
>;

/**
 * Every series in the catalogue with something the catalog sweep couldn't fix, followed or
 * not: the owner's review list (admins). Nobody is alerted about these.
 */
export async function loadCatalogAttention(): Promise<AttentionSeries[]> {
  const out: AttentionSeries[] = [];
  for (let from = 0; ; from += 1000) {
    const { data, error } = await supabase
      .from('series')
      .select(
        'id, title_display, health_problems, completeness, health_misses, health_stale, digital_only_books, line_ends',
      )
      .neq('health_problems', '{}')
      .order('id')
      .range(from, from + 999);
    if (error) throw new Error(error.message);
    out.push(...((data ?? []) as AttentionSeries[]));
    if ((data ?? []).length < 1000) break;
  }
  return withFixedDropped(out);
}

// Series whose warnings are worked out again when the list opens; the hourly job does any others.
const ATTENTION_RECHECK = 50;

/**
 * The list without warnings already fixed: series whose books changed since the last check
 * (health_stale) have theirs worked out again from the saved books now.
 */
async function withFixedDropped(list: AttentionSeries[]): Promise<AttentionSeries[]> {
  const ids = list.filter((s) => s.health_stale).slice(0, ATTENTION_RECHECK).map((s) => s.id);
  if (!ids.length) return list;
  const volumes = new Map<string, Volume[]>(ids.map((id) => [id, []]));
  // Read whole, a page at a time: a series judged on part of its books would look wrong.
  for (let from = 0; ; from += 1000) {
    const { data, error } = await supabase
      .from('volumes')
      .select(VOLUME_COLUMNS)
      .in('series_id', ids)
      .order('id')
      .range(from, from + 999);
    if (error) return list;
    for (const v of (data ?? []) as unknown as Volume[]) volumes.get(v.series_id)?.push(v);
    if ((data ?? []).length < 1000) break;
  }
  return list
    .map((s) => (volumes.has(s.id) ? withCurrentProblems(s, volumes.get(s.id)!) : s))
    .filter((s) => s.health_problems?.length);
}

export type UnmatchedEnglish = {
  mu_id: number;
  title: string;
  type: string;
  year: number | null;
  match_note: string | null;
  /** Added from MangaUpdates instead (or already in the catalogue under another name). */
  series_id: string | null;
  add_note: string | null;
};

/**
 * Series printed in English (MangaUpdates' English list) that the catalog job couldn't match
 * to an AniList entry: added from MangaUpdates instead, or not (no English books found), for
 * an admin to look over (a duplicate under another name, a wrong book). Empty before the
 * English list's migration, and for everyone else.
 */
export async function loadUnmatchedEnglish(): Promise<{ total: number; rows: UnmatchedEnglish[] }> {
  const { data, count, error } = await supabase
    .from('english_index')
    .select('mu_id, title, type, year, match_note, series_id, add_note', { count: 'exact' })
    .eq('print', true)
    .not('matched_at', 'is', null)
    .is('anilist_id', null)
    .order('title')
    .limit(100);
  if (error) return { total: 0, rows: [] };
  return { total: count ?? 0, rows: (data ?? []) as UnmatchedEnglish[] };
}

export type PossibleDuplicate = {
  series_a: string;
  title_a: string;
  series_b: string;
  title_b: string;
  shared: number;
  /** The shared books, as each series lists them. */
  books_a: { edition: string; number: number }[];
  books_b: { edition: string; number: number }[];
};

/** Pairs of series that list the same book (ISBN): a duplicate, or books in the wrong series. Admins only. */
export async function loadPossibleDuplicates(): Promise<PossibleDuplicate[]> {
  const { data, error } = await supabase.rpc('possible_duplicates');
  return error ? [] : ((data ?? []) as PossibleDuplicate[]);
}

export type CatalogTotals = {
  counted_at: string;
  series: number;
  books: number;
  books_with_cover: number;
  /** Printed in English (MangaUpdates' list) but not in the catalogue yet. */
  series_to_add: number;
  books_no_isbn: number;
  books_no_cover: number;
  /** The part of books_no_cover that has an ISBN to look a cover up by. */
  books_no_cover_with_isbn: number;
  series_no_books: number;
  series_no_cover: number;
  series_flagged: number;
  flagged_books_missing: number;
  flagged_covers_missing: number;
  flagged_contents_unknown: number;
  flagged_odd_isbn: number;
  possible_duplicates: number;
};

/** Live counts of the whole catalogue: what it holds, what is missing and what needs fixing. Admins only. */
export async function loadCatalogTotals(): Promise<CatalogTotals> {
  return check(await supabase.rpc('catalog_totals')) as CatalogTotals;
}

/** Whether the signed-in person is an admin (public.user_roles), who may change any series. */
export async function isAdmin(): Promise<boolean> {
  const { data } = await supabase.rpc('is_admin');
  return data === true;
}

export async function updateFollow(seriesId: string, patch: Partial<Omit<UserSeries, 'series_id'>>) {
  check(
    await supabase
      .from('user_series')
      .update({ ...patch, updated_at: new Date().toISOString() })
      .eq('series_id', seriesId),
  );
  await shelfCopy.setFollow(seriesId, patch);
}

export async function removeFromLibrary(seriesId: string) {
  check(await supabase.from('user_series').delete().eq('series_id', seriesId));
  await shelfCopy.drop(seriesId);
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
  await shelfCopy.setMarks(
    new Map(rows.map((r) => [r.volume_id, { owned: r.owned, read: r.read, wishlist: r.wishlist, preordered: r.preordered }])),
  );
  if (patch.owned) logUsage('volumes_marked', volumes.filter((v) => !userVolume(v).owned).length);
}

/**
 * "Report a problem": asks the server's health check to look this series over again on its
 * next hourly run (the app also looks it up again right away).
 */
export async function reportSeriesProblem(seriesId: string) {
  check(await supabase.rpc('request_series_check', { p_series_id: seriesId }));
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
      .select('series_id, number, release_date, date_approximate, source')
      .in('series_id', [...anilistOf.keys()])
      .eq('edition', 'standard')
      .not('isbn', 'is', null)
      .range(0, 999),
  ) as Pick<Volume, 'series_id' | 'number' | 'release_date' | 'date_approximate' | 'source'>[];
  for (const [seriesId, id] of anilistOf) {
    const mine = vols.filter((v) => v.series_id === seriesId);
    const states = releaseStates(
      mine.map((v) => ({
        number: v.number,
        edition: 'standard',
        date: v.release_date,
        approximate: v.date_approximate,
        source: v.source,
      })),
      today,
    );
    const count = states.filter((s) => s === 'released').length;
    if (count) out.set(id, count);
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
