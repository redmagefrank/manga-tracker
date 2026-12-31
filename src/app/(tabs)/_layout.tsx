// The five tabs along the bottom: Library, Wishlist, Add (opens the search page), Stats and
// More. The ☰ menu at the top right keeps the account items.

import { router } from 'expo-router';
import { Tabs } from 'expo-router/tabs';
import { Platform, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { AppMenu } from '@/components/app-menu';
import { T } from '@/components/ui';
import { Family, scale } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';

function Glyph({ char, color, size = 20 }: { char: string; color: string; size?: number }) {
  return (
    <T size={size} color={color} style={{ lineHeight: scale(size) * 1.15 }}>
      {char}
    </T>
  );
}

/** Books on a shelf, the last one leaning. Drawn, so it looks the same on every phone. */
function ShelfIcon({ color }: { color: string }) {
  const book = { width: scale(5), borderWidth: scale(1.5), borderColor: color, borderRadius: scale(1.5) };
  return (
    <View style={{ width: scale(24), borderBottomWidth: scale(2), borderColor: color }}>
      <View style={{ height: scale(18), flexDirection: 'row', alignItems: 'flex-end', gap: scale(1.5) }}>
        <View style={[book, { height: scale(17) }]} />
        <View style={[book, { height: scale(13) }]} />
        <View style={[book, { height: scale(16), marginLeft: scale(2), transform: [{ rotate: '-16deg' }] }]} />
      </View>
    </View>
  );
}

/** A bar chart with solid bars going up. */
function ChartIcon({ color }: { color: string }) {
  return (
    <View style={{ height: scale(20), flexDirection: 'row', alignItems: 'flex-end', gap: scale(3) }}>
      {[8, 13, 19].map((h) => (
        <View key={h} style={{ width: scale(5), height: scale(h), borderRadius: scale(1.5), backgroundColor: color }} />
      ))}
    </View>
  );
}

export default function TabsLayout() {
  const theme = useTheme();
  const insets = useSafeAreaInsets();
  return (
    <Tabs
      screenOptions={{
        headerStyle: { backgroundColor: theme.background, height: scale(Platform.OS === 'web' ? 76 : 100) },
        headerShadowVisible: false,
        headerTitleAlign: 'left',
        headerTitleStyle: { fontFamily: Family.display, fontSize: scale(40), color: theme.text },
        headerRight: () => <AppMenu />,
        sceneStyle: { backgroundColor: theme.background },
        tabBarStyle: {
          backgroundColor: theme.background,
          borderTopColor: theme.border,
          height: scale(64) + insets.bottom,
          paddingTop: scale(6),
          paddingBottom: insets.bottom + scale(6),
        },
        tabBarActiveTintColor: theme.accent,
        tabBarInactiveTintColor: theme.textSecondary,
        tabBarLabelStyle: { fontFamily: Family.medium, fontSize: scale(11) },
      }}
    >
      <Tabs.Screen
        name="index"
        options={{
          title: 'My Manga',
          tabBarLabel: 'Library',
          tabBarIcon: ({ color }) => <ShelfIcon color={String(color)} />,
        }}
      />
      <Tabs.Screen
        name="wishlist"
        options={{ title: 'Wishlist', tabBarIcon: ({ color }) => <Glyph char="☆" color={String(color)} /> }}
      />
      <Tabs.Screen
        name="add"
        options={{
          title: 'Add',
          tabBarIcon: () => (
            <View
              style={{
                width: scale(28),
                height: scale(28),
                borderRadius: 999,
                backgroundColor: theme.accent,
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              <Glyph char="+" color="#fff" size={18} />
            </View>
          ),
        }}
        // Not a page of its own: it opens Add a series on top of the tabs.
        listeners={{
          tabPress: (e) => {
            e.preventDefault();
            router.push('/search');
          },
        }}
      />
      <Tabs.Screen
        name="stats"
        options={{ title: 'Stats', tabBarIcon: ({ color }) => <ChartIcon color={String(color)} /> }}
      />
      <Tabs.Screen
        name="more"
        options={{ title: 'More', tabBarIcon: ({ color }) => <Glyph char="⊞" color={String(color)} /> }}
      />
    </Tabs>
  );
}
