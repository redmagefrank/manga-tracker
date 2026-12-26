import { Link } from 'expo-router';
import { memo } from 'react';
import { Pressable, StyleSheet, View } from 'react-native';

import { SeriesCover } from '@/components/series-cover';
import { T } from '@/components/ui';
import { Colors, scale } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { formatDate, readingLine, shelfBadge, seriesTotals, shortDate, todayIso, totalsLine } from '@/lib/collection';
import { seriesCoverSources } from '@/lib/covers';
import { userVolume, type LibraryEntry } from '@/lib/data';

export function toVolumeInputs(entry: Pick<LibraryEntry, 'volumes'>) {
  return entry.volumes.map((v) => ({
    number: v.number,
    edition: v.edition,
    releaseDate: v.release_date,
    dateApproximate: v.date_approximate,
    coversFrom: v.covers_from,
    coversTo: v.covers_to,
    source: v.source,
    ...userVolume(v),
  }));
}

/** Memoized, so typing in the filter or scrolling doesn't redraw every card. */
export const SeriesCard = memo(function SeriesCard({
  entry,
  width,
  showNext = false,
}: {
  entry: LibraryEntry;
  width: number;
  /** Show when the next volume comes out instead of the totals (the Next release sort). */
  showNext?: boolean;
}) {
  const theme = useTheme();
  const totals = seriesTotals(toVolumeInputs(entry), todayIso());
  const covers = seriesCoverSources(entry.series, entry.volumes);
  const shelf = shelfBadge(entry.series.status, totals);
  const reading = readingLine(totals);
  const allRead = totals.readingOwnedCount > 0 && totals.ownedReadCount === totals.readingOwnedCount;
  // Green once the series is complete on the shelf and every volume is read.
  const finished = shelf === 'complete' && totals.allRead;

  return (
    <View style={{ width }}>
      <Link href={{ pathname: '/series/[id]', params: { id: entry.series_id } }} asChild>
        <Pressable style={({ pressed }) => ({ opacity: pressed ? 0.8 : 1 })}>
          <View
            style={[
              styles.coverWrap,
              {
                backgroundColor: entry.series.cover_color ?? theme.backgroundElement,
              },
            ]}
          >
            <SeriesCover
              sources={covers}
              fallback={
                <T display size={24} color="#fff" numberOfLines={3} style={{ padding: 10 }}>
                  {entry.series.title_display}
                </T>
              }
            />
            {totals.newRelease ? (
              <View
                accessibilityLabel={`New: ${totals.unitLabel} ${totals.newRelease.number} out ${shortDate(totals.newRelease.releaseDate, totals.newRelease.dateApproximate)}`}
                style={[styles.newBadge, { backgroundColor: theme.gold }]}
              >
                <T size={11} weight="700" color="#17171F">
                  NEW
                </T>
              </View>
            ) : null}
            {/* Owning (missing count, or ✓ when you own everything out) and reading (📖 lit
                once you've read everything you own), stacked at the top right. */}
            <View style={styles.status}>
              {totals.missingCount > 0 ? (
                <View style={[styles.pill, { backgroundColor: theme.missing }]}>
                  <T size={12} weight="700" color="#fff">
                    {totals.missingCount} missing
                  </T>
                </View>
              ) : shelf ? (
                <View
                  accessibilityLabel={
                    shelf === 'complete'
                      ? 'Complete: you own every volume'
                      : 'Caught up: you own every volume out so far'
                  }
                  style={[styles.icon, { backgroundColor: shelf === 'complete' ? theme.complete : theme.caughtUp }]}
                >
                  <T size={14} weight="700" color="#fff" style={{ lineHeight: scale(17) }}>
                    ✓
                  </T>
                </View>
              ) : null}
              {totals.readingOwnedCount ? (
                <View
                  accessibilityLabel={allRead ? 'Read everything you own' : 'Unread volumes on your shelf'}
                  style={[styles.icon, { backgroundColor: allRead ? theme.reading : 'rgba(23,23,31,0.78)' }]}
                >
                  <T size={13} style={{ opacity: allRead ? 1 : 0.45, lineHeight: scale(16) }}>
                    📖
                  </T>
                </View>
              ) : null}
            </View>
            {totals.readingOwnedCount ? (
              <View
                accessibilityLabel={reading ?? undefined}
                style={[styles.readTrack, { backgroundColor: 'rgba(0,0,0,0.35)' }]}
              >
                <View
                  style={{
                    width: `${Math.round((totals.ownedReadCount / totals.readingOwnedCount) * 100)}%`,
                    height: '100%',
                    backgroundColor: finished ? theme.complete : theme.reading,
                  }}
                />
              </View>
            ) : null}
          </View>
          <T size={14} weight="700" numberOfLines={2} style={{ marginTop: 8 }}>
            {entry.series.title_display}
          </T>
          {totals.newRelease && !showNext ? (
            <T size={12} weight="600" color={theme.gold} numberOfLines={1}>
              New: {totals.unitLabel} {totals.newRelease.number} · out{' '}
              {totals.newRelease.dateApproximate
                ? shortDate(totals.newRelease.releaseDate, true)
                : shortDay(totals.newRelease.releaseDate)}
            </T>
          ) : null}
          <T size={12} secondary numberOfLines={2}>
            {showNext
              ? totals.newRelease
                ? `New: ${totals.unitLabel} ${totals.newRelease.number} · out ${shortDate(totals.newRelease.releaseDate, totals.newRelease.dateApproximate)}`
                : totals.nextVolume
                  ? `Next: ${totals.unitLabel} ${totals.nextVolume.number}${totals.nextVolume.dateText ? ` · ${totals.nextVolume.dateText}` : ''}`
                  : 'No upcoming volume known'
              : totalsLine(totals, shelf === 'complete')}
          </T>
          {/* Once everything owned is read, the lit 📖 says so: no "All read" line. */}
          {reading && !allRead ? (
            <T size={12} numberOfLines={1} color={theme.textSecondary}>
              {totals.nextToRead != null && totals.ownedReadCount > 0
                ? `${reading} · next ${totals.nextToRead}`
                : reading}
            </T>
          ) : null}
        </Pressable>
      </Link>
    </View>
  );
});

/** "Dec 9" */
const shortDay = (iso: string) => formatDate(iso).replace(/, \d{4}$/, '');

/** In-progress reading bar; green once complete and all read. */
export const READING_ORANGE = Colors.dark.reading;

const styles = StyleSheet.create({
  coverWrap: {
    aspectRatio: 2 / 3,
    borderRadius: 12,
    overflow: 'hidden',
    justifyContent: 'flex-end',
  },
  readTrack: { position: 'absolute', left: 0, right: 0, bottom: 0, height: scale(9) },
  newBadge: {
    position: 'absolute',
    top: scale(6),
    left: scale(6),
    borderRadius: 999,
    paddingHorizontal: scale(7),
    paddingVertical: scale(2),
  },
  status: {
    position: 'absolute',
    top: scale(6),
    right: scale(6),
    alignItems: 'flex-end',
    gap: scale(5),
  },
  pill: {
    borderRadius: 999,
    paddingHorizontal: scale(8),
    paddingVertical: scale(2),
  },
  icon: {
    width: scale(26),
    height: scale(26),
    borderRadius: 999,
    alignItems: 'center',
    justifyContent: 'center',
  },
});
