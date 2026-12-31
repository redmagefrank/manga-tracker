// The "Coming up" row on My Manga: the next books of the series you collect, soonest first.

import { router } from 'expo-router';
import { useMemo } from 'react';
import { Pressable, ScrollView, View } from 'react-native';

import { SeriesCover } from '@/components/series-cover';
import { Label, T } from '@/components/ui';
import { scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { bookLabel, comingUp } from '@/lib/calendar';
import { shortDate, todayIso } from '@/lib/collection';
import { volumeCoverSources } from '@/lib/covers';
import { libraryReleases, type LibraryEntry } from '@/lib/data';

/** `pad` is the page's side padding, which the row scrolls through to the screen's edge. */
export function ComingUp({ library, pad }: { library: LibraryEntry[] | null; pad: number }) {
  const theme = useTheme();
  const today = todayIso();
  const books = useMemo(() => comingUp(libraryReleases(library ?? []), today), [library, today]);
  if (!books.length) return null;
  return (
    <View style={{ gap: scale(Spacing.two) }}>
      <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' }}>
        <Label>Coming up</Label>
        <Pressable accessibilityRole="link" hitSlop={12} onPress={() => router.push('/calendar')}>
          <T size={13} weight="600" color={theme.accent}>
            Release calendar ›
          </T>
        </Pressable>
      </View>
      <ScrollView
        horizontal
        showsHorizontalScrollIndicator={false}
        style={{ marginHorizontal: -pad }}
        contentContainerStyle={{ gap: scale(10), paddingHorizontal: pad }}
      >
        {books.map((b) => (
          <Pressable
            key={b.id}
            accessibilityRole="link"
            onPress={() => router.push({ pathname: '/series/[id]', params: { id: b.seriesId } })}
            style={({ pressed }) => ({
              width: scale(212),
              flexDirection: 'row',
              alignItems: 'center',
              gap: scale(10),
              padding: scale(8),
              borderRadius: scale(12),
              backgroundColor: theme.backgroundElement,
              borderWidth: 1,
              borderColor: 'rgba(255,255,255,0.06)',
              opacity: pressed ? 0.75 : 1,
            })}
          >
            <View
              style={{
                width: scale(46),
                aspectRatio: 2 / 3,
                borderRadius: scale(6),
                overflow: 'hidden',
                backgroundColor: b.color ?? theme.backgroundSelected,
              }}
            >
              <SeriesCover
                sources={volumeCoverSources(b.volume)}
                fallback={
                  <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center', backgroundColor: 'rgba(0,0,0,0.45)' }}>
                    <T display size={24} color="#fff">
                      {b.number}
                    </T>
                  </View>
                }
              />
            </View>
            <View style={{ flex: 1 }}>
              <T size={14} weight="700" numberOfLines={1}>
                {b.title}
              </T>
              <T size={12} secondary numberOfLines={1}>
                {bookLabel(b)}
              </T>
              <T size={12} weight="600" color={theme.gold} numberOfLines={1}>
                {b.date === today && !b.approximate ? 'Out today' : shortDate(b.date, b.approximate)}
              </T>
              {b.preordered ? (
                <T size={11} weight="600" color={theme.caughtUp}>
                  Preordered
                </T>
              ) : null}
            </View>
          </Pressable>
        ))}
      </ScrollView>
    </View>
  );
}
