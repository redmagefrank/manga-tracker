import { Image } from 'expo-image';
import { router, useLocalSearchParams } from 'expo-router';
import { useState } from 'react';
import { Pressable, View } from 'react-native';

import { Button, Card, ErrorText, Field, Screen, T } from '@/components/ui';
import { Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { canAttachScreenshot, deviceLabel, pickScreenshot, sendBugReport, type Screenshot } from '@/lib/bug-report';
import { appVersionLabel } from '@/components/app-version';

/** Report a bug: what went wrong, an optional screenshot, and the app version and phone. */
export default function ReportBug() {
  const theme = useTheme();
  // A report started from another screen (Report this cover) comes with its text filled in.
  const { message: prefill } = useLocalSearchParams<{ message?: string }>();
  const [message, setMessage] = useState(typeof prefill === 'string' ? prefill : '');
  const [shot, setShot] = useState<Screenshot | null>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [sent, setSent] = useState(false);

  async function send() {
    setBusy(true);
    setError(null);
    try {
      await sendBugReport(message, shot);
      setSent(true);
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e));
    }
    setBusy(false);
  }

  if (sent) {
    return (
      <Screen>
        <Card>
          <T weight="600">Thanks, your report was sent.</T>
          <T size={14} secondary>
            It went to the app&apos;s owner by email, with your app version and phone model.
          </T>
        </Card>
        <Button label="Back to My Manga" onPress={() => router.back()} />
      </Screen>
    );
  }

  return (
    <Screen>
      <T size={14} secondary>
        Describe what went wrong and what you expected instead. Which screen and series it happened on helps a lot.
      </T>
      <Field
        placeholder="What happened?"
        value={message}
        onChangeText={setMessage}
        multiline
        style={{ minHeight: 140, textAlignVertical: 'top' }}
      />

      {canAttachScreenshot() ? (
        shot ? (
          <View style={{ flexDirection: 'row', gap: Spacing.three, alignItems: 'center' }}>
            <Image
              source={{ uri: shot.uri }}
              style={{ width: 72, height: 128, borderRadius: 6, backgroundColor: theme.backgroundElement }}
              contentFit="cover"
            />
            <Pressable onPress={() => setShot(null)} accessibilityRole="button">
              <T size={14} color={theme.gap}>
                Remove screenshot
              </T>
            </Pressable>
          </View>
        ) : (
          <Button
            label="Attach a screenshot (optional)"
            kind="secondary"
            onPress={() => void pickScreenshot().then((s) => s && setShot(s))}
          />
        )
      ) : (
        <T size={13} secondary>
          Attaching a screenshot comes with the next app install.
        </T>
      )}

      <Card>
        <T size={13} secondary>
          Sent along automatically: your account, app version ({appVersionLabel()}) and device ({deviceLabel()}).
        </T>
      </Card>

      <ErrorText error={error} />
      <Button
        label={busy ? 'Sending…' : 'Send report'}
        disabled={busy || !message.trim()}
        onPress={() => void send()}
      />
    </Screen>
  );
}
