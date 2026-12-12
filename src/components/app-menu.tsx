// The menu behind the button at the top right of the library: app updates and version,
// phone notifications, and signing out.

import { useState } from 'react';
import { Linking, Modal, Pressable, StyleSheet } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { AppVersion } from '@/components/app-version';
import { Button, T } from '@/components/ui';
import { scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { signOutEverywhere, type PushStatus } from '@/lib/push';
import { supabase } from '@/lib/supabase';

export function AppMenu({ push }: { push: PushStatus }) {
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
              { top: insets.top + scale(52), backgroundColor: theme.background, borderColor: theme.border },
            ]}
          >
            {push === 'on' ? (
              <T secondary size={13}>
                Phone notifications are on for new volumes.
              </T>
            ) : null}
            {push === 'off' ? (
              <Pressable onPress={() => Linking.openSettings()} accessibilityRole="button">
                <T secondary size={13}>
                  Phone notifications are off. Tap to allow them in settings.
                </T>
              </Pressable>
            ) : null}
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
