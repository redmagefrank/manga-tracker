import { router, Stack, useFocusEffect, useLocalSearchParams } from 'expo-router';
import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { ActivityIndicator, View } from 'react-native';

import { Button, Card, Chip, ErrorText, Screen, T } from '@/components/ui';
import { SeriesCover } from '@/components/series-cover';
import { toVolumeInputs } from '@/components/series-card';
import { CoverFix, type CoverFixTarget } from '@/components/cover-fix';
import { LookupSettings } from '@/components/lookup-settings';
import { GridLegend, VolumeGrid, type GridVolume } from '@/components/volume-grid';
import { scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import {
  classifyVolumes,
  EDITION_LABEL,
  formatDate,
  isCollected,
  seriesTotals,
  shortDate,
  todayIso,
  totalsLine,
} from '@/lib/collection';
import {
  loadSeries,
  READING_STATUSES,
  removeFromLibrary,
  reportSeriesProblem,
  setVolumeFlags,
  updateFollow,
  userVolume,
  type ReadingStatus,
  type SeriesDetail,
  type UserVolume,
} from '@/lib/data';
import { combinedBooks } from '@/lib/combined-books';
import { seriesCoverSources, volumeCoverSources } from '@/lib/covers';
import { needsVolumeSync, syncEnglishVolumes } from '@/lib/volumes';

const EDITION_TITLE: Record<string, string> = {
  omnibus: 'Omnibus editions',
  deluxe: 'Deluxe editions',
  collector: "Collector's editions",
  perfect: 'Perfect editions',
  complete: 'Complete editions',
};

const STATUS_LABEL: Record<ReadingStatus, string> = {
  reading: 'Reading',
  caught_up: 'Caught up',
  planning: 'Plan to read',
  paused: 'Paused',
  completed: 'Completed',
  dropped: 'Dropped',
};

export default function SeriesScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const theme = useTheme();
  const [detail, setDetail] = useState<SeriesDetail | null>(null);
  const [fixing, setFixing] = useState<CoverFixTarget | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState<string | null>(null);
  const [syncMessage, setSyncMessage] = useState<string | null>(null);
  // Set when lookup settings change: look volumes up again once the new settings are loaded.
  const syncAfterReload = useRef(false);
  const autoSynced = useRef(false);
  // Saves for the same volume run one after another, so quick double clicks land in order.
  const saveQueue = useRef(new Map<string, Promise<unknown>>());

  const reload = useCallback(async () => {
    try {
      setDetail(await loadSeries(id));
      setError(null);
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e));
    }
  }, [id]);

  useFocusEffect(
    useCallback(() => {
      reload();
    }, [reload]),
  );

  /** Runs a write, shows any error, then reloads. */
  const run = useCallback(
    async (key: string, fn: () => Promise<unknown>) => {
      setBusy(key);
      setError(null);
      try {
        await fn();
        await reload();
      } catch (e) {
        setError(e instanceof Error ? e.message : String(e));
      } finally {
        setBusy(null);
      }
    },
    [reload],
  );

  const sync = useCallback(
    async (auto: boolean) => {
      if (!detail) return;
      setBusy('sync');
      setSyncMessage(auto ? 'Looking up English volumes…' : null);
      try {
        const r = await syncEnglishVolumes(detail.series, detail.titles);
        const result =
          r.found === 0
            ? null
            : r.added || r.updated
              ? `Volume list updated: ${r.added} added, ${r.updated} changed.`
              : 'Volume list is up to date.';
        // Say when a source was limited or down, so a short list isn't a mystery.
        const trouble = r.problems?.length ? `Note: ${r.problems.join('; ')}.` : null;
        setSyncMessage([result, trouble].filter(Boolean).join(' ') || null);
        await reload();
      } catch (e) {
        setSyncMessage(e instanceof Error ? e.message : String(e));
      } finally {
        setBusy(null);
      }
    },
    [detail, reload],
  );
  // "Report a problem": look the series up again now, and have the server's health check
  // (with MangaUpdates and the cover search) go over it on its next hourly run.
  const [reported, setReported] = useState(false);
  const report = useCallback(async () => {
    if (!detail) return;
    try {
      await reportSeriesProblem(detail.series.id);
      setReported(true);
    } catch (e) {
      setSyncMessage(e instanceof Error ? e.message : String(e));
      return;
    }
    await sync(false);
  }, [detail, sync]);
  useEffect(() => {
    if (!syncAfterReload.current || !detail) return;
    syncAfterReload.current = false;
    void sync(false);
  }, [detail, sync]);

  // Fill in the English volume list the first time a collected series is opened,
  // and refresh it when it is more than a week old.
  useEffect(() => {
    if (!detail?.follow || autoSynced.current) return;
    if (!needsVolumeSync(detail.series)) return;
    autoSynced.current = true;
    const t = setTimeout(() => sync(true), 0);
    return () => clearTimeout(t);
  }, [detail, sync]);

  const today = todayIso();
  const follow = detail?.follow ?? null;

  const { grid, editionGrids, combinedIds } = useMemo(() => {
    // Combined book id → its own volume id and those of the volumes inside, flipped together.
    const combinedIds = new Map<string, string[]>();
    if (!detail)
      return {
        grid: [] as GridVolume[],
        editionGrids: [] as { edition: string; volumes: GridVolume[] }[],
        combinedIds,
      };
    const byKey = new Map(detail.volumes.map((v) => [`${v.number}|${v.edition}`, v]));
    const views = classifyVolumes(toVolumeInputs(detail), today).map((cv): GridVolume & { unit: boolean } => {
      const v = byKey.get(`${cv.number}|${cv.edition}`)!;
      const collected = isCollected(cv.edition);
      const name = `${EDITION_LABEL[cv.edition ?? ''] ?? 'Edition'} ${cv.number}`;
      const range = collected && cv.coversFrom != null ? `Vols. ${cv.coversFrom}–${cv.coversTo}` : null;
      return {
        id: v.id,
        number: cv.number,
        edition: cv.edition ?? 'standard',
        // When 2-in-1s etc. are the shelf unit (Vinland Saga), they carry the publisher's own
        // English numbering, "Vol. 2", and nothing else.
        label: !collected || (cv.unit && cv.edition === 'omnibus') ? `Vol. ${cv.number}` : (range ?? name),
        sublabel: collected && !(cv.unit && cv.edition === 'omnibus') && range ? name : null,
        coverKind: cv.unit && cv.edition === 'omnibus' ? 'Vol.' : undefined,
        state: cv.state,
        viaOmnibus: cv.viaOmnibus,
        read: cv.read,
        wishlist: Boolean(cv.wishlist),
        preordered: Boolean(cv.preordered),
        dateLabel: cv.state === 'upcoming' && v.release_date ? shortDate(v.release_date, v.date_approximate) : null,
        covers: volumeCoverSources(v),
        unit: cv.unit,
      };
    });
    // Singles (or the main omnibus line, for omnibus-only series) form the main grid;
    // each other line of collected editions gets its own row.
    let main = views.filter((v) => v.unit);
    let others = views.filter((v) => !v.unit && isCollected(v.edition));
    // One-off books that hold a run of volumes (Air Gear 15/16/17): one entry in the main
    // grid, in the place of the volumes inside it, and out of the omnibus row.
    for (const { from, to } of combinedBooks(detail.series.anilist_id)) {
      const book = others.find((v) => {
        const cv = byKey.get(`${v.number}|${v.edition}`);
        return cv?.covers_from === from && cv?.covers_to === to;
      });
      const inside = main.filter((v) => v.edition === 'standard' && v.number >= from && v.number <= to);
      if (!book || !inside.length) continue;
      const first = inside[0];
      const entry = {
        ...book,
        label: `Vol. ${from}–${to}`,
        sublabel: null,
        coverKind: undefined,
        // Missing, owned or a gap, as the volumes inside are.
        state: inside.every((v) => v.state === 'owned')
          ? ('owned' as const)
          : first.state === 'owned'
            ? 'missing'
            : first.state,
        viaOmnibus: false,
        number: from,
      };
      main = main.flatMap((v) => (v === first ? [entry] : inside.includes(v) ? [] : [v]));
      others = others.filter((v) => v !== book);
      combinedIds.set(book.id, [book.id, ...inside.map((v) => v.id)]);
    }
    const editions = [...new Set(others.map((v) => v.edition))];
    return {
      combinedIds,
      grid: main,
      editionGrids: editions.map((edition) => ({ edition, volumes: others.filter((v) => v.edition === edition) })),
    };
  }, [detail, today]);

  if (!detail) {
    return (
      <Screen>
        <ErrorText error={error} />
        {!error ? <ActivityIndicator /> : null}
      </Screen>
    );
  }

  const { series } = detail;
  const totals = seriesTotals(toVolumeInputs(detail), today);
  const otherNames = detail.titles.filter((t) => t !== series.title_display);

  /**
   * One click flips a volume: Owned for released volumes, Preordered for upcoming ones,
   * or Read from the small button under the cover. The screen updates at once and the
   * change is saved in the background; if saving fails the screen is reloaded.
   */
  const flip = (volumeId: string, field: 'owned' | 'read' | 'preordered') => {
    const volume = detail.volumes.find((v) => v.id === volumeId);
    if (!volume) return;
    const current = userVolume(volume);
    const patch: Partial<UserVolume> = { [field]: !current[field] };
    if (field === 'owned' && patch.owned) Object.assign(patch, { wishlist: false, preordered: false });
    // A combined book (Air Gear 15/16/17) sets the volumes inside it the same way.
    const ids = new Set(combinedIds.get(volumeId) ?? [volumeId]);
    const targets = detail.volumes.filter((v) => ids.has(v.id));
    setDetail((d) =>
      d
        ? {
            ...d,
            volumes: d.volumes.map((v) =>
              ids.has(v.id) ? { ...v, user_volumes: [{ ...userVolume(v), ...patch }] } : v,
            ),
          }
        : d,
    );
    const previous = saveQueue.current.get(volumeId) ?? Promise.resolve();
    const next = previous
      .then(() => setVolumeFlags(targets, patch))
      .catch(async (e) => {
        setError(e instanceof Error ? e.message : String(e));
        await reload();
      });
    saveQueue.current.set(volumeId, next);
  };

  return (
    <Screen>
      <Stack.Screen options={{ title: series.title_display }} />
      <ErrorText error={error} />

      {/* Header */}
      <View style={{ flexDirection: 'row', gap: Spacing.three }}>
        <View
          style={{
            width: scale(130),
            aspectRatio: 2 / 3,
            borderRadius: 8,
            overflow: 'hidden',
            backgroundColor: series.cover_color ?? theme.backgroundElement,
          }}
        >
          <SeriesCover sources={seriesCoverSources(series, detail.volumes)} />
        </View>
        <View style={{ flex: 1, gap: 2 }}>
          <T size={20} weight="700">
            {series.title_display}
          </T>
          {otherNames.slice(0, 4).map((n) => (
            <T key={n} size={13} secondary>
              {n}
            </T>
          ))}
          {series.status ? (
            <T size={12} secondary>
              {series.status === 'RELEASING' ? 'Ongoing' : series.status.toLowerCase()}
            </T>
          ) : null}
        </View>
      </View>

      {!follow ? (
        <Button label="Add to my library" onPress={() => router.push('/search')} />
      ) : (
        <>
          {/* Status */}
          <Card>
            <T size={18} weight="700">
              Status
            </T>
            <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two }}>
              {READING_STATUSES.map((s) => (
                <Chip
                  key={s}
                  label={STATUS_LABEL[s]}
                  selected={follow.reading_status === s}
                  onPress={() => run('status', () => updateFollow(series.id, { reading_status: s }))}
                />
              ))}
            </View>
            <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.two, flexWrap: 'wrap' }}>
              <Chip
                label={follow.alerts_enabled ? '✓ New volume alerts on' : 'New volume alerts off'}
                selected={follow.alerts_enabled}
                onPress={() => run('alerts', () => updateFollow(series.id, { alerts_enabled: !follow.alerts_enabled }))}
              />
              <T size={12} secondary style={{ flexShrink: 1 }}>
                Email when a new English volume is announced or comes out.
              </T>
            </View>
          </Card>

          {/* Physical collection */}
          <Card>
            <T size={18} weight="700">
              Physical collection
            </T>
            <>
              <T weight="600">{totalsLine(totals)}</T>
              {totals.gapCount > 0 ? (
                <T size={13} color={theme.gap}>
                  {totals.gapCount}{' '}
                  {totals.unitLabel === 'omnibus'
                    ? totals.gapCount === 1
                      ? 'omnibus is'
                      : 'omnibuses are'
                    : totals.gapCount === 1
                      ? 'volume is'
                      : 'volumes are'}{' '}
                  missing below your highest owned {totals.unitLabel === 'omnibus' ? 'omnibus' : 'volume'}.
                </T>
              ) : null}
              <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.two, flexWrap: 'wrap' }}>
                <T size={12} secondary style={{ flexShrink: 1 }}>
                  {busy === 'sync'
                    ? 'Looking up English volumes on Wikipedia, Google Books and Open Library…'
                    : series.volumes_sync_note
                      ? series.volumes_sync_note
                      : series.volumes_synced_at
                        ? `English volumes from Wikipedia, Google Books and Open Library, checked ${formatDate(series.volumes_synced_at.slice(0, 10))}.`
                        : 'English volumes have not been looked up yet.'}
                </T>
                <Button
                  small
                  kind="secondary"
                  label="Refresh volumes"
                  onPress={() => sync(false)}
                  busy={busy === 'sync'}
                />
                <Button small kind="secondary" label="Report a problem" onPress={report} disabled={busy === 'sync'} />
              </View>
              {series.health_problems?.length ? (
                <View style={{ gap: 2 }}>
                  <T size={12} weight="600" color={theme.gap}>
                    Needs attention (the weekly check retried and couldn&apos;t fix this):
                  </T>
                  {series.health_problems.map((p) => (
                    <T key={p} size={12} color={theme.gap}>
                      • {p}
                    </T>
                  ))}
                </View>
              ) : null}
              {syncMessage && busy !== 'sync' ? (
                <T size={12} secondary>
                  {syncMessage}
                </T>
              ) : null}
              {reported && busy !== 'sync' ? (
                <T size={12} secondary>
                  Thanks. It was looked up again just now, and the server will check it more thoroughly within the hour.
                  Anything it can&apos;t fix shows up under Needs attention.
                </T>
              ) : null}
              {series.anilist_id === null ? (
                <LookupSettings
                  seriesId={series.id}
                  publisher={series.publisher_en}
                  onSaved={async () => {
                    syncAfterReload.current = true;
                    await reload();
                  }}
                />
              ) : null}
              <GridLegend />
              {grid.length ? (
                <>
                  <T size={13} secondary>
                    Click a cover to add it to or remove it from your collection. Upcoming volumes toggle Preordered.
                  </T>
                  <VolumeGrid
                    volumes={grid}
                    onPressCover={(v) => flip(v.id, v.state === 'upcoming' ? 'preordered' : 'owned')}
                    onToggleRead={(v) => flip(v.id, 'read')}
                    onFixCover={(v, reasons) => setFixing({ volumeId: v.id, title: v.label, reasons })}
                  />
                  {editionGrids.map(({ edition, volumes }) => (
                    <View key={edition} style={{ gap: Spacing.two }}>
                      <T weight="600" style={{ marginTop: Spacing.two }}>
                        {EDITION_TITLE[edition] ?? 'Other editions'}
                      </T>
                      <T size={13} secondary>
                        Owning one counts the volumes inside it as owned.
                      </T>
                      <VolumeGrid
                        volumes={volumes}
                        onPressCover={(v) => flip(v.id, v.state === 'upcoming' ? 'preordered' : 'owned')}
                        onToggleRead={(v) => flip(v.id, 'read')}
                        onFixCover={(v, reasons) => setFixing({ volumeId: v.id, title: v.label, reasons })}
                      />
                    </View>
                  ))}
                </>
              ) : (
                <T secondary>
                  {busy === 'sync' ? 'Loading volumes…' : 'No English volumes found yet. Try Refresh volumes.'}
                </T>
              )}
            </>
          </Card>

          <Button
            kind="danger"
            label="Remove from my library"
            busy={busy === 'remove'}
            onPress={() =>
              run('remove', async () => {
                await removeFromLibrary(series.id);
                router.back();
              })
            }
          />
        </>
      )}
      <CoverFix
        key={fixing?.volumeId ?? 'closed'}
        target={fixing}
        onClose={() => setFixing(null)}
        onSaved={() => {
          setFixing(null);
          reload();
        }}
      />
    </Screen>
  );
}
