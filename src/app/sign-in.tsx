import { useState } from 'react';
import { Pressable, View } from 'react-native';

import { Button, ErrorText, Field, Screen, T } from '@/components/ui';
import { Spacing } from '@/constants/theme';
import { useAuthHold } from '@/lib/auth';
import { supabase } from '@/lib/supabase';

type Mode = 'sign-in' | 'forgot' | 'code' | 'confirm';

function Link({ label, onPress }: { label: string; onPress: () => void }) {
  return (
    <Pressable onPress={onPress} accessibilityRole="button" style={{ alignSelf: 'center', padding: Spacing.two }}>
      <T secondary style={{ textDecorationLine: 'underline' }}>
        {label}
      </T>
    </Pressable>
  );
}

export default function SignIn() {
  const { setHolding } = useAuthHold();
  const [mode, setMode] = useState<Mode>('sign-in');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [code, setCode] = useState('');
  const [verified, setVerified] = useState(false);
  const [busy, setBusy] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [notice, setNotice] = useState<string | null>(null);

  function go(next: Mode) {
    setMode(next);
    setError(null);
    setNotice(null);
    setPassword('');
    setCode('');
  }

  async function submit(action: 'in' | 'up') {
    setBusy(action);
    setError(null);
    setNotice(null);
    const creds = { email: email.trim(), password };
    const { data, error } =
      action === 'in' ? await supabase.auth.signInWithPassword(creds) : await supabase.auth.signUp(creds);
    setBusy(null);
    if (error) {
      // Signed up but never confirmed: send a fresh code and ask for it.
      if (action === 'in' && /not confirmed/i.test(error.message)) return void confirmAgain();
      return setError(error.message);
    }
    if (action === 'up' && !data.session) {
      // Supabase answers a sign-up for an email that already has an account without saying
      // so (and sends nothing); such an answer has no sign-in methods.
      if (data.user && !data.user.identities?.length)
        return setError('That email already has an account. Sign in, or tap "Forgot password?" below.');
      askForCode();
    }
  }

  function askForCode() {
    setMode('confirm');
    setCode('');
    setError(null);
    setNotice(`We emailed a code to ${email.trim()}. It can take a minute; check spam too.`);
  }

  async function confirmAgain() {
    const { error } = await supabase.auth.resend({ type: 'signup', email: email.trim() });
    if (error) return setError(error.message);
    askForCode();
  }

  async function confirmAccount() {
    setBusy('confirm');
    setError(null);
    const { error } = await supabase.auth.verifyOtp({ email: email.trim(), token: code.trim(), type: 'signup' });
    setBusy(null);
    if (error)
      setError(
        /expired|invalid/i.test(error.message)
          ? 'That code is wrong or has expired. Check it, or send a new one.'
          : error.message,
      );
    // Confirmed: the code signs you in and the app opens.
  }

  async function sendCode() {
    setBusy('send');
    setError(null);
    const { error } = await supabase.auth.resetPasswordForEmail(email.trim());
    setBusy(null);
    if (error) return setError(error.message);
    go('code');
    setNotice(`If ${email.trim()} has an account, a code is on its way. It can take a minute; check spam too.`);
  }

  async function setNewPassword() {
    setBusy('reset');
    setError(null);
    // The code signs you in; keep this screen up until the new password is saved.
    setHolding(true);
    if (!verified) {
      const { error } = await supabase.auth.verifyOtp({ email: email.trim(), token: code.trim(), type: 'recovery' });
      if (error) {
        setHolding(false);
        setBusy(null);
        return setError(
          /expired|invalid/i.test(error.message)
            ? 'That code is wrong or has expired. Check it, or send a new one.'
            : error.message,
        );
      }
      setVerified(true);
    }
    const { error } = await supabase.auth.updateUser({ password });
    setBusy(null);
    if (error) return setError(error.message); // still signed in by the code: fix the password and try again
    setHolding(false); // into the app
  }

  return (
    <Screen>
      <View style={{ flex: 1, justifyContent: 'center', gap: Spacing.three }}>
        <T size={32} weight="700">
          Manga Tracker
        </T>
        <T secondary>
          {mode === 'sign-in'
            ? 'Track what you read and what is on your shelf.'
            : mode === 'forgot'
              ? "Forgot your password? We'll email you a code to set a new one."
              : mode === 'confirm'
                ? 'Enter the code from the email to finish creating your account.'
                : 'Enter the code from the email and choose a new password.'}
        </T>
        {mode === 'sign-in' || mode === 'forgot' ? (
          <Field
            label="Email"
            value={email}
            onChangeText={setEmail}
            autoCapitalize="none"
            keyboardType="email-address"
            autoComplete="email"
          />
        ) : null}
        {(mode === 'code' && !verified) || mode === 'confirm' ? (
          <Field
            label="Code from the email"
            value={code}
            onChangeText={(t) => setCode(t.replace(/\D/g, ''))}
            keyboardType="number-pad"
            autoComplete="one-time-code"
            maxLength={10}
          />
        ) : null}
        {mode === 'sign-in' || mode === 'code' ? (
          <Field
            label={mode === 'code' ? 'New password (at least 6 characters)' : 'Password'}
            value={password}
            onChangeText={setPassword}
            secureTextEntry
            autoComplete={mode === 'code' ? 'new-password' : 'password'}
          />
        ) : null}
        <ErrorText error={error} />
        {notice ? <T secondary>{notice}</T> : null}

        {mode === 'sign-in' ? (
          <>
            <Button label="Sign in" onPress={() => submit('in')} busy={busy === 'in'} disabled={!email || !password} />
            <Button
              label="Create account"
              kind="secondary"
              onPress={() => submit('up')}
              busy={busy === 'up'}
              disabled={!email || password.length < 6}
            />
            <Link label="Forgot password?" onPress={() => go('forgot')} />
          </>
        ) : null}
        {mode === 'forgot' ? (
          <>
            <Button label="Email me a code" onPress={sendCode} busy={busy === 'send'} disabled={!email.includes('@')} />
            <Link label="Back to sign in" onPress={() => go('sign-in')} />
          </>
        ) : null}
        {mode === 'confirm' ? (
          <>
            <Button
              label="Confirm account"
              onPress={confirmAccount}
              busy={busy === 'confirm'}
              disabled={code.length < 6}
            />
            <Link label="Send a new code" onPress={confirmAgain} />
            <Link label="Back to sign in" onPress={() => go('sign-in')} />
          </>
        ) : null}
        {mode === 'code' ? (
          <>
            <Button
              label="Set new password"
              onPress={setNewPassword}
              busy={busy === 'reset'}
              disabled={(!verified && code.length < 6) || password.length < 6}
            />
            {!verified ? <Link label="Send a new code" onPress={() => go('forgot')} /> : null}
            {!verified ? <Link label="Back to sign in" onPress={() => go('sign-in')} /> : null}
          </>
        ) : null}
      </View>
    </Screen>
  );
}
