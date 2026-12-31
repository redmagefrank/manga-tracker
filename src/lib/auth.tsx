import type { Session } from '@supabase/supabase-js';
import { createContext, useContext, useEffect, useState, type ReactNode } from 'react';

import { shelfCopy } from './shelf-copy';
import { storedSession, supabase, supabaseConfigured } from './supabase';

type AuthState = { session: Session | null; loading: boolean };

const AuthContext = createContext<AuthState>({ session: null, loading: true });
const HoldContext = createContext<{ holding: boolean; setHolding: (hold: boolean) => void }>({
  holding: false,
  setHolding: () => {},
});

export function AuthProvider({ children }: { children: ReactNode }) {
  const [state, setState] = useState<AuthState>({ session: null, loading: supabaseConfigured });
  const [holding, setHolding] = useState(false);

  useEffect(() => {
    if (!supabaseConfigured) return;
    let heard = false;
    let gone = false;
    // The saved sign-in opens the app at once, with or without signal. If the server has since
    // ended it, SIGNED_OUT follows and the sign-in page shows.
    void storedSession().then((saved) => {
      if (saved && !heard && !gone) setState({ session: saved, loading: false });
    });
    const { data } = supabase.auth.onAuthStateChange((event, session) => {
      if (event === 'SIGNED_OUT') void shelfCopy.clear();
      if (session || event === 'SIGNED_OUT') {
        heard = true;
        setState({ session, loading: false });
        return;
      }
      // No sign-in, or one that couldn't be renewed without signal: the saved one tells which.
      void storedSession().then((saved) => {
        if (heard || gone) return;
        // Signed out while the app was starting: the copy goes too.
        if (!saved) void shelfCopy.clear();
        setState({ session: saved, loading: false });
      });
    });
    return () => {
      gone = true;
      data.subscription.unsubscribe();
    };
  }, []);

  return (
    <AuthContext.Provider value={state}>
      <HoldContext.Provider value={{ holding, setHolding }}>{children}</HoldContext.Provider>
    </AuthContext.Provider>
  );
}

export function useAuth() {
  return useContext(AuthContext);
}

/**
 * While a password reset is finishing, the reset code has already signed you in but the new
 * password isn't saved yet. Holding keeps the sign-in screen up until it is.
 */
export function useAuthHold() {
  return useContext(HoldContext);
}
