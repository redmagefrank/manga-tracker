// Phone notifications for new-volume alerts. When you're signed in, the app asks once for
// permission, then saves this phone's Expo push token in Supabase (push_tokens). The alert
// job sends to it along with the daily email. Tapping a notification opens the series.

import Constants, { ExecutionEnvironment } from 'expo-constants';
import * as Device from 'expo-device';
import * as Notifications from 'expo-notifications';
import { AndroidImportance } from 'expo-notifications';
import { router } from 'expo-router';
import { useEffect, useState } from 'react';
import { AppState, Platform } from 'react-native';

import { supabase } from './supabase';

export type PushStatus = 'on' | 'off' | 'unavailable';

Notifications.setNotificationHandler({
  handleNotification: async () => ({
    shouldPlaySound: true,
    shouldSetBadge: false,
    shouldShowBanner: true,
    shouldShowList: true,
  }),
});

// Expo Go can't receive push notifications on Android, and emulators without Google Play can't either.
const pushSupported = Device.isDevice && Constants.executionEnvironment !== ExecutionEnvironment.StoreClient;
let currentToken: string | null = null;

async function register(askIfNeeded: boolean): Promise<PushStatus> {
  if (!pushSupported) return 'unavailable';
  if (Platform.OS === 'android') {
    await Notifications.setNotificationChannelAsync('new-volumes', {
      name: 'New volumes',
      description: 'New English volumes announced or out now, for series you follow',
      importance: AndroidImportance.HIGH,
    });
  }
  let { status } = await Notifications.getPermissionsAsync();
  if (status !== 'granted' && askIfNeeded) status = (await Notifications.requestPermissionsAsync()).status;
  if (status !== 'granted') return 'off';
  const projectId = Constants.expoConfig?.extra?.eas?.projectId ?? Constants.easConfig?.projectId;
  if (!projectId) return 'unavailable';
  const token = (await Notifications.getExpoPushTokenAsync({ projectId })).data;
  currentToken = token;
  // The phone's own Firebase token too, for testing notifications straight against Google.
  const device = await Notifications.getDevicePushTokenAsync().catch(() => null);
  const { error } = await supabase.rpc('register_push_token', {
    p_token: token,
    p_platform: Platform.OS,
    p_device_token: typeof device?.data === 'string' ? device.data : null,
  });
  if (error) console.warn('Could not save the notification token:', error.message);
  return 'on';
}

/**
 * Registers this phone for notifications while signed in, opens the right screen when a
 * notification is tapped, and reports whether notifications are on. Re-checks when the app
 * comes back to the front, in case they were turned on in the phone's settings.
 */
let lastStatus: PushStatus = 'unavailable';
/** The phone notification state last seen by usePushNotifications (for Account settings). */
export function pushStatus(): PushStatus {
  return lastStatus;
}

export function usePushNotifications(signedIn: boolean): PushStatus {
  const [status, setStatus] = useState<PushStatus>('unavailable');
  const response = Notifications.useLastNotificationResponse();

  useEffect(() => {
    if (!signedIn) return;
    let asked = false;
    const check = () => {
      register(!asked)
        .then((st) => {
          lastStatus = st;
          setStatus(st);
        })
        .catch((e) => console.warn('Notification setup failed:', e));
      asked = true;
    };
    check();
    const sub = AppState.addEventListener('change', (s) => s === 'active' && check());
    return () => sub.remove();
  }, [signedIn]);

  useEffect(() => {
    if (!signedIn || !response || response.actionIdentifier !== Notifications.DEFAULT_ACTION_IDENTIFIER) return;
    const url = response.notification.request.content.data?.url;
    if (typeof url === 'string' && url.startsWith('/series/')) router.push(url as never);
    Notifications.clearLastNotificationResponseAsync();
  }, [signedIn, response]);

  return status;
}

/** Signs out, and stops notifications to this phone for this account first. */
export async function signOutEverywhere(signOut: () => Promise<unknown>) {
  if (currentToken) await supabase.from('push_tokens').delete().eq('token', currentToken);
  currentToken = null;
  await signOut();
}
