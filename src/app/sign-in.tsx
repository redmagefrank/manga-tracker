import { useState } from 'react';
import { View } from 'react-native';

import { Button, ErrorText, Field, Screen, T } from '@/components/ui';
import { Spacing } from '@/constants/theme';
import { supabase } from '@/lib/supabase';

export default function SignIn() {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [busy, setBusy] = useState<'in' | 'up' | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [notice, setNotice] = useState<string | null>(null);

  async function submit(mode: 'in' | 'up') {
    setBusy(mode);
    setError(null);
    setNotice(null);
    const creds = { email: email.trim(), password };
    const { data, error } =
      mode === 'in' ? await supabase.auth.signInWithPassword(creds) : await supabase.auth.signUp(creds);
    setBusy(null);
    if (error) setError(error.message);
    else if (mode === 'up' && !data.session) setNotice('Check your email to confirm your account, then sign in.');
  }

  return (
    <Screen>
      <View style={{ flex: 1, justifyContent: 'center', gap: Spacing.three }}>
        <T size={32} weight="700">
          Manga Tracker
        </T>
        <T secondary>Track what you read and what is on your shelf.</T>
        <Field
          label="Email"
          value={email}
          onChangeText={setEmail}
          autoCapitalize="none"
          keyboardType="email-address"
          autoComplete="email"
        />
        <Field label="Password" value={password} onChangeText={setPassword} secureTextEntry autoComplete="password" />
        <ErrorText error={error} />
        {notice ? <T secondary>{notice}</T> : null}
        <Button label="Sign in" onPress={() => submit('in')} busy={busy === 'in'} disabled={!email || !password} />
        <Button
          label="Create account"
          kind="secondary"
          onPress={() => submit('up')}
          busy={busy === 'up'}
          disabled={!email || password.length < 6}
        />
      </View>
    </Screen>
  );
}
