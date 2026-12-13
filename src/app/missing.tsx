import { Link } from 'expo-router';
import { useMemo, useState } from 'react';
import { ActivityIndicator, Pressable, View } from 'react-native';

import { toVolumeInputs } from '@/components/series-card';
import { Card, ErrorText, Field, Screen, T } from '@/components/ui';
import { Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { classifyVolumes, EDITION_LABEL, isCollected, todayIso, type VolumeView } from '@/lib/collection';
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
  return `${(EDITION_LABEL[vols[0].edition ?? ''] ?? 'edition').toLowerCase()} ${vols.map((v) => (v.coversFrom != null ? `${v.number} (vols. ${v.coversFrom}–${v.coversTo})` : v.number)).join(', ')}`;
}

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
      .sort((a, b) => a.entry.series.title_display.localeCompare(b.entry.series.title_display));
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
        <T secondary>
          {total === 0
            ? 'Nothing missing. Every released volume you track is on your shelf.'
            : `${total} volumes missing across ${rows.length} series.`}
        </T>
      ) : null}
      {rows.length ? (
        <Field placeholder="Search titles: English, romaji or Japanese" value={query} onChangeText={setQuery} />
      ) : null}
      {query && rows.length && !shown.length ? <T secondary>No missing volumes in series matching that.</T> : null}
      {shown.map(({ entry, gaps, newer }) => (
        <Link key={entry.series_id} href={{ pathname: '/series/[id]', params: { id: entry.series_id } }} asChild>
          <Pressable>
            <Card>
              <T weight="600">{entry.series.title_display}</T>
              <View style={{ gap: Spacing.one }}>
                {gaps.length ? (
                  <T size={14} color={theme.gap}>
                    Gaps: {listLabel(gaps)}
                  </T>
                ) : null}
                {newer.length ? (
                  <T size={14} color={theme.missing}>
                    Not yet bought: {listLabel(newer)}
                  </T>
                ) : null}
              </View>
            </Card>
          </Pressable>
        </Link>
      ))}
    </Screen>
  );
}
