import { Image } from 'expo-image';
import { router } from 'expo-router';
import { useEffect, useState } from 'react';
import { ActivityIndicator, Pressable, View } from 'react-native';

import { FilterButton } from '@/components/filter-sheet';
import { Button, Card, Chip, ErrorText, Label, Screen, T } from '@/components/ui';
import { Colors, scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { displayTitle, recommendationsFor } from '@/lib/anilist';
import { matchesStatus, publicationStatus, STATUS_FILTERS, type StatusFilter } from '@/lib/collection';
import { addSeriesFromAniList, knownEnglishVolumes, loadLibrary, loadWishlist, removeFromLibrary } from '@/lib/data';
import { becauseLine, recommend, topGenres, type Recommendation } from '@/lib/recommend';
import { loadSettings } from '@/lib/settings';

const STATUS_COLOR: Record<string, string> = {
  FINISHED: Colors.dark.complete,
  RELEASING: Colors.dark.caughtUp,
  HIATUS: Colors.dark.hiatus,
};

/** "30 volumes · Finished", "18 volumes so far · Ongoing", "On hiatus". */
function SeriesFacts({ media, englishVolumes }: { media: Recommendation['media']; englishVolumes: number | null }) {
  const finished = media.status === 'FINISHED';
  const count = finished ? (media.volumes ?? englishVolumes) : englishVolumes;
  const volumes = count ? `${count} ${count === 1 ? 'volume' : 'volumes'}${finished ? '' : ' so far'}` : null;
  const status = publicationStatus(media.status);
  if (!volumes && !status) return null;
  return (
    <T size={13} weight="600">
      {volumes ? <T size={13}>{volumes}</T> : null}
      {volumes && status ? <T size={13}> · </T> : null}
      {status ? (
        <T size={13} weight="600" color={STATUS_COLOR[media.status ?? '']}>
          {status}
        </T>
      ) : null}
    </T>
  );
}

/** Series AniList readers recommend for the ones you collect, that are out in English. */
export default function Recommendations() {
  const theme = useTheme();
  const [recs, setRecs] = useState<Recommendation[] | null>(null);
  const [genres, setGenres] = useState<string[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [adding, setAdding] = useState<number | null>(null);
  // Series put on the wishlist from this page: taken off the list, with an Undo for the last one.
  const [wished, setWished] = useState<Set<number>>(new Set());
  const [lastWished, setLastWished] = useState<{ id: number; seriesId: string; title: string } | null>(null);
  const [english, setEnglish] = useState<Map<number, number>>(new Map());
  const [status, setStatus] = useState<StatusFilter>('any');
  // Genres picked: a recommendation shows if it has any of them.
  const [picked, setPicked] = useState<string[]>([]);
  const [sort, setSort] = useState<'best' | 'volumes' | 'title'>('best');
  const recGenres = [...new Set((recs ?? []).flatMap((r) => r.media.genres ?? []))].sort((a, b) => a.localeCompare(b));
  const volumesOf = (r: Recommendation) => r.media.volumes ?? english.get(r.media.id) ?? 0;
  const shown =
    recs
      ?.filter((r) => !wished.has(r.media.id))
      .filter((r) => matchesStatus(r.media.status, status))
      .filter((r) => !picked.length || picked.some((g) => (r.media.genres ?? []).includes(g)))
      .sort((a, b) =>
        sort === 'volumes'
          ? volumesOf(b) - volumesOf(a)
          : sort === 'title'
            ? displayTitle(a.media).localeCompare(displayTitle(b.media))
            : 0,
      ) ?? null;

  useEffect(() => {
    let cancelled = false;
    (async () => {
      try {
        const [library, wishlist, settings] = await Promise.all([loadLibrary(), loadWishlist(), loadSettings()]);
        const titleOf = new Map(
          library.filter((e) => e.series.anilist_id).map((e) => [e.series.anilist_id!, e.series.title_display]),
        );
        const media = await recommendationsFor([...titleOf.keys()]);
        const sources = media.map((m) => ({
          id: m.id,
          title: titleOf.get(m.id) ?? '',
          genres: m.genres ?? [],
          recommendations: m.recommendations.nodes.map((n) => ({ rating: n.rating, media: n.mediaRecommendation })),
        }));
        if (cancelled) return;
        setGenres(topGenres(sources));
        // Nothing already collected or already on the wishlist.
        const skip = new Set([...titleOf.keys(), ...wishlist.flatMap((e) => e.series.anilist_id ?? [])]);
        const list = recommend(sources, skip, {
          hideAdult: settings.hide_adult,
          ownedTitles: library
            .flatMap((e) => [e.series.title_display, e.series.title_english, e.series.title_romaji])
            .filter((t): t is string => Boolean(t)),
        });
        // English volume counts we already know, for ongoing series AniList has no count for.
        const known = await knownEnglishVolumes(list.map((r) => r.media.id)).catch(() => new Map<number, number>());
        if (cancelled) return;
        setEnglish(known);
        setRecs(list);
      } catch (e) {
        if (!cancelled) setError(e instanceof Error ? e.message : String(e));
      }
    })();
    return () => {
      cancelled = true;
    };
  }, []);

  const add = async (r: Recommendation, wishlist = false) => {
    setAdding(r.media.id);
    try {
      const { seriesId } = await addSeriesFromAniList(r.media, { wishlist });
      if (wishlist) {
        setWished((w) => new Set(w).add(r.media.id));
        setLastWished({ id: r.media.id, seriesId, title: displayTitle(r.media) });
      } else router.push({ pathname: '/series/[id]', params: { id: seriesId } });
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e));
    } finally {
      setAdding(null);
    }
  };

  const undoWishlist = async () => {
    if (!lastWished) return;
    const { id, seriesId } = lastWished;
    setLastWished(null);
    try {
      // Just starred, so nothing is marked on it yet: no warning needed (see removalWarning).
      await removeFromLibrary(seriesId);
      setWished((w) => {
        const next = new Set(w);
        next.delete(id);
        return next;
      });
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e));
    }
  };

  return (
    <Screen>
      <ErrorText error={error} />
      {lastWished ? (
        <Card style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.three }}>
          <T size={14} style={{ flex: 1 }}>
            ★ Added {lastWished.title} to your wishlist.
          </T>
          <Pressable onPress={() => void undoWishlist()} accessibilityRole="button" hitSlop={10}>
            <T size={14} weight="600" color={theme.accent}>
              Undo
            </T>
          </Pressable>
        </Card>
      ) : null}
      {!recs && !error ? (
        <View style={{ gap: Spacing.two, alignItems: 'center' }}>
          <ActivityIndicator />
          <T size={14} secondary>
            Looking at what readers of your series also like…
          </T>
        </View>
      ) : null}
      {genres.length ? (
        <Card>
          <Label>Your top genres</Label>
          <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two }}>
            {genres.map((g) => (
              <Chip key={g} label={g} />
            ))}
          </View>
        </Card>
      ) : null}
      {recs?.length ? (
        <FilterButton
          activeCount={Number(status !== 'any') + picked.length}
          summary={`Sorted by ${sort === 'best' ? 'best match' : sort === 'volumes' ? 'most volumes' : 'title (A to Z)'}`}
          onReset={() => {
            setStatus('any');
            setPicked([]);
            setSort('best');
          }}
          sections={[
            {
              title: 'Publication status',
              options: STATUS_FILTERS,
              selected: [status],
              onPress: (k) => setStatus(k as StatusFilter),
            },
            {
              title: 'Sort by',
              options: [
                { key: 'best', label: 'Best match' },
                { key: 'volumes', label: 'Most volumes' },
                { key: 'title', label: 'Title (A to Z)' },
              ],
              selected: [sort],
              onPress: (k) => setSort(k as 'best' | 'volumes' | 'title'),
            },
            {
              title: 'Genre',
              collapsible: true,
              options: recGenres.map((g) => ({ key: g, label: g })),
              selected: picked,
              onPress: (k) => setPicked((l) => (l.includes(k) ? l.filter((x) => x !== k) : [...l, k])),
            },
          ]}
        />
      ) : null}
      {recs && !recs.length ? (
        <T secondary>No recommendations yet. Add a few series you collect and check back.</T>
      ) : null}
      {recs?.length && shown && !shown.length ? <T secondary>None match these filters.</T> : null}
      {shown?.map((r) => (
        <Card key={r.media.id} style={{ flexDirection: 'row', gap: Spacing.three }}>
          <View
            style={{
              width: scale(92),
              aspectRatio: 2 / 3,
              alignSelf: 'flex-start',
              borderRadius: scale(10),
              overflow: 'hidden',
              backgroundColor: r.media.coverImage.color ?? theme.backgroundSelected,
            }}
          >
            {r.media.coverImage.large ? (
              <Image source={{ uri: r.media.coverImage.large }} style={{ flex: 1 }} contentFit="cover" />
            ) : null}
          </View>
          <View style={{ flex: 1, gap: Spacing.one }}>
            <T size={17} weight="700">
              {displayTitle(r.media)}
            </T>
            {r.media.genres?.length ? (
              <T size={13} secondary>
                {r.media.genres.slice(0, 3).join(' · ')}
              </T>
            ) : null}
            <SeriesFacts media={r.media} englishVolumes={english.get(r.media.id) ?? null} />
            <T size={13} secondary>
              {becauseLine(r.because)}
            </T>
            <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two, marginTop: Spacing.one }}>
              <Button small label="Add to my library" busy={adding === r.media.id} onPress={() => add(r)} />
              <Button small kind="secondary" label="☆ Wishlist" onPress={() => add(r, true)} />
            </View>
          </View>
        </Card>
      ))}
    </Screen>
  );
}
