import { Link } from 'expo-router';
import { useMemo } from 'react';
import { ActivityIndicator, Pressable, View } from 'react-native';

import { toVolumeInputs } from '@/components/series-card';
import { Card, ErrorText, Screen, T } from '@/components/ui';
import { Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { shortDate, todayIso } from '@/lib/collection';
import { collectionStats, monthName, type SeriesCount } from '@/lib/stats';
import { useLibrary } from '@/lib/use-library';

function Tile({ value, label }: { value: string | number; label: string }) {
  return (
    <Card style={{ flexGrow: 1, flexBasis: 140, alignItems: 'center' }}>
      <T size={28} weight="700">
        {value}
      </T>
      <T size={13} secondary>
        {label}
      </T>
    </Card>
  );
}

function SeriesList({ title, rows, empty }: { title: string; rows: SeriesCount[]; empty: string }) {
  const theme = useTheme();
  return (
    <Card style={{ flexGrow: 1, flexBasis: 280 }}>
      <T weight="600">{title}</T>
      {rows.length ? (
        rows.map((r) => (
          <Link key={r.id} href={{ pathname: '/series/[id]', params: { id: r.id } }} asChild>
            <Pressable style={{ flexDirection: 'row', justifyContent: 'space-between', gap: Spacing.two }}>
              <T size={14} numberOfLines={1} style={{ flexShrink: 1 }}>
                {r.title}
              </T>
              <T size={14} color={theme.missing} style={{ flexShrink: 0 }}>
                {r.missing === 1 ? '1 volume away' : `${r.missing} volumes away`}
              </T>
            </Pressable>
          </Link>
        ))
      ) : (
        <T size={14} secondary>
          {empty}
        </T>
      )}
    </Card>
  );
}

/** Collection stats: totals, the unread backlog, nearly complete series and upcoming releases. */
export default function Stats() {
  const { library, error } = useLibrary();
  const stats = useMemo(
    () =>
      library
        ? collectionStats(
            library.map((e) => ({ id: e.series_id, title: e.series.title_display, volumes: toVolumeInputs(e) })),
            todayIso(),
          )
        : null,
    [library],
  );

  return (
    <Screen>
      <ErrorText error={error} />
      {!stats && !error ? <ActivityIndicator /> : null}
      {stats ? (
        <>
          <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two }}>
            <Tile value={stats.series} label="Series" />
            <Tile value={stats.owned} label="Volumes owned" />
            <Tile value={stats.missing} label="Missing" />
            <Tile value={stats.preordered} label="Pre-ordered" />
          </View>
          <Card>
            <T weight="600">Reading backlog</T>
            <T size={14} secondary>
              {stats.owned === 0
                ? 'No volumes owned yet.'
                : stats.unread === 0
                  ? 'You have read every volume you own.'
                  : `${stats.unread} of your ${stats.readable} volumes are unread (${stats.unreadPercent}%).`}
            </T>
          </Card>
          <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two }}>
            <SeriesList title="Closest to complete" rows={stats.closest} empty="Nothing missing." />
            <SeriesList title="Biggest gaps" rows={stats.biggestGaps} empty="Nothing missing." />
          </View>
          <Card>
            <T weight="600">Upcoming releases</T>
            {stats.upcomingByMonth.length ? (
              stats.upcomingByMonth.map(({ month, releases }) => (
                <View key={month} style={{ gap: Spacing.one, marginTop: Spacing.one }}>
                  <T size={14} weight="600">
                    {monthName(month)}
                  </T>
                  {releases.map((r) => (
                    <Link key={`${r.id}-${r.number}`} href={{ pathname: '/series/[id]', params: { id: r.id } }} asChild>
                      <Pressable>
                        <T size={14}>
                          {r.title} vol. {r.number}
                          <T size={14} secondary>
                            {` · ${shortDate(r.date)}${r.preordered ? ' · pre-ordered' : ''}`}
                          </T>
                        </T>
                      </Pressable>
                    </Link>
                  ))}
                </View>
              ))
            ) : (
              <T size={14} secondary>
                No dated releases coming up for the series you collect.
              </T>
            )}
          </Card>
        </>
      ) : null}
    </Screen>
  );
}
