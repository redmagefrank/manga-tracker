import { Link } from 'expo-router';
import { useMemo, useState } from 'react';
import { ActivityIndicator, Pressable, View } from 'react-native';

import { toVolumeInputs } from '@/components/series-card';
import { SeriesCover } from '@/components/series-cover';
import { Card, CountCard, ErrorText, Field, Pill, Screen, T } from '@/components/ui';
import { scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { classifyVolumes, editionLabel, isCollected, todayIso, type VolumeView, compareTitles } from '@/lib/collection';
import { seriesCoverSources } from '@/lib/covers';
import { normalizeTitle } from '@/lib/titles';
import { useLibrary } from '@/lib/use-library';

/**
 * "vol. 1, 3" in the publisher's English numbering. For a series published as 2-in-1s that
 * is the 2-in-1s' own numbers; other collected-only lines say their name ("deluxe 2").
 */
function listLabel(vols: VolumeView[]): string {
  const edition = vols[0]?.edition;
  if (!isCollected(edition) || edition === 'omnibus')
    return `vol. ${vols.map((v) => (!isCollected(v.edition) && v.coversFrom != null && v.coversTo != null && v.coversTo > v.coversFrom ? `${v.coversFrom}–${v.coversTo}` : v.number)).join(', ')}`;
  return `${(editionLabel(vols[0].edition) ?? 'edition').toLowerCase()} ${vols.map((v) => (v.coversFrom != null ? `${v.number} (vols. ${v.coversFrom}–${v.coversTo})` : v.number)).join(', ')}`;
}

const capitalize = (s: string) => s.charAt(0).toUpperCase() + s.slice(1);

/** Every released volume not owned, across the whole collection: a shopping list. */
export default function Missing() {
  const theme = useTheme();
  const { library, error } = useLibrary();
  const [query, setQuery] = useState('');

  const rows = useMemo(() => {
    if (!library) return [];
    const today = todayIso();
    return library
      .map((e) => {
        const vols = classifyVolumes(toVolumeInputs(e), today).filter(
          (v) => v.unit && (v.state === 'missing' || v.state === 'missing-gap'),
        );
        return {
          entry: e,
          gaps: vols.filter((v) => v.state === 'missing-gap'),
          newer: vols.filter((v) => v.state === 'missing'),
        };
      })
      .filter((r) => r.gaps.length + r.newer.length > 0)
      .sort((a, b) => compareTitles(a.entry.series.title_display, b.entry.series.title_display));
  }, [library]);

  const total = rows.reduce((s, r) => s + r.gaps.length + r.newer.length, 0);

  const shown = useMemo(() => {
    const q = normalizeTitle(query);
    if (!q) return rows;
    return rows.filter(({ entry: { series: s } }) =>
      [s.title_display, s.title_romaji, s.title_english, s.title_native].some(
        (n) => n && normalizeTitle(n).includes(q),
      ),
    );
  }, [rows, query]);

  return (
    <Screen>
      <ErrorText error={error} />
      {!library && !error ? <ActivityIndicator /> : null}
      {library ? (
        <CountCard
          label="To complete your shelf"
          count={total}
          color={total ? theme.missing : theme.complete}
          detail={
            total === 0
              ? 'missing. Every released volume you track is on your shelf.'
              : `${total === 1 ? 'volume' : 'volumes'} missing across ${rows.length} series`
          }
        />
      ) : null}
      {rows.length ? (
        <Field placeholder="Search titles: English, romaji or Japanese" value={query} onChangeText={setQuery} />
      ) : null}
      {query && rows.length && !shown.length ? <T secondary>No missing volumes in series matching that.</T> : null}
      {shown.map(({ entry, gaps, newer }) => (
        <Link key={entry.series_id} href={{ pathname: '/series/[id]', params: { id: entry.series_id } }} asChild>
          <Pressable style={({ pressed }) => ({ opacity: pressed ? 0.75 : 1 })}>
            <Card style={{ flexDirection: 'row', gap: scale(Spacing.three) }}>
              <View
                style={{
                  width: scale(64),
                  aspectRatio: 2 / 3,
                  alignSelf: 'flex-start',
                  borderRadius: scale(10),
                  overflow: 'hidden',
                  backgroundColor: entry.series.cover_color ?? theme.backgroundSelected,
                }}
              >
                <SeriesCover sources={seriesCoverSources(entry.series, entry.volumes)} />
              </View>
              <View style={{ flex: 1, gap: scale(6) }}>
                <T size={17} weight="700">
                  {entry.series.title_display}
                </T>
                <Pill label={`${gaps.length + newer.length} missing`} color={theme.missing} />
                <T size={14} secondary>
                  {capitalize(listLabel([...gaps, ...newer].sort((a, b) => a.number - b.number)))}
                </T>
              </View>
            </Card>
          </Pressable>
        </Link>
      ))}
    </Screen>
  );
}
