import { needsPerson } from '@shared/health.ts';
import { compareTitles } from '@/lib/collection';
import { Link } from 'expo-router';
import { ActivityIndicator, Pressable, View } from 'react-native';

import { Card, ErrorText, Screen, T } from '@/components/ui';
import { Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { useLibrary } from '@/lib/use-library';

/**
 * Series the catalog sweep looked up again and still couldn't get right, with what is wrong
 * and how complete each is. Ones it has tried daily without luck are marked for a person and
 * listed first. Everything it could fix by itself isn't listed.
 */
export default function Attention() {
  const theme = useTheme();
  const { library, error } = useLibrary();
  const rows = (library ?? [])
    .filter((e) => e.series.health_problems?.length)
    .sort(
      (a, b) =>
        Number(needsPerson(b.series)) - Number(needsPerson(a.series)) ||
        compareTitles(a.series.title_display, b.series.title_display),
    );

  return (
    <Screen>
      <ErrorText error={error} />
      {!library && !error ? <ActivityIndicator /> : null}
      {library ? (
        <T secondary>
          {rows.length
            ? 'The catalog check looked these up again and still found something wrong. It tries again daily, and after three misses marks a series for a person and checks it weekly, since book catalogues sometimes catch up later.'
            : 'Nothing needs attention. The catalog check found every series in good shape.'}
        </T>
      ) : null}
      {rows.map((e) => (
        <Link key={e.series_id} href={{ pathname: '/series/[id]', params: { id: e.series_id } }} asChild>
          <Pressable>
            <Card>
              <T weight="600">{e.series.title_display}</T>
              {e.series.completeness != null || needsPerson(e.series) ? (
                <T size={13} secondary>
                  {[
                    e.series.completeness != null ? `${e.series.completeness}% complete` : null,
                    needsPerson(e.series) ? `needs a person (tried ${e.series.health_misses} times)` : null,
                  ]
                    .filter(Boolean)
                    .join(' · ')}
                </T>
              ) : null}
              <View style={{ gap: Spacing.one }}>
                {(e.series.health_problems ?? []).map((p) => (
                  <T key={p} size={14} color={theme.gap}>
                    {p}
                  </T>
                ))}
              </View>
            </Card>
          </Pressable>
        </Link>
      ))}
    </Screen>
  );
}
