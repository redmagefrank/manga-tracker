// The release calendar: every English manga book coming out, month by month, with the ones from
// your library and wishlist marked.

import { router, useFocusEffect } from 'expo-router';
import { memo, useCallback, useMemo, useState } from 'react';
import { ActivityIndicator, FlatList, Platform, Pressable, View } from 'react-native';

import { SeriesCover } from '@/components/series-cover';
import { Card, Chip, ErrorText, Field, Label, Pill, Screen, T } from '@/components/ui';
import { MaxContentWidth, scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import {
  bookLabel,
  calendarBooks,
  calendarPages,
  comparePages,
  dayGroups,
  firstPage,
  matchesFilter,
  monthWeeks,
  pageOf,
  searchBooks,
  type CalendarFilter,
} from '@/lib/calendar';
import { todayIso } from '@/lib/collection';
import { volumeCoverSources } from '@/lib/covers';
import { loadReleases, type ReleaseBook } from '@/lib/data';
import { monthName } from '@/lib/stats';

const FILTERS: { key: CalendarFilter; label: string; none: string }[] = [
  { key: 'all', label: 'All books', none: 'No books' },
  { key: 'library', label: 'My library', none: 'Nothing from your library' },
  { key: 'wishlist', label: 'Wishlist', none: 'Nothing from your wishlist' },
  { key: 'first', label: 'First volumes', none: 'No first volumes' },
];

const WEEKDAYS = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
const pageName = (page: string) => (page.length === 4 ? `${page}, no month yet` : monthName(page));
const bookCount = (n: number) => `${n} ${n === 1 ? 'book' : 'books'}`;

type Item = { kind: 'heading'; key: string; title: string; out: boolean; count: number } | { kind: 'book'; key: string; book: ReleaseBook };

const BookRow = memo(function BookRow({ book }: { book: ReleaseBook }) {
  const theme = useTheme();
  const label = bookLabel(book);
  return (
    <Pressable
      accessibilityRole="link"
      onPress={() => router.push({ pathname: '/series/[id]', params: { id: book.seriesId } })}
      style={({ pressed }) => ({
        flexDirection: 'row',
        alignItems: 'center',
        gap: scale(14),
        paddingVertical: scale(6),
        opacity: pressed ? 0.75 : 1,
      })}
    >
      <View
        style={{
          width: scale(52),
          aspectRatio: 2 / 3,
          borderRadius: scale(8),
          overflow: 'hidden',
          backgroundColor: book.color ?? theme.backgroundSelected,
        }}
      >
        <SeriesCover
          sources={volumeCoverSources(book.volume)}
          fallback={
            <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center', backgroundColor: 'rgba(0,0,0,0.45)' }}>
              <T display size={28} color="#fff">
                {book.number}
              </T>
            </View>
          }
        />
      </View>
      <View style={{ flex: 1, gap: scale(3) }}>
        <T size={16} weight="700" numberOfLines={2}>
          {book.title}
        </T>
        <T size={13} secondary>
          {label}
        </T>
        {book.follow || book.owned || book.preordered ? (
          <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: scale(6), marginTop: scale(2) }}>
            {book.follow === 'library' ? <Pill label="In your library" color={theme.accent} /> : null}
            {book.follow === 'wishlist' ? <Pill label="Wishlist" color={theme.gold} dark /> : null}
            {book.owned ? (
              <Pill label="Owned" color={theme.owned} dark />
            ) : book.preordered ? (
              <Pill label="Preordered" color={theme.caughtUp} dark />
            ) : null}
          </View>
        ) : null}
      </View>
      <T size={20} secondary>
        ›
      </T>
    </Pressable>
  );
});

function Arrow({ to, char, onPress }: { to: string | undefined; char: string; onPress: (page: string) => void }) {
  const theme = useTheme();
  return (
    <Pressable
      accessibilityRole="button"
      accessibilityLabel={to ? `Go to ${pageName(to)}` : undefined}
      accessibilityElementsHidden={!to}
      disabled={!to}
      onPress={() => to && onPress(to)}
      style={({ pressed }) => ({
        width: scale(44),
        height: scale(44),
        borderRadius: 999,
        alignItems: 'center',
        justifyContent: 'center',
        backgroundColor: theme.backgroundSelected,
        opacity: to ? (pressed ? 0.7 : 1) : 0.3,
      })}
    >
      <T size={24}>{char}</T>
    </Pressable>
  );
}

/** The month as a grid: how many books come out each day, with a dot on days that have yours. */
function MonthGrid({
  month,
  books,
  today,
  day,
  onDay,
}: {
  month: string;
  books: ReleaseBook[];
  today: string;
  day: string | null;
  onDay: (day: string) => void;
}) {
  const theme = useTheme();
  const byDay = new Map<string, ReleaseBook[]>();
  for (const b of books) if (!b.approximate) byDay.set(b.date, [...(byDay.get(b.date) ?? []), b]);
  return (
    <View style={{ gap: scale(4) }}>
      <View style={{ flexDirection: 'row', gap: scale(4) }}>
        {WEEKDAYS.map((d, i) => (
          <T key={i} size={12} secondary style={{ flex: 1, textAlign: 'center' }}>
            {d}
          </T>
        ))}
      </View>
      {monthWeeks(month).map((week, i) => (
        <View key={i} style={{ flexDirection: 'row', gap: scale(4) }}>
          {week.map((date, j) => {
            if (!date) return <View key={j} style={{ flex: 1 }} />;
            const mine = byDay.get(date) ?? [];
            const library = mine.some((b) => b.follow === 'library');
            const wishlist = mine.some((b) => b.follow === 'wishlist');
            const selected = date === day;
            return (
              <Pressable
                key={j}
                disabled={!mine.length}
                accessibilityRole="button"
                accessibilityState={{ selected }}
                accessibilityLabel={`${monthName(month).split(' ')[0]} ${Number(date.slice(8))}, ${bookCount(mine.length)}${library ? ', some from your library' : ''}${wishlist ? ', some from your wishlist' : ''}`}
                onPress={() => onDay(date)}
                style={({ pressed }) => ({
                  flex: 1,
                  height: scale(50),
                  borderRadius: scale(10),
                  alignItems: 'center',
                  justifyContent: 'center',
                  backgroundColor: mine.length ? theme.backgroundSelected : 'transparent',
                  borderWidth: 1.5,
                  borderColor: selected ? theme.accent : date === today ? theme.textSecondary : 'transparent',
                  opacity: pressed ? 0.7 : 1,
                })}
              >
                <T size={12} secondary>
                  {Number(date.slice(8))}
                </T>
                {mine.length ? (
                  <T size={15} weight="700">
                    {mine.length}
                  </T>
                ) : null}
                {/* In opposite corners, clear of the day's number on a narrow phone. */}
                {library ? (
                  <View style={{ position: 'absolute', top: scale(4), right: scale(4) }}>
                    <Dot color={theme.accent} />
                  </View>
                ) : null}
                {wishlist ? (
                  <View style={{ position: 'absolute', top: scale(4), left: scale(4) }}>
                    <Dot color={theme.gold} />
                  </View>
                ) : null}
              </Pressable>
            );
          })}
        </View>
      ))}
    </View>
  );
}

function Dot({ color }: { color: string }) {
  return <View style={{ width: scale(7), height: scale(7), borderRadius: 999, backgroundColor: color }} />;
}

export default function ReleaseCalendar() {
  const theme = useTheme();
  const [today, setToday] = useState(todayIso);
  const [loaded, setLoaded] = useState<ReleaseBook[] | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [filter, setFilter] = useState<CalendarFilter>('all');
  const [query, setQuery] = useState('');
  const [picked, setPicked] = useState<string | null>(null);
  const [day, setDay] = useState<string | null>(null);

  // Again on coming back from a series page, where it may have been added or preordered.
  useFocusEffect(
    useCallback(() => {
      let left = false;
      const now = todayIso();
      loadReleases(now)
        .then((list) => {
          if (left) return;
          setToday(now);
          setLoaded(calendarBooks(list, now));
          setError(null);
        })
        .catch((e) => {
          if (!left) setError(e instanceof Error ? e.message : String(e));
        });
      return () => {
        left = true;
      };
    }, []),
  );

  const books = useMemo(() => (loaded ?? []).filter((b) => matchesFilter(b, filter)), [loaded, filter]);
  const pages = useMemo(() => calendarPages(loaded ?? [], today), [loaded, today]);
  const page = picked ?? firstPage(loaded ?? [], today);
  const at = pages.indexOf(page);
  const searching = Boolean(query.trim());
  const onPage = useMemo(() => books.filter((b) => pageOf(b) === page), [books, page]);
  // The next page with a book for this filter, to jump to from an empty one.
  const nextWith = books.map(pageOf).find((p) => comparePages(p, page) > 0);

  const items = useMemo(() => {
    const shown = searching ? searchBooks(books, query) : day ? onPage.filter((b) => !b.approximate && b.date === day) : onPage;
    return dayGroups(shown, today, monthName).flatMap((g): Item[] => [
      {
        kind: 'heading',
        key: g.key,
        // Search runs over every month, so the year is shown there too.
        title: searching && g.key.length === 10 ? `${g.title}, ${g.key.slice(0, 4)}` : g.title,
        out: g.out,
        count: g.books.length,
      },
      ...g.books.map((book): Item => ({ kind: 'book', key: book.id, book })),
    ]);
  }, [books, onPage, day, query, searching, today]);

  const go = (p: string) => {
    setPicked(p);
    setDay(null);
  };
  const { none } = FILTERS.find((f) => f.key === filter)!;

  return (
    <Screen scroll={false} padded={false}>
      <FlatList
        data={loaded ? items : []}
        keyExtractor={(i) => i.key}
        renderItem={({ item }) =>
          item.kind === 'book' ? (
            <BookRow book={item.book} />
          ) : (
            <View
              style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.two, marginTop: scale(18), marginBottom: scale(4) }}
            >
              <Label color={item.out ? undefined : theme.text} style={{ flex: 1 }}>
                {item.title}
              </Label>
              <T size={12} secondary>
                {item.out ? 'already out · ' : ''}
                {bookCount(item.count)}
              </T>
            </View>
          )
        }
        initialNumToRender={12}
        windowSize={7}
        removeClippedSubviews={Platform.OS === 'android'}
        keyboardShouldPersistTaps="handled"
        contentContainerStyle={{
          width: '100%',
          maxWidth: Math.min(MaxContentWidth, scale(800)),
          alignSelf: 'center',
          padding: scale(Spacing.three),
        }}
        ListHeaderComponent={
          <View style={{ gap: scale(Spacing.three) }}>
            <ErrorText error={error} />
            {!loaded && !error ? <ActivityIndicator /> : null}
            {loaded ? (
              <>
                <Field placeholder="Search every month by title" value={query} onChangeText={setQuery} />
                <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: scale(Spacing.two) }}>
                  {FILTERS.map((f) => (
                    <Chip
                      key={f.key}
                      label={f.label}
                      selected={filter === f.key}
                      onPress={() => {
                        setFilter(f.key);
                        setDay(null);
                      }}
                    />
                  ))}
                </View>
                {searching ? null : (
                  <Card>
                    <View style={{ flexDirection: 'row', alignItems: 'center' }}>
                      <Arrow to={pages[at - 1]} char="‹" onPress={go} />
                      <View style={{ flex: 1, alignItems: 'center' }}>
                        <T display size={28}>
                          {pageName(page)}
                        </T>
                        <T size={13} secondary>
                          {bookCount(onPage.length)}
                        </T>
                      </View>
                      <Arrow to={pages[at + 1]} char="›" onPress={go} />
                    </View>
                    {page.length === 7 ? (
                      <>
                        <MonthGrid
                          month={page}
                          books={onPage}
                          today={today}
                          day={day}
                          onDay={(d) => setDay((was) => (was === d ? null : d))}
                        />
                        <View style={{ flexDirection: 'row', flexWrap: 'wrap', alignItems: 'center', columnGap: scale(14) }}>
                          {(
                            [
                              [theme.accent, 'In your library'],
                              [theme.gold, 'On your wishlist'],
                            ] as const
                          ).map(([color, text]) => (
                            <View key={text} style={{ flexDirection: 'row', alignItems: 'center', gap: scale(6) }}>
                              <Dot color={color} />
                              <T size={12} secondary>
                                {text}
                              </T>
                            </View>
                          ))}
                        </View>
                      </>
                    ) : null}
                  </Card>
                )}
                {day && !searching ? (
                  <Pressable accessibilityRole="button" hitSlop={8} onPress={() => setDay(null)}>
                    <T size={14} weight="600" color={theme.accent}>
                      Show all of {pageName(page)}
                    </T>
                  </Pressable>
                ) : null}
                {searching && !items.length ? <T secondary>No upcoming books match that.</T> : null}
                {!searching && !onPage.length ? (
                  <View style={{ gap: scale(Spacing.two) }}>
                    <T secondary>
                      {none} in {pageName(page)}.
                    </T>
                    {nextWith ? (
                      <Pressable accessibilityRole="button" hitSlop={8} onPress={() => go(nextWith)}>
                        <T size={14} weight="600" color={theme.accent}>
                          Next: {pageName(nextWith)} ›
                        </T>
                      </Pressable>
                    ) : null}
                  </View>
                ) : null}
              </>
            ) : null}
          </View>
        }
      />
    </Screen>
  );
}
