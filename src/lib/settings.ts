// Account settings kept in the database (user_settings), one row per person.

import { useCallback, useEffect, useState } from 'react';

import { supabase } from './supabase';

export type Settings = {
  email_alerts: boolean;
  alert_frequency: 'instant' | 'weekly';
  hide_adult: boolean;
  /** New-volume alerts for wishlisted series. */
  wishlist_alerts: boolean;
};

export const DEFAULT_SETTINGS: Settings = {
  email_alerts: true,
  alert_frequency: 'instant',
  hide_adult: false,
  wishlist_alerts: true,
};

export async function loadSettings(): Promise<Settings> {
  const { data, error } = await supabase.from('user_settings').select('*').maybeSingle();
  // Before the settings migration has run there is no table: the defaults apply.
  if (error || !data) return DEFAULT_SETTINGS;
  return { ...DEFAULT_SETTINGS, ...(data as Partial<Settings>) };
}

export async function saveSettings(patch: Partial<Settings>): Promise<void> {
  const { data } = await supabase.auth.getUser();
  if (!data.user) throw new Error('Not signed in');
  const { error } = await supabase
    .from('user_settings')
    .upsert({ user_id: data.user.id, ...patch, updated_at: new Date().toISOString() }, { onConflict: 'user_id' });
  if (error) throw new Error(error.message);
}

/** The settings, and a setter that shows the change at once and saves it in the background. */
export function useSettings() {
  const [settings, setSettings] = useState<Settings | null>(null);
  const [error, setError] = useState<string | null>(null);
  useEffect(() => {
    void loadSettings().then(setSettings);
  }, []);
  /** True once saved; when it couldn't be, the old setting is shown again with the error. */
  const update = useCallback(async (patch: Partial<Settings>): Promise<boolean> => {
    setSettings((s) => ({ ...(s ?? DEFAULT_SETTINGS), ...patch }));
    try {
      await saveSettings(patch);
      setError(null);
      return true;
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e));
      setSettings(await loadSettings());
      return false;
    }
  }, []);
  return { settings, update, error };
}

/** Deletes the signed-in person's account and everything of theirs, then signs out. */
export async function deleteMyAccount(): Promise<void> {
  const { error } = await supabase.rpc('delete_my_account');
  if (error) throw new Error(error.message);
  await supabase.auth.signOut({ scope: 'local' });
}
