import { useState } from 'react';
import { Pressable, View } from 'react-native';

import { PasswordField } from '@/components/password-field';
import { Button, ErrorText, Field, Screen, T } from '@/components/ui';
import { Spacing } from '@/constants/theme';
import { useAuthHold } from '@/lib/auth';
import { supabase } from '@/lib/supabase';

// The app is invite-only (sign-ups are off in Supabase): a new person is invited from the
// Supabase dashboard, gets an email with a code, and sets their password here ("invite").
type Mode = 'sign-in' | 'forgot' | 'code' | 'invite';

const MIN_PASSWORD = 6;

function Link({ label, onPress }: { label: string; onPress: () => void }) {
  return (
    <Pressable onPress={onPress} accessibilityRole="button" style={{ alignSelf: 'center', padding: Spacing.two }}>
      <T secondary style={{ textDecorationLine: 'underline', textAlign: 'center' }}>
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
  const [again, setAgain] = useState('');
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
    setAgain('');
    setCode('');
    setVerified(false);
  }

  async function signIn() {
    setBusy('in');
    setError(null);
    setNotice(null);
    const { error } = await supabase.auth.signInWithPassword({ email: email.trim(), password });
    setBusy(null);
    if (error)
      setError(
        /invalid login/i.test(error.message)
          ? 'That email and password don\'t match. Check them, or tap "Forgot password?".'
          : error.message,
      );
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

  /** Forgot password ("code") or a new account from an invite ("invite"): code, then password. */
  async function setNewPassword() {
    if (password !== again) return setError("The two passwords don't match. Type them again.");
    setBusy('reset');
    setError(null);
    // The code signs you in; keep this screen up until the new password is saved.
    setHolding(true);
    if (!verified) {
      const { error } = await supabase.auth.verifyOtp({
        email: email.trim(),
        token: code.trim(),
        type: mode === 'invite' ? 'invite' : 'recovery',
      });
      if (error) {
        setHolding(false);
        setBusy(null);
        return setError(
          /expired|invalid/i.test(error.message)
            ? mode === 'invite'
              ? 'That code is wrong or has expired. Check it, or ask for a new invite.'
              : 'That code is wrong or has expired. Check it, or send a new one.'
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
              : mode === 'invite'
                ? 'Invited to Manga Tracker? Enter your email, the code from the invite, and choose a password.'
                : 'Enter the code from the email and choose a new password.'}
        </T>
        {mode === 'sign-in' || mode === 'forgot' || (mode === 'invite' && !verified) ? (
          <Field
            label="Email"
            value={email}
            onChangeText={setEmail}
            autoCapitalize="none"
            keyboardType="email-address"
            autoComplete="email"
          />
        ) : null}
        {(mode === 'code' || mode === 'invite') && !verified ? (
          <Field
            label={mode === 'invite' ? 'Code from the invite email' : 'Code from the email'}
            value={code}
            onChangeText={(t) => setCode(t.replace(/\D/g, ''))}
            keyboardType="number-pad"
            autoComplete="one-time-code"
            maxLength={10}
          />
        ) : null}
        {mode === 'sign-in' ? (
          <Field
            label="Password"
            value={password}
            onChangeText={setPassword}
            secureTextEntry
            autoComplete="password"
          />
        ) : null}
        {mode === 'code' || mode === 'invite' ? (
          <>
            <PasswordField
              label={`${mode === 'invite' ? 'Choose a password' : 'New password'} (at least ${MIN_PASSWORD} characters)`}
              value={password}
              onChangeText={setPassword}
            />
            <PasswordField label="Type it again" value={again} onChangeText={setAgain} />
            {again && password !== again && again.length >= password.length ? (
              <T size={13} secondary>
                The two passwords don&apos;t match yet.
              </T>
            ) : null}
          </>
        ) : null}
        <ErrorText error={error} />
        {notice ? <T secondary>{notice}</T> : null}

        {mode === 'sign-in' ? (
          <>
            <Button label="Sign in" onPress={signIn} busy={busy === 'in'} disabled={!email || !password} />
            <Link label="Forgot password?" onPress={() => go('forgot')} />
            <Link label="Got an invite? Set up your account" onPress={() => go('invite')} />
          </>
        ) : null}
        {mode === 'forgot' ? (
          <>
            <Button label="Email me a code" onPress={sendCode} busy={busy === 'send'} disabled={!email.includes('@')} />
            <Link label="Back to sign in" onPress={() => go('sign-in')} />
          </>
        ) : null}
        {mode === 'code' || mode === 'invite' ? (
          <>
            <Button
              label={mode === 'invite' ? 'Create my account' : 'Set new password'}
              onPress={setNewPassword}
              busy={busy === 'reset'}
              disabled={
                (!verified && (code.length < 6 || (mode === 'invite' && !email.includes('@')))) ||
                password.length < MIN_PASSWORD ||
                password !== again
              }
            />
            {!verified && mode === 'code' ? <Link label="Send a new code" onPress={() => go('forgot')} /> : null}
            {!verified ? <Link label="Back to sign in" onPress={() => go('sign-in')} /> : null}
          </>
        ) : null}
      </View>
    </Screen>
  );
}
