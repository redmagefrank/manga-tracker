// Scan a book's barcode to see whether you own it, or to mark a stack of books owned.

import { router, useFocusEffect, useIsFocused } from 'expo-router';
import { lazy, Suspense, useCallback, useRef, useState } from 'react';
import { ActivityIndicator, Pressable, ScrollView, Vibration, View } from 'react-native';

import { toVolumeInputs } from '@/components/series-card';
import { SeriesCover } from '@/components/series-cover';
import { Button, Card, Chip, ErrorText, Field, Pill, Screen, T } from '@/components/ui';
import { MaxContentWidth, scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { seriesTotals, todayIso, totalsLine } from '@/lib/collection';
import { volumeCoverSources } from '@/lib/covers';
import {
  addToLibrary,
  findBookByIsbn,
  loadSeries,
  setVolumeFlags,
  userVolume,
  type ScanMatch,
  type SeriesDetail,
  type UserVolume,
  type Volume,
} from '@/lib/data';
import { newlySeen, readBarcode, scanAnswer, scanLabel, typedIsbn, type ScanAnswer } from '@/lib/scan';
import { canScan } from '@/lib/scanner';

const ScannerCamera = lazy(() => import('@/components/scanner-camera'));

type Mode = 'check' | 'own';

type Entry = {
  isbn: string;
  state: 'looking' | 'found' | 'unknown' | 'failed';
  match: ScanMatch | null;
  /** Books marked owned from this scan, each with its marks from before (for Undo). */
  marked: Record<string, UserVolume>;
  /** The book being saved. */
  saving: string | null;
  error: string | null;
};

const NOT_AN_ISBN =
  "That's a store barcode, not the book's ISBN. Look for the one starting with 978 (on older manga it can be inside the front cover), or type the ISBN.";

const message = (e: unknown) => (e instanceof Error ? e.message : String(e));

/** The series with one book's marks changed. */
const withMarks = (detail: SeriesDetail, volumeId: string, marks: UserVolume): SeriesDetail => ({
  ...detail,
  volumes: detail.volumes.map((v) => (v.id === volumeId ? { ...v, user_volumes: [marks] } : v)),
});

export default function Scan() {
  const theme = useTheme();
  const focused = useIsFocused();
  const camera = canScan();
  const [mode, setMode] = useState<Mode>('check');
  const [entries, setEntries] = useState<Entry[]>([]);
  const [hint, setHint] = useState<string | null>(null);
  const [typing, setTyping] = useState(!camera);
  const [typed, setTyped] = useState('');
  const lastSeen = useRef<{ code: string; at: number } | null>(null);
  const opened = useRef<string | null>(null);

  const patch = (isbn: string, change: Partial<Entry> | ((e: Entry) => Partial<Entry>)) =>
    setEntries((list) =>
      list.map((e) => (e.isbn === isbn ? { ...e, ...(typeof change === 'function' ? change(e) : change) } : e)),
    );
  /** Updates a series on every scanned book of it, so an omnibus and its singles stay in step. */
  const patchSeries = useCallback(
    (seriesId: string, change: (d: SeriesDetail) => SeriesDetail) =>
      setEntries((list) =>
        list.map((e) =>
          e.match?.detail.series.id === seriesId ? { ...e, match: { ...e.match, detail: change(e.match.detail) } } : e,
        ),
      ),
    [],
  );

  // Back from a series page, where its marks may have changed.
  useFocusEffect(
    useCallback(() => {
      const id = opened.current;
      opened.current = null;
      if (id)
        loadSeries(id)
          .then((d) => patchSeries(id, () => d))
          .catch(() => undefined);
    }, [patchSeries]),
  );

  /** Marks a book owned, first adding its series to the library when it isn't there. */
  const own = async (isbn: string, detail: SeriesDetail, volume: Volume) => {
    const before = userVolume(volume);
    const seriesId = detail.series.id;
    patch(isbn, { saving: volume.id, error: null });
    try {
      if (!detail.follow || detail.follow.wishlist) {
        await addToLibrary(seriesId);
        const now = await loadSeries(seriesId);
        patchSeries(seriesId, () => now);
      }
      await setVolumeFlags([volume], { owned: true });
      patchSeries(seriesId, (d) =>
        withMarks(d, volume.id, { ...before, owned: true, wishlist: false, preordered: false }),
      );
      patch(isbn, (e) => ({ saving: null, marked: { ...e.marked, [volume.id]: before } }));
    } catch (e) {
      patch(isbn, { saving: null, error: `Not saved: ${message(e)}` });
    }
  };

  const undo = async (isbn: string, detail: SeriesDetail, volume: Volume, before: UserVolume) => {
    patch(isbn, { saving: volume.id, error: null });
    try {
      await setVolumeFlags([volume], before);
      patchSeries(detail.series.id, (d) => withMarks(d, volume.id, before));
      patch(isbn, (e) => ({
        saving: null,
        marked: Object.fromEntries(Object.entries(e.marked).filter(([id]) => id !== volume.id)),
      }));
    } catch (e) {
      patch(isbn, { saving: null, error: `Not undone: ${message(e)}` });
    }
  };

  const lookUp = async (isbn: string) => {
    setHint(null);
    // The newest scan goes on top; one scanned before moves up and is looked up afresh.
    setEntries((list) => {
      const known = list.find((e) => e.isbn === isbn);
      const entry: Entry = { isbn, state: 'looking', match: null, marked: known?.marked ?? {}, saving: null, error: null };
      return [entry, ...list.filter((e) => e !== known)];
    });
    try {
      const match = await findBookByIsbn(isbn);
      patch(isbn, { state: match ? 'found' : 'unknown', match });
      // Marked right away only when there's nothing to ask: one book, of a series you collect.
      if (mode !== 'own' || !match || match.volumeIds.length !== 1) return;
      const { detail } = match;
      const volume = detail.volumes.find((v) => v.id === match.volumeIds[0])!;
      if (detail.follow && !detail.follow.wishlist && !userVolume(volume).owned) await own(isbn, detail, volume);
    } catch {
      patch(isbn, { state: 'failed' });
    }
  };

  const onCode = (code: string) => {
    const read = readBarcode(code);
    if (!read) return;
    const now = Date.now();
    const isNew = newlySeen(lastSeen.current, code, now);
    lastSeen.current = { code, at: now };
    if (!isNew) return;
    if (read === 'store') {
      setHint(NOT_AN_ISBN);
      return;
    }
    Vibration.vibrate(40);
    void lookUp(read.isbn);
  };

  const submit = () => {
    const isbn = typedIsbn(typed);
    if (!isbn) {
      setHint("That isn't a full ISBN. It has 13 digits starting with 978 (or 10 on older books), and one may be off.");
      return;
    }
    setTyped('');
    void lookUp(isbn);
  };

  const markedCount = entries.reduce((n, e) => n + Object.keys(e.marked).length, 0);
  const width = {
    width: '100%',
    maxWidth: Math.min(MaxContentWidth, scale(800)),
    alignSelf: 'center',
    paddingHorizontal: scale(Spacing.three),
  } as const;

  return (
    <Screen scroll={false} padded={false}>
      {/* Stays put while the scanned books scroll under it. */}
      <View style={{ ...width, gap: scale(12), paddingVertical: scale(12) }}>
        <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: scale(Spacing.two) }}>
          <Chip label="Do I own it?" selected={mode === 'check'} onPress={() => setMode('check')} />
          <Chip label="Mark as owned" selected={mode === 'own'} onPress={() => setMode('own')} />
        </View>
        {camera ? (
          <View
            style={{
              height: scale(210),
              borderRadius: scale(16),
              overflow: 'hidden',
              backgroundColor: theme.backgroundElement,
            }}
          >
            {/* Off while another page is on top: only one camera can run at a time. */}
            {focused ? (
              <Suspense fallback={<ActivityIndicator style={{ flex: 1 }} />}>
                <ScannerCamera onCode={onCode} />
              </Suspense>
            ) : null}
          </View>
        ) : null}
        {typing ? (
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: scale(Spacing.two) }}>
            <View style={{ flex: 1 }}>
              <Field
                placeholder="ISBN, such as 9781421580364"
                accessibilityLabel="ISBN"
                value={typed}
                onChangeText={setTyped}
                onSubmitEditing={submit}
                keyboardType="numbers-and-punctuation"
                returnKeyType="search"
                autoCorrect={false}
              />
            </View>
            <Button label="Look up" disabled={!typed.trim()} onPress={submit} />
          </View>
        ) : (
          <Pressable accessibilityRole="button" hitSlop={8} onPress={() => setTyping(true)}>
            <T size={14} weight="600" color={theme.accent}>
              Type the ISBN instead
            </T>
          </Pressable>
        )}
        {hint ? (
          <T size={13} color={theme.gold}>
            {hint}
          </T>
        ) : null}
      </View>

      <ScrollView
        style={{ flex: 1 }}
        keyboardShouldPersistTaps="handled"
        contentContainerStyle={{ ...width, gap: scale(12), paddingBottom: scale(Spacing.four) }}
      >
        {markedCount ? (
          <T size={13} secondary>
            {markedCount} {markedCount === 1 ? 'book' : 'books'} marked owned just now
          </T>
        ) : null}
        {entries.length ? null : (
          <T size={14} secondary>
            {camera
              ? mode === 'check'
                ? "Point the camera at the barcode on the back of a book. You'll see whether you own it, and nothing is changed."
                : "Scan one book after another. Each is marked owned as you go, and you're asked first if its series isn't in your library."
              : "Type the number under a book's barcode to see whether you own it. Scanning with the camera comes with the next app install on Android."}
          </T>
        )}
        {entries.map((e) => (
          <EntryCard
            key={e.isbn}
            entry={e}
            onRetry={() => void lookUp(e.isbn)}
            onOpen={(id) => {
              opened.current = id;
              router.push({ pathname: '/series/[id]', params: { id } });
            }}
            onOwn={(d, v) => void own(e.isbn, d, v)}
            onUndo={(d, v, before) => void undo(e.isbn, d, v, before)}
          />
        ))}
      </ScrollView>
    </Screen>
  );
}

function EntryCard({
  entry,
  onRetry,
  onOpen,
  onOwn,
  onUndo,
}: {
  entry: Entry;
  onRetry: () => void;
  onOpen: (seriesId: string) => void;
  onOwn: (detail: SeriesDetail, volume: Volume) => void;
  onUndo: (detail: SeriesDetail, volume: Volume, before: UserVolume) => void;
}) {
  const { isbn, state, match, marked, saving, error } = entry;
  if (state === 'looking') {
    return (
      <Card style={{ flexDirection: 'row', alignItems: 'center', gap: scale(12) }}>
        <ActivityIndicator />
        <T size={14} secondary>
          Looking up {isbn}…
        </T>
      </Card>
    );
  }
  if (state === 'failed') {
    return (
      <Card>
        <T weight="600">Couldn&apos;t look it up</T>
        <T size={13} secondary>
          Check your connection and try again. ISBN {isbn}
        </T>
        <View style={{ flexDirection: 'row' }}>
          <Button small kind="secondary" label="Try again" onPress={onRetry} />
        </View>
      </Card>
    );
  }
  if (!match) {
    return (
      <Card>
        <T weight="600">Not in the catalog yet</T>
        <T size={13} secondary>
          No manga here has ISBN {isbn}. It may still be listed without its ISBN, so try searching by title.
        </T>
        <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: scale(Spacing.two) }}>
          <Button small kind="secondary" label="Search by title" onPress={() => router.push('/search')} />
          <Button
            small
            kind="secondary"
            label="Report it"
            onPress={() =>
              router.push({
                pathname: '/report-bug',
                params: { message: `This book's ISBN isn't recognized: ${isbn}\nTitle and volume: ` },
              })
            }
          />
        </View>
      </Card>
    );
  }

  const { detail, volumeIds, otherPrinting } = match;
  const { series, follow } = detail;
  const today = todayIso();
  const inputs = toVolumeInputs(detail);
  const books = volumeIds.flatMap((id) => {
    const i = detail.volumes.findIndex((v) => v.id === id);
    return i < 0 ? [] : [{ volume: detail.volumes[i], input: inputs[i], answer: scanAnswer(inputs, inputs[i], today) }];
  });
  const collecting = Boolean(follow && !follow.wishlist);
  return (
    <Card style={{ gap: scale(12) }}>
      {books.length > 1 ? (
        <T size={13} secondary>
          This ISBN is listed {books.length} times. Mark each one that this book is.
        </T>
      ) : null}
      {books.map(({ volume, input, answer }) => (
        <View key={volume.id} style={{ flexDirection: 'row', gap: scale(14) }}>
          <Pressable
            accessibilityRole="link"
            accessibilityLabel={`Open ${series.title_display}`}
            onPress={() => onOpen(series.id)}
            style={{ width: scale(64), aspectRatio: 2 / 3, borderRadius: scale(8), overflow: 'hidden' }}
          >
            <Cover volume={volume} color={series.cover_color} />
          </Pressable>
          <View style={{ flex: 1, gap: scale(4) }}>
            <Pressable accessibilityRole="link" onPress={() => onOpen(series.id)}>
              <T size={16} weight="700" numberOfLines={2}>
                {series.title_display}
              </T>
              <T size={13} secondary>
                {scanLabel(input)}
              </T>
            </Pressable>
            <Answer answer={answer} />
            {otherPrinting ? (
              <T size={12} secondary>
                This is another printing of the book the app lists.
              </T>
            ) : null}
            <View style={{ flexDirection: 'row', alignItems: 'center', gap: scale(Spacing.two), marginTop: scale(4) }}>
              {marked[volume.id] && answer.own === 'yes' ? (
                <>
                  <T size={13} secondary>
                    Marked owned.
                  </T>
                  <Button
                    small
                    kind="secondary"
                    label="Undo"
                    busy={saving === volume.id}
                    onPress={() => onUndo(detail, volume, marked[volume.id])}
                  />
                </>
              ) : answer.own !== 'yes' ? (
                <Button
                  small
                  kind="secondary"
                  label={collecting ? 'Mark as owned' : 'Add series and mark owned'}
                  busy={saving === volume.id}
                  onPress={() => onOwn(detail, volume)}
                />
              ) : null}
            </View>
          </View>
        </View>
      ))}
      <T size={12} secondary>
        {collecting
          ? totalsLine(seriesTotals(inputs, today))
          : follow
            ? 'This series is on your wishlist.'
            : "This series isn't in your library."}
      </T>
      <ErrorText error={error} />
    </Card>
  );
}

function Answer({ answer }: { answer: ScanAnswer }) {
  const theme = useTheme();
  const color = { yes: theme.owned, inside: theme.caughtUp, part: theme.gold, no: theme.missing }[answer.own];
  return (
    <View style={{ gap: scale(3) }}>
      <Pill label={answer.title} color={color} dark={answer.own !== 'no'} />
      {answer.detail ? (
        <T size={13} secondary>
          {answer.detail}
        </T>
      ) : null}
    </View>
  );
}

function Cover({ volume, color }: { volume: Volume; color: string | null }) {
  const theme = useTheme();
  return (
    <View style={{ flex: 1, backgroundColor: color ?? theme.backgroundSelected }}>
      <SeriesCover
        sources={volumeCoverSources(volume)}
        fallback={
          <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center', backgroundColor: 'rgba(0,0,0,0.45)' }}>
            <T display size={30} color="#fff">
              {volume.number}
            </T>
          </View>
        }
      />
    </View>
  );
}
