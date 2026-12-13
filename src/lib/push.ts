// Phone notifications live in push.native.ts. On the web there's nothing to register: the
// web version gets alerts by email only.

export type PushStatus = 'on' | 'off' | 'unavailable';

/** Phone notification state, for a status line. Always 'unavailable' on the web. */
export function usePushNotifications(_signedIn: boolean): PushStatus {
  return 'unavailable';
}

/** The phone notification state: always 'unavailable' on the web. */
export function pushStatus(): PushStatus {
  return 'unavailable';
}

/** Signs out. On a phone this also stops notifications to this phone for this account. */
export async function signOutEverywhere(signOut: () => Promise<unknown>) {
  await signOut();
}
