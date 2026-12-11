import { useFocusEffect } from 'expo-router';
import { useCallback, useState } from 'react';

import { loadLibrary, type LibraryEntry } from './data';

/** Loads the library and reloads it whenever the screen regains focus. */
export function useLibrary() {
  const [library, setLibrary] = useState<LibraryEntry[] | null>(null);
  const [error, setError] = useState<string | null>(null);

  const reload = useCallback(async () => {
    try {
      setLibrary(await loadLibrary());
      setError(null);
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e));
    }
  }, []);

  useFocusEffect(
    useCallback(() => {
      reload();
    }, [reload]),
  );

  return { library, error, reload };
}
