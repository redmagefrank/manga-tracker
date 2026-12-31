import { router, Stack, useFocusEffect, useLocalSearchParams } from 'expo-router';
import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { ActivityIndicator, View } from 'react-native';

import { Button, Card, Chip, ErrorText, Label, Screen, T } from '@/components/ui';
import { SavedNote } from '@/components/saved-note';
import { SeriesCover } from '@/components/series-cover';
import { toVolumeInputs } from '@/components/series-card';
import { CoverFix, type CoverFixTarget } from '@/components/cover-fix';
import { LookupSettings } from '@/components/lookup-settings';
import { ReadingCard } from '@/components/reading-card';
import { RemovalWarning } from '@/components/removal-warning';
import { GridLegend, VolumeGrid, type GridVolume } from '@/components/volume-grid';
import { Colors, Spacing, scale } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import {
  apartLines,
  classifyVolumes,
  inexactLines,
  ownAllPlan,
  ownAllWarning,
  removalWarning,
  sectionName,
  sharedVolumes,
  publicationStatus,
  editionLabel,
  formatDate,
  isCollected,
  seriesTotals,
  shelfBadge,
  shortDate,
  todayIso,
  totalsLine,
} from '@/lib/collection';
import {
  addToLibrary,
  isAdmin,
  loadSeries,
  READING_STATUSES,
  removeFromLibrary,
  savedSeries,
  startCollecting,
  setVolumeFlags,
  updateFollow,
  userVolume,
  type ReadingStatus,
  type SeriesDetail,
  type UserVolume,
} from '@/lib/data';
import { useAuth } from '@/lib/auth';
import { isOffline, NoSignalError } from '@/lib/connection';
import { useRetry } from '@/lib/use-retry';
import { normalizeTitle } from '@/lib/titles';

import { seriesCoverSources, volumeCoverSources } from '@/lib/covers';
import { needsVolumeSync, syncEnglishVolumes } from '@/lib/volumes';

type EditionGrid = {
  edition: string;
  volumes: GridVolume[];
  /** Every book of the line says exactly which volumes it holds. */
  exact: boolean;
  /** The line runs past the last single (numbered its own way): how far each goes. */
  apart: { reach: number; lastSingle: number } | null;
  /** Volumes two books of the line share ("Vol. 8 is split between Deluxe 2 and 3"). */
  shared: { number: number; books: string }[];
};

const EDITION_TITLE: Record<string, string> = {
  omnibus: 'Omnibus editions',
  deluxe: 'Deluxe editions',
  collector: "Collector's editions",
  perfect: 'Perfect editions',
  complete: 'Complete editions',
  special: 'Special editions',
  black: 'Black Edition (2-in-1)',
  allinone: 'All-in-One Edition',
};

const NOT_SAVED = 'No signal, so nothing was changed. Try again once you’re connected.';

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
  // The cover details sheet for a volume (what each source gave, and Report this cover).
  const fixTarget = (v: GridVolume, reasons: string[]): CoverFixTarget => {
    const row = detail?.volumes.find((x) => x.id === v.id);
    return {
      volumeId: v.id,
      title: `${detail?.series.title_display ?? ''} ${v.label}`.trim(),
      reasons,
      isbn: row?.isbn ?? null,
    };
  };
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState<string | null>(null);
  const [syncMessage, setSyncMessage] = useState<string | null>(null);
  // Which remove button's warning is showing (you own books in the series).
  const [removeAsk, setRemoveAsk] = useState<'unwish' | 'remove' | null>(null);
  // "Own all": the section whose warning is showing, and the last one done (for Undo).
  const [ownAllAsk, setOwnAllAsk] = useState<string | null>(null);
  const [ownAllDone, setOwnAllDone] = useState<{
    section: string;
    count: number;
    before: Map<string, UserVolume>;
  } | null>(null);
  // Set when lookup settings change: look volumes up again once the new settings are loaded.
  const syncAfterReload = useRef(false);
  const autoSynced = useRef(false);
  // Saves for the same volume run one after another, so quick double clicks land in order.
  const saveQueue = useRef(new Map<string, Promise<unknown>>());

  // Set while the page shows the phone's saved copy (when it's from), until the server answers.
  const userId = useAuth().session?.user.id;
  const [savedAt, setSavedAt] = useState<string | null>(null);
  const [waiting, setWaiting] = useState(false);
  const latest = useRef(0);
  const loaded = useRef(false);

  const reload = useCallback(async () => {
    const mine = ++latest.current;
    const showSaved = async () => {
      const saved = userId ? await savedSeries(id, userId) : null;
      if (!saved || mine !== latest.current) return;
      setDetail(saved.detail);
      setSavedAt(saved.at);
    };
    // Known to be offline: no waiting for this load to fail too.
    if (!loaded.current || isOffline()) await showSaved();
    try {
      const fresh = await loadSeries(id);
      if (mine !== latest.current) return;
      loaded.current = true;
      setDetail(fresh);
      setSavedAt(null);
      setError(null);
      setWaiting(false);
    } catch (e) {
      // Back to what the server last had, without a mark that couldn't be saved.
      await showSaved();
      if (mine !== latest.current) return;
      loaded.current = false;
      const noSignal = e instanceof NoSignalError;
      setWaiting(noSignal);
      if (!noSignal) setError(e instanceof Error ? e.message : String(e));
    }
  }, [id, userId]);
  useRetry(waiting, reload);

  // The saved copy is for looking only: a change made on it could undo a newer one.
  const lookOnly = savedAt !== null;
  const blocked = () => {
    if (!lookOnly) return false;
    setError(waiting || isOffline() ? NOT_SAVED : 'Still checking for changes. Try that again in a moment.');
    return true;
  };

  useFocusEffect(
    useCallback(() => {
      reload();
    }, [reload]),
  );

  /** Runs a write, shows any error, then reloads. */
  const run = useCallback(
    async (key: string, fn: () => Promise<unknown>) => {
      if (lookOnly) {
        setError(NOT_SAVED);
        return;
      }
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
    [reload, lookOnly],
  );

  // Lookup settings change a series for everyone who follows it: admins only.
  const [admin, setAdmin] = useState(false);
  useEffect(() => {
    void isAdmin().then(setAdmin);
  }, []);

  const sync = useCallback(
    async (auto: boolean) => {
      if (!detail) return;
      if (lookOnly) {
        setError(NOT_SAVED);
        return;
      }
      setBusy('sync');
      setSyncMessage(auto ? 'Looking up English volumes…' : null);
      try {
        const r = await syncEnglishVolumes(detail.series);
        const result =
          r.found === 0
            ? null
            : r.added || r.updated
              ? `Volume list updated: ${r.added} added, ${r.updated} changed.`
              : 'Volume list is up to date.';
        setSyncMessage(result);
        await reload();
      } catch (e) {
        setSyncMessage(e instanceof Error ? e.message : String(e));
      } finally {
        setBusy(null);
      }
    },
    [detail, reload, lookOnly],
  );
  // "Report a problem": a short form that emails the app's owner which series and what's wrong
  // (see report-bug.tsx); the server's health check also looks the series over again.
  const report = useCallback(() => {
    if (!detail) return;
    router.push({
      pathname: '/report-bug',
      params: { seriesId: detail.series.id, title: detail.series.title_display },
    });
  }, [detail]);
  useEffect(() => {
    if (!syncAfterReload.current || !detail || lookOnly) return;
    syncAfterReload.current = false;
    void sync(false);
  }, [detail, sync, lookOnly]);

  // Fill in the English volume list the first time a collected series is opened,
  // and refresh it when it is more than a week old.
  useEffect(() => {
    if (!detail?.follow || lookOnly || autoSynced.current) return;
    if (!needsVolumeSync(detail.series)) return;
    autoSynced.current = true;
    const t = setTimeout(() => sync(true), 0);
    return () => clearTimeout(t);
  }, [detail, sync, lookOnly]);

  const today = todayIso();
  const follow = detail?.follow ?? null;

  const { grid, editionGrids } = useMemo(() => {
    if (!detail) return { grid: [] as GridVolume[], editionGrids: [] as EditionGrid[] };
    const byKey = new Map(detail.volumes.map((v) => [`${v.number}|${v.edition}`, v]));
    const views = classifyVolumes(toVolumeInputs(detail), today).map((cv): GridVolume & { unit: boolean } => {
      const v = byKey.get(`${cv.number}|${cv.edition}`)!;
      const collected = isCollected(cv.edition);
      const name =
        cv.edition === 'special' ? 'Special edition' : `${editionLabel(cv.edition) ?? 'Edition'} ${cv.number}`;
      // A special printing reprints one volume: "Vol. 1", with "Special edition" under it.
      const single = cv.coversFrom != null && cv.coversFrom === cv.coversTo;
      const range =
        collected && cv.coversFrom != null
          ? single
            ? `Vol. ${cv.coversFrom}`
            : `Vols. ${cv.coversFrom}–${cv.coversTo}`
          : null;
      return {
        id: v.id,
        number: cv.number,
        edition: cv.edition ?? 'standard',
        // When 2-in-1s etc. are the shelf unit (Vinland Saga), they carry the publisher's own
        // English numbering, "Vol. 2", and nothing else.
        // A one-off book holding several volumes among the singles (Air Gear 15/16/17).
        label:
          !collected && cv.coversFrom != null && cv.coversTo != null && cv.coversTo > cv.coversFrom
            ? `Vol. ${cv.coversFrom}–${cv.coversTo}`
            : !collected || (cv.unit && cv.edition === 'omnibus')
              ? `Vol. ${cv.number}`
              : (range ?? name),
        sublabel: collected && !(cv.unit && cv.edition === 'omnibus') && range ? name : null,
        coverKind: cv.unit && cv.edition === 'omnibus' ? 'Vol.' : undefined,
        // Not in your library: nothing is missing, every volume is just listed.
        state: !follow && (cv.state === 'missing' || cv.state === 'missing-gap') ? 'optional' : cv.state,
        viaOmnibus: cv.viaOmnibus,
        omnibusLabel: cv.omnibusLabel,
        partial: follow ? (cv.partial ?? null) : null,
        read: cv.read,
        readViaOmnibus: cv.readViaOmnibus,
        readViaVolumes: cv.readViaVolumes
          ? single
            ? `vol. ${cv.coversFrom}`
            : `vols. ${cv.coversFrom}–${cv.coversTo}`
          : null,
        wishlist: Boolean(cv.wishlist),
        preordered: Boolean(cv.preordered),
        dateLabel:
          (cv.state === 'upcoming' || cv.state === 'unknown') && v.release_date
            ? shortDate(v.release_date, v.date_approximate)
            : null,
        covers: volumeCoverSources(v),
        description: v.description ?? null,
        unit: cv.unit,
      };
    });
    // Singles (or the main omnibus line, for omnibus-only series) form the main grid;
    // each other line of collected editions gets its own row.
    const others = views.filter((v) => !v.unit && isCollected(v.edition));
    const editions = [...new Set(others.map((v) => v.edition))];
    const inputs = toVolumeInputs(detail);
    const loose = inexactLines(inputs);
    const apart = apartLines(inputs);
    const shared = sharedVolumes(inputs);
    return {
      grid: views.filter((v) => v.unit),
      editionGrids: editions.map((edition) => ({
        edition,
        volumes: others.filter((v) => v.edition === edition),
        exact: !loose.has(edition),
        apart: apart.get(edition) ?? null,
        shared: shared.filter((s) => s.edition === edition),
      })),
    };
  }, [detail, follow, today]);

  if (!detail) {
    return (
      <Screen>
        <SavedNote savedAt={savedAt} waiting={waiting} />
        <ErrorText error={error} />
        {!error && !waiting ? <ActivityIndicator /> : null}
      </Screen>
    );
  }

  const { series } = detail;
  const totals = seriesTotals(toVolumeInputs(detail), today);
  // Only the Japanese title in Latin letters (romaji), when it differs from the main name.
  const romaji =
    series.title_romaji && normalizeTitle(series.title_romaji) !== normalizeTitle(series.title_display)
      ? series.title_romaji
      : null;

  /**
   * One click flips a volume: Owned for released volumes, Preordered for upcoming ones,
   * or Read from the small button under the cover. The screen updates at once and the
   * change is saved in the background; if saving fails the screen is reloaded.
   */
  const flip = (volumeId: string, field: 'owned' | 'read' | 'preordered') => {
    const volume = detail.volumes.find((v) => v.id === volumeId);
    if (!volume || blocked()) return;
    const current = userVolume(volume);
    const patch: Partial<UserVolume> = { [field]: !current[field] };
    if (field === 'owned' && patch.owned) Object.assign(patch, { wishlist: false, preordered: false });
    setDetail((d) =>
      d
        ? {
            ...d,
            volumes: d.volumes.map((v) => (v.id === volumeId ? { ...v, user_volumes: [{ ...current, ...patch }] } : v)),
          }
        : d,
    );
    const previous = saveQueue.current.get(volumeId) ?? Promise.resolve();
    const next = previous
      .then(() => setVolumeFlags([{ ...volume, user_volumes: [current] }], patch))
      .catch(async (e) => {
        setError(e instanceof Error ? e.message : String(e));
        await reload();
      });
    saveQueue.current.set(volumeId, next);
  };

  /** "Read up to…": the released main-shelf volumes up to `upTo` become read, the rest unread. */
  const readUpTo = (upTo: number) => {
    const changes = grid
      .filter((g) => g.state !== 'upcoming' && g.state !== 'unknown' && g.read !== g.number <= upTo)
      .map((g) => detail.volumes.find((v) => v.id === g.id))
      .filter((v): v is NonNullable<typeof v> => Boolean(v));
    if (!changes.length || blocked()) return;
    const ids = new Set(changes.map((v) => v.id));
    setDetail((d) =>
      d
        ? {
            ...d,
            volumes: d.volumes.map((v) =>
              ids.has(v.id) ? { ...v, user_volumes: [{ ...userVolume(v), read: !userVolume(v).read }] } : v,
            ),
          }
        : d,
    );
    const toRead = changes.filter((v) => !userVolume(v).read);
    const toUnread = changes.filter((v) => userVolume(v).read);
    Promise.all([setVolumeFlags(toRead, { read: true }), setVolumeFlags(toUnread, { read: false })]).catch(
      async (e) => {
        setError(e instanceof Error ? e.message : String(e));
        await reload();
      },
    );
  };

  /** Removes the series (and, in the database, every mark on its books), then goes back. */
  const removeSeries = (key: 'unwish' | 'remove') =>
    run(key, async () => {
      await removeFromLibrary(series.id);
      setRemoveAsk(null);
      router.back();
    });
  const removeWarning = removalWarning(detail.volumes.map(userVolume));
  /** Asks first when you own any of its books; otherwise removes right away. */
  const askRemove = (key: 'unwish' | 'remove') => (removeWarning ? setRemoveAsk(key) : removeSeries(key));

  /** "Own all" in one section: its released books you don't own yet. */
  const ownAllFor = (section: string) => {
    const inputs = toVolumeInputs(detail).map((v, i) => ({ ...v, volume: detail.volumes[i] }));
    const plan = ownAllPlan(inputs, section, today);
    return { volumes: plan.toOwn.map((v) => v.volume), warning: ownAllWarning(plan.overlaps) };
  };

  const ownAll = (section: string) => {
    const { volumes: changes } = ownAllFor(section);
    if (!changes.length || blocked()) return;
    const before = new Map(changes.map((v) => [v.id, userVolume(v)]));
    setOwnAllAsk(null);
    setDetail((d) =>
      d
        ? {
            ...d,
            volumes: d.volumes.map((v) =>
              before.has(v.id)
                ? { ...v, user_volumes: [{ ...userVolume(v), owned: true, wishlist: false, preordered: false }] }
                : v,
            ),
          }
        : d,
    );
    setOwnAllDone({ section, count: changes.length, before });
    setVolumeFlags(changes, { owned: true }).catch(async (e) => {
      setError(e instanceof Error ? e.message : String(e));
      await reload();
    });
  };

  /** Puts back what "Own all" changed, each book as it was. */
  const undoOwnAll = () => {
    if (!ownAllDone || blocked()) return;
    const { before } = ownAllDone;
    setOwnAllDone(null);
    const changed = detail.volumes.filter((v) => before.has(v.id));
    setDetail((d) =>
      d
        ? { ...d, volumes: d.volumes.map((v) => (before.has(v.id) ? { ...v, user_volumes: [before.get(v.id)!] } : v)) }
        : d,
    );
    Promise.all(changed.map((v) => setVolumeFlags([v], before.get(v.id)!))).catch(async (e) => {
      setError(e instanceof Error ? e.message : String(e));
      await reload();
    });
  };

  /** The "Own all" button for a section, with its warning and its undo line. */
  const ownAllBar = (section: string) => {
    if (!follow || follow.wishlist) return null;
    const { volumes: todo, warning } = ownAllFor(section);
    const asking = ownAllAsk === section;
    const done = ownAllDone?.section === section ? ownAllDone : null;
    return (
      <View style={{ gap: Spacing.one }}>
        {todo.length && !asking ? (
          <View style={{ flexDirection: 'row' }}>
            <Button
              small
              kind="secondary"
              label={`Own all ${sectionName(section)} (${todo.length})`}
              onPress={() => (warning ? setOwnAllAsk(section) : ownAll(section))}
            />
          </View>
        ) : null}
        {asking && warning ? (
          <View style={{ gap: Spacing.one }}>
            <T size={12} secondary>
              {warning}
            </T>
            <View style={{ flexDirection: 'row', gap: Spacing.two, flexWrap: 'wrap' }}>
              <Button small label={`Own all ${todo.length}`} onPress={() => ownAll(section)} />
              <Button small kind="secondary" label="Cancel" onPress={() => setOwnAllAsk(null)} />
            </View>
          </View>
        ) : null}
        {done ? (
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.two }}>
            <T size={12} secondary>
              Marked {done.count} owned.
            </T>
            <Button small kind="secondary" label="Undo" onPress={undoOwnAll} />
          </View>
        ) : null}
      </View>
    );
  };

  return (
    <Screen>
      <Stack.Screen options={{ title: series.title_display }} />
      <SavedNote savedAt={savedAt} waiting={waiting} />
      <ErrorText error={error} />

      {/* Header */}
      <View style={{ flexDirection: 'row', gap: Spacing.three }}>
        <View
          style={{
            width: scale(130),
            aspectRatio: 2 / 3,
            borderRadius: 12,
            overflow: 'hidden',
            backgroundColor: series.cover_color ?? theme.backgroundElement,
          }}
        >
          <SeriesCover sources={seriesCoverSources(series, detail.volumes)} />
        </View>
        <View style={{ flex: 1, gap: 2 }}>
          <T display size={36}>
            {series.title_display}
          </T>
          {romaji ? (
            <T size={14} secondary>
              {romaji}
            </T>
          ) : null}
          <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: scale(6), marginTop: scale(6) }}>
            {series.status ? (
              <Pill
                color={STATUS_TONE[series.status] ?? theme.backgroundSelected}
                label={publicationStatus(series.status) ?? ''}
              />
            ) : null}
            {follow && !follow.wishlist && totals.missingCount > 0 ? (
              <Pill color={theme.missing} label={`${totals.missingCount} missing`} />
            ) : null}
          </View>
        </View>
      </View>

      {!follow ? (
        <Button
          label="Add to my library"
          busy={busy === 'add'}
          onPress={() => run('add', () => addToLibrary(series.id))}
        />
      ) : (
        <>
          {follow.wishlist ? (
            <Card>
              <T weight="600">★ On your wishlist</T>
              <T size={14} secondary>
                It isn&apos;t counted in My Manga, Missing volumes or your stats until you start collecting.
              </T>
              <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two }}>
                <Button
                  label="Start collecting"
                  busy={busy === 'start'}
                  onPress={() => run('start', () => startCollecting(series.id))}
                />
                {removeAsk !== 'unwish' ? (
                  <Button
                    label="★ Remove from wishlist"
                    kind="secondary"
                    busy={busy === 'unwish'}
                    onPress={() => askRemove('unwish')}
                  />
                ) : null}
              </View>
              {removeAsk === 'unwish' && removeWarning ? (
                <RemovalWarning
                  text={removeWarning}
                  confirmLabel="Remove from wishlist"
                  busy={busy === 'unwish'}
                  onConfirm={() => removeSeries('unwish')}
                  onCancel={() => setRemoveAsk(null)}
                />
              ) : null}
            </Card>
          ) : null}
          {/* Status */}
          <Card>
            <Label>Status</Label>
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
                onPress={() => run('alerts', () => updateFollow(series.id, { alerts_enabled: !follow.alerts_enabled, alerts_chosen: true }))}
              />
              <T size={12} secondary style={{ flexShrink: 1 }}>
                Email when a new English volume is announced or comes out.
              </T>
            </View>
          </Card>

          {!follow.wishlist ? (
            <ReadingCard
              totals={totals}
              finished={shelfBadge(series.status, totals) === 'complete' && totals.allRead}
              units={grid
                .filter((g) => g.state !== 'upcoming' && g.state !== 'unknown')
                .map((g) => ({ id: g.id, number: g.number, read: g.read, owned: g.state === 'owned' }))}
              onFinished={(u) => flip(u.id, 'read')}
              onReadUpTo={readUpTo}
            />
          ) : null}
        </>
      )}

      {/* Physical collection */}
      <Card>
        <Label>Physical collection</Label>
        <>
          {follow ? (
            <T weight="600">{totalsLine(totals)}</T>
          ) : (
            <T size={13} secondary>
              Every English volume found for this series. Add it to your library to mark what you own.
            </T>
          )}
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.two, flexWrap: 'wrap' }}>
            <T size={12} secondary style={{ flexShrink: 1 }}>
              {busy === 'sync'
                ? 'Refreshing…'
                : series.volumes_sync_note
                  ? series.volumes_sync_note
                  : series.volumes_synced_at
                    ? `Last refreshed ${formatDate(series.volumes_synced_at.slice(0, 10))}`
                    : 'Not refreshed yet'}
            </T>
            <Button small kind="secondary" label="Refresh volumes" onPress={() => sync(false)} busy={busy === 'sync'} />
            <Button small kind="secondary" label="Report a problem" onPress={report} />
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
          {series.anilist_id === null && admin ? (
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
                {follow
                  ? 'Tap a cover to add it to or remove it from your collection (upcoming ones toggle Preordered). Press and hold to see it larger, or to report a wrong cover.'
                  : 'Press and hold a cover to see it larger, or to report a wrong cover.'}
              </T>
              {ownAllBar(grid[0]?.edition ?? 'standard')}
              <VolumeGrid
                volumes={grid}
                onPressCover={(v) => (follow ? flip(v.id, v.state === 'upcoming' ? 'preordered' : 'owned') : undefined)}
                onToggleRead={(v) => (follow ? flip(v.id, 'read') : undefined)}
                onFixCover={(v, reasons) => setFixing(fixTarget(v, reasons))}
              />
              {editionGrids.map(({ edition, volumes, exact, apart, shared }) => (
                <View key={edition} style={{ gap: Spacing.two }}>
                  <T weight="600" style={{ marginTop: Spacing.two }}>
                    {EDITION_TITLE[edition] ?? editionLabel(edition) ?? 'Other editions'}
                  </T>
                  <T size={13} secondary>
                    {apart
                      ? `Numbered their own way: these books run to vol. ${apart.reach}, and the single volumes stop at vol. ${apart.lastSingle}. They're tracked as a set of their own, so owning one doesn't mark the single volumes.`
                      : !exact
                        ? "Which volumes are inside these books isn't known exactly, so owning one doesn't mark the single volumes."
                        : edition === 'special'
                          ? 'One-off printings, like anniversary editions. Owning one counts that volume as owned.'
                          : 'Owning one counts the volumes inside it as owned.'}
                  </T>
                  {ownAllBar(edition)}
                  {shared.map((s) => (
                    <T key={s.number} size={13} color={theme.gap}>
                      Vol. {s.number} is split between {s.books}: own both to count it as owned.
                    </T>
                  ))}
                  <VolumeGrid
                    volumes={volumes}
                    onPressCover={(v) =>
                      follow ? flip(v.id, v.state === 'upcoming' ? 'preordered' : 'owned') : undefined
                    }
                    onToggleRead={(v) => (follow ? flip(v.id, 'read') : undefined)}
                    onFixCover={(v, reasons) => setFixing(fixTarget(v, reasons))}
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

      {follow ? (
        <>
          {removeAsk === 'remove' && removeWarning ? (
            <RemovalWarning
              text={removeWarning}
              confirmLabel={follow.wishlist ? 'Remove from wishlist' : 'Remove from library'}
              busy={busy === 'remove'}
              onConfirm={() => removeSeries('remove')}
              onCancel={() => setRemoveAsk(null)}
            />
          ) : (
            <Button
              kind="danger"
              label={follow.wishlist ? 'Remove from my wishlist' : 'Remove from my library'}
              busy={busy === 'remove'}
              onPress={() => askRemove('remove')}
            />
          )}
        </>
      ) : null}
      <CoverFix key={fixing?.volumeId ?? 'closed'} target={fixing} onClose={() => setFixing(null)} />
    </Screen>
  );
}

const STATUS_TONE: Record<string, string> = {
  FINISHED: Colors.dark.complete,
  RELEASING: Colors.dark.caughtUp,
  HIATUS: Colors.dark.hiatus,
};

function Pill({ color, label }: { color: string; label: string }) {
  return (
    <View
      style={{ backgroundColor: color, borderRadius: 999, paddingHorizontal: scale(10), paddingVertical: scale(2) }}
    >
      <T size={12} weight="700" color="#fff">
        {label}
      </T>
    </View>
  );
}
