import { useEffect, useState } from 'react';
import type { User } from '@supabase/supabase-js';
import { supabase } from '@/integrations/supabase/client';

export interface AuthState {
  user: User | null;
  isAdmin: boolean;
  loading: boolean;
}

export const ALLOWED_EMAIL = 'rajashwin2017@gmail.com';

const isAllowedUser = (candidate: User | null) =>
  candidate?.email?.toLowerCase() === ALLOWED_EMAIL;

export function useAuth() {
  const [user, setUser]       = useState<User | null>(null);
  const [isAdmin, setIsAdmin] = useState(false);
  const [loading, setLoading] = useState(true);

  const fetchAdminFlag = async (userId: string) => {
    const { data } = await supabase
      .from('profiles' as any)
      .select('is_admin')
      .eq('id', userId)
      .single();
    setIsAdmin((data as any)?.is_admin === true);
  };

  const acceptUser = (candidate: User | null) => {
    if (!isAllowedUser(candidate)) {
      setUser(null);
      setIsAdmin(false);
      return null;
    }
    setUser(candidate);
    return candidate;
  };

  useEffect(() => {
    supabase.auth.getUser().then(({ data }) => {
      const u = acceptUser(data.user);
      if (u) {
        fetchAdminFlag(u.id).finally(() => setLoading(false));
      } else {
        setLoading(false);
      }
    });

    const { data: { subscription } } = supabase.auth.onAuthStateChange((_event, session) => {
      const u = acceptUser(session?.user ?? null);
      if (u) {
        fetchAdminFlag(u.id);
      } else {
        setIsAdmin(false);
      }
    });

    return () => subscription.unsubscribe();
  }, []);

  const signIn = (email: string, password: string) => {
    if (email.trim().toLowerCase() !== ALLOWED_EMAIL) {
      return Promise.resolve({
        data: { user: null, session: null },
        error: { message: 'This account is not authorised to access Zen Chef.' } as never,
      });
    }
    return supabase.auth.signInWithPassword({ email, password });
  };

  const signOut = async () => {
    await supabase.auth.signOut();
    setIsAdmin(false);
  };

  return { user, isAdmin, loading, signIn, signOut };
}
