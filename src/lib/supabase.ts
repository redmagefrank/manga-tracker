import 'react-native-url-polyfill/auto';

import AsyncStorage from '@react-native-async-storage/async-storage';
import { createClient, type Session } from '@supabase/supabase-js';
import { AppState, Platform } from 'react-native';

import { watchedFetch } from './connection';

const url = process.env.EXPO_PUBLIC_SUPABASE_URL;
const anonKey = process.env.EXPO_PUBLIC_SUPABASE_ANON_KEY;

export const supabaseConfigured = Boolean(url && anonKey);

// Supabase's own default name for the saved sign-in, spelled out because storedSession reads it.
const SESSION_KEY = `sb-${new URL(url ?? 'http://localhost:54321').hostname.split('.')[0]}-auth-token`;

export const supabase = createClient(url ?? 'http://localhost:54321', anonKey ?? 'missing-anon-key', {
  global: { fetch: watchedFetch },
  auth: {
    storageKey: SESSION_KEY,
    // On the web the default localStorage is used; native apps persist the session in AsyncStorage.
    storage: Platform.OS === 'web' ? undefined : AsyncStorage,
    autoRefreshToken: true,
    persistSession: true,
    detectSessionInUrl: Platform.OS === 'web',
  },
});

/**
 * The sign-in saved on this device, read without asking the server. Supabase reports no sign-in
 * at all while an hour-old one can't be renewed for lack of signal, but keeps it saved.
 */
export async function storedSession(): Promise<Session | null> {
  try {
    const text = Platform.OS === 'web' ? localStorage.getItem(SESSION_KEY) : await AsyncStorage.getItem(SESSION_KEY);
    const saved = JSON.parse(text ?? 'null') as Session | null;
    return saved?.user?.id && saved.refresh_token ? saved : null;
  } catch {
    return null;
  }
}

// On a phone, keep the sign-in fresh only while the app is open (Supabase's advice for React Native).
if (Platform.OS !== 'web') {
  AppState.addEventListener('change', (state) => {
    if (state === 'active') supabase.auth.startAutoRefresh();
    else supabase.auth.stopAutoRefresh();
  });
}
