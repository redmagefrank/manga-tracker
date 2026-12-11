import { Image } from 'expo-image';
import { router, Stack, useFocusEffect, useLocalSearchParams } from 'expo-router';
import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { ActivityIndicator, Linking, Switch, View } from 'react-native';

import { Button, Card, Chip, ErrorText, Field, Screen, T } from '@/components/ui';
import { GridLegend, VolumeGrid, type GridVolume } from '@/components/volume-grid';
import { Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { classifyVolumes, formatDate, parseVolumeRange, seriesTotals, shortDate, todayIso, totalsLine } from '@/lib/collection';
import {
  addVolumes,
  loadSeries,
  markChaptersRead,
  READ_SOURCES,
  READING_STATUSES,
  removeFromLibrary,
  setVolumeFlags,
  updateFollow,
  updateVolume,
  userVolume,
  type ReadingStatus,
  type SeriesDetail,
  type UserVolume,
} from '@/lib/data';
import { googleBooksKey, needsVolumeSync, syncEnglishVolumes } from '@/lib/volumes';

const STATUS_LABEL: Record<ReadingStatus, string> = {
  reading: 'Reading',
  caught_up: 'Caught up',
  planning: 'Plan to read',
  paused: 'Paused',
  completed: 'Completed',
  dropped: 'Dropped',
};

const DATE_RE = /^\d{4}-\d{2}-\d{2}$/;

export default function SeriesScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const theme = useTheme();
  const [detail, setDetail] = useState<SeriesDetail | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [selected, setSelected] = useState<Set<string>>(new Set());
  const [busy, setBusy] = useState<string | null>(null);
  const [syncMessage, setSyncMessage] = useState<string | null>(null);
  const autoSynced = useRef(false);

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
        const r = await syncEnglishVolumes(detail.series);
        setSyncMessage(
          r.found === 0
            ? null
            : r.added || r.updated
              ? `Volume list updated: ${r.added} added, ${r.updated} changed.`
              : 'Volume list is up to date.',
        );
        await reload();
      } catch (e) {
        setSyncMessage(e instanceof Error ? e.message : String(e));
      } finally {
        setBusy(null);
      }
    },
    [detail, reload],
  );

  // Fill in the English volume list the first time a collected series is opened,
  // and refresh it when it is more than a week old.
  useEffect(() => {
    if (!detail?.follow?.collects_physical || autoSynced.current) return;
    if (!needsVolumeSync(detail.series)) return;
    autoSynced.current = true;
    const t = setTimeout(() => sync(true), 0);
    return () => clearTimeout(t);
  }, [detail, sync]);

  const today = todayIso();
  const follow = detail?.follow ?? null;
  const currentChapter = follow?.current_chapter ?? 0;

  const grid: GridVolume[] = useMemo(() => {
    if (!detail) return [];
    const byKey = new Map(detail.volumes.map((v) => [`${v.number}|${v.edition}`, v]));
    return classifyVolumes(
      detail.volumes.map((v) => ({ number: v.number, edition: v.edition, releaseDate: v.release_date, ...userVolume(v) })),
      today,
    ).map((cv) => {
      const v = byKey.get(`${cv.number}|${cv.edition}`)!;
      return {
        id: v.id,
        number: cv.number,
        edition: cv.edition ?? 'standard',
        state: cv.state,
        read: cv.read,
        wishlist: Boolean(cv.wishlist),
        preordered: Boolean(cv.preordered),
        chaptersRead: v.last_chapter !== null && currentChapter >= v.last_chapter,
        dateLabel: cv.state === 'upcoming' && v.release_date ? shortDate(v.release_date, v.date_approximate) : null,
      };
    });
  }, [detail, today, currentChapter]);

  if (!detail) {
    return (
      <Screen>
        <ErrorText error={error} />
        {!error ? <ActivityIndicator /> : null}
      </Screen>
    );
  }

  const { series } = detail;
  const totals = seriesTotals(
    detail.volumes.map((v) => ({ number: v.number, edition: v.edition, releaseDate: v.release_date, ...userVolume(v) })),
    today,
  );
  const otherNames = detail.titles.filter((t) => t !== series.title_display);
  const selectedVolumes = detail.volumes.filter((v) => selected.has(v.id));
  const single = selectedVolumes.length === 1 ? selectedVolumes[0] : null;

  // Chapters read online that no known volume collects yet.
  const lastCollected = detail.volumes.reduce((max, v) => (v.last_chapter !== null && v.last_chapter > max ? v.last_chapter : max), 0);
  const aheadOfPrint = lastCollected > 0 && currentChapter > lastCollected;

  const toggle = (volumeId: string) =>
    setSelected((prev) => {
      const next = new Set(prev);
      if (next.has(volumeId)) next.delete(volumeId);
      else next.add(volumeId);
      return next;
    });

  const flag = (patch: Partial<UserVolume>, label: string) =>
    run(label, async () => {
      await setVolumeFlags(selectedVolumes, patch);
      setSelected(new Set());
    });

  return (
    <Screen>
      <Stack.Screen options={{ title: series.title_display }} />
      <ErrorText error={error} />

      {/* Header */}
      <View style={{ flexDirection: 'row', gap: Spacing.three }}>
        <View style={{ width: 110, aspectRatio: 2 / 3, borderRadius: 8, overflow: 'hidden', backgroundColor: series.cover_color ?? theme.backgroundElement }}>
          {series.cover_url ? <Image source={series.cover_url} style={{ flex: 1 }} contentFit="cover" /> : null}
        </View>
        <View style={{ flex: 1, gap: 2 }}>
          <T size={20} weight="700">{series.title_display}</T>
          {otherNames.slice(0, 4).map((n) => (
            <T key={n} size={13} secondary>{n}</T>
          ))}
          {series.status ? <T size={12} secondary>{series.status === 'RELEASING' ? 'Ongoing' : series.status.toLowerCase()}</T> : null}
        </View>
      </View>

      {!follow ? (
        <Button label="Add to my library" onPress={() => router.push('/search')} />
      ) : (
        <>
          {/* Reading */}
          <Card>
            <T size={18} weight="700">Reading</T>
            <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two }}>
              {READING_STATUSES.map((s) => (
                <Chip key={s} label={STATUS_LABEL[s]} selected={follow.reading_status === s} onPress={() => run('status', () => updateFollow(series.id, { reading_status: s }))} />
              ))}
            </View>
            <ChapterCounter
              current={follow.current_chapter}
              busy={busy === 'chapter'}
              onSet={(n) => run('chapter', () => markChaptersRead(series.id, (follow.current_chapter ?? 0) + 1, n))}
            />
            {aheadOfPrint ? (
              <T size={13} secondary>
                Chapters {Math.floor(lastCollected) + 1} to {currentChapter} are read but not collected in a volume yet.
              </T>
            ) : null}

            <T size={13} secondary style={{ marginTop: Spacing.two }}>Where I read it</T>
            <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two }}>
              {READ_SOURCES.map((s) => (
                <Chip key={s} label={s} selected={follow.read_source === s} onPress={() => run('source', () => updateFollow(series.id, { read_source: follow.read_source === s ? null : s }))} />
              ))}
            </View>
            <ReadLink
              url={follow.read_url}
              onSave={(url) => run('link', () => updateFollow(series.id, { read_url: url || null }))}
            />
          </Card>

          {/* Physical collection */}
          <Card>
            <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' }}>
              <T size={18} weight="700">Physical collection</T>
              <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.two }}>
                <T size={13} secondary>I collect this</T>
                <Switch
                  value={follow.collects_physical}
                  onValueChange={(v) => run('physical', () => updateFollow(series.id, { collects_physical: v }))}
                />
              </View>
            </View>

            {follow.collects_physical ? (
              <>
                <T weight="600">{totalsLine(totals)}</T>
                {totals.gapCount > 0 ? (
                  <T size={13} color={theme.gap}>
                    {totals.gapCount} {totals.gapCount === 1 ? 'volume is' : 'volumes are'} missing below your highest owned volume.
                  </T>
                ) : null}
                <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.two, flexWrap: 'wrap' }}>
                  <T size={12} secondary style={{ flexShrink: 1 }}>
                    {busy === 'sync'
                      ? 'Looking up English volumes on Google Books…'
                      : !googleBooksKey
                        ? 'Add a Google Books API key to fill in volumes automatically (see README).'
                        : series.volumes_sync_note
                          ? series.volumes_sync_note
                          : series.volumes_synced_at
                            ? `English volumes from Google Books, checked ${formatDate(series.volumes_synced_at.slice(0, 10))}.`
                            : 'English volumes have not been looked up yet.'}
                  </T>
                  {googleBooksKey ? (
                    <Button small kind="secondary" label="Refresh volumes" onPress={() => sync(false)} busy={busy === 'sync'} />
                  ) : null}
                </View>
                {syncMessage && busy !== 'sync' ? <T size={12} secondary>{syncMessage}</T> : null}
                <GridLegend />
                {grid.length ? (
                  <>
                    <T size={13} secondary>Tap volumes to select them, then mark them below.</T>
                    <VolumeGrid volumes={grid} selected={selected} onToggle={toggle} />
                  </>
                ) : (
                  <T secondary>
                    {busy === 'sync' ? 'Loading volumes…' : 'No volumes yet. Refresh the list, or add volumes by hand below.'}
                  </T>
                )}

                {selectedVolumes.length > 0 ? (
                  <View style={{ gap: Spacing.two }}>
                    <T weight="600">
                      {selectedVolumes.length === 1 ? `Volume ${selectedVolumes[0].number}` : `${selectedVolumes.length} volumes selected`}
                    </T>
                    <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two }}>
                      <Button small label="Owned" onPress={() => flag({ owned: true }, 'owned')} busy={busy === 'owned'} />
                      <Button small kind="secondary" label="Not owned" onPress={() => flag({ owned: false }, 'unowned')} busy={busy === 'unowned'} />
                      <Button small label="Read" onPress={() => flag({ read: true }, 'read')} busy={busy === 'read'} />
                      <Button small kind="secondary" label="Unread" onPress={() => flag({ read: false }, 'unread')} busy={busy === 'unread'} />
                      <Button small kind="secondary" label="Wishlist" onPress={() => flag({ wishlist: true, preordered: false }, 'wish')} busy={busy === 'wish'} />
                      <Button small kind="secondary" label="Preordered" onPress={() => flag({ preordered: true, wishlist: false }, 'pre')} busy={busy === 'pre'} />
                      <Button small kind="secondary" label="Clear selection" onPress={() => setSelected(new Set())} />
                    </View>
                    {single ? (
                      <VolumeDetails
                        key={single.id}
                        releaseDate={single.release_date}
                        firstChapter={single.first_chapter}
                        lastChapter={single.last_chapter}
                        currentChapter={currentChapter}
                        busy={busy === 'vol'}
                        onSave={(patch) => run('vol', () => updateVolume(single.id, patch))}
                      />
                    ) : null}
                  </View>
                ) : null}

                <AddVolumes
                  suggested={totals.latestReleased ?? 0}
                  busy={busy === 'add'}
                  onAdd={(nums, date) => run('add', () => addVolumes(series.id, nums, date))}
                />
              </>
            ) : (
              <T secondary>Tracked by chapters only. Turn this on to track the volumes on your shelf.</T>
            )}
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
    </Screen>
  );
}

function ChapterCounter({ current, onSet, busy }: { current: number | null; onSet: (n: number) => void; busy: boolean }) {
  const [value, setValue] = useState('');
  const next = (current ?? 0) + 1;
  const typed = Number(value);
  return (
    <View style={{ gap: Spacing.two }}>
      <T size={16}>
        {current !== null ? `Read through chapter ${current}` : 'No chapters read yet'}
      </T>
      <View style={{ flexDirection: 'row', gap: Spacing.two, alignItems: 'flex-end', flexWrap: 'wrap' }}>
        <Button small label={`Read ch. ${next}`} onPress={() => onSet(next)} busy={busy} />
        <View style={{ width: 120 }}>
          <Field placeholder="Chapter" value={value} onChangeText={setValue} keyboardType="decimal-pad" />
        </View>
        <Button
          small
          kind="secondary"
          label="Set"
          disabled={!value || !Number.isFinite(typed) || typed <= 0}
          onPress={() => {
            onSet(typed);
            setValue('');
          }}
        />
      </View>
    </View>
  );
}

function ReadLink({ url, onSave }: { url: string | null; onSave: (url: string) => void }) {
  const [value, setValue] = useState(url ?? '');
  const dirty = value.trim() !== (url ?? '');
  return (
    <View style={{ gap: Spacing.two }}>
      <Field placeholder="Link to the series page (optional)" value={value} onChangeText={setValue} autoCapitalize="none" keyboardType="url" />
      <View style={{ flexDirection: 'row', gap: Spacing.two }}>
        {dirty ? <Button small label="Save link" onPress={() => onSave(value.trim())} /> : null}
        {url ? <Button small kind="secondary" label="Open" onPress={() => Linking.openURL(url)} /> : null}
      </View>
    </View>
  );
}

function VolumeDetails(props: {
  releaseDate: string | null;
  firstChapter: number | null;
  lastChapter: number | null;
  currentChapter: number;
  busy: boolean;
  onSave: (patch: { release_date: string | null; first_chapter: number | null; last_chapter: number | null }) => void;
}) {
  const [date, setDate] = useState(props.releaseDate ?? '');
  const [first, setFirst] = useState(props.firstChapter?.toString() ?? '');
  const [last, setLast] = useState(props.lastChapter?.toString() ?? '');
  const dateOk = date === '' || DATE_RE.test(date);
  const num = (s: string) => (s.trim() === '' ? null : Number(s));
  const allRead = props.lastChapter !== null && props.currentChapter >= props.lastChapter;

  return (
    <View style={{ gap: Spacing.two }}>
      <View style={{ flexDirection: 'row', gap: Spacing.two, flexWrap: 'wrap' }}>
        <View style={{ width: 150 }}>
          <Field label="Release date" placeholder="YYYY-MM-DD" value={date} onChangeText={setDate} />
        </View>
        <View style={{ width: 100 }}>
          <Field label="First chapter" value={first} onChangeText={setFirst} keyboardType="decimal-pad" />
        </View>
        <View style={{ width: 100 }}>
          <Field label="Last chapter" value={last} onChangeText={setLast} keyboardType="decimal-pad" />
        </View>
      </View>
      {props.firstChapter !== null && props.lastChapter !== null ? (
        <T size={13} secondary>
          Collects chapters {props.firstChapter} to {props.lastChapter}
          {allRead ? ', all read online' : ''}
        </T>
      ) : null}
      {!dateOk ? <ErrorText error="Use a date like 2027-03-03" /> : null}
      <View style={{ flexDirection: 'row' }}>
        <Button
          small
          label="Save volume details"
          busy={props.busy}
          disabled={!dateOk}
          onPress={() => props.onSave({ release_date: date || null, first_chapter: num(first), last_chapter: num(last) })}
        />
      </View>
    </View>
  );
}

function AddVolumes({ suggested, onAdd, busy }: { suggested: number; onAdd: (nums: number[], date: string | null) => void; busy: boolean }) {
  const [range, setRange] = useState('');
  const [date, setDate] = useState('');
  const [error, setError] = useState<string | null>(null);

  function submit() {
    try {
      if (date && !DATE_RE.test(date)) throw new Error('Use a date like 2027-03-03');
      const nums = parseVolumeRange(range);
      if (!nums.length) throw new Error('Enter volume numbers');
      setError(null);
      onAdd(nums, date || null);
      setRange('');
      setDate('');
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e));
    }
  }

  return (
    <View style={{ gap: Spacing.two, marginTop: Spacing.two }}>
      <T weight="600">Add or fix volumes by hand</T>
      <View style={{ flexDirection: 'row', gap: Spacing.two, flexWrap: 'wrap', alignItems: 'flex-end' }}>
        <View style={{ width: 150 }}>
          <Field label="Volumes" placeholder={suggested ? `${suggested + 1}` : '1-12'} value={range} onChangeText={setRange} />
        </View>
        <View style={{ width: 150 }}>
          <Field label="Release date (if upcoming)" placeholder="YYYY-MM-DD" value={date} onChangeText={setDate} />
        </View>
        <Button small label="Add" onPress={submit} busy={busy} disabled={!range.trim()} />
      </View>
      <T size={12} secondary>Ranges work: 1-12, or 1, 3, 5-7. Volumes with no date count as released.</T>
      <ErrorText error={error} />
    </View>
  );
}
