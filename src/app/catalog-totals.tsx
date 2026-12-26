// Catalog totals: how much the shared catalogue holds right now and what is still missing or
// wrong. Admins only (the More tab shows the link to them; the server refuses anyone else).

import { Link, useFocusEffect } from 'expo-router';
import { useCallback, useState } from 'react';
import { ActivityIndicator, Pressable, View } from 'react-native';

import { Button, Card, ErrorText, Label, Screen, T } from '@/components/ui';
import { scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { loadCatalogTotals, type CatalogTotals } from '@/lib/data';
import { countText, percentText } from '@/lib/stats';

function Total({ value, label }: { value: number; label: string }) {
  return (
    <Card style={{ flexGrow: 1, flexBasis: 140, alignItems: 'center' }}>
      <T display size={44}>
        {countText(value)}
      </T>
      <T size={13} secondary>
        {label}
      </T>
    </Card>
  );
}

/** One count with what it means; a sub-row (a part of the count above) is indented. */
function CountRow({ count, title, detail, sub }: { count: number; title: string; detail?: string; sub?: boolean }) {
  const theme = useTheme();
  return (
    <View
      style={{
        flexDirection: 'row',
        alignItems: 'flex-start',
        gap: scale(Spacing.three),
        paddingLeft: sub ? scale(Spacing.three) : 0,
      }}
    >
      <View style={{ flex: 1 }}>
        <T size={sub ? 14 : 16} weight={sub ? '500' : '600'} secondary={sub}>
          {title}
        </T>
        {detail ? (
          <T size={13} secondary>
            {detail}
          </T>
        ) : null}
      </View>
      <T
        size={sub ? 14 : 18}
        weight={sub ? '500' : '700'}
        color={sub ? theme.textSecondary : count ? theme.gold : theme.complete}
        style={{ fontVariant: ['tabular-nums'] }}
      >
        {countText(count)}
      </T>
    </View>
  );
}

function CatalogCounts({ t }: { t: CatalogTotals }) {
  const theme = useTheme();
  const covered = t.books ? (t.books_with_cover / t.books) * 100 : 0;
  return (
    <>
      <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: scale(Spacing.two) }}>
        <Total value={t.series} label="Series" />
        <Total value={t.books} label="Books" />
      </View>
      <Card>
        <Label>Books with a saved cover</Label>
        <View style={{ flexDirection: 'row', alignItems: 'baseline', gap: scale(Spacing.two) }}>
          <T display size={44} color={theme.complete}>
            {percentText(t.books_with_cover, t.books)}
          </T>
          <T size={14} secondary style={{ flexShrink: 1 }}>
            {countText(t.books_with_cover)} of {countText(t.books)}
          </T>
        </View>
        <View
          style={{
            height: scale(10),
            borderRadius: scale(5),
            overflow: 'hidden',
            backgroundColor: theme.backgroundSelected,
          }}
        >
          <View style={{ width: `${covered}%`, height: '100%', backgroundColor: theme.complete }} />
        </View>
      </Card>
      <Card style={{ gap: scale(Spacing.three) }}>
        <Label>Missing</Label>
        <CountRow
          count={t.series_to_add}
          title="Printed series not added yet"
          detail="On MangaUpdates' list as printed in English. Some may be listed twice under different names."
        />
        <CountRow count={t.series_no_books} title="Series with no books listed" />
        <CountRow
          count={t.books_no_isbn}
          title="Books with no ISBN"
          detail="The volume number is known, but no printed book has been matched to it."
        />
        <View style={{ gap: scale(Spacing.one) }}>
          <CountRow count={t.books_no_cover} title="Books with no saved cover" />
          <CountRow sub count={t.books_no_cover - t.books_no_cover_with_isbn} title="Waiting for an ISBN first" />
          <CountRow sub count={t.books_no_cover_with_isbn} title="Has an ISBN, no cover saved" />
        </View>
        <CountRow
          count={t.series_no_cover}
          title="Series with no picture at all"
          detail="No picture of its own and no book cover to show instead."
        />
      </Card>
      <Card style={{ gap: scale(Spacing.three) }}>
        <Label>Needs fixing</Label>
        <View style={{ gap: scale(Spacing.one) }}>
          <CountRow
            count={t.series_flagged}
            title="Series flagged in Needs attention"
            detail="A series can have more than one of these:"
          />
          <CountRow sub count={t.flagged_books_missing} title="Books missing" />
          <CountRow sub count={t.flagged_covers_missing} title="Cover not found" />
          <CountRow sub count={t.flagged_contents_unknown} title="Contents of a collected book unknown" />
          <CountRow sub count={t.flagged_odd_isbn} title="ISBN from a different publisher" />
          <Link href="/attention" asChild>
            <Pressable accessibilityRole="button" style={{ paddingVertical: scale(Spacing.one) }}>
              <T size={14} weight="600" color={theme.accent}>
                Open Needs attention
              </T>
            </Pressable>
          </Link>
        </View>
        <CountRow
          count={t.possible_duplicates}
          title="Possible duplicates"
          detail="Pairs of series that list the same book. Shown at the end of Needs attention."
        />
      </Card>
      <T size={13} secondary>
        These overlap, so they don&apos;t add up to one total: a book with no ISBN usually has no cover either, and its
        series is often flagged too.
      </T>
    </>
  );
}

export default function CatalogTotalsPage() {
  const [totals, setTotals] = useState<CatalogTotals | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  const reload = useCallback(async () => {
    setBusy(true);
    try {
      setTotals(await loadCatalogTotals());
      setError(null);
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e));
    } finally {
      setBusy(false);
    }
  }, []);

  useFocusEffect(
    useCallback(() => {
      void reload();
    }, [reload]),
  );

  return (
    <Screen>
      <ErrorText error={error} />
      {!totals && !error ? <ActivityIndicator /> : null}
      {totals ? <CatalogCounts t={totals} /> : null}
      {totals || error ? (
        <View style={{ gap: scale(Spacing.two) }}>
          <Button label="Count again" kind="secondary" busy={busy} onPress={() => void reload()} />
          {totals ? (
            <T size={13} secondary style={{ textAlign: 'center' }}>
              Counted{' '}
              {new Date(totals.counted_at).toLocaleString(undefined, { dateStyle: 'medium', timeStyle: 'short' })}
            </T>
          ) : null}
        </View>
      ) : null}
    </Screen>
  );
}
