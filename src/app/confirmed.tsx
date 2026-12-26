// "Account confirmed": where the link in the sign-up email leads. Supabase confirms the
// account, then opens this page in the app with the new sign-in attached, so the person is
// signed in straight away.

import * as Linking from 'expo-linking';
import { router } from 'expo-router';
import { useEffect, useState } from 'react';
import { ActivityIndicator, View } from 'react-native';

import { Button, Screen, T } from '@/components/ui';
import { scale, Spacing } from '@/constants/theme';
import { supabase } from '@/lib/supabase';

type State = 'working' | 'signed-in' | 'confirmed' | 'failed';

/** The values Supabase adds after "#" (or "?") in the link it opens. */
function linkParams(url: string | null): Record<string, string> {
  if (!url) return {};
  const out: Record<string, string> = {};
  for (const part of [url.split('?')[1]?.split('#')[0], url.split('#')[1]]) {
    if (!part) continue;
    for (const [k, v] of new URLSearchParams(part)) out[k] = v;
  }
  return out;
}

export default function Confirmed() {
  const url = Linking.useURL();
  const [state, setState] = useState<State>('working');
  const [problem, setProblem] = useState<string | null>(null);

  useEffect(() => {
    let cancelled = false;
    (async () => {
      const p = linkParams(url ?? (typeof window !== 'undefined' ? window.location?.href : null) ?? null);
      if (p.error || p.error_description) {
        if (cancelled) return;
        setProblem(
          /expired|invalid/i.test(`${p.error_code} ${p.error_description}`)
            ? 'This link has expired or was already used. If you confirmed before, just sign in. Otherwise sign in and the app will send a new link.'
            : (p.error_description ?? p.error).replace(/\+/g, ' '),
        );
        return setState('failed');
      }
      if (p.access_token && p.refresh_token) {
        // Anyone can make a link to this page. If someone is signed in already, a link never
        // swaps their account for another one.
        const { data: now } = await supabase.auth.getSession();
        if (now.session) {
          if (!cancelled) setState('signed-in');
          return;
        }
        const { error } = await supabase.auth.setSession({
          access_token: p.access_token,
          refresh_token: p.refresh_token,
        });
        if (!cancelled) setState(error ? 'confirmed' : 'signed-in');
        return;
      }
      // Opened without the sign-in attached: the account is confirmed all the same.
      const { data } = await supabase.auth.getSession();
      if (!cancelled) setState(data.session ? 'signed-in' : 'confirmed');
    })();
    return () => {
      cancelled = true;
    };
  }, [url]);

  return (
    <Screen>
      <View
        style={{
          flex: 1,
          justifyContent: 'center',
          gap: Spacing.three,
          width: '100%',
          maxWidth: scale(440),
          alignSelf: 'center',
        }}
      >
        {state === 'working' ? <ActivityIndicator /> : null}
        {state === 'signed-in' || state === 'confirmed' ? (
          <>
            <T display size={48} style={{ textAlign: 'center' }}>
              Account confirmed
            </T>
            <T secondary style={{ textAlign: 'center' }}>
              {state === 'signed-in'
                ? "Welcome to Manga Tracker. You're signed in."
                : 'Welcome to Manga Tracker. Sign in with your email and password to start.'}
            </T>
            <Button
              label={state === 'signed-in' ? 'Start adding your manga' : 'Sign in'}
              onPress={() => router.replace(state === 'signed-in' ? '/' : '/sign-in')}
            />
          </>
        ) : null}
        {state === 'failed' ? (
          <>
            <T display size={48} style={{ textAlign: 'center' }}>
              Couldn&apos;t confirm
            </T>
            <T secondary style={{ textAlign: 'center' }}>
              {problem}
            </T>
            <Button label="Go to sign in" onPress={() => router.replace('/sign-in')} />
          </>
        ) : null}
      </View>
    </Screen>
  );
}
