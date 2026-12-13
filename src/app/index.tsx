import { router, Stack, useFocusEffect } from 'expo-router';
import { useCallback, useMemo, useState } from 'react';
import { ActivityIndicator, FlatList, Platform, Pressable, useWindowDimensions, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { AppMenu } from '@/components/app-menu';
import { SeriesCard, toVolumeInputs } from '@/components/series-card';
import { Button, Chip, ErrorText, Field, T } from '@/components/ui';
import { MaxContentWidth, scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { matchesStatus, seriesTotals, shelfBadge, STATUS_FILTERS, todayIso, type StatusFilter } from '@/lib/collection';
import { wishlistCount, type LibraryEntry } from '@/lib/data';
import { usePushNotifications } from '@/lib/push';
import { normalizeTitle } from '@/lib/titles';
import { useLibrary } from '@/lib/use-library';

type Filter = 'all' | 'missing' | 'caught-up' | 'complete';
type Sort = 'recent' | 'title' | 'missing' | 'next';

const FILTERS: { key: Filter; label: string }[] = [
  { key: 'all', label: 'All' },
  { key: 'missing', label: 'Missing volumes' },
  { key: 'caught-up', label: 'Caught up' },
  { key: 'complete', label: 'Complete' },
];

const SORTS: { key: Sort; label: string }[] = [
  { key: 'recent', label: 'Recent' },
  { key: 'title', label: 'Title' },
  { key: 'missing', label: 'Most missing' },
  { key: 'next', label: 'Next release' },
];

export default function Library() {
  const theme = useTheme();
  const { library, error } = useLibrary();
  const [filter, setFilter] = useState<Filter>('all');
  const [status, setStatus] = useState<StatusFilter>('any');
  const [sort, setSort] = useState<Sort>('recent');
  const [query, setQuery] = useState('');
  const { width } = useWindowDimensions();
  const push = usePushNotifications(true);
  const [wishCount, setWishCount] = useState(0);
  useFocusEffect(
    useCallback(() => {
      void wishlistCount()
        .then(setWishCount)
        .catch(() => undefined);
    }, []),
  );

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
    if (sort === 'title') list.sort((a, b) => a.e.series.title_display.localeCompare(b.e.series.title_display));
    if (sort === 'missing') list.sort((a, b) => b.t.missingCount - a.t.missingCount || b.t.gapCount - a.t.gapCount);
    // Soonest dated next volume first; series with nothing dated coming last, by title.
    if (sort === 'next') {
      const next = (x: (typeof list)[number]) => x.t.nextVolume?.releaseDate ?? '9999';
      list.sort(
        (a, b) => next(a).localeCompare(next(b)) || a.e.series.title_display.localeCompare(b.e.series.title_display),
      );
    }
    return list.map((x) => x.e);
  }, [library, filter, status, sort, query]);

  const totalMissing = useMemo(() => {
    if (!library) return 0;
    const today = todayIso();
    return library.reduce((sum, e) => sum + seriesTotals(toVolumeInputs(e), today).missingCount, 0);
  }, [library]);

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
      <Stack.Screen options={{ headerRight: () => <AppMenu push={push} /> }} />
      <FlatList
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
            <View style={{ flexDirection: 'row', gap: Spacing.two, flexWrap: 'wrap' }}>
              <View style={{ flexGrow: 1 }}>
                <Button label="Add a series" onPress={() => router.push('/search')} />
              </View>
              <View style={{ flexGrow: 1 }}>
                <Button
                  label={totalMissing ? `Missing volumes (${totalMissing})` : 'Missing volumes'}
                  kind="secondary"
                  onPress={() => router.push('/missing')}
                />
              </View>
              <View style={{ flexGrow: 1, flexBasis: '100%' }}>
                <Button label="Collection stats" kind="secondary" onPress={() => router.push('/stats')} />
              </View>
              <View style={{ flexGrow: 1, flexBasis: '100%' }}>
                <Button label="Recommendations" kind="secondary" onPress={() => router.push('/recommendations')} />
              </View>
              <View style={{ flexGrow: 1, flexBasis: '100%' }}>
                <Button
                  label={wishCount ? `Wishlist (${wishCount})` : 'Wishlist'}
                  kind="secondary"
                  onPress={() => router.push('/wishlist')}
                />
              </View>
            </View>

            {attention ? (
              <Pressable onPress={() => router.push('/attention')} accessibilityRole="button">
                <T size={14} color={theme.gap}>
                  {attention === 1 ? '1 series needs' : `${attention} series need`} attention: tap to see why ›
                </T>
              </Pressable>
            ) : null}

            <Field
              placeholder="Filter by any title: English, romaji or Japanese"
              value={query}
              onChangeText={setQuery}
            />

            <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two }}>
              {FILTERS.map((f) => (
                <Chip key={f.key} label={f.label} selected={filter === f.key} onPress={() => setFilter(f.key)} />
              ))}
            </View>
            <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two, alignItems: 'center' }}>
              <T size={13} secondary>
                Status
              </T>
              {STATUS_FILTERS.map((f) => (
                <Chip key={f.key} label={f.label} selected={status === f.key} onPress={() => setStatus(f.key)} />
              ))}
            </View>
            <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two, alignItems: 'center' }}>
              <T size={13} secondary>
                Sort
              </T>
              {SORTS.map((s) => (
                <Chip key={s.key} label={s.label} selected={sort === s.key} onPress={() => setSort(s.key)} />
              ))}
            </View>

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
    </SafeAreaView>
  );
}

function RowGap() {
  return <View style={{ height: scale(Spacing.three) }} />;
}
