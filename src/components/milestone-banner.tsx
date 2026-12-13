import AsyncStorage from '@react-native-async-storage/async-storage';
import { router } from 'expo-router';
import { useEffect, useMemo, useState } from 'react';
import { Pressable, View } from 'react-native';

import { T } from '@/components/ui';
import { Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import type { LibraryEntry } from '@/lib/data';
import { libraryStats } from '@/lib/library-stats';
import { levels, milestones, newlyEarned, tierGoal } from '@/lib/milestones';

const KEY = 'milestones-seen';

/**
 * A one-time banner on My Manga when a milestone tier is earned. The tiers already shown are
 * kept on this device; the first time, the current tiers are saved quietly.
 */
export function MilestoneBanner({ library }: { library: LibraryEntry[] | null }) {
  const theme = useTheme();
  const list = useMemo(() => (library?.length ? milestones(libraryStats(library)) : null), [library]);
  const [seen, setSeen] = useState<Record<string, number> | null | undefined>(undefined);

  useEffect(() => {
    AsyncStorage.getItem(KEY)
      .then((raw) => setSeen(raw ? (JSON.parse(raw) as Record<string, number>) : null))
      .catch(() => setSeen(null));
  }, []);

  // First look: remember where things stand without announcing anything.
  useEffect(() => {
    if (list && seen === null) {
      void AsyncStorage.setItem(KEY, JSON.stringify(levels(list)));
    }
  }, [list, seen]);

  if (!list || !seen) return null;
  const fresh = newlyEarned(list, seen);
  if (!fresh.length) return null;
  const m = fresh[0];

  const acknowledge = () => {
    // Only the shown milestone counts as seen; a second new one shows next.
    const next = { ...seen, [m.key]: m.level };
    setSeen(next);
    void AsyncStorage.setItem(KEY, JSON.stringify(next));
  };

  return (
    <View
      style={{
        flexDirection: 'row',
        alignItems: 'center',
        gap: Spacing.two,
        padding: Spacing.three,
        borderRadius: 14,
        borderWidth: 1.5,
        borderColor: theme.gold,
        backgroundColor: theme.backgroundElement,
      }}
    >
      <Pressable
        accessibilityRole="button"
        style={{ flex: 1, flexDirection: 'row', alignItems: 'center', gap: Spacing.two }}
        onPress={() => {
          acknowledge();
          router.push('/stats');
        }}
      >
        <T size={30}>{m.icon}</T>
        <View style={{ flex: 1 }}>
          <T size={12} weight="700" color={theme.gold}>
            NEW MILESTONE{fresh.length > 1 ? ` · ${fresh.length - 1} more` : ''}
          </T>
          <T weight="700">
            {m.title} · tier {m.level} of {m.tiers}
          </T>
          <T size={13} secondary>
            {tierGoal(m.key, m.level)} · see your stats
          </T>
        </View>
      </Pressable>
      <Pressable accessibilityRole="button" accessibilityLabel="Dismiss" onPress={acknowledge} hitSlop={12}>
        <T size={18} secondary>
          ✕
        </T>
      </Pressable>
    </View>
  );
}
