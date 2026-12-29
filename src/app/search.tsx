import { router } from 'expo-router';
import { useEffect, useMemo, useRef, useState } from 'react';
import { Pressable, View } from 'react-native';

import { Typeahead, type Suggestion } from '@/components/typeahead';
import { Button, Card, ErrorText, Screen, T } from '@/components/ui';
import { scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { displayTitle, mangaByIds, searchManga, type AniListManga } from '@/lib/anilist';
import { coverCandidates } from '@shared/cover-sources.ts';
import { titleCase } from '@shared/volume-parse.ts';

import { SeriesCover } from '@/components/series-cover';
import {
  englishBookNames,
  firstEnglishIsbn,
  firstVolumeIsbn,
  hasEnglishVolumes,
  type BookNames,
  knownEditions,
  mainAniListId,
  oneSeriesResults,
  oneShotIsBook,
  oneShotToCheck,
  searchCatalog,
  type CatalogSeries,
  type KnownEdition,
} from '@/lib/catalog-search';
import {
  addKnownEdition,
  addSeriesByName,
  addSeriesFromAniList,
  libraryMatches,
  loadWishlist,
  nameMatches,
  removeFromLibrary,
  seriesWithEnglishVolumes,
  titleIndexMatches,
  indexedFirstIsbns,
  coverIndexProgress,
  saveFoundCovers,
  userVolume,
  type CoverVolume,
  type LibraryEntry,
} from '@/lib/data';
import { seriesCoverSources } from '@/lib/covers';
import { rankByQuery, titleKeys } from '@/lib/titles';
import { publicationStatus, removalWarning } from '@/lib/collection';
import { RemovalWarning } from '@/components/removal-warning';
import { loadSettings } from '@/lib/settings';
import { useLibrary } from '@/lib/use-library';

const FORMAT_LABEL: Record<string, string> = { MANGA: 'Manga', NOVEL: 'Light novel', ONE_SHOT: 'One-shot' };
const COUNTRY_LABEL: Record<string, string> = { JP: 'Japan', KR: 'Korea', CN: 'China', TW: 'Taiwan' };
const MAX_LIBRARY_SUGGESTIONS = 5;
const MAX_ANILIST_SUGGESTIONS = 30; // the dropdown scrolls

const mangaTitles = (m: AniListManga) => [m.title.english, m.title.romaji, m.title.native];
const mangaSynonyms = (m: AniListManga) => m.synonyms;
const mangaNames = (m: AniListManga) => [...mangaTitles(m), ...mangaSynonyms(m)];
const MAX_INDEX_LOOKUPS = 20;

/** A search result, with its English cover pictures (empty when no English book is known). */
type Found = AniListManga & { englishCovers: string[]; coverLookedUp?: boolean };

/**
 * English cover pictures for a result: the app's own first volumes (saved copy, publisher
 * scans), else volume 1 by the ISBN Open Library gave. AniList's picture is the Japanese cover.
 */
function englishCoversFor(m: AniListManga, held: CoverVolume[] | undefined, firstIsbn: string | null): string[] {
  if (held?.length) return seriesCoverSources({ cover_url: null }, held);
  return firstIsbn ? coverCandidates({ isbn: firstIsbn, cover_url: null }) : [];
}

/**
 * AniList's search only matches whole words ("Naru" doesn't find Naruto), so the typed text
 * is also matched against the start of popular titles. The best of those are fetched in full
 * and added to AniList's results, most popular first.
 *
 * Only series with English volumes are shown (see hasEnglishVolumes). Open Library, which
 * confirms most of them, is slow (often a second or more), so `onSure` first gets the results
 * already known to be English (the app holds their volumes, or AniList links an English print
 * publisher), and the rest join when Open Library answers.
 */
async function findSeries(q: string, onSure?: (sure: Found[]) => void): Promise<Found[]> {
  // Open Library is asked at once, alongside AniList.
  const bookNamesAnswer = englishBookNames(q);
  const [rawFound, indexed] = await Promise.all([searchManga(q), titleIndexMatches(q).catch(() => [])]);
  // A series AniList splits into an entry per book shows once, under its own name.
  const found = oneSeriesResults(rawFound);
  const have = new Set(found.map((m) => m.id));
  const extraIds = rankByQuery(
    indexed.filter((e) => !have.has(e.anilist_id)),
    (e) => [e.title_english, e.title_romaji],
    q,
  )
    .filter((r) => r.score > 0)
    .slice(0, MAX_INDEX_LOOKUPS)
    .map((r) => r.item.anilist_id);
  const ids = [...new Set([...have, ...extraIds].map(mainAniListId))];
  const [extra, withVolumes, indexedIsbns] = await Promise.all([
    mangaByIds(extraIds).catch(() => [] as AniListManga[]),
    seriesWithEnglishVolumes(ids).catch(() => new Map<number, CoverVolume[]>()),
    indexedFirstIsbns(ids).catch(() => new Map<number, string | null>()),
  ]);
  const all = oneSeriesResults([...found, ...extra]);
  // Equal matches show the most popular first.
  const shown = (bookNames: BookNames | null, oneShotBooks: Set<number>) =>
    all
      .filter((m) => hasEnglishVolumes(m, { withVolumes, bookNames, oneShotBooks }))
      .sort((a, b) => (b.popularity ?? 0) - (a.popularity ?? 0))
      .map((m) => ({
        ...m,
        // Looked up ahead of time (see indexedFirstIsbns): no need to look again below.
        coverLookedUp: indexedIsbns.has(m.id),
        englishCovers: englishCoversFor(
          m,
          withVolumes.get(m.id),
          indexedIsbns.get(m.id) ?? firstEnglishIsbn(m, bookNames),
        ),
      }));
  // An empty answer counts nothing as found in Open Library: only the sure ones pass.
  onSure?.(shown(new Map(), new Set()));
  const oneShots = all.flatMap((m) => {
    const title = oneShotToCheck(m);
    return title ? [{ m, title }] : [];
  });
  const [bookNames, oneShotBooks] = await Promise.all([
    bookNamesAnswer,
    Promise.all(
      oneShots
        .slice(0, 5)
        .map(async ({ m, title }) => (oneShotIsBook(m, await englishBookNames(title, 'title')) ? [m.id] : [])),
    ).then((ids) => new Set(ids.flat())),
  ]);
  return shown(bookNames, oneShotBooks);
}

const MAX_TITLE_COVER_LOOKUPS = 8;

/**
 * For the top results with no English cover yet, volume 1's ISBN from an Open Library search
 * by the result's own title (see firstVolumeIsbn). Returns the same list when nothing was found.
 */
async function withTitleCovers(found: Found[]): Promise<Found[]> {
  const todo = found.filter((m) => !m.englishCovers.length && !m.coverLookedUp).slice(0, MAX_TITLE_COVER_LOOKUPS);
  if (!todo.length) return found;
  const isbns = new Map<number, string>();
  await Promise.all(
    todo.map(async (m) => {
      const isbn = await firstVolumeIsbn([m.title.english, m.title.romaji]).catch(() => null);
      if (isbn) isbns.set(m.id, isbn);
    }),
  );
  if (!isbns.size) return found;
  // Saved for everyone, so this series shows its English cover from the start next time.
  void saveFoundCovers(isbns).catch(() => {});
  return found.map((m) =>
    isbns.has(m.id) ? { ...m, englishCovers: coverCandidates({ isbn: isbns.get(m.id)!, cover_url: null }) } : m,
  );
}

/**
 * A result's pictures: English covers only. AniList's picture is the Japanese cover, so a
 * result whose English cover isn't known (yet) shows a plain tile in its colour instead.
 */
const coversOf = (m: Found) => m.englishCovers;

/** Names that differ by more than capitals ("Bleach" and "BLEACH" are one name), first spelling kept. */
function distinctNames(names: (string | null | undefined)[]): string[] {
  const seen = new Set<string>();
  return names.filter((n): n is string => {
    if (!n || seen.has(n.toLowerCase())) return false;
    seen.add(n.toLowerCase());
    return true;
  });
}
const entryNames = (e: LibraryEntry) => [
  e.series.title_display,
  e.series.title_english,
  e.series.title_romaji,
  e.series.title_native,
];

type Target =
  | { kind: 'library'; entry: LibraryEntry }
  | { kind: 'anilist'; manga: Found; inLibrary?: LibraryEntry }
  | { kind: 'known'; edition: KnownEdition }
  | { kind: 'catalog'; series: CatalogSeries };

// No volume count: AniList's is the Japanese edition's, and English editions are sometimes
// split or combined differently. The series page counts the English volumes.
function metaLine(m: AniListManga) {
  return [
    FORMAT_LABEL[m.format ?? ''] ?? m.format,
    COUNTRY_LABEL[m.countryOfOrigin ?? ''] ?? m.countryOfOrigin,
    m.startDate?.year,
    publicationStatus(m.status),
  ]
    .filter(Boolean)
    .join(' · ');
}

/**
 * What a result's card shows and does. Every result not in the library yet opens this card, so
 * nothing is added before "Add to my library" or "Wishlist" is tapped.
 */
type Choice = {
  key: string;
  title: string;
  otherNames: string[];
  meta: string;
  covers: string[];
  color: string | null;
  /** This series among the library's or the wishlist's entries. */
  findIn: (entries: LibraryEntry[]) => LibraryEntry | undefined;
  add: (wishlist: boolean) => Promise<{ seriesId: string }>;
};

function aniListChoice(m: Found): Choice {
  // English title on top, romaji underneath. Japanese and alternate names still match the search but aren't shown.
  const [title = displayTitle(m), ...otherNames] = distinctNames([m.title.english, m.title.romaji]).concat(
    m.title.english || m.title.romaji ? [] : distinctNames([m.title.native]),
  );
  return {
    key: `al-${m.id}`,
    title,
    otherNames,
    meta: metaLine(m),
    covers: coversOf(m),
    color: m.coverImage.color,
    findIn: (entries) => libraryMatches(entries, m),
    add: (wishlist) => addSeriesFromAniList(m, { wishlist }),
  };
}

function knownChoice(e: KnownEdition): Choice {
  return {
    key: `known-${e.key}`,
    title: e.title,
    otherNames: [],
    meta: e.note,
    covers: coverCandidates({ isbn: e.isbns[0], cover_url: null }),
    color: null,
    findIn: (entries) => nameMatches(entries, e.title),
    add: (wishlist) => addKnownEdition(e, { wishlist }),
  };
}

const catalogMeta = (c: CatalogSeries) => `Manga · ${c.volumes} English volume${c.volumes === 1 ? '' : 's'}`;

function catalogChoice(c: CatalogSeries): Choice {
  return {
    key: `cat-${c.name}`,
    title: c.name,
    otherNames: [],
    meta: catalogMeta(c),
    covers: c.coverUrl ? [c.coverUrl] : [],
    color: null,
    findIn: (entries) => nameMatches(entries, c.name),
    add: (wishlist) => addSeriesByName(c.name, { coverUrl: c.coverUrl, wishlist }),
  };
}

/** For a series no source has: its volumes are looked up by the typed name. */
function typedChoice(name: string): Choice {
  return {
    key: `typed-${name}`,
    title: titleCase(name),
    otherNames: [],
    meta: 'Its volumes are looked up by this name',
    covers: [],
    color: null,
    findIn: (entries) => nameMatches(entries, name),
    add: (wishlist) => addSeriesByName(name, { wishlist }),
  };
}

export default function Search() {
  const { library } = useLibrary();
  const [query, setQuery] = useState('');
  const [results, setResults] = useState<{ query: string; items: Found[] } | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [preview, setPreview] = useState<Choice | null>(null);
  const [showAll, setShowAll] = useState(false);
  const cache = useRef(new Map<string, Found[]>());
  // Series found in Open Library's catalogue, for ones AniList doesn't have.
  const [catalog, setCatalog] = useState<{ query: string; items: CatalogSeries[] } | null>(null);
  const catalogCache = useRef(new Map<string, CatalogSeries[]>());

  useEffect(() => {
    const q = query.trim();
    if (q.length < 3) return;
    const key = q.toLowerCase();
    const cached = catalogCache.current.get(key);
    let cancelled = false;
    const timer = setTimeout(
      async () => {
        const found = cached ?? (await searchCatalog(q).catch(() => [] as CatalogSeries[]));
        catalogCache.current.set(key, found);
        if (!cancelled) setCatalog({ query: q, items: found });
      },
      cached ? 0 : 500,
    );
    return () => {
      cancelled = true;
      clearTimeout(timer);
    };
  }, [query]);

  // Fetch suggestions as the person types: short debounce, cached per query,
  // and a stale response never overwrites a newer one.
  useEffect(() => {
    const q = query.trim();
    if (q.length < 2) return;
    const key = q.toLowerCase();
    const cached = cache.current.get(key);
    let cancelled = false;
    const timer = setTimeout(
      async () => {
        if (cached) {
          setResults({ query: q, items: cached });
          return;
        }
        setLoading(true);
        try {
          const found = await findSeries(q, (sure) => {
            // The sure results show at once; the full list replaces them in a moment.
            if (!cancelled && sure.length) {
              setResults({ query: q, items: sure });
              setLoading(false);
            }
          });
          cache.current.set(key, found);
          if (!cancelled) {
            setResults({ query: q, items: found });
            setError(null);
          }
          // Then English covers for the top results still without one (typed text like
          // "demon sl" doesn't find their books): each looked up by its own title.
          const covered = await withTitleCovers(found);
          if (covered !== found) {
            cache.current.set(key, covered);
            if (!cancelled) setResults({ query: q, items: covered });
          }
        } catch (e) {
          if (!cancelled) setError(e instanceof Error ? e.message : String(e));
        } finally {
          if (!cancelled) setLoading(false);
        }
      },
      cached ? 0 : 250,
    );
    return () => {
      cancelled = true;
      clearTimeout(timer);
      // A search cut short by the next keystroke never clears its spinner itself (and a cached
      // answer for the next text doesn't start one), so it's cleared here. The text-vs-results
      // check below keeps the spinner up until the newer answer arrives.
      setLoading(false);
    };
  }, [query]);

  // While the server is still fetching English covers for the title list, say so.
  const [coverProgress, setCoverProgress] = useState<{ done: number; total: number } | null>(null);
  useEffect(() => {
    void coverIndexProgress()
      .then(setCoverProgress)
      .catch(() => {});
  }, []);

  const active = query.trim().length >= 2;
  // Adult (18+) titles are left out when Account settings says to hide them.
  const [hideAdult, setHideAdult] = useState(false);
  useEffect(() => {
    void loadSettings().then((s) => setHideAdult(s.hide_adult));
  }, []);
  const items = useMemo(
    () => (active && results ? results.items.filter((m) => !(hideAdult && m.isAdult)) : []),
    [active, results, hideAdult],
  );

  const { suggestions, byKey } = useMemo(() => {
    const byKey = new Map<string, Target>();
    if (!active) return { suggestions: [] as Suggestion[], byKey };

    const fromLibrary = rankByQuery(library ?? [], entryNames, query)
      .filter((r) => r.score > 0)
      .slice(0, MAX_LIBRARY_SUGGESTIONS);
    const libraryIds = new Set(fromLibrary.map((r) => r.item.series_id));

    const fromAniList = rankByQuery(items, mangaTitles, query, mangaSynonyms)
      .map((r) => ({ ...r, inLibrary: library ? libraryMatches(library, r.item) : undefined }))
      .filter((r) => !(r.inLibrary && libraryIds.has(r.inLibrary.series_id)))
      .slice(0, MAX_ANILIST_SUGGESTIONS);

    // Built-in editions, unless that edition is already in the library.
    const libraryNames = new Set(
      (library ?? []).flatMap((e) =>
        entryNames(e)
          .filter(Boolean)
          .flatMap((n) => titleKeys(n!)),
      ),
    );
    const fromKnown = knownEditions(query).filter(
      (e) => !(library ?? []).some((l) => l.series.anilist_id === null && l.series.title_display === e.title),
    );
    // Catalogue series that neither AniList nor the library already shows.
    const shownNames = new Set([
      ...libraryNames,
      ...items.flatMap((m) =>
        mangaNames(m)
          .filter(Boolean)
          .flatMap((n) => titleKeys(n!)),
      ),
    ]);
    const fromCatalog =
      catalog && catalog.query === query.trim()
        ? catalog.items.filter((c) => !titleKeys(c.name).some((k) => shownNames.has(k)))
        : [];

    const suggestions: Suggestion[] = [];
    for (const e of fromKnown) {
      const key = `known-${e.key}`;
      byKey.set(key, { kind: 'known', edition: e });
      suggestions.push({
        key,
        title: e.title,
        meta: e.note,
        coverUrl: `https://images.penguinrandomhouse.com/cover/${e.isbns[0]}`,
        coverColor: null,
      });
    }
    for (const r of fromLibrary) {
      const key = `lib-${r.item.series_id}`;
      byKey.set(key, { kind: 'library', entry: r.item });
      suggestions.push({
        key,
        title: r.item.series.title_display,
        matchedName: r.matchedName,
        meta: 'In your library',
        coverUrl: r.item.series.cover_url,
        covers: seriesCoverSources(r.item.series, r.item.volumes),
        coverColor: r.item.series.cover_color,
        tag: 'In library',
      });
    }
    for (const r of fromAniList) {
      const key = `al-${r.item.id}`;
      byKey.set(key, { kind: 'anilist', manga: r.item, inLibrary: r.inLibrary });
      suggestions.push({
        key,
        title: displayTitle(r.item),
        matchedName: r.matchedName,
        meta: metaLine(r.item),
        coverUrl: r.item.coverImage.large,
        // English covers only (the library's copy, then the app's or Open Library's volume 1).
        covers: r.inLibrary ? seriesCoverSources(r.inLibrary.series, r.inLibrary.volumes) : coversOf(r.item),
        coverColor: r.item.coverImage.color,
        tag: r.inLibrary ? 'In library' : undefined,
      });
    }
    for (const c of fromCatalog) {
      const key = `cat-${c.name}`;
      byKey.set(key, { kind: 'catalog', series: c });
      suggestions.push({
        key,
        title: c.name,
        meta: catalogMeta(c),
        coverUrl: c.coverUrl,
        coverColor: null,
      });
    }
    return {
      suggestions,
      byKey,
    };
  }, [active, library, items, query, catalog]);

  function showChoice(choice: Choice) {
    setPreview(choice);
    setShowAll(false);
  }

  function select(s: Suggestion) {
    const target = byKey.get(s.key);
    if (!target) return;
    if (target.kind === 'known') return showChoice(knownChoice(target.edition));
    if (target.kind === 'catalog') return showChoice(catalogChoice(target.series));
    if (target.kind === 'library') {
      router.push({ pathname: '/series/[id]', params: { id: target.entry.series_id } });
    } else if (target.inLibrary) {
      router.push({ pathname: '/series/[id]', params: { id: target.inLibrary.series_id } });
    } else {
      showChoice(aniListChoice(target.manga));
    }
  }

  const theme = useTheme();
  const ranked = useMemo(
    () => rankByQuery(items, mangaTitles, query, mangaSynonyms).map((r) => r.item),
    [items, query],
  );
  const waiting = active && (loading || (results?.query !== query.trim() && !error));

  return (
    <Screen>
      <Typeahead
        value={query}
        onChangeText={(t) => {
          setQuery(t);
          setPreview(null);
          setShowAll(false);
        }}
        placeholder="Start typing a title in English, romaji or Japanese"
        suggestions={suggestions}
        loading={waiting}
        footer={items.length ? `See all ${items.length} results for "${query.trim()}"` : undefined}
        onSelect={select}
        onSubmit={() => {
          setPreview(null);
          setShowAll(true);
        }}
        onFooter={() => {
          setPreview(null);
          setShowAll(true);
        }}
      />
      <T size={13} secondary>
        Only series with English volumes are shown. Data from AniList and Open Library.
      </T>
      {coverProgress && coverProgress.done < coverProgress.total ? (
        <Card style={{ gap: 4, borderWidth: 1, borderColor: theme.accent }}>
          <T size={14} weight="600">
            English covers are still loading ({Math.floor((coverProgress.done / coverProgress.total) * 100)}% done)
          </T>
          <T size={13} secondary>
            We’re fetching the English cover for every popular series. Until a series’ cover is ready, it shows a plain
            tile. This should be finished by tomorrow.
          </T>
        </Card>
      ) : null}
      {query.trim().length >= 2 && !waiting && suggestions.length === 0 ? (
        <Pressable onPress={() => showChoice(typedChoice(query.trim()))} accessibilityRole="button">
          <T size={13} weight="600" color={theme.accent}>
            {`Can't find it? Add "${query.trim()}" by its name`}
          </T>
        </Pressable>
      ) : null}
      {query.trim().length >= 2 && !waiting && (suggestions.length === 0 || (showAll && ranked.length === 0)) ? (
        <Pressable
          onPress={() =>
            router.push({
              pathname: '/report-bug',
              params: { message: `Missing series: I searched for "${query.trim()}" and couldn't find it.` },
            })
          }
          accessibilityRole="button"
        >
          <T size={13} weight="600" color={theme.accent}>
            Or report it missing, and it gets added for everyone
          </T>
        </Pressable>
      ) : null}
      <ErrorText error={error} />

      {preview ? <ResultCard key={preview.key} choice={preview} library={library} onError={setError} /> : null}

      {showAll && !preview ? (
        <>
          {!waiting && ranked.length === 0 ? <T secondary>No matches.</T> : null}
          {ranked.map((m) => (
            <ResultCard key={m.id} choice={aniListChoice(m)} library={library} onError={setError} />
          ))}
        </>
      ) : null}
    </Screen>
  );
}

function ResultCard({
  choice,
  library,
  onError,
}: {
  choice: Choice;
  library: LibraryEntry[] | null;
  onError: (e: string) => void;
}) {
  const theme = useTheme();
  const [adding, setAdding] = useState(false);
  const inLibrary = library ? choice.findIn(library) : undefined;
  const [wishlist, setWishlist] = useState<LibraryEntry[] | null>(null);
  useEffect(() => {
    void loadWishlist()
      .then(setWishlist)
      .catch(() => setWishlist([]));
  }, []);
  const onWishlist = wishlist ? choice.findIn(wishlist) : undefined;
  // The wishlisted series' id while it's on the wishlist (tapping the star again takes it off).
  const [wished, setWished] = useState<string | null>(null);
  const wishedId = wished ?? onWishlist?.series_id ?? null;
  // Starring a series here marks nothing, so only one that was already on the wishlist can
  // hold owned books: ask before taking it off then.
  const unwishWarning = !wished && onWishlist ? removalWarning(onWishlist.volumes.map(userVolume)) : null;
  const [unwishAsk, setUnwishAsk] = useState(false);
  async function unwish() {
    if (!wishedId) return;
    setUnwishAsk(false);
    setAdding(true);
    try {
      await removeFromLibrary(wishedId);
      setWished(null);
      setWishlist((w) => (w ?? []).filter((e) => e.series_id !== wishedId));
    } catch (e) {
      onError(e instanceof Error ? e.message : String(e));
    }
    setAdding(false);
  }

  async function add(toWishlist = false) {
    setAdding(true);
    try {
      const result = await choice.add(toWishlist);
      if (toWishlist) {
        setWished(result.seriesId);
        setAdding(false);
        return;
      }
      router.replace({ pathname: '/series/[id]', params: { id: result.seriesId } });
    } catch (e) {
      onError(e instanceof Error ? e.message : String(e));
      setAdding(false);
    }
  }

  return (
    <Card style={{ gap: Spacing.three }}>
      <View style={{ flexDirection: 'row', gap: Spacing.three }}>
        <View
          style={{
            width: scale(92),
            aspectRatio: 2 / 3,
            borderRadius: 10,
            overflow: 'hidden',
            backgroundColor: choice.color ?? theme.backgroundSelected,
          }}
        >
          <SeriesCover sources={choice.covers} />
        </View>
        <View style={{ flex: 1, gap: 2 }}>
          <T size={17} weight="700">
            {choice.title}
          </T>
          {choice.otherNames.map((n) => (
            <T key={n} size={13} secondary>
              {n}
            </T>
          ))}
          <T size={12} secondary>
            {choice.meta}
          </T>
          <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two, marginTop: Spacing.two }}>
            {inLibrary ? (
              <Pressable
                onPress={() => router.replace({ pathname: '/series/[id]', params: { id: inLibrary.series_id } })}
              >
                <T size={14} weight="600" color={theme.complete}>
                  ✓ In your library · open
                </T>
              </Pressable>
            ) : (
              <>
                <Button label="Add to my library" small onPress={() => void add()} busy={adding} />
                {wishedId ? (
                  <Button
                    label="★ On your wishlist"
                    kind="secondary"
                    small
                    onPress={() => (unwishWarning ? setUnwishAsk(true) : void unwish())}
                  />
                ) : (
                  <Button label="☆ Wishlist" kind="secondary" small onPress={() => void add(true)} />
                )}
              </>
            )}
          </View>
        </View>
      </View>
      {unwishAsk && unwishWarning && !inLibrary ? (
        <RemovalWarning
          text={unwishWarning}
          confirmLabel="Remove from wishlist"
          busy={adding}
          onConfirm={() => void unwish()}
          onCancel={() => setUnwishAsk(false)}
        />
      ) : null}
    </Card>
  );
}
