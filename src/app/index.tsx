import { router } from 'expo-router';
import { useMemo, useState } from 'react';
import { ActivityIndicator, useWindowDimensions, View } from 'react-native';

import { SeriesCard, toVolumeInputs } from '@/components/series-card';
import { Button, Chip, ErrorText, Field, Screen, T } from '@/components/ui';
import { MaxContentWidth, Spacing } from '@/constants/theme';
import { seriesTotals, todayIso } from '@/lib/collection';
import type { LibraryEntry } from '@/lib/data';
import { supabase } from '@/lib/supabase';
import { normalizeTitle } from '@/lib/titles';
import { useLibrary } from '@/lib/use-library';

type Filter = 'all' | 'reading' | 'missing' | 'physical' | 'digital';
type Sort = 'recent' | 'title' | 'missing';

const FILTERS: { key: Filter; label: string }[] = [
  { key: 'all', label: 'All' },
  { key: 'reading', label: 'Reading' },
  { key: 'missing', label: 'Missing volumes' },
  { key: 'physical', label: 'Collecting' },
  { key: 'digital', label: 'Online only' },
];

const SORTS: { key: Sort; label: string }[] = [
  { key: 'recent', label: 'Recent' },
  { key: 'title', label: 'Title' },
  { key: 'missing', label: 'Most missing' },
];

export default function Library() {
  const { library, error } = useLibrary();
  const [filter, setFilter] = useState<Filter>('all');
  const [sort, setSort] = useState<Sort>('recent');
  const [query, setQuery] = useState('');
  const { width } = useWindowDimensions();

  const contentWidth = Math.min(width, MaxContentWidth) - Spacing.three * 2;
  const columns = contentWidth > 640 ? 5 : contentWidth > 480 ? 4 : contentWidth > 340 ? 3 : 2;
  const cardWidth = Math.floor((contentWidth - Spacing.three * (columns - 1)) / columns);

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
      switch (filter) {
        case 'reading':
          return e.reading_status === 'reading' || e.reading_status === 'caught_up';
        case 'missing':
          return e.collects_physical && t.missingCount > 0;
        case 'physical':
          return e.collects_physical;
        case 'digital':
          return !e.collects_physical;
        default:
          return true;
      }
    };
    const list = withTotals.filter(matches);
    if (sort === 'title') list.sort((a, b) => a.e.series.title_display.localeCompare(b.e.series.title_display));
    if (sort === 'missing') list.sort((a, b) => b.t.missingCount - a.t.missingCount || b.t.gapCount - a.t.gapCount);
    return list.map((x) => x.e);
  }, [library, filter, sort, query]);

  const totalMissing = useMemo(() => {
    if (!library) return 0;
    const today = todayIso();
    return library
      .filter((e) => e.collects_physical)
      .reduce((sum, e) => sum + seriesTotals(toVolumeInputs(e), today).missingCount, 0);
  }, [library]);

  return (
    <Screen>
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
      </View>

      <Field placeholder="Filter by any title: English, romaji or Japanese" value={query} onChangeText={setQuery} />

      <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two }}>
        {FILTERS.map((f) => (
          <Chip key={f.key} label={f.label} selected={filter === f.key} onPress={() => setFilter(f.key)} />
        ))}
      </View>
      <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two, alignItems: 'center' }}>
        <T size={13} secondary>Sort</T>
        {SORTS.map((s) => (
          <Chip key={s.key} label={s.label} selected={sort === s.key} onPress={() => setSort(s.key)} />
        ))}
      </View>

      <ErrorText error={error} />
      {!library && !error ? <ActivityIndicator /> : null}
      {library && library.length === 0 ? (
        <T secondary>Your library is empty. Add a series to start tracking chapters and volumes.</T>
      ) : null}
      {library && library.length > 0 && shown.length === 0 ? <T secondary>No series match this filter.</T> : null}

      <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.three }}>
        {shown.map((entry) => (
          <SeriesCard key={entry.series_id} entry={entry} width={cardWidth} />
        ))}
      </View>

      <View style={{ marginTop: 'auto', paddingTop: Spacing.four }}>
        <Button label="Sign out" kind="secondary" small onPress={() => supabase.auth.signOut()} />
      </View>
    </Screen>
  );
}
