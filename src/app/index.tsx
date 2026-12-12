import { router } from 'expo-router';
import { useMemo, useState } from 'react';
import { ActivityIndicator, Linking, Pressable, useWindowDimensions, View } from 'react-native';

import { AppVersion } from '@/components/app-version';
import { SeriesCard, toVolumeInputs } from '@/components/series-card';
import { Button, Chip, ErrorText, Field, Screen, T } from '@/components/ui';
import { MaxContentWidth, scale, Spacing } from '@/constants/theme';
import { seriesTotals, todayIso } from '@/lib/collection';
import type { LibraryEntry } from '@/lib/data';
import { signOutEverywhere, usePushNotifications } from '@/lib/push';
import { supabase } from '@/lib/supabase';
import { normalizeTitle } from '@/lib/titles';
import { useLibrary } from '@/lib/use-library';

type Filter = 'all' | 'missing' | 'complete' | 'reading';
type Sort = 'recent' | 'title' | 'missing';

const FILTERS: { key: Filter; label: string }[] = [
  { key: 'all', label: 'All' },
  { key: 'missing', label: 'Missing volumes' },
  { key: 'complete', label: 'Complete on shelf' },
  { key: 'reading', label: 'Reading' },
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
  const push = usePushNotifications(true);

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
      switch (filter) {
        case 'reading':
          return e.reading_status === 'reading' || e.reading_status === 'caught_up';
        case 'missing':
          return t.missingCount > 0;
        case 'complete':
          return t.releasedCount > 0 && t.missingCount === 0;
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

      <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap }}>
        {shown.map((entry) => (
          <SeriesCard key={entry.series_id} entry={entry} width={cardWidth} />
        ))}
      </View>

      <View style={{ marginTop: 'auto', paddingTop: Spacing.four }}>
        {push === 'on' ? <T secondary>Phone notifications are on for new volumes.</T> : null}
        {push === 'off' ? (
          <Pressable onPress={() => Linking.openSettings()} accessibilityRole="button">
            <T secondary>Phone notifications are off. Tap to allow them in settings.</T>
          </Pressable>
        ) : null}
        {coverage ? (
          <T secondary size={13}>
            Covers saved for {coverage.total - coverage.missing.length} of {coverage.total} released volumes.
            {coverage.missing.length
              ? ` Still looking for: ${coverage.missing.slice(0, 8).join(', ')}${coverage.missing.length > 8 ? `, and ${coverage.missing.length - 8} more` : ''}. They're retried automatically every few days; long-press one in its series to fix it by hand.`
              : ''}
          </T>
        ) : null}
        <View style={{ height: Spacing.two }} />
        <Button
          label="Sign out"
          kind="secondary"
          small
          // Only this device: you stay signed in on your other phone and on the web.
          onPress={() => signOutEverywhere(() => supabase.auth.signOut({ scope: 'local' }))}
        />
        <AppVersion />
      </View>
    </Screen>
  );
}
