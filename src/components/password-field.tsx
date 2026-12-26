// A field for choosing a new password: each letter shows for a moment as it's typed, then turns
// into a dot, so a typo is easy to catch. "Show" reveals the whole password. Used where a new
// password is set (invites, Forgot password); signing in keeps the phone's own password field
// so password managers fill it.
//
// The field holds dots on screen and the real password in state. Typing and deleting work at
// the end of the password (the cursor stays there); selecting all and typing starts over.

import { useEffect, useRef, useState } from 'react';
import { Pressable, View } from 'react-native';

import { Field, T } from '@/components/ui';
import { Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { maskPassword, nextPassword } from '@/lib/password-mask';

const REVEAL_MS = 1000;

export function PasswordField({
  label,
  value,
  onChangeText,
}: {
  label: string;
  value: string;
  onChangeText: (password: string) => void;
}) {
  const theme = useTheme();
  const [reveal, setReveal] = useState(false);
  const [showAll, setShowAll] = useState(false);
  const timer = useRef<ReturnType<typeof setTimeout> | null>(null);
  useEffect(() => () => void (timer.current && clearTimeout(timer.current)), []);

  const shown = showAll ? value : maskPassword(value, reveal);

  function change(next: string) {
    const password = showAll ? next : nextPassword(value, shown, next);
    if (timer.current) clearTimeout(timer.current);
    const typed = password.length > value.length;
    setReveal(typed);
    if (typed) timer.current = setTimeout(() => setReveal(false), REVEAL_MS);
    onChangeText(password);
  }

  return (
    <View style={{ gap: Spacing.one }}>
      <Field
        label={label}
        value={shown}
        onChangeText={change}
        selection={showAll ? undefined : { start: shown.length, end: shown.length }}
        autoCapitalize="none"
        autoCorrect={false}
        spellCheck={false}
        autoComplete="new-password"
        textContentType="newPassword"
        importantForAutofill="no"
        // No suggestions bar on Android, so the keyboard doesn't learn the password.
        keyboardType="visible-password"
      />
      <Pressable
        onPress={() => setShowAll((s) => !s)}
        accessibilityRole="button"
        style={{ alignSelf: 'flex-end', paddingHorizontal: Spacing.one }}
      >
        <T size={13} weight="600" color={theme.accent}>
          {showAll ? 'Hide password' : 'Show password'}
        </T>
      </Pressable>
    </View>
  );
}
