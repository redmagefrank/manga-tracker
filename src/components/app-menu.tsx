// The menu behind the button at the top right of the library: account settings, reporting
// a bug, app updates and version, and signing out.

import { router } from 'expo-router';
import { useState } from 'react';
import { Modal, Pressable, StyleSheet } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { AppVersion } from '@/components/app-version';
import { Button, T } from '@/components/ui';
import { scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { signOutEverywhere, type PushStatus } from '@/lib/push';
import { supabase } from '@/lib/supabase';

// `push` is kept so the library screen's call stays the same; the status line now lives in
// Account settings.
export function AppMenu(_props: { push?: PushStatus }) {
  const theme = useTheme();
  const insets = useSafeAreaInsets();
  const [open, setOpen] = useState(false);

  return (
    <>
      <Pressable
        onPress={() => setOpen(true)}
        accessibilityRole="button"
        accessibilityLabel="Menu"
        hitSlop={12}
        style={({ pressed }) => [styles.button, { opacity: pressed ? 0.6 : 1 }]}
      >
        <T size={24} weight="600">
          ☰
        </T>
      </Pressable>
      <Modal visible={open} transparent animationType="fade" onRequestClose={() => setOpen(false)}>
        <Pressable style={styles.backdrop} onPress={() => setOpen(false)}>
          <Pressable
            onPress={() => {}}
            style={[
              styles.sheet,
              { top: insets.top + scale(72), backgroundColor: theme.background, borderColor: theme.border },
            ]}
          >
            <Button
              label="Account settings"
              kind="secondary"
              small
              onPress={() => {
                setOpen(false);
                router.push('/settings');
              }}
            />
            <Button
              label="Report a bug"
              kind="secondary"
              small
              onPress={() => {
                setOpen(false);
                router.push('/report-bug');
              }}
            />
            <AppVersion />
            <Button
              label="Sign out"
              kind="secondary"
              small
              // Only this device: you stay signed in on your other phone and on the web.
              onPress={() => {
                setOpen(false);
                void signOutEverywhere(() => supabase.auth.signOut({ scope: 'local' }));
              }}
            />
          </Pressable>
        </Pressable>
      </Modal>
    </>
  );
}
const styles = StyleSheet.create({
  button: { paddingHorizontal: Spacing.three, paddingVertical: Spacing.one },
  backdrop: { flex: 1, backgroundColor: 'rgba(0,0,0,0.25)' },
  sheet: {
    position: 'absolute',
    right: Spacing.three,
    width: scale(300),
    maxWidth: '90%',
    gap: Spacing.three,
    padding: Spacing.three,
    borderRadius: 12,
    borderWidth: 1,
  },
});
