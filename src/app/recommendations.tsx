import { Image } from 'expo-image';
import { router } from 'expo-router';
import { useEffect, useState } from 'react';
import { ActivityIndicator, View } from 'react-native';

import { Button, Card, ErrorText, Screen, T } from '@/components/ui';
import { scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { displayTitle, recommendationsFor } from '@/lib/anilist';
import { addSeriesFromAniList, loadLibrary } from '@/lib/data';
import { becauseLine, recommend, topGenres, type Recommendation } from '@/lib/recommend';
import { loadSettings } from '@/lib/settings';

/** Series AniList readers recommend for the ones you collect, that are out in English. */
export default function Recommendations() {
  const theme = useTheme();
  const [recs, setRecs] = useState<Recommendation[] | null>(null);
  const [genres, setGenres] = useState<string[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [adding, setAdding] = useState<number | null>(null);

  useEffect(() => {
    let cancelled = false;
    (async () => {
      try {
        const [library, settings] = await Promise.all([loadLibrary(), loadSettings()]);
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
        setRecs(
          recommend(sources, new Set(titleOf.keys()), {
            hideAdult: settings.hide_adult,
            ownedTitles: library
              .flatMap((e) => [e.series.title_display, e.series.title_english, e.series.title_romaji])
              .filter((t): t is string => Boolean(t)),
          }),
        );
      } catch (e) {
        if (!cancelled) setError(e instanceof Error ? e.message : String(e));
      }
    })();
    return () => {
      cancelled = true;
    };
  }, []);

  const add = async (r: Recommendation) => {
    setAdding(r.media.id);
    try {
      const { seriesId } = await addSeriesFromAniList(r.media);
      router.push({ pathname: '/series/[id]', params: { id: seriesId } });
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e));
    } finally {
      setAdding(null);
    }
  };

  return (
    <Screen>
      <ErrorText error={error} />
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
          <T weight="600">Your top genres</T>
          <T size={14} secondary>
            {genres.join(' · ')}
          </T>
        </Card>
      ) : null}
      {recs && !recs.length ? (
        <T secondary>No recommendations yet. Add a few series you collect and check back.</T>
      ) : null}
      {recs?.map((r) => (
        <Card key={r.media.id} style={{ flexDirection: 'row', gap: Spacing.three }}>
          <View
            style={{
              width: scale(80),
              aspectRatio: 2 / 3,
              borderRadius: 6,
              overflow: 'hidden',
              backgroundColor: r.media.coverImage.color ?? theme.backgroundSelected,
            }}
          >
            {r.media.coverImage.large ? (
              <Image source={{ uri: r.media.coverImage.large }} style={{ flex: 1 }} contentFit="cover" />
            ) : null}
          </View>
          <View style={{ flex: 1, gap: Spacing.one }}>
            <T weight="600">{displayTitle(r.media)}</T>
            {r.media.genres?.length ? (
              <T size={13} secondary>
                {r.media.genres.slice(0, 3).join(' · ')}
              </T>
            ) : null}
            <T size={13}>{becauseLine(r.because)}</T>
            <View style={{ alignSelf: 'flex-start', marginTop: Spacing.one }}>
              <Button small label="Add to my library" busy={adding === r.media.id} onPress={() => add(r)} />
            </View>
          </View>
        </Card>
      ))}
    </Screen>
  );
}
