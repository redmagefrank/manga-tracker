import type { Session } from '@supabase/supabase-js';
import { createContext, useContext, useEffect, useState, type ReactNode } from 'react';

import { supabase, supabaseConfigured } from './supabase';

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
    supabase.auth.getSession().then(({ data }) => setState({ session: data.session, loading: false }));
    const { data } = supabase.auth.onAuthStateChange((_event, session) => setState({ session, loading: false }));
    return () => data.subscription.unsubscribe();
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
