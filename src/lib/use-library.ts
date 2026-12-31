import { useFocusEffect } from 'expo-router';
import { useCallback, useRef, useState } from 'react';

import { useAuth } from './auth';
import { isOffline, NoSignalError } from './connection';
import { loadLibrary, loadWishlist, type LibraryEntry } from './data';
import type { Shelf } from './saved-copy';
import { keepCovers } from './keep-covers';
import { shelfCopy } from './shelf-copy';
import { useRetry } from './use-retry';

const LOAD = { library: loadLibrary, wishlist: loadWishlist };

// The wishlist's saved copy is made along with the library's, once each time the app opens, so it
// is there even if you haven't been to that tab.
let wishlistKept: string | undefined;
function keepWishlist(userId: string | undefined) {
  if (wishlistKept === userId) return;
  wishlistKept = userId;
  loadWishlist().then(keepCovers, () => {
    wishlistKept = undefined;
  });
}

/**
 * Loads one of your lists, and reloads it whenever the screen regains focus. The phone's saved
 * copy shows first (`savedAt` says when it's from) and stays up when the server can't be reached.
 */
export function useShelf(shelf: Shelf) {
  const userId = useAuth().session?.user.id;
  const [entries, setEntries] = useState<LibraryEntry[] | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [savedAt, setSavedAt] = useState<string | null>(null);
  const [waiting, setWaiting] = useState(false);
  // Only the newest load may change the screen.
  const latest = useRef(0);
  const loaded = useRef(false);

  const reload = useCallback(async () => {
    const mine = ++latest.current;
    const showSaved = async () => {
      const saved = userId ? await shelfCopy.read(shelf, userId) : null;
      if (!saved || mine !== latest.current) return;
      setEntries(saved.entries);
      setSavedAt(saved.at);
    };
    // Known to be offline: no waiting for this load to fail too.
    if (!loaded.current || isOffline()) await showSaved();
    try {
      const fresh = await LOAD[shelf]();
      if (mine !== latest.current) return;
      loaded.current = true;
      setEntries(fresh);
      keepCovers(fresh);
      if (shelf === 'library') keepWishlist(userId);
      setSavedAt(null);
      setError(null);
      setWaiting(false);
    } catch (e) {
      // The copy has every change made since this list was last loaded.
      await showSaved();
      if (mine !== latest.current) return;
      loaded.current = false;
      const noSignal = e instanceof NoSignalError;
      setWaiting(noSignal);
      setError(noSignal ? null : e instanceof Error ? e.message : String(e));
    }
  }, [shelf, userId]);

  useFocusEffect(
    useCallback(() => {
      void reload();
    }, [reload]),
  );
  useRetry(waiting, reload);

  return { entries, error, savedAt, waiting, reload };
}

/** The series you collect (see useShelf). */
export function useLibrary() {
  const { entries, ...rest } = useShelf('library');
  return { library: entries, ...rest };
}
