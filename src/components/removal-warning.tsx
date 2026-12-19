import { View } from 'react-native';

import { Button, T } from '@/components/ui';
import { Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';

/** Asks before removing a series you own books in (see removalWarning). */
export function RemovalWarning({
  text,
  confirmLabel,
  busy,
  onConfirm,
  onCancel,
}: {
  text: string;
  confirmLabel: string;
  busy?: boolean;
  onConfirm: () => void;
  onCancel: () => void;
}) {
  const theme = useTheme();
  return (
    <View
      style={{
        gap: Spacing.two,
        padding: Spacing.two,
        borderRadius: 10,
        borderWidth: 1,
        borderColor: theme.gap,
        backgroundColor: theme.gapSoft,
      }}
    >
      <T size={13} color={theme.gap} weight="600">
        {text}
      </T>
      <View style={{ flexDirection: 'row', gap: Spacing.two, flexWrap: 'wrap' }}>
        <Button small kind="danger" label={confirmLabel} busy={busy} onPress={onConfirm} />
        <Button small kind="secondary" label="Cancel" disabled={busy} onPress={onCancel} />
      </View>
    </View>
  );
}
