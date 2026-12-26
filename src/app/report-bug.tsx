import { Image } from 'expo-image';
import { router, Stack, useLocalSearchParams } from 'expo-router';
import { useState } from 'react';
import { Pressable, View } from 'react-native';

import { Button, Card, Chip, ErrorText, Field, Label, Screen, T } from '@/components/ui';
import { scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import {
  canAttachScreenshot,
  deviceLabel,
  pickScreenshot,
  sendBugReport,
  SERIES_PROBLEMS,
  type Screenshot,
  type SeriesProblem,
} from '@/lib/bug-report';
import { reportSeriesProblem } from '@/lib/data';
import { appVersionLabel } from '@/components/app-version';

/**
 * Report a bug: what went wrong, an optional screenshot, and the app version and phone.
 * Opened from a series page ("Report a problem") it's about that series: the person picks
 * what's wrong, and the server also looks the series over again on its next hourly run.
 */
export default function ReportBug() {
  const theme = useTheme();
  // A report started from another screen (Report this cover) comes with its text filled in.
  const params = useLocalSearchParams<{ message?: string; seriesId?: string; title?: string }>();
  const prefill = params.message;
  const seriesId = typeof params.seriesId === 'string' ? params.seriesId : null;
  const seriesTitle = typeof params.title === 'string' ? params.title : 'this series';
  const [message, setMessage] = useState(typeof prefill === 'string' ? prefill : '');
  const [problem, setProblem] = useState<SeriesProblem | null>(null);
  const [shot, setShot] = useState<Screenshot | null>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [sent, setSent] = useState(false);

  async function send() {
    setBusy(true);
    setError(null);
    try {
      if (seriesId && problem) {
        const label = SERIES_PROBLEMS.find((p) => p.key === problem)!.label;
        await sendBugReport(message.trim() || label, shot, { seriesId, problem });
        // The server's health check also goes over it (more sources) within the hour.
        await reportSeriesProblem(seriesId).catch(() => null);
      } else {
        await sendBugReport(message, shot);
      }
      setSent(true);
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e));
    }
    setBusy(false);
  }

  if (sent) {
    return (
      <Screen>
        <Card style={{ alignItems: 'center', paddingVertical: scale(Spacing.five) }}>
          <View
            style={{
              width: scale(56),
              height: scale(56),
              borderRadius: 999,
              backgroundColor: theme.complete,
              alignItems: 'center',
              justifyContent: 'center',
            }}
          >
            <T size={28} weight="700" color="#fff">
              ✓
            </T>
          </View>
          <T display size={34}>
            Report sent
          </T>
          <T size={14} secondary style={{ textAlign: 'center' }}>
            Thanks!{' '}
            {seriesId
              ? "It went to the app's owner by email, who fixes series for everyone. The server will also look this series over again within the hour."
              : "It went to the app's owner by email, with your app version and phone model."}
          </T>
        </Card>
        <Button label={seriesId ? 'Back to the series' : 'Back to My Manga'} onPress={() => router.back()} />
      </Screen>
    );
  }

  return (
    <Screen>
      {seriesId ? (
        <Card>
          <Stack.Screen options={{ title: 'Report a problem' }} />
          <Label>What&apos;s wrong</Label>
          <T size={17} weight="700">
            {seriesTitle}
          </T>
          <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two }}>
            {SERIES_PROBLEMS.map((p) => (
              <Chip key={p.key} label={p.label} selected={problem === p.key} onPress={() => setProblem(p.key)} />
            ))}
          </View>
          <T size={14} secondary>
            Details help: which volumes are missing, what the cover shows, or what the title should be.
          </T>
        </Card>
      ) : null}
      <Card style={{ gap: scale(12) }}>
        <Label>{seriesId ? 'Details' : 'What happened'}</Label>
        {seriesId ? null : (
          <T size={14} secondary>
            Describe what went wrong and what you expected instead. Which screen and series it happened on helps a lot.
          </T>
        )}
        <Field
          placeholder={seriesId ? 'Details (optional)' : 'What happened?'}
          value={message}
          onChangeText={setMessage}
          multiline
          style={{ minHeight: 140, textAlignVertical: 'top', backgroundColor: theme.background }}
        />
        {canAttachScreenshot() ? (
          shot ? (
            <View style={{ flexDirection: 'row', gap: Spacing.three, alignItems: 'center' }}>
              <Image
                source={{ uri: shot.uri }}
                style={{ width: 72, height: 128, borderRadius: scale(10), backgroundColor: theme.backgroundSelected }}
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
              small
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
      </Card>

      <T size={13} secondary>
        Sent along automatically: your account, app version ({appVersionLabel()}) and device ({deviceLabel()}).
      </T>

      <ErrorText error={error} />
      <Button
        label={busy ? 'Sending…' : 'Send report'}
        disabled={busy || (seriesId ? !problem || (problem === 'other' && !message.trim()) : !message.trim())}
        onPress={() => void send()}
      />
    </Screen>
  );
}
