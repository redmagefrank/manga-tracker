// Shows which version of the app is running (the installed build, or an over-the-air
// update on top of it) and lets you fetch the newest update right away.

import Constants from 'expo-constants';
import * as Updates from 'expo-updates';
import { useState } from 'react';
import { View } from 'react-native';

import { Button, T } from '@/components/ui';
import { Spacing } from '@/constants/theme';

// Bumped with app changes worth confirming on the phone (shown in the version line).
const CODE_VERSION = 'tips and pinned search';

function when(d: Date | null) {
  return d ? d.toLocaleString(undefined, { month: 'short', day: 'numeric', hour: 'numeric', minute: '2-digit' }) : '';
}

/** The same version line as text, for bug reports. */
export function appVersionLabel(): string {
  const running = Updates.isEmbeddedLaunch ? 'installed build' : `update ${Updates.updateId?.slice(0, 8) ?? ''}`;
  return `${Constants.expoConfig?.version ?? ''} · ${CODE_VERSION} · ${running}`;
}

export function AppVersion() {
  const [status, setStatus] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const version = Constants.expoConfig?.version ?? '';
  const running = Updates.isEmbeddedLaunch
    ? 'installed build'
    : `update ${Updates.updateId?.slice(0, 8) ?? ''} from ${when(Updates.createdAt)}`;

  async function check() {
    setBusy(true);
    setStatus(null);
    try {
      const res = await Updates.checkForUpdateAsync();
      if (!res.isAvailable) {
        setStatus('You have the newest version.');
      } else {
        setStatus('Downloading the update...');
        await Updates.fetchUpdateAsync();
        await Updates.reloadAsync(); // restarts the app on the new version
      }
    } catch (e) {
      setStatus(`Couldn't check for updates: ${e instanceof Error ? e.message : String(e)}`);
    }
    setBusy(false);
  }

  return (
    <View style={{ gap: Spacing.one, marginTop: Spacing.two }}>
      <T size={12} secondary>
        App {version} · {CODE_VERSION} · {running}
        {Updates.channel ? ` · ${Updates.channel}` : ''}
      </T>
      {Updates.isEnabled ? (
        <Button label="Check for app updates" kind="secondary" small onPress={check} busy={busy} />
      ) : null}
      {status ? (
        <T size={12} secondary>
          {status}
        </T>
      ) : null}
    </View>
  );
}
