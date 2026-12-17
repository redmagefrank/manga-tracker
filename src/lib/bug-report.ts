// "Report a bug" from the ☰ menu: saves the report (with an optional screenshot and the app
// version and phone it came from) and asks the server to email it to the app's owner.

import { requireOptionalNativeModule } from 'expo';
import * as Device from 'expo-device';
import { Platform } from 'react-native';

import { appVersionLabel } from '@/components/app-version';
import { supabase } from './supabase';

export type Screenshot = { base64: string; uri: string; mimeType: string };

/** What can be wrong with a series ("Report a problem"); the email shows the label. */
export const SERIES_PROBLEMS = [
  { key: 'missing_volumes', label: 'Missing volumes' },
  { key: 'wrong_cover', label: 'Wrong cover' },
  { key: 'wrong_details', label: 'Wrong title or details' },
  { key: 'other', label: 'Something else' },
] as const;
export type SeriesProblem = (typeof SERIES_PROBLEMS)[number]['key'];

/** False on phones whose installed app predates the screenshot picker (it comes with the next build). */
export const canAttachScreenshot = () =>
  Platform.OS === 'web' || Boolean(requireOptionalNativeModule('ExponentImagePicker'));

/** Lets the person pick a screenshot from their photos. Null if they cancel. */
export async function pickScreenshot(): Promise<Screenshot | null> {
  if (!canAttachScreenshot()) return null;
  const ImagePicker = await import('expo-image-picker');
  const res = await ImagePicker.launchImageLibraryAsync({ mediaTypes: ['images'], quality: 0.6, base64: true });
  const a = res.canceled ? null : res.assets[0];
  if (!a?.base64) return null;
  return { base64: a.base64, uri: a.uri, mimeType: a.mimeType ?? 'image/jpeg' };
}

export function deviceLabel(): string {
  if (Platform.OS === 'web') return 'Web browser';
  return [Device.manufacturer, Device.modelName, Device.osName && `${Device.osName} ${Device.osVersion ?? ''}`.trim()]
    .filter(Boolean)
    .join(' · ');
}

/** Saves the report and emails it. Returns once it's saved, even if the email has to wait. */
export async function sendBugReport(
  message: string,
  screenshot: Screenshot | null,
  /** From a series page's "Report a problem": which series, and what's wrong with it. */
  about?: { seriesId: string; problem: SeriesProblem },
): Promise<void> {
  const { data: auth } = await supabase.auth.getUser();
  const userId = auth.user?.id;
  if (!userId) throw new Error('Sign in to send a report.');

  let screenshotPath: string | null = null;
  if (screenshot) {
    const ext = screenshot.mimeType.includes('png') ? 'png' : 'jpg';
    const path = `${userId}/${Date.now()}.${ext}`;
    const bytes = Uint8Array.from(atob(screenshot.base64), (c) => c.charCodeAt(0));
    const { error } = await supabase.storage
      .from('bug-screenshots')
      .upload(path, bytes, { contentType: screenshot.mimeType, upsert: false });
    if (error) throw new Error(`Couldn't upload the screenshot: ${error.message}`);
    screenshotPath = path;
  }

  const { data, error } = await supabase
    .from('bug_reports')
    .insert({
      message: message.trim(),
      screenshot_path: screenshotPath,
      app_version: appVersionLabel(),
      device: deviceLabel(),
      platform: Platform.OS,
      ...(about ? { series_id: about.seriesId, problem: about.problem } : {}),
    })
    .select('id')
    .single();
  if (error) throw new Error(error.message);
  // Emailed now; if that fails, the hourly job sends it later.
  await supabase.functions.invoke('bug-report', { body: { id: data.id } }).catch(() => null);
}
