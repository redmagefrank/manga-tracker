// The More tab: the lists that used to be buttons on My Manga.

import { router, type Href } from 'expo-router';
import { useEffect, useMemo, useState } from 'react';
import { Pressable, View } from 'react-native';

import { toVolumeInputs } from '@/components/series-card';
import { Screen, T } from '@/components/ui';
import { scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { seriesTotals, todayIso } from '@/lib/collection';
import { isAdmin } from '@/lib/data';
import { canScan } from '@/lib/scanner';
import { useLibrary } from '@/lib/use-library';

function Row({
  icon,
  title,
  detail,
  count,
  tone,
  href,
}: {
  icon: string;
  title: string;
  detail: string;
  count?: number;
  tone?: string;
  href: Href;
}) {
  const theme = useTheme();
  return (
    <Pressable
      accessibilityRole="button"
      onPress={() => router.push(href)}
      style={({ pressed }) => ({
        flexDirection: 'row',
        alignItems: 'center',
        gap: scale(14),
        padding: scale(Spacing.three),
        borderRadius: scale(16),
        backgroundColor: theme.backgroundElement,
        borderWidth: 1,
        borderColor: 'rgba(255,255,255,0.06)',
        opacity: pressed ? 0.75 : 1,
      })}
    >
      <View
        style={{
          width: scale(40),
          height: scale(40),
          borderRadius: scale(12),
          backgroundColor: theme.backgroundSelected,
          alignItems: 'center',
          justifyContent: 'center',
        }}
      >
        <T size={20}>{icon}</T>
      </View>
      <View style={{ flex: 1 }}>
        <T size={16} weight="600">
          {title}
        </T>
        <T size={13} secondary>
          {detail}
        </T>
      </View>
      {count ? (
        <View
          style={{
            backgroundColor: tone ?? theme.accent,
            borderRadius: 999,
            paddingHorizontal: scale(9),
            paddingVertical: scale(2),
          }}
        >
          <T size={13} weight="700" color="#fff">
            {count}
          </T>
        </View>
      ) : null}
      <T size={20} secondary>
        ›
      </T>
    </Pressable>
  );
}

export default function More() {
  const theme = useTheme();
  const { library } = useLibrary();
  const [admin, setAdmin] = useState(false);
  useEffect(() => {
    void isAdmin().then(setAdmin);
  }, []);
  const missing = useMemo(() => {
    const today = todayIso();
    return (library ?? []).reduce((sum, e) => sum + seriesTotals(toVolumeInputs(e), today).missingCount, 0);
  }, [library]);
  const attention = (library ?? []).filter((e) => e.series.health_problems?.length).length;

  return (
    <Screen>
      <View style={{ gap: scale(Spacing.two) }}>
        <Row
          icon="📚"
          title="Missing volumes"
          detail="Every released volume you don't have yet"
          count={missing}
          tone={theme.missing}
          href="/missing"
        />
        <Row
          icon="📷"
          title={canScan() ? 'Scan a book' : 'Look up a book'}
          detail={canScan() ? 'Check if you own it, or mark it owned' : 'Check if you own it by its ISBN'}
          href="/scan"
        />
        <Row
          icon="🗓️"
          title="Release calendar"
          detail="Every manga book coming out in English, by day"
          href="/calendar"
        />
        <Row icon="✨" title="Recommendations" detail="Series picked from what you collect" href="/recommendations" />
        <Row
          icon="⚠️"
          title="Needs attention"
          detail="Series the weekly check couldn't fix on its own"
          count={attention}
          tone={theme.gold}
          href="/attention"
        />
        {admin ? (
          <Row
            icon="🧮"
            title="Catalog totals"
            detail="Series, books and covers so far, and what's missing"
            href="/catalog-totals"
          />
        ) : null}
        <Row
          icon="💡"
          title="Tips & symbols"
          detail="What the marks on the covers mean, and handy tricks"
          href="/tips"
        />
      </View>
    </Screen>
  );
}
