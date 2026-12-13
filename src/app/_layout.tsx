import { DarkTheme, DefaultTheme, Stack, ThemeProvider } from 'expo-router';
import * as SplashScreen from 'expo-splash-screen';
import { useEffect } from 'react';
import { AppState, useColorScheme } from 'react-native';

import { scale } from '@/constants/theme';
import { AuthProvider, useAuth, useAuthHold } from '@/lib/auth';
import { supabaseConfigured } from '@/lib/supabase';
import { logUsage } from '@/lib/usage';

SplashScreen.preventAutoHideAsync();

function RootStack() {
  const { session, loading } = useAuth();
  const { holding } = useAuthHold();

  useEffect(() => {
    if (!loading) SplashScreen.hideAsync();
  }, [loading]);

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

  if (loading) return null;
  const signedIn = Boolean(session) && !holding;

  return (
    <Stack screenOptions={{ headerTitleStyle: { fontSize: scale(18), fontWeight: '600' } }}>
      {/* Where the sign-up email's link leads: open whether or not anyone is signed in. */}
      <Stack.Screen name="confirmed" options={{ title: 'Account confirmed', headerShown: false }} />
      <Stack.Protected guard={!supabaseConfigured}>
        <Stack.Screen name="setup" options={{ title: 'Setup needed' }} />
      </Stack.Protected>
      <Stack.Protected guard={supabaseConfigured && !signedIn}>
        <Stack.Screen name="sign-in" options={{ title: 'Sign in', headerShown: false }} />
      </Stack.Protected>
      <Stack.Protected guard={supabaseConfigured && signedIn}>
        <Stack.Screen name="index" options={{ title: 'My Manga' }} />
        <Stack.Screen name="search" options={{ title: 'Add a series' }} />
        <Stack.Screen name="missing" options={{ title: 'Missing volumes' }} />
        <Stack.Screen name="attention" options={{ title: 'Needs attention' }} />
        <Stack.Screen name="stats" options={{ title: 'Collection stats' }} />
        <Stack.Screen name="settings" options={{ title: 'Account settings' }} />
        <Stack.Screen name="report-bug" options={{ title: 'Report a bug' }} />
        <Stack.Screen name="wishlist" options={{ title: 'Wishlist' }} />
        <Stack.Screen name="recommendations" options={{ title: 'Recommendations' }} />
        <Stack.Screen name="series/[id]" options={{ title: '' }} />
      </Stack.Protected>
    </Stack>
  );
}

export default function RootLayout() {
  const colorScheme = useColorScheme();
  return (
    <ThemeProvider value={colorScheme === 'dark' ? DarkTheme : DefaultTheme}>
      <AuthProvider>
        <RootStack />
      </AuthProvider>
    </ThemeProvider>
  );
}
