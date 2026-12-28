import * as Linking from 'expo-linking';
import { useEffect, useState } from 'react';
import { Linking as SystemLinking, Pressable, View } from 'react-native';

import { Button, Card, Chip, ErrorText, Field, Label, Screen, T } from '@/components/ui';
import { scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { exportCollection } from '@/lib/export-collection';
import { pushStatus } from '@/lib/push';
import { setWishlistAlerts } from '@/lib/data';
import { deleteMyAccount, useSettings } from '@/lib/settings';
import { supabase } from '@/lib/supabase';

/** A thin line between the settings in a card. */
function Divider() {
  const theme = useTheme();
  return <View style={{ height: 1, backgroundColor: theme.border }} />;
}

/** Account settings: sign-in details, alerts, search, and your data. */
export default function AccountSettings() {
  const theme = useTheme();
  const { settings, update, error: settingsError } = useSettings();
  const [email, setEmail] = useState<string | null>(null);
  const [newEmail, setNewEmail] = useState('');
  const [newPassword, setNewPassword] = useState('');
  const [busy, setBusy] = useState<string | null>(null);
  const [note, setNote] = useState<{ text: string; error: boolean } | null>(null);
  const [wishlistError, setWishlistError] = useState<string | null>(null);
  const [confirmDelete, setConfirmDelete] = useState(false);
  const push = pushStatus();

  useEffect(() => {
    void supabase.auth.getUser().then(({ data }) => setEmail(data.user?.email ?? null));
  }, []);

  const switchWishlistAlerts = async (on: boolean) => {
    setWishlistError(null);
    const failed = "That couldn't be saved, so your wishlist alerts haven't changed. Try again.";
    if (!(await update({ wishlist_alerts: on }))) return setWishlistError(failed);
    try {
      await setWishlistAlerts(on);
    } catch {
      // The series themselves weren't switched: put the setting back to match them.
      await update({ wishlist_alerts: !on });
      setWishlistError(failed);
    }
  };

  const run = async (key: string, work: () => Promise<string | null>) => {
    setBusy(key);
    setNote(null);
    try {
      const text = await work();
      if (text) setNote({ text, error: false });
    } catch (e) {
      setNote({ text: e instanceof Error ? e.message : String(e), error: true });
    } finally {
      setBusy(null);
    }
  };

  return (
    <Screen>
      <ErrorText error={settingsError} />
      {note ? (
        <T size={14} color={note.error ? theme.gap : theme.owned}>
          {note.text}
        </T>
      ) : null}

      <Card style={{ gap: scale(12) }}>
        <Label>Account</Label>
        <View>
          <T size={13} secondary>
            Signed in as
          </T>
          <T size={17} weight="700">
            {email ?? '…'}
          </T>
        </View>
        <Divider />
        <Field
          label="Change email"
          placeholder="New email address"
          value={newEmail}
          onChangeText={setNewEmail}
          autoCapitalize="none"
          keyboardType="email-address"
          autoComplete="email"
        />
        <Button
          small
          kind="secondary"
          label="Send confirmation link"
          busy={busy === 'email'}
          disabled={!/^\S+@\S+\.\S+$/.test(newEmail.trim())}
          onPress={() =>
            run('email', async () => {
              const { error } = await supabase.auth.updateUser(
                { email: newEmail.trim() },
                { emailRedirectTo: Linking.createURL('confirmed') },
              );
              if (error) throw new Error(error.message);
              setNewEmail('');
              return 'Check your new inbox: the change takes effect once you tap the link there.';
            })
          }
        />
        <Divider />
        <Field
          label="Change password"
          placeholder="New password (at least 6 characters)"
          value={newPassword}
          onChangeText={setNewPassword}
          secureTextEntry
          autoComplete="new-password"
        />
        <Button
          small
          kind="secondary"
          label="Save new password"
          busy={busy === 'password'}
          disabled={newPassword.length < 6}
          onPress={() =>
            run('password', async () => {
              const { error } = await supabase.auth.updateUser({ password: newPassword });
              if (error) throw new Error(error.message);
              setNewPassword('');
              return 'Password changed.';
            })
          }
        />
      </Card>

      <Card style={{ gap: scale(12) }}>
        <Label>New volume alerts</Label>
        <T size={15} weight="600">
          Email
        </T>
        <View style={{ flexDirection: 'row', gap: Spacing.two, flexWrap: 'wrap' }}>
          <Chip label="On" selected={settings?.email_alerts !== false} onPress={() => update({ email_alerts: true })} />
          <Chip
            label="Off"
            selected={settings?.email_alerts === false}
            onPress={() => update({ email_alerts: false })}
          />
        </View>
        <Divider />
        <T size={15} weight="600">
          How often
        </T>
        <View style={{ flexDirection: 'row', gap: Spacing.two, flexWrap: 'wrap' }}>
          <Chip
            label="Right away"
            selected={settings?.alert_frequency !== 'weekly'}
            onPress={() => update({ alert_frequency: 'instant' })}
          />
          <Chip
            label="Weekly digest"
            selected={settings?.alert_frequency === 'weekly'}
            onPress={() => update({ alert_frequency: 'weekly' })}
          />
        </View>
        <Divider />
        <T size={15} weight="600">
          Wishlisted series
        </T>
        <View style={{ flexDirection: 'row', gap: Spacing.two, flexWrap: 'wrap' }}>
          <Chip
            label="Alert me too"
            selected={settings?.wishlist_alerts !== false}
            onPress={() => void switchWishlistAlerts(true)}
          />
          <Chip
            label="Collection only"
            selected={settings?.wishlist_alerts === false}
            onPress={() => void switchWishlistAlerts(false)}
          />
        </View>
        <T size={13} secondary>
          Alerts can also be switched for one series on its page. This setting leaves those alone.
        </T>
        <ErrorText error={wishlistError} />
        <Divider />
        <T size={15} weight="600">
          Phone notifications
        </T>
        {push === 'off' ? (
          <Pressable onPress={() => SystemLinking.openSettings()} accessibilityRole="button">
            <T size={14} color={theme.accent}>
              Off on this phone. Tap to allow them in settings ›
            </T>
          </Pressable>
        ) : (
          <T size={14} secondary>
            {push === 'on' ? 'On for this phone.' : 'Only in the phone app.'}
          </T>
        )}
      </Card>

      <Card style={{ gap: scale(12) }}>
        <Label>Search</Label>
        <T size={15} weight="600">
          Adult (18+) titles
        </T>
        <View style={{ flexDirection: 'row', gap: Spacing.two, flexWrap: 'wrap' }}>
          <Chip label="Show" selected={settings?.hide_adult !== true} onPress={() => update({ hide_adult: false })} />
          <Chip label="Hide" selected={settings?.hide_adult === true} onPress={() => update({ hide_adult: true })} />
        </View>
      </Card>

      <Card style={{ gap: scale(12) }}>
        <Label>Your data</Label>
        <Button
          small
          kind="secondary"
          label={busy === 'export' ? 'Preparing spreadsheet…' : 'Export to spreadsheet'}
          disabled={busy === 'export'}
          onPress={() => run('export', exportCollection)}
        />
        {confirmDelete ? (
          <>
            <T size={14} color={theme.gap}>
              This deletes your account, library and alerts for good. It can&apos;t be undone.
            </T>
            <Button
              small
              kind="danger"
              label="Yes, delete my account"
              busy={busy === 'delete'}
              onPress={() => run('delete', async () => (await deleteMyAccount(), null))}
            />
            <Button small kind="secondary" label="Keep my account" onPress={() => setConfirmDelete(false)} />
          </>
        ) : (
          <Button small kind="danger" label="Delete my account" onPress={() => setConfirmDelete(true)} />
        )}
      </Card>
    </Screen>
  );
}
