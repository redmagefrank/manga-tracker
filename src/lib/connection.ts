// Whether the app can reach its server right now, judged by its own requests (a phone can show
// full bars and still get nothing through), so no extra piece is needed in the installed app.

import { useSyncExternalStore } from 'react';

let offline = false;
let reconnects = 0;
const listeners = new Set<() => void>();

function setOffline(next: boolean) {
  if (next === offline) return;
  offline = next;
  if (!next) reconnects += 1;
  listeners.forEach((l) => l());
}

const subscribe = (l: () => void) => {
  listeners.add(l);
  return () => {
    listeners.delete(l);
  };
};

/** True from the first request that got no answer until one does. */
export const useOffline = () => useSyncExternalStore(subscribe, () => offline, () => false);

export const isOffline = () => offline;

/** Goes up each time the signal comes back: a key for pictures, so ones that failed are tried again. */
export const useReconnects = () => useSyncExternalStore(subscribe, () => reconnects, () => 0);

/** Thrown in place of the phone's own wording when a request got no answer. */
export class NoSignalError extends Error {
  constructor() {
    super('No signal right now, so that didn’t go through. Try again once you’re connected.');
    this.name = 'NoSignalError';
  }
}

const NO_ANSWER = /network request failed|failed to fetch|fetch failed|load failed|networkerror|aborterror|aborted|offline/i;
export const isNoAnswer = (message: string) => NO_ANSWER.test(message);

// With one bar of signal a request can hang for minutes. Reads, sign-in checks and changes to
// your own shelf give up after this; lookups and other server work can rightly take longer.
const GIVE_UP_MS = 30_000;

export function givesUp(url: string, method: string): boolean {
  if (/\/rest\/v1\/rpc\/|\/functions\/v1\/|\/storage\/v1\//.test(url)) return false;
  return method === 'GET' || method === 'HEAD' || /\/rest\/v1\/user_|\/auth\/v1\/token/.test(url);
}

/** The app's requests to Supabase go through here. */
export const watchedFetch: typeof fetch = async (input, init) => {
  const url = typeof input === 'string' ? input : 'url' in input ? input.url : input.href;
  const stop = new AbortController();
  const caller = init?.signal;
  if (caller?.aborted) stop.abort();
  const forward = () => stop.abort();
  caller?.addEventListener('abort', forward);
  const timer = givesUp(url, (init?.method ?? 'GET').toUpperCase()) ? setTimeout(forward, GIVE_UP_MS) : undefined;
  try {
    const res = await fetch(input, { ...init, signal: stop.signal });
    setOffline(false);
    return res;
  } catch (e) {
    // Called off by the app itself: says nothing about the signal.
    if (!caller?.aborted) setOffline(true);
    throw e;
  } finally {
    clearTimeout(timer);
    caller?.removeEventListener('abort', forward);
  }
};
