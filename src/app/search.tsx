import { Image } from 'expo-image';
import { router } from 'expo-router';
import { useEffect, useState } from 'react';
import { ActivityIndicator, Pressable, View } from 'react-native';

import { Button, Card, ErrorText, Field, Screen, T } from '@/components/ui';
import { Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { searchManga, type AniListManga } from '@/lib/anilist';
import { addSeriesFromAniList, libraryMatches } from '@/lib/data';
import { useLibrary } from '@/lib/use-library';

const FORMAT_LABEL: Record<string, string> = { MANGA: 'Manga', NOVEL: 'Light novel', ONE_SHOT: 'One-shot' };
const COUNTRY_LABEL: Record<string, string> = { JP: 'Japan', KR: 'Korea', CN: 'China', TW: 'Taiwan' };

export default function Search() {
  const theme = useTheme();
  const { library } = useLibrary();
  const [query, setQuery] = useState('');
  const [results, setResults] = useState<AniListManga[] | null>(null);
  const [loading, setLoading] = useState(false);
  const [adding, setAdding] = useState<number | null>(null);
  const [error, setError] = useState<string | null>(null);

  // Debounced search as the person types.
  useEffect(() => {
    const q = query.trim();
    if (q.length < 2) return;
    let cancelled = false;
    const timer = setTimeout(async () => {
      setLoading(true);
      try {
        const found = await searchManga(q);
        if (!cancelled) {
          setResults(found);
          setError(null);
        }
      } catch (e) {
        if (!cancelled) setError(e instanceof Error ? e.message : String(e));
      } finally {
        if (!cancelled) setLoading(false);
      }
    }, 400);
    return () => {
      cancelled = true;
      clearTimeout(timer);
    };
  }, [query]);

  // Results for an earlier, longer query are hidden once the box is cleared.
  const shown = query.trim().length < 2 ? null : results;

  async function add(m: AniListManga) {
    setAdding(m.id);
    setError(null);
    try {
      const result = await addSeriesFromAniList(m);
      router.replace({ pathname: '/series/[id]', params: { id: result.seriesId } });
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e));
    } finally {
      setAdding(null);
    }
  }

  return (
    <Screen>
      <Field
        autoFocus
        placeholder="Search in English, romaji or Japanese"
        value={query}
        onChangeText={setQuery}
        autoCorrect={false}
      />
      <T size={13} secondary>Series data from AniList. Each result shows every name it is known by.</T>
      <ErrorText error={error} />
      {loading ? <ActivityIndicator /> : null}
      {shown && shown.length === 0 && !loading ? <T secondary>No matches.</T> : null}

      {shown?.map((m) => {
        const inLibrary = library ? libraryMatches(library, m) : undefined;
        const names = [m.title.english, m.title.romaji, m.title.native].filter(Boolean) as string[];
        const [main, ...others] = [...new Set(names)];
        const meta = [
          FORMAT_LABEL[m.format ?? ''] ?? m.format,
          COUNTRY_LABEL[m.countryOfOrigin ?? ''] ?? m.countryOfOrigin,
          m.startDate?.year,
          m.volumes ? `${m.volumes} vols (JP)` : null,
          m.status === 'RELEASING' ? 'Ongoing' : m.status === 'FINISHED' ? 'Finished' : m.status?.toLowerCase(),
        ].filter(Boolean);

        return (
          <Card key={m.id} style={{ flexDirection: 'row', gap: Spacing.three }}>
            <View style={{ width: 64, aspectRatio: 2 / 3, borderRadius: 6, overflow: 'hidden', backgroundColor: m.coverImage.color ?? theme.backgroundSelected }}>
              {m.coverImage.large ? <Image source={m.coverImage.large} style={{ flex: 1 }} contentFit="cover" /> : null}
            </View>
            <View style={{ flex: 1, gap: 2 }}>
              <T weight="600">{main}</T>
              {others.map((n) => (
                <T key={n} size={13} secondary>{n}</T>
              ))}
              <T size={12} secondary>{meta.join(' · ')}</T>
              <View style={{ flexDirection: 'row', marginTop: Spacing.two }}>
                {inLibrary ? (
                  <Pressable onPress={() => router.replace({ pathname: '/series/[id]', params: { id: inLibrary.series_id } })}>
                    <T size={14} weight="600" color={theme.owned}>In your library · open</T>
                  </Pressable>
                ) : (
                  <Button label="Add" small onPress={() => add(m)} busy={adding === m.id} disabled={adding !== null} />
                )}
              </View>
            </View>
          </Card>
        );
      })}
    </Screen>
  );
}
