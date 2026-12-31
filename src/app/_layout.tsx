import { BebasNeue_400Regular } from '@expo-google-fonts/bebas-neue';
import {
  SpaceGrotesk_400Regular,
  SpaceGrotesk_500Medium,
  SpaceGrotesk_600SemiBold,
  SpaceGrotesk_700Bold,
} from '@expo-google-fonts/space-grotesk';
import { useFonts } from 'expo-font';
import { DarkTheme, Stack, ThemeProvider } from 'expo-router';
import * as SplashScreen from 'expo-splash-screen';
import { useEffect } from 'react';
import { AppState } from 'react-native';

import { Colors, Family, scale } from '@/constants/theme';
import { AuthProvider, useAuth, useAuthHold } from '@/lib/auth';
import { supabaseConfigured } from '@/lib/supabase';
import { logUsage } from '@/lib/usage';

SplashScreen.preventAutoHideAsync();

const night = Colors.dark;
const NavTheme = {
  ...DarkTheme,
  colors: {
    ...DarkTheme.colors,
    primary: night.accent,
    background: night.background,
    card: night.background,
    text: night.text,
    border: night.border,
    notification: night.accent,
  },
};

/** Pages opened from the tabs: a slim header with the title in the heading face. */
const pageHeader = {
  headerStyle: { backgroundColor: night.background },
  headerShadowVisible: false,
  headerTintColor: night.text,
  headerTitleStyle: { fontFamily: Family.display, fontSize: scale(26), color: night.text },
  contentStyle: { backgroundColor: night.background },
} as const;

function RootStack() {
  const { session, loading } = useAuth();
  const { holding } = useAuthHold();
  // Night Market's fonts; if they fail to load, the phone's own font is used.
  const [fontsLoaded, fontError] = useFonts({
    BebasNeue_400Regular,
    SpaceGrotesk_400Regular,
    SpaceGrotesk_500Medium,
    SpaceGrotesk_600SemiBold,
    SpaceGrotesk_700Bold,
  });
  const ready = !loading && (fontsLoaded || Boolean(fontError));

  useEffect(() => {
    if (ready) SplashScreen.hideAsync();
  }, [ready]);

  // Note each visit (opening the app, or coming back to it) for the owner's usage summary.
  const userId = session?.user.id;
  useEffect(() => {
    if (!userId || holding) return;
    logUsage('open');
    const sub = AppState.addEventListener('change', (state) => {
      if (state === 'active') logUsage('open');
    });
    return () => sub.remove();
  }, [userId, holding]);

  if (!ready) return null;
  const signedIn = Boolean(session) && !holding;

  return (
    <Stack screenOptions={pageHeader}>
      {/* Where the sign-up email's link leads: open whether or not anyone is signed in. */}
      <Stack.Screen name="confirmed" options={{ title: 'Account confirmed', headerShown: false }} />
      <Stack.Protected guard={!supabaseConfigured}>
        <Stack.Screen name="setup" options={{ title: 'Setup needed' }} />
      </Stack.Protected>
      <Stack.Protected guard={supabaseConfigured && !signedIn}>
        <Stack.Screen name="sign-in" options={{ title: 'Sign in', headerShown: false }} />
      </Stack.Protected>
      <Stack.Protected guard={supabaseConfigured && signedIn}>
        <Stack.Screen name="(tabs)" options={{ headerShown: false, title: 'My Manga' }} />
        <Stack.Screen name="search" options={{ title: 'Add a series' }} />
        <Stack.Screen name="scan" options={{ title: 'Scan a book' }} />
        <Stack.Screen name="calendar" options={{ title: 'Release calendar' }} />
        <Stack.Screen name="missing" options={{ title: 'Missing volumes' }} />
        <Stack.Screen name="attention" options={{ title: 'Needs attention' }} />
        <Stack.Screen name="catalog-totals" options={{ title: 'Catalog totals' }} />
        <Stack.Screen name="settings" options={{ title: 'Account settings' }} />
        <Stack.Screen name="report-bug" options={{ title: 'Report a bug' }} />
        <Stack.Screen name="recommendations" options={{ title: 'Recommendations' }} />
        <Stack.Screen name="tips" options={{ title: 'Tips & symbols' }} />
        <Stack.Screen name="series/[id]" options={{ title: '' }} />
      </Stack.Protected>
    </Stack>
  );
}

export default function RootLayout() {
  return (
    <ThemeProvider value={NavTheme}>
      <AuthProvider>
        <RootStack />
      </AuthProvider>
    </ThemeProvider>
  );
}
