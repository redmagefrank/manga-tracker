import { needsPerson, sharedBookList } from '@shared/health.ts';
import { compareTitles } from '@/lib/collection';
import { Link, useFocusEffect } from 'expo-router';
import { useCallback, useState, type ReactNode } from 'react';
import { ActivityIndicator, FlatList, Pressable, View } from 'react-native';

import { Bar, Card, Chip, CountCard, ErrorText, Label, Pill, Screen, T } from '@/components/ui';
import { MaxContentWidth, scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { ExternalLink } from '@/components/external-link';
import {
  isAdmin,
  loadCatalogAttention,
  loadPossibleDuplicates,
  loadUnmatchedEnglish,
  type AttentionSeries,
  type PossibleDuplicate,
  type UnmatchedEnglish,
} from '@/lib/data';
import { useLibrary } from '@/lib/use-library';

/** One series: its title, how complete it is, and what the check couldn't fix. */
function SeriesRow({ s, inLibrary }: { s: AttentionSeries; inLibrary: boolean }) {
  const theme = useTheme();
  const person = needsPerson(s);
  return (
    <Link href={{ pathname: '/series/[id]', params: { id: s.id } }} asChild>
      <Pressable style={({ pressed }) => ({ opacity: pressed ? 0.75 : 1 })}>
        <Card>
          <T size={17} weight="700">
            {s.title_display}
          </T>
          {person || !inLibrary ? (
            <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: scale(6) }}>
              {person ? (
                <Pill label={`Needs a person · tried ${s.health_misses} times`} color={theme.gold} dark />
              ) : null}
              {inLibrary ? null : <Pill label="Not in your library" color={theme.backgroundSelected} />}
            </View>
          ) : null}
          {s.completeness != null ? (
            <View style={{ flexDirection: 'row', alignItems: 'center', gap: scale(10) }}>
              <View style={{ flex: 1 }}>
                <Bar pct={s.completeness} color={theme.caughtUp} height={6} />
              </View>
              <T size={13} secondary>
                {s.completeness}% complete
              </T>
            </View>
          ) : null}
          <View style={{ gap: Spacing.one }}>
            {(s.health_problems ?? []).map((p) => (
              <View key={p} style={{ flexDirection: 'row', gap: scale(8) }}>
                <T size={14} color={theme.missing}>
                  •
                </T>
                <T size={14} style={{ flex: 1 }}>
                  {p}
                </T>
              </View>
            ))}
          </View>
        </Card>
      </Pressable>
    </Link>
  );
}

/** The start of a further list on the page: its heading and what it holds. */
function ListIntro({ title, count, children }: { title: string; count: number; children: ReactNode }) {
  return (
    <View style={{ gap: scale(6), marginTop: scale(Spacing.three) }}>
      <Label>
        {title} ({count})
      </Label>
      <T size={13} secondary>
        {children}
      </T>
    </View>
  );
}

/**
 * Series the catalog sweep looked up again and still couldn't get right, with what is wrong
 * and how complete each is. Ones it has tried daily without luck are marked for a person and
 * listed first. Everything it could fix by itself isn't listed. Admins also see the whole
 * catalogue, series nobody follows included, to review; nobody is alerted about those.
 */
export default function Attention() {
  const theme = useTheme();
  const { library, error } = useLibrary();
  const [admin, setAdmin] = useState(false);
  const [catalog, setCatalog] = useState<AttentionSeries[] | null>(null);
  const [catalogError, setCatalogError] = useState<string | null>(null);
  const [scope, setScope] = useState<'all' | 'mine'>('all');
  const [duplicates, setDuplicates] = useState<PossibleDuplicate[]>([]);
  const [unmatched, setUnmatched] = useState<{ total: number; rows: UnmatchedEnglish[] }>({ total: 0, rows: [] });
  // Read again each time you come back to the page, so a series you just fixed is gone.
  const reload = useCallback(() => {
    void isAdmin().then((yes) => {
      setAdmin(yes);
      if (yes)
        loadCatalogAttention()
          .then((list) => {
            setCatalog(list);
            setCatalogError(null);
          })
          .catch((e) => setCatalogError(e instanceof Error ? e.message : String(e)));
      if (yes) void loadUnmatchedEnglish().then(setUnmatched);
      if (yes) void loadPossibleDuplicates().then(setDuplicates);
    });
  }, []);
  useFocusEffect(reload);

  const mine = (library ?? []).map((e) => e.series).filter((s) => s.health_problems?.length);
  const inLibrary = new Set((library ?? []).map((e) => e.series_id));
  // The library's copy is fresher (opening a series drops warnings that no longer apply).
  const fresh = new Map(mine.map((s) => [s.id, s]));
  const everyone = catalog
    ? catalog.filter((s) => !inLibrary.has(s.id) || fresh.has(s.id)).map((s) => fresh.get(s.id) ?? s)
    : null;
  const showAll = admin && scope === 'all';
  const loaded = showAll ? everyone : library ? mine : null;
  const rows = [...(loaded ?? [])].sort(
    (a, b) => Number(needsPerson(b)) - Number(needsPerson(a)) || compareTitles(a.title_display, b.title_display),
  );

  const gap = scale(Spacing.three);
  const header = (
    <View style={{ gap, marginBottom: gap }}>
      <ErrorText error={error ?? (showAll ? catalogError : null)} />
      {admin ? (
        <View style={{ flexDirection: 'row', gap: Spacing.two }}>
          <Chip
            label={`Whole catalogue${everyone ? ` (${everyone.length})` : ''}`}
            selected={scope === 'all'}
            onPress={() => setScope('all')}
          />
          <Chip
            label={`My series${library ? ` (${mine.length})` : ''}`}
            selected={scope === 'mine'}
            onPress={() => setScope('mine')}
          />
        </View>
      ) : null}
      {!loaded && !error ? <ActivityIndicator /> : null}
      {loaded ? (
        <CountCard
          label={showAll ? 'Whole catalogue' : 'My series'}
          count={rows.length}
          color={rows.length ? theme.gold : theme.complete}
          detail={`${rows.length === 1 ? 'series needs' : 'series need'} attention`}
        >
          <T size={13} secondary>
            {rows.length
              ? showAll
                ? 'Every series in the catalogue the catalog check couldn\u2019t get right, including ones nobody follows. Only you see this; nobody is alerted. It tries again daily, and after three misses marks a series for a person and checks it weekly.'
                : 'The catalog check looked these up again and still found something wrong. It tries again daily, and after three misses marks a series for a person and checks it weekly, since book catalogues sometimes catch up later.'
              : 'The catalog check found every series in good shape.'}
          </T>
        </CountCard>
      ) : null}
    </View>
  );
  const footer = (
    <View style={{ gap }}>
      {showAll && duplicates.length ? (
        <>
          <ListIntro title="Possible duplicates" count={duplicates.length}>
            These pairs of series list the same books (ISBNs). One book belongs to one series, so either a series is in
            the catalogue twice under different names, or one took the other&apos;s books. Only the shared books are
            named here; each series can have more.
          </ListIntro>
          {duplicates.map((d) => (
            <Card key={`${d.series_a}-${d.series_b}`}>
              <T size={13} secondary>
                {d.shared === 1 ? 'The same ISBN is saved in both' : `The same ${d.shared} ISBNs are saved in both`}
              </T>
              {[
                { id: d.series_a, title: d.title_a, books: d.books_a },
                { id: d.series_b, title: d.title_b, books: d.books_b },
              ].map(({ id, title, books }) => (
                <Link key={id} href={{ pathname: '/series/[id]', params: { id } }} asChild>
                  <Pressable>
                    <T weight="600" color={theme.accent}>
                      {title}
                    </T>
                    {books?.length ? <T size={14}>{sharedBookList(books)}</T> : null}
                  </Pressable>
                </Link>
              ))}
            </Card>
          ))}
        </>
      ) : null}
      {showAll && unmatched.total ? (
        <>
          <ListIntro title="Printed in English, no AniList entry" count={unmatched.total}>
            MangaUpdates lists these as printed in English, but no AniList entry fit for sure. The catalog job adds each
            one from MangaUpdates and looks up its books by name; check it isn&apos;t a series already listed under
            another name.
            {unmatched.total > unmatched.rows.length ? ` The first ${unmatched.rows.length} are shown.` : ''}
          </ListIntro>
          {unmatched.rows.map((u) => {
            const body = (
              <Card>
                <T size={17} weight="700">
                  {u.title}
                </T>
                <T size={13} secondary>
                  {[u.type, u.year, u.add_note ?? 'not added yet'].filter(Boolean).join(' · ')}
                </T>
                <ExternalLink href={`https://www.mangaupdates.com/series/${u.mu_id.toString(36)}`}>
                  <T size={13} color={theme.accent}>
                    Open on MangaUpdates
                  </T>
                </ExternalLink>
              </Card>
            );
            return u.series_id ? (
              <Link key={u.mu_id} href={{ pathname: '/series/[id]', params: { id: u.series_id } }} asChild>
                <Pressable>{body}</Pressable>
              </Link>
            ) : (
              <View key={u.mu_id}>{body}</View>
            );
          })}
        </>
      ) : null}
    </View>
  );

  // A list that draws rows as you reach them: the whole catalogue can have hundreds.
  return (
    <Screen scroll={false} padded={false}>
      <FlatList
        data={rows}
        keyExtractor={(s) => s.id}
        renderItem={({ item }) => <SeriesRow s={item} inLibrary={!showAll || inLibrary.has(item.id)} />}
        ItemSeparatorComponent={RowGap}
        ListHeaderComponent={header}
        ListFooterComponent={footer}
        contentContainerStyle={{ width: '100%', maxWidth: MaxContentWidth, alignSelf: 'center', padding: gap }}
      />
    </Screen>
  );
}

function RowGap() {
  return <View style={{ height: scale(Spacing.three) }} />;
}
