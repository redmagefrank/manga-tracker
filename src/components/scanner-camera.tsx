// The camera on the scan page. It imports expo-camera, which older installs don't have, so it is
// only ever loaded on demand, once canScan() says the camera is there (see lib/scanner.ts).

import { CameraView, useCameraPermissions } from 'expo-camera';
import { useState } from 'react';
import { ActivityIndicator, Linking, Pressable, StyleSheet, View } from 'react-native';

import { Button, T } from '@/components/ui';
import { scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';

export default function ScannerCamera({ onCode }: { onCode: (code: string) => void }) {
  const theme = useTheme();
  const [permission, ask] = useCameraPermissions();
  const [light, setLight] = useState(false);
  const [failed, setFailed] = useState(false);

  if (!permission) return <ActivityIndicator style={{ flex: 1 }} />;
  if (!permission.granted || failed) {
    return (
      <View style={styles.message}>
        <T size={14} secondary style={{ textAlign: 'center' }}>
          {failed
            ? "The camera didn't start. Close this page and open it again, or type the ISBN."
            : 'Scanning needs the camera. Nothing is recorded or saved.'}
        </T>
        {failed ? null : (
          <Button
            small
            label={permission.canAskAgain ? 'Allow the camera' : 'Open phone settings'}
            onPress={() => void (permission.canAskAgain ? ask() : Linking.openSettings())}
          />
        )}
      </View>
    );
  }
  return (
    <>
      <CameraView
        style={StyleSheet.absoluteFill}
        facing="back"
        enableTorch={light}
        barcodeScannerSettings={{ barcodeTypes: ['ean13', 'upc_a'] }}
        onBarcodeScanned={({ data }) => onCode(data)}
        onMountError={() => setFailed(true)}
      />
      <View pointerEvents="none" style={styles.aim}>
        <View style={[styles.frame, { borderColor: theme.accent }]} />
      </View>
      <Pressable
        accessibilityRole="button"
        accessibilityState={{ selected: light }}
        onPress={() => setLight(!light)}
        style={[styles.light, light ? { backgroundColor: theme.gold } : null]}
      >
        <T size={13} weight="600" color={light ? '#17171F' : '#fff'}>
          {light ? 'Light on' : 'Light'}
        </T>
      </Pressable>
    </>
  );
}

const styles = StyleSheet.create({
  message: { flex: 1, alignItems: 'center', justifyContent: 'center', gap: Spacing.two, padding: Spacing.three },
  aim: { ...StyleSheet.absoluteFill, alignItems: 'center', justifyContent: 'center' },
  frame: { width: '72%', height: '56%', borderWidth: 2, borderRadius: scale(12) },
  light: {
    position: 'absolute',
    right: scale(10),
    bottom: scale(10),
    paddingHorizontal: scale(12),
    paddingVertical: scale(6),
    borderRadius: 999,
    backgroundColor: 'rgba(13,13,18,0.75)',
  },
});
