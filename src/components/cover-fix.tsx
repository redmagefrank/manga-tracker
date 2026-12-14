// "Why no cover?" / "Report this cover" sheet: says what each cover source gave for a volume,
// and sends a report to the app's owner, who fixes covers for everyone. Covers aren't edited
// from the app, so a change on one phone never changes what other people see.

import { router } from 'expo-router';
import { Modal, Pressable, StyleSheet, View } from 'react-native';

import { Button, T } from '@/components/ui';
import { Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';

export type CoverFixTarget = {
  volumeId: string;
  /** "Blue Lock vol. 20" */
  title: string;
  reasons: string[];
  isbn?: string | null;
};

export function CoverFix({ target, onClose }: { target: CoverFixTarget | null; onClose: () => void }) {
  const theme = useTheme();
  const report = () => {
    const t = target!;
    const message = [
      `Wrong or missing cover: ${t.title}${t.isbn ? ` (ISBN ${t.isbn})` : ''}.`,
      '',
      'What I see instead: ',
      '',
      '— details —',
      `Volume id: ${t.volumeId}`,
      ...t.reasons,
    ].join('\n');
    onClose();
    router.push({ pathname: '/report-bug', params: { message } });
  };

  return (
    <Modal visible={Boolean(target)} transparent animationType="fade" onRequestClose={onClose}>
      <Pressable style={styles.backdrop} onPress={onClose}>
        <Pressable style={[styles.sheet, { backgroundColor: theme.background }]} onPress={() => {}}>
          <T size={18} weight="700">
            {target?.title}: {target?.reasons[0]?.startsWith('Showing') ? 'cover details' : 'no cover found'}
          </T>
          <View style={{ gap: Spacing.one }}>
            {target?.reasons.length ? (
              target.reasons.map((r) => (
                <T key={r} size={13} secondary>
                  • {r}
                </T>
              ))
            ) : (
              <T size={13} secondary>
                This volume has no ISBN or cover link saved, so there was nothing to look up.
              </T>
            )}
          </View>
          <T size={14}>
            Wrong, poor or missing picture? Report it and it gets fixed for everyone. The details above are included.
          </T>
          <Button label="Report this cover" onPress={report} />
          <Button label="Close" kind="secondary" onPress={onClose} />
        </Pressable>
      </Pressable>
    </Modal>
  );
}

const styles = StyleSheet.create({
  backdrop: { flex: 1, backgroundColor: 'rgba(0,0,0,0.45)', justifyContent: 'center', padding: Spacing.three },
  sheet: {
    borderRadius: 16,
    padding: Spacing.four,
    gap: Spacing.three,
    maxWidth: 520,
    width: '100%',
    alignSelf: 'center',
  },
});
