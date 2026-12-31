// The line at the top of a page showing the phone's saved copy of your shelf.

import { useEffect, useState } from 'react';
import { View } from 'react-native';

import { T } from '@/components/ui';
import { scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { useOffline } from '@/lib/connection';
import { savedWhen } from '@/lib/saved-when';

// On a normal connection the server answers before this, and the line never flashes by.
const SLOW_MS = 3000;

export function SavedNote({ savedAt, waiting }: { savedAt: string | null; waiting: boolean }) {
  return savedAt || waiting ? <Note savedAt={savedAt} waiting={waiting} /> : null;
}

function Note({ savedAt, waiting }: { savedAt: string | null; waiting: boolean }) {
  const theme = useTheme();
  const offline = useOffline() || waiting;
  const [slow, setSlow] = useState(false);
  useEffect(() => {
    const t = setTimeout(() => setSlow(true), SLOW_MS);
    return () => clearTimeout(t);
  }, []);
  if (!offline && !slow) return null;
  return (
    <View
      accessibilityRole="alert"
      style={{
        borderRadius: scale(12),
        borderWidth: 1,
        borderColor: theme.border,
        backgroundColor: theme.backgroundElement,
        paddingVertical: scale(Spacing.two),
        paddingHorizontal: scale(12),
      }}
    >
      <T size={13} weight="600">
        {offline ? 'No signal' : 'Slow connection'}
      </T>
      <T size={13} secondary>
        {savedAt
          ? `This is your shelf as of ${savedWhen(savedAt, new Date())}. You can look, but changes need a connection.`
          : 'This page will load once you’re connected.'}
      </T>
    </View>
  );
}
