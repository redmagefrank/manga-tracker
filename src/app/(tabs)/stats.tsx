import { Link } from 'expo-router';
import { useMemo } from 'react';
import { ActivityIndicator, Pressable, View } from 'react-native';

import { SavedNote } from '@/components/saved-note';
import { Bar, Card, ErrorText, Label, Screen, T } from '@/components/ui';
import { scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { shortDate } from '@/lib/collection';
import { milestoneCount, milestones, type Milestone } from '@/lib/milestones';
import { libraryStats } from '@/lib/library-stats';
import { monthName, type NameCount, type Publication, type SeriesCount } from '@/lib/stats';
import { useLibrary } from '@/lib/use-library';

function Tile({ value, label, sub }: { value: string | number; label: string; sub?: string }) {
  return (
    <Card style={{ flexGrow: 1, flexBasis: 140, alignItems: 'center' }}>
      <T display size={34}>
        {value}
      </T>
      <T size={13} secondary>
        {label}
      </T>
      {sub ? (
        <T size={11} secondary style={{ textAlign: 'center' }}>
          {sub}
        </T>
      ) : null}
    </Card>
  );
}

/** One bar split into the shelf states, with a legend underneath. */
function ShelfMixCard({
  mix,
  publication,
}: {
  mix: { label: string; count: number; color: string }[];
  publication: Publication;
}) {
  const theme = useTheme();
  const total = mix.reduce((n, m) => n + m.count, 0) || 1;
  return (
    <Card>
      <Label>Where your series stand</Label>
      <View
        style={{
          flexDirection: 'row',
          height: scale(14),
          borderRadius: scale(7),
          overflow: 'hidden',
          backgroundColor: theme.backgroundSelected,
        }}
      >
        {mix
          .filter((m) => m.count)
          .map((m) => (
            <View key={m.label} style={{ flex: m.count / total, backgroundColor: m.color }} />
          ))}
      </View>
      <View style={{ flexDirection: 'row', flexWrap: 'wrap', columnGap: Spacing.three, rowGap: Spacing.one }}>
        {mix.map((m) => (
          <View key={m.label} style={{ flexDirection: 'row', alignItems: 'center', gap: 6 }}>
            <View style={{ width: 10, height: 10, borderRadius: 5, backgroundColor: m.color }} />
            <T size={13}>
              {m.label} <T weight="700">{m.count}</T>
            </T>
          </View>
        ))}
      </View>
      <View style={{ height: 1, backgroundColor: theme.border, marginVertical: Spacing.one }} />
      <T size={13} secondary>
        Publication: <T size={13}>Ongoing</T>{' '}
        <T size={13} weight="700">
          {publication.ongoing}
        </T>{' '}
        · <T size={13}>Finished</T>{' '}
        <T size={13} weight="700">
          {publication.finished}
        </T>{' '}
        ·{' '}
        <T size={13} color={theme.hiatus}>
          On hiatus
        </T>{' '}
        <T size={13} weight="700">
          {publication.hiatus}
        </T>
      </T>
    </Card>
  );
}

function CountBars({ title, rows, color, note }: { title: string; rows: NameCount[]; color: string; note?: string }) {
  const max = rows[0]?.count ?? 1;
  return (
    <Card style={{ flexGrow: 1, flexBasis: 280 }}>
      <Label>{title}</Label>
      {rows.length ? (
        rows.map((r) => (
          <View key={r.name} style={{ gap: 3 }}>
            <View style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
              <T size={14}>{r.name}</T>
              <T size={14} secondary>
                {r.count} series
              </T>
            </View>
            <Bar pct={(r.count / max) * 100} color={color} height={6} />
          </View>
        ))
      ) : (
        <T size={14} secondary>
          Genres fill in as you open My Manga.
        </T>
      )}
      {note ? (
        <T size={12} secondary>
          {note}
        </T>
      ) : null}
    </Card>
  );
}

function Badge({ m }: { m: Milestone }) {
  const theme = useTheme();
  const earned = m.level > 0;
  const done = m.next === null;
  const pct = m.next ? (m.value / m.next) * 100 : 100;
  return (
    <View
      style={{
        flexGrow: 1,
        flexBasis: '45%',
        borderRadius: 12,
        padding: Spacing.two,
        gap: 4,
        borderWidth: 1.5,
        borderColor: done ? theme.owned : earned ? theme.gold : theme.border,
        backgroundColor: earned ? theme.background : 'transparent',
        opacity: earned ? 1 : 0.75,
      }}
    >
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: 6 }}>
        <T size={20} style={{ opacity: earned ? 1 : 0.4 }}>
          {m.icon}
        </T>
        <View style={{ flexShrink: 1 }}>
          <T size={14} weight="700">
            {m.title}
          </T>
          <T size={11} secondary>
            {done ? 'All tiers earned' : earned ? `Tier ${m.level} of ${m.tiers}` : 'Not earned yet'}
          </T>
        </View>
      </View>
      <View style={{ flexDirection: 'row', gap: 3 }}>
        {Array.from({ length: m.tiers }, (_, i) => (
          <View
            key={i}
            style={{
              flex: 1,
              height: 4,
              borderRadius: 2,
              backgroundColor: i < m.level ? (done ? theme.owned : theme.gold) : theme.backgroundSelected,
            }}
          />
        ))}
      </View>
      <T size={12} secondary>
        {done ? m.goal : `Next: ${m.goal}`}
      </T>
      {!done ? (
        <>
          <Bar pct={pct} color={theme.reading} height={5} />
          <T size={11} secondary>
            {m.value} / {m.next}
          </T>
        </>
      ) : null}
    </View>
  );
}

function SeriesList({ title, rows, empty }: { title: string; rows: SeriesCount[]; empty: string }) {
  const theme = useTheme();
  return (
    <Card style={{ flexGrow: 1, flexBasis: 280 }}>
      <Label>{title}</Label>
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
  const theme = useTheme();
  const { library, error, savedAt, waiting } = useLibrary();
  const stats = useMemo(() => (library ? libraryStats(library) : null), [library]);

  return (
    <Screen>
      <SavedNote savedAt={savedAt} waiting={waiting} />
      <ErrorText error={error} />
      {!stats && !error ? <ActivityIndicator /> : null}
      {stats ? (
        <>
          <Card>
            <Label>Collection completion</Label>
            <View style={{ flexDirection: 'row', alignItems: 'baseline', gap: Spacing.two }}>
              <T display size={72} color={theme.complete}>
                {stats.completionPercent}
                <T display size={30} color={theme.complete}>
                  %
                </T>
              </T>
              <T size={14} secondary style={{ flexShrink: 1 }}>
                of released volumes owned ({stats.ownedReleased} of {stats.released})
              </T>
            </View>
            <Bar pct={stats.completionPercent} color={theme.complete} />
          </Card>
          <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two }}>
            <Tile value={stats.series} label="Series" />
            <Tile value={stats.owned} label="Volumes owned" />
            <Tile value={stats.missing} label="Missing" />
            <Tile
              value={`${stats.shelfMetres} m`}
              label="Of shelf"
              sub={`about ${Math.max(1, Math.round(stats.shelfMetres / 0.8))} bookcase shelves`}
            />
          </View>
          <ShelfMixCard
            mix={[
              { label: 'Complete', count: stats.shelfMix.complete, color: theme.complete },
              { label: 'Caught up', count: stats.shelfMix.caughtUp, color: theme.caughtUp },
              { label: 'Missing', count: stats.shelfMix.missing, color: theme.missing },
            ]}
            publication={stats.publication}
          />
          <Card>
            <Label>Reading</Label>
            <View style={{ flexDirection: 'row', alignItems: 'baseline', gap: Spacing.two }}>
              <T display size={44} color={theme.reading}>
                {stats.readPercent}%
              </T>
              <T size={14} secondary style={{ flexShrink: 1 }}>
                of your volumes read ({stats.read} of {stats.readable})
              </T>
            </View>
            <Bar pct={stats.readPercent} color={theme.reading} />
            <T size={13} secondary>
              {stats.readable === 0
                ? 'No volumes owned yet.'
                : `${stats.unread === 0 ? 'Nothing unread' : `${stats.unread} unread`} · ${stats.fullyRead} ${stats.fullyRead === 1 ? 'series' : 'series'} fully read`}
            </T>
          </Card>
          <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two }}>
            <CountBars
              title="Top genres and themes"
              rows={stats.topGenres}
              color={theme.accent}
              note={
                stats.audiences.length
                  ? `Audience: ${stats.audiences.map((a) => `${a.name} ${a.count}`).join(' · ')}`
                  : undefined
              }
            />
            <Card style={{ flexGrow: 1, flexBasis: 280 }}>
              <Label>Biggest series</Label>
              {stats.biggest.map((b) => (
                <Link key={b.id} href={{ pathname: '/series/[id]', params: { id: b.id } }} asChild>
                  <Pressable style={{ flexDirection: 'row', justifyContent: 'space-between', gap: Spacing.two }}>
                    <T size={14} numberOfLines={1} style={{ flexShrink: 1 }}>
                      {b.title}
                    </T>
                    <T size={14} secondary style={{ flexShrink: 0 }}>
                      {b.owned} {b.owned === 1 ? 'volume' : 'volumes'}
                    </T>
                  </Pressable>
                </Link>
              ))}
            </Card>
          </View>
          <Card>
            <View style={{ flexDirection: 'row', justifyContent: 'space-between', alignItems: 'baseline' }}>
              <Label>Milestones</Label>
              <T size={13} secondary>
                {(() => {
                  const c = milestoneCount(milestones(stats));
                  return `${c.earned} of ${c.total} tiers earned`;
                })()}
              </T>
            </View>
            <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two }}>
              {milestones(stats).map((m) => (
                <Badge key={m.key} m={m} />
              ))}
            </View>
          </Card>
          <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two }}>
            <SeriesList title="Closest to complete" rows={stats.closest} empty="Nothing missing." />
            <SeriesList title="Most missing" rows={stats.biggestGaps} empty="Nothing missing." />
          </View>
          <Card>
            <Label>Upcoming releases</Label>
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
                            {` · ${shortDate(r.date, r.approximate)}${r.preordered ? ' · pre-ordered' : ''}`}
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
            <Link href="/calendar" asChild>
              <Pressable accessibilityRole="link" hitSlop={8} style={{ marginTop: Spacing.one }}>
                <T size={14} weight="600" color={theme.accent}>
                  See everything coming out in the release calendar ›
                </T>
              </Pressable>
            </Link>
          </Card>
        </>
      ) : null}
    </Screen>
  );
}
