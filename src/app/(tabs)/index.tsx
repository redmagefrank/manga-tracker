import { router } from 'expo-router';
import { Tabs } from 'expo-router/tabs';
import { useMemo, useRef, useState } from 'react';
import { ActivityIndicator, FlatList, Platform, Pressable, useWindowDimensions, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { AppMenu } from '@/components/app-menu';
import { FilterButton } from '@/components/filter-sheet';
import { AUDIENCES, GENRES, genreOptions, matchesGenres, THEMES } from '@/lib/genres';
import { SeriesCard, toVolumeInputs } from '@/components/series-card';
import { ErrorText, Field, T } from '@/components/ui';
import { MaxContentWidth, scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import {
  matchesStatus,
  NEW_RELEASE_DAYS,
  seriesTotals,
  shelfBadge,
  STATUS_FILTERS,
  todayIso,
  type StatusFilter,
  compareTitles,
} from '@/lib/collection';
import { userVolume, type LibraryEntry } from '@/lib/data';
import { usePushNotifications } from '@/lib/push';
import { normalizeTitle } from '@/lib/titles';
import { useLibrary } from '@/lib/use-library';
import { MilestoneBanner } from '@/components/milestone-banner';

type Filter = 'all' | 'missing' | 'caught-up' | 'complete';
type Sort = 'recent' | 'added' | 'title' | 'missing' | 'fewest' | 'next' | 'volumes';
type Extra = 'new' | 'preorders' | 'allread' | 'unread' | 'soon';

const FILTERS: { key: Filter; label: string }[] = [
  { key: 'all', label: 'All' },
  { key: 'missing', label: 'Missing volumes' },
  { key: 'caught-up', label: 'Own everything out' },
  { key: 'complete', label: 'Complete' },
];

const SORTS: { key: Sort; label: string }[] = [
  { key: 'title', label: 'Title (A to Z)' },
  { key: 'recent', label: 'Recently changed' },
  { key: 'added', label: 'Recently added' },
  { key: 'missing', label: 'Most missing' },
  { key: 'fewest', label: 'Fewest missing' },
  { key: 'next', label: 'Next release' },
  { key: 'volumes', label: 'Most volumes' },
];

const EXTRAS: { key: Extra; label: string }[] = [
  { key: 'new', label: `New volume out in the last ${NEW_RELEASE_DAYS} days` },
  { key: 'preorders', label: 'Has pre-orders' },
  { key: 'allread', label: 'Read everything owned' },
  { key: 'unread', label: 'Has unread volumes' },
  { key: 'soon', label: 'Next volume within 30 days' },
];

/** Today plus 30 days, as YYYY-MM-DD. */
const in30Days = () => new Date(Date.now() + 30 * 86400e3).toISOString().slice(0, 10);

export default function Library() {
  const theme = useTheme();
  const { library, error } = useLibrary();
  const [filter, setFilter] = useState<Filter>('all');
  const [status, setStatus] = useState<StatusFilter>('any');
  const [sort, setSort] = useState<Sort>('title');
  // Audiences picked, and genres or themes picked: a series shows if it has any of the
  // audiences (when some are picked) and any of the genres or themes (when some are picked).
  const [audiences, setAudiences] = useState<string[]>([]);
  const [topics, setTopics] = useState<string[]>([]);
  const flip = (k: string) => (list: string[]) => (list.includes(k) ? list.filter((x) => x !== k) : [...list, k]);
  const [extras, setExtras] = useState<Extra[]>([]);
  const [query, setQuery] = useState('');
  const toggleExtra = (k: Extra) => setExtras((x) => (x.includes(k) ? x.filter((y) => y !== k) : [...x, k]));
  const activeFilters =
    Number(filter !== 'all') + Number(status !== 'any') + audiences.length + topics.length + extras.length;
  const { width } = useWindowDimensions();
  const push = usePushNotifications(true);
  // The title filter opens from the ⌕ button in the header.
  const [searching, setSearching] = useState(false);
  // The back-to-top button shows once you've scrolled about a screen's worth of covers.
  const list = useRef<FlatList<LibraryEntry>>(null);
  const [showTop, setShowTop] = useState(false);

  const gap = scale(Spacing.three);
  const contentWidth = Math.min(width, MaxContentWidth) - gap * 2;
  // Covers about 190 px wide on desktop and 150 px on phones.
  const columns = Math.max(2, Math.floor((contentWidth + gap) / (scale(150) + gap)));
  const cardWidth = Math.floor((contentWidth - gap * (columns - 1)) / columns);

  const shown = useMemo(() => {
    if (!library) return [];
    const today = todayIso();
    const q = normalizeTitle(query);
    const withTotals = library.map((e) => ({ e, t: seriesTotals(toVolumeInputs(e), today) }));
    const matches = ({ e, t }: { e: LibraryEntry; t: ReturnType<typeof seriesTotals> }) => {
      if (q) {
        const names = [e.series.title_display, e.series.title_romaji, e.series.title_english, e.series.title_native];
        if (!names.some((n) => n && normalizeTitle(n).includes(q))) return false;
      }
      if (!matchesStatus(e.series.status, status)) return false;
      if (!matchesGenres(e, audiences, topics)) return false;
      const mine = e.volumes.map(userVolume);
      if (extras.includes('new') && !t.newRelease) return false;
      if (extras.includes('preorders') && !mine.some((u) => u.preordered && !u.owned)) return false;
      if (extras.includes('allread') && !(t.readingOwnedCount > 0 && t.ownedReadCount >= t.readingOwnedCount))
        return false;
      if (extras.includes('unread') && t.ownedReadCount >= t.readingOwnedCount) return false;
      if (extras.includes('soon')) {
        const d = t.nextVolume?.releaseDate;
        if (!d || d > in30Days()) return false;
      }
      switch (filter) {
        case 'missing':
          return t.missingCount > 0;
        // The same as the badges on the covers.
        case 'caught-up':
        case 'complete':
          return shelfBadge(e.series.status, t) === filter;
        default:
          return true;
      }
    };
    const list = withTotals.filter(matches);
    if (sort === 'title') list.sort((a, b) => compareTitles(a.e.series.title_display, b.e.series.title_display));
    const byTitle = (a: (typeof list)[number], b: (typeof list)[number]) =>
      compareTitles(a.e.series.title_display, b.e.series.title_display);
    if (sort === 'missing') list.sort((a, b) => b.t.missingCount - a.t.missingCount || b.t.gapCount - a.t.gapCount);
    if (sort === 'fewest') list.sort((a, b) => a.t.missingCount - b.t.missingCount || byTitle(a, b));
    if (sort === 'volumes') list.sort((a, b) => b.t.releasedCount - a.t.releasedCount || byTitle(a, b));
    if (sort === 'added') list.sort((a, b) => (b.e.added_at ?? '').localeCompare(a.e.added_at ?? ''));
    // Soonest dated next volume first; series with nothing dated coming last, by title.
    // Just-released volumes you haven't bought come first, then the soonest dated next volume.
    if (sort === 'next') {
      const next = (x: (typeof list)[number]) =>
        x.t.newRelease ? `0${x.t.newRelease.releaseDate}` : (x.t.nextVolume?.releaseDate ?? '9999');
      list.sort(
        (a, b) => next(a).localeCompare(next(b)) || compareTitles(a.e.series.title_display, b.e.series.title_display),
      );
    }
    return list.map((x) => x.e);
  }, [library, filter, status, sort, query, audiences, topics, extras]);

  // How many released volumes have a cover saved by the server, and which don't yet.
  const coverage = useMemo(() => {
    if (!library) return null;
    const today = todayIso();
    let total = 0;
    const missing: string[] = [];
    for (const e of library) {
      for (const v of e.volumes) {
        if (v.cover_path === undefined) return null; // cover migration not run
        if (!v.isbn && !(v.release_date && v.release_date <= today)) continue; // not out yet
        total++;
        if (!v.cover_path)
          missing.push(`${e.series.title_display} ${v.edition === 'standard' ? 'vol.' : v.edition} ${v.number}`);
      }
    }
    return total ? { total, missing } : null;
  }, [library]);
  // Series the weekly health check couldn't fix on its own.
  const attention = (library ?? []).filter((e) => e.series.health_problems?.length).length;

  // A list that only draws the covers on (or near) the screen: with a big library, drawing
  // every cover at once made scrolling choppy on phones with sharp, high-resolution screens.
  const pad = scale(Spacing.three);
  return (
    <SafeAreaView edges={['bottom', 'left', 'right']} style={{ flex: 1, backgroundColor: theme.background }}>
      <Tabs.Screen
        options={{
          headerRight: () => (
            <View style={{ flexDirection: 'row', alignItems: 'center' }}>
              <Pressable
                onPress={() => {
                  if (searching) setQuery('');
                  setSearching(!searching);
                }}
                accessibilityRole="button"
                accessibilityLabel={searching ? 'Close title filter' : 'Filter by title'}
                hitSlop={10}
                style={({ pressed }) => ({ paddingHorizontal: scale(6), opacity: pressed ? 0.6 : 1 })}
              >
                {searching ? (
                  <T size={22} weight="600" color={theme.accent}>
                    ✕
                  </T>
                ) : (
                  <Magnifier color={theme.text} />
                )}
              </Pressable>
              <AppMenu push={push} />
            </View>
          ),
        }}
      />
      {/* The title filter sits above the list, so it opens where you are and stays put as you scroll. */}
      {searching ? (
        <View
          style={{
            width: '100%',
            maxWidth: MaxContentWidth,
            alignSelf: 'center',
            paddingHorizontal: pad,
            paddingTop: scale(Spacing.two),
            paddingBottom: scale(Spacing.two),
            backgroundColor: theme.background,
            borderBottomWidth: 1,
            borderBottomColor: 'rgba(255,255,255,0.06)',
          }}
        >
          <Field
            autoFocus
            placeholder="Filter by any title: English, romaji or Japanese"
            value={query}
            onChangeText={setQuery}
          />
        </View>
      ) : null}
      <FlatList
        ref={list}
        onScroll={(e) => {
          const away = e.nativeEvent.contentOffset.y > 400;
          if (away !== showTop) setShowTop(away);
        }}
        scrollEventThrottle={100}
        key={columns}
        data={shown}
        keyExtractor={(e) => e.series_id}
        numColumns={columns}
        renderItem={({ item }) => <SeriesCard entry={item} width={cardWidth} showNext={sort === 'next'} />}
        columnWrapperStyle={{ gap }}
        ItemSeparatorComponent={RowGap}
        initialNumToRender={columns * 4}
        maxToRenderPerBatch={columns * 3}
        windowSize={7}
        removeClippedSubviews={Platform.OS === 'android'}
        keyboardShouldPersistTaps="handled"
        contentContainerStyle={{
          width: '100%',
          maxWidth: MaxContentWidth,
          alignSelf: 'center',
          padding: pad,
          flexGrow: 1,
        }}
        ListHeaderComponent={
          <View style={{ gap: pad, marginBottom: pad }}>
            <MilestoneBanner library={library} />
            {attention ? (
              <Pressable onPress={() => router.push('/attention')} accessibilityRole="button">
                <T size={14} color={theme.gold}>
                  {attention === 1 ? '1 series needs' : `${attention} series need`} attention: tap to see why ›
                </T>
              </Pressable>
            ) : null}

            <FilterButton
              activeCount={activeFilters}
              summary={`Sorted by ${SORTS.find((x) => x.key === sort)?.label.toLowerCase()}${
                library ? ` · ${shown.length} of ${library.length} series` : ''
              }`}
              onReset={() => {
                setFilter('all');
                setStatus('any');
                setAudiences([]);
                setTopics([]);
                setExtras([]);
                setSort('title');
              }}
              sections={[
                {
                  title: 'Show',
                  options: FILTERS,
                  selected: [filter],
                  onPress: (k) => setFilter(k as Filter),
                },
                {
                  title: 'Publication status',
                  options: STATUS_FILTERS,
                  selected: [status],
                  onPress: (k) => setStatus(k as StatusFilter),
                },
                {
                  title: 'Only series that',
                  options: EXTRAS,
                  selected: extras,
                  onPress: (k) => toggleExtra(k as Extra),
                },
                {
                  title: 'Sort by',
                  options: SORTS,
                  selected: [sort],
                  onPress: (k) => setSort(k as Sort),
                },
                {
                  title: 'Audience',
                  collapsible: true,
                  options: genreOptions(library ?? [], AUDIENCES),
                  selected: audiences,
                  onPress: (k) => setAudiences(flip(k)),
                },
                {
                  title: 'Genre',
                  collapsible: true,
                  options: genreOptions(library ?? [], GENRES),
                  selected: topics,
                  onPress: (k) => setTopics(flip(k)),
                },
                {
                  title: 'Theme',
                  collapsible: true,
                  options: genreOptions(library ?? [], THEMES),
                  selected: topics,
                  onPress: (k) => setTopics(flip(k)),
                },
              ]}
            />

            <ErrorText error={error} />
            {!library && !error ? <ActivityIndicator /> : null}
            {library && library.length === 0 ? (
              <T secondary>Your library is empty. Add a series to start tracking your volumes.</T>
            ) : null}
            {library && library.length > 0 && shown.length === 0 ? <T secondary>No series match this filter.</T> : null}
          </View>
        }
        ListFooterComponent={
          <View style={{ marginTop: 'auto' }}>
            <View style={{ marginTop: 'auto', paddingTop: Spacing.four }}>
              {coverage ? (
                <T secondary size={13}>
                  Covers saved for {coverage.total - coverage.missing.length} of {coverage.total} released volumes.
                  {coverage.missing.length
                    ? ` Still looking for: ${coverage.missing.slice(0, 8).join(', ')}${coverage.missing.length > 8 ? `, and ${coverage.missing.length - 8} more` : ''}. They're retried automatically every few days; long-press one in its series to fix it by hand.`
                    : ''}
                </T>
              ) : null}
            </View>
          </View>
        }
        ListFooterComponentStyle={{ flexGrow: 1 }}
      />
      {showTop ? (
        <Pressable
          accessibilityRole="button"
          accessibilityLabel="Back to top"
          onPress={() => list.current?.scrollToOffset({ offset: 0, animated: true })}
          hitSlop={8}
          style={({ pressed }) => ({
            position: 'absolute',
            right: scale(Spacing.three),
            bottom: scale(Spacing.three),
            width: scale(46),
            height: scale(46),
            borderRadius: 999,
            backgroundColor: 'rgba(23,23,31,0.92)',
            borderWidth: 1,
            borderColor: 'rgba(255,255,255,0.14)',
            alignItems: 'center',
            justifyContent: 'center',
            opacity: pressed ? 0.7 : 1,
            shadowColor: '#000',
            shadowOpacity: 0.4,
            shadowRadius: 8,
            shadowOffset: { width: 0, height: 3 },
            elevation: 6,
          })}
        >
          <UpArrow color={theme.text} />
        </Pressable>
      ) : null}
    </SafeAreaView>
  );
}

/** A drawn magnifying glass: the ⌕ character is tiny in most fonts. */
/** A drawn up chevron, so it looks the same on every phone. */
function UpArrow({ color }: { color: string }) {
  const size = scale(13);
  return (
    <View
      style={{
        width: size,
        height: size,
        marginTop: size * 0.45,
        borderLeftWidth: scale(2.5),
        borderTopWidth: scale(2.5),
        borderColor: color,
        transform: [{ rotate: '45deg' }],
      }}
    />
  );
}

function Magnifier({ color }: { color: string }) {
  const r = scale(15);
  return (
    <View style={{ width: scale(24), height: scale(24) }}>
      <View style={{ width: r, height: r, borderRadius: r, borderWidth: scale(2.5), borderColor: color }} />
      <View
        style={{
          position: 'absolute',
          width: scale(9),
          height: scale(2.5),
          borderRadius: 2,
          backgroundColor: color,
          left: r - scale(3),
          top: r + scale(1),
          transform: [{ rotate: '45deg' }],
        }}
      />
    </View>
  );
}

function RowGap() {
  return <View style={{ height: scale(Spacing.three) }} />;
}
