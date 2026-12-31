import { useFocusEffect } from 'expo-router';
import { useCallback } from 'react';
import { AppState } from 'react-native';

const RETRY_MS = 15_000;

/** While `waiting` for the server, tries `load` again every so often and on coming back to the app. */
export function useRetry(waiting: boolean, load: () => Promise<unknown>) {
  useFocusEffect(
    useCallback(() => {
      if (!waiting) return;
      // Tries also start here, so one still hanging isn't piled onto.
      let running = false;
      const again = () => {
        if (running) return;
        running = true;
        void load().finally(() => {
          running = false;
        });
      };
      const timer = setInterval(again, RETRY_MS);
      const sub = AppState.addEventListener('change', (s) => s === 'active' && again());
      return () => {
        clearInterval(timer);
        sub.remove();
      };
    }, [waiting, load]),
  );
}
