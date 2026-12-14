import { compareTitles } from '@/lib/collection';
import { Link } from 'expo-router';
import { ActivityIndicator, Pressable, View } from 'react-native';

import { Card, ErrorText, Screen, T } from '@/components/ui';
import { Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { useLibrary } from '@/lib/use-library';

/**
 * Series the weekly health check looked up again and still couldn't get right, with what is
 * wrong. Everything it could fix by itself isn't listed.
 */
export default function Attention() {
  const theme = useTheme();
  const { library, error } = useLibrary();
  const rows = (library ?? [])
    .filter((e) => e.series.health_problems?.length)
    .sort((a, b) => compareTitles(a.series.title_display, b.series.title_display));

  return (
    <Screen>
      <ErrorText error={error} />
      {!library && !error ? <ActivityIndicator /> : null}
      {library ? (
        <T secondary>
          {rows.length
            ? 'The weekly check looked these up again and still found something wrong. Book catalogues sometimes catch up later, so they are checked again each week.'
            : 'Nothing needs attention. The weekly check found every series in good shape.'}
        </T>
      ) : null}
      {rows.map((e) => (
        <Link key={e.series_id} href={{ pathname: '/series/[id]', params: { id: e.series_id } }} asChild>
          <Pressable>
            <Card>
              <T weight="600">{e.series.title_display}</T>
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
