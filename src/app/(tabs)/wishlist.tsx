import { useFocusEffect, router } from 'expo-router';
import { useCallback, useMemo, useState } from 'react';
import { ActivityIndicator, Pressable, Share, View } from 'react-native';

import { RemovalWarning } from '@/components/removal-warning';
import { SeriesCover } from '@/components/series-cover';
import { toVolumeInputs } from '@/components/series-card';
import { FilterButton } from '@/components/filter-sheet';
import { AUDIENCES, GENRES, genreOptions, matchesGenres, THEMES } from '@/lib/genres';
import { Button, Card, ErrorText, Field, Screen, T } from '@/components/ui';
import { Colors, Spacing, scale } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { wishlistText } from '@/lib/share-text';
import {
  classifyVolumes,
  formatDate,
  isCollected,
  matchesStatus,
  publicationStatus,
  removalWarning,
  seriesTotals,
  STATUS_FILTERS,
  todayIso,
  type StatusFilter,
  compareTitles,
} from '@/lib/collection';
import { seriesCoverSources } from '@/lib/covers';
import {
  loadLibrary,
  loadWishlist,
  removeFromLibrary,
  startCollecting,
  updateFollow,
  userVolume,
  type LibraryEntry,
} from '@/lib/data';

type Sort = 'recent' | 'title' | 'next' | 'volumes';
const SORTS: { key: Sort; label: string }[] = [
  { key: 'recent', label: 'Recently added' },
  { key: 'title', label: 'Title (A to Z)' },
  { key: 'next', label: 'Next release' },
  { key: 'volumes', label: 'Most volumes' },
];

/** Today plus 30 days, as YYYY-MM-DD. */
const in30Days = () => new Date(Date.now() + 30 * 86400e3).toISOString().slice(0, 10);

const STATUS_COLOR: Record<string, string> = {
  FINISHED: Colors.dark.complete,
  RELEASING: Colors.dark.caughtUp,
  HIATUS: Colors.dark.hiatus,
};

/** Series wanted but not collected yet: what they are, what's coming, and Start collecting. */
export default function Wishlist() {
  const [items, setItems] = useState<LibraryEntry[] | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [status, setStatus] = useState<StatusFilter>('any');
  const [sort, setSort] = useState<Sort>('recent');
  // Audiences picked, and genres or themes picked: a series shows if it has any of the
  // audiences (when some are picked) and any of the genres or themes (when some are picked).
  const [audiences, setAudiences] = useState<string[]>([]);
  const [topics, setTopics] = useState<string[]>([]);
  const flip = (k: string) => (list: string[]) => (list.includes(k) ? list.filter((x) => x !== k) : [...list, k]);
  const [soon, setSoon] = useState(false);
  const [sharing, setSharing] = useState(false);
  // Shown when the share menu isn't available (some browsers), so the text can be copied.
  const [shareText, setShareText] = useState<string | null>(null);

  /** The whole wishlist, plus what's missing from series being collected, through the share menu. */
  async function share() {
    if (!items) return;
    setSharing(true);
    try {
      const today = todayIso();
      const library = await loadLibrary();
      const missing = library
        .map((e) => {
          const vols = classifyVolumes(toVolumeInputs(e), today).filter(
            (v) => v.unit && (v.state === 'missing' || v.state === 'missing-gap'),
          );
          const omnibus = vols.length > 0 && isCollected(vols[0].edition) && vols[0].edition !== 'omnibus';
          return {
            title: e.series.title_display,
            numbers: vols.map((v) => v.number),
            word: (omnibus ? 'Omnibus' : 'Vol.') as 'Omnibus' | 'Vol.',
          };
        })
        .filter((m) => m.numbers.length)
        .sort((a, b) => compareTitles(a.title, b.title));
      const wish = [...items]
        .sort((a, b) => compareTitles(a.series.title_display, b.series.title_display))
        .map((e) => ({
          title: e.series.title_display,
          note: e.notes,
          releasedCount: seriesTotals(toVolumeInputs(e), today).releasedCount,
        }));
      const message = wishlistText(wish, missing);
      try {
        await Share.share({ message });
      } catch {
        setShareText(message);
      }
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e));
    }
    setSharing(false);
  }

  const reload = useCallback(async () => {
    try {
      setItems(await loadWishlist());
      setError(null);
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e));
    }
  }, []);
  useFocusEffect(
    useCallback(() => {
      void reload();
    }, [reload]),
  );

  const shown = useMemo(() => {
    const today = todayIso();
    const list = (items ?? [])
      .filter((e) => matchesStatus(e.series.status, status))
      .filter((e) => matchesGenres(e, audiences, topics))
      .map((e) => ({ e, t: seriesTotals(toVolumeInputs(e), today) }))
      .filter(({ t }) => !soon || (t.nextVolume?.releaseDate ?? '9999') <= in30Days());
    if (sort === 'title') list.sort((a, b) => compareTitles(a.e.series.title_display, b.e.series.title_display));
    if (sort === 'volumes') list.sort((a, b) => b.t.releasedCount - a.t.releasedCount);
    if (sort === 'next') {
      const next = (x: (typeof list)[number]) => x.t.nextVolume?.releaseDate ?? '9999';
      list.sort(
        (a, b) => next(a).localeCompare(next(b)) || compareTitles(a.e.series.title_display, b.e.series.title_display),
      );
    }
    return list;
  }, [items, status, sort, audiences, topics, soon]);

  return (
    <Screen>
      <ErrorText error={error} />
      {!items && !error ? <ActivityIndicator /> : null}
      {items && !items.length ? (
        <T secondary>
          Your wishlist is empty. Tap ☆ Wishlist on a series in Add a series or Recommendations to keep track of series
          you want to start.
        </T>
      ) : null}
      {items?.length ? (
        <>
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.three }}>
            <T size={13} secondary style={{ flex: 1 }}>
              Series you want but haven&apos;t started. They count toward My Manga and your stats once you start
              collecting.
            </T>
            <Button label="↗ Share" kind="secondary" small busy={sharing} onPress={() => void share()} />
          </View>
          {shareText ? (
            <Card>
              <T size={13} secondary>
                Sharing isn&apos;t available here. Copy this instead:
              </T>
              <T size={13} style={{ userSelect: 'text' }}>
                {shareText}
              </T>
            </Card>
          ) : null}
          <FilterButton
            activeCount={Number(status !== 'any') + audiences.length + topics.length + Number(soon)}
            summary={`Sorted by ${SORTS.find((x) => x.key === sort)?.label.toLowerCase()}`}
            onReset={() => {
              setStatus('any');
              setAudiences([]);
              setTopics([]);
              setSoon(false);
              setSort('recent');
            }}
            sections={[
              {
                title: 'Publication status',
                options: STATUS_FILTERS,
                selected: [status],
                onPress: (k) => setStatus(k as StatusFilter),
              },
              {
                title: 'Only series that',
                options: [{ key: 'soon', label: 'Next volume within 30 days' }],
                selected: soon ? ['soon'] : [],
                onPress: () => setSoon((x) => !x),
              },
              { title: 'Sort by', options: SORTS, selected: [sort], onPress: (k) => setSort(k as Sort) },
              {
                title: 'Audience',
                collapsible: true,
                options: genreOptions(items ?? [], AUDIENCES),
                selected: audiences,
                onPress: (k) => setAudiences(flip(k)),
              },
              {
                title: 'Genre',
                collapsible: true,
                options: genreOptions(items ?? [], GENRES),
                selected: topics,
                onPress: (k) => setTopics(flip(k)),
              },
              {
                title: 'Theme',
                collapsible: true,
                options: genreOptions(items ?? [], THEMES),
                selected: topics,
                onPress: (k) => setTopics(flip(k)),
              },
            ]}
          />
          {!shown.length ? <T secondary>None with that status.</T> : null}
        </>
      ) : null}
      {shown.map(({ e, t }) => (
        <WishCard key={e.series_id} entry={e} totals={t} onChanged={reload} onError={setError} />
      ))}
    </Screen>
  );
}

function WishCard({
  entry,
  totals,
  onChanged,
  onError,
}: {
  entry: LibraryEntry;
  totals: ReturnType<typeof seriesTotals>;
  onChanged: () => Promise<void>;
  onError: (e: string) => void;
}) {
  const theme = useTheme();
  const [note, setNote] = useState(entry.notes ?? '');
  const [editing, setEditing] = useState(false);
  const [busy, setBusy] = useState<string | null>(null);
  // Showing the warning before Remove (you own books in this series).
  const [asking, setAsking] = useState(false);
  const removeWarning = removalWarning(entry.volumes.map(userVolume));
  const s = entry.series;
  const finished = s.status === 'FINISHED';
  const volumes = totals.releasedCount
    ? `${totals.releasedCount} ${totals.releasedCount === 1 ? 'volume' : 'volumes'}${finished ? '' : ' so far'}`
    : 'No volumes out in English yet';
  const statusLabel = publicationStatus(s.status);

  const run = async (key: string, work: () => Promise<unknown>) => {
    setBusy(key);
    try {
      await work();
      await onChanged();
    } catch (e) {
      onError(e instanceof Error ? e.message : String(e));
    }
    setBusy(null);
  };

  return (
    <Card style={{ gap: Spacing.three }}>
      <View style={{ flexDirection: 'row', gap: Spacing.three }}>
        <Pressable
          onPress={() => router.push({ pathname: '/series/[id]', params: { id: entry.series_id } })}
          style={{
            width: scale(92),
            aspectRatio: 2 / 3,
            borderRadius: 10,
            overflow: 'hidden',
            backgroundColor: s.cover_color ?? theme.backgroundSelected,
          }}
        >
          <SeriesCover sources={seriesCoverSources(s, entry.volumes)} />
        </Pressable>
        <View style={{ flex: 1, gap: Spacing.one }}>
          <Pressable onPress={() => router.push({ pathname: '/series/[id]', params: { id: entry.series_id } })}>
            <T size={17} weight="700">
              {s.title_display}
            </T>
          </Pressable>
          <T size={13}>
            {volumes}
            {statusLabel ? (
              <T size={13} weight="600" color={STATUS_COLOR[s.status ?? ''] ?? theme.textSecondary}>
                {` · ${statusLabel}`}
              </T>
            ) : null}
          </T>
          {totals.nextVolume ? (
            <T size={13} secondary>
              Next: {totals.unitLabel} {totals.nextVolume.number}
              {totals.nextVolume.releaseDate ? ` · ${formatDate(totals.nextVolume.releaseDate)}` : ''}
            </T>
          ) : null}
          {editing ? (
            <Field
              placeholder="A note, like “start with the box set”"
              value={note}
              onChangeText={setNote}
              autoFocus
              onBlur={() => {
                setEditing(false);
                if (note !== (entry.notes ?? ''))
                  void run('note', () => updateFollow(entry.series_id, { notes: note }));
              }}
            />
          ) : (
            <Pressable onPress={() => setEditing(true)} accessibilityRole="button">
              <T size={13} secondary={!note} style={note ? { fontStyle: 'italic' } : undefined}>
                {note ? `“${note}”` : '+ Add a note'}
              </T>
            </Pressable>
          )}
          <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two, marginTop: Spacing.one }}>
            <Button
              small
              label="Start collecting"
              busy={busy === 'start'}
              onPress={() =>
                void run('start', async () => {
                  await startCollecting(entry.series_id);
                  router.push({ pathname: '/series/[id]', params: { id: entry.series_id } });
                })
              }
            />
            {!asking ? (
              <Button
                small
                kind="secondary"
                label="Remove"
                busy={busy === 'remove'}
                onPress={() =>
                  removeWarning ? setAsking(true) : void run('remove', () => removeFromLibrary(entry.series_id))
                }
              />
            ) : null}
          </View>
        </View>
      </View>
      {asking && removeWarning ? (
        <RemovalWarning
          text={removeWarning}
          confirmLabel="Remove from wishlist"
          busy={busy === 'remove'}
          onConfirm={() => void run('remove', () => removeFromLibrary(entry.series_id))}
          onCancel={() => setAsking(false)}
        />
      ) : null}
    </Card>
  );
}
