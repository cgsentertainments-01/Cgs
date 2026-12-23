"use client";

import React, { createContext, useContext, useEffect, useState, useMemo, useCallback } from "react";
import { User, Session } from "@supabase/supabase-js";
import { createClient } from "@/lib/supabase/client";
import { AuthContextType, AdminProfile } from "@/types/auth";
import { useRouter } from "next/navigation";

const AuthContext = createContext<AuthContextType | undefined>(undefined);

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [user, setUser] = useState<User | null>(null);
  const [adminProfile, setAdminProfile] = useState<AdminProfile | null>(null);
  const [session, setSession] = useState<Session | null>(null);
  const [loading, setLoading] = useState<boolean>(true);

  // Single stable Supabase client instance
  const supabase = useMemo(() => createClient(), []);
  const router = useRouter();

  const fetchedUserRef = React.useRef<string | null>(null);
  const inFlightFetchRef = React.useRef<{ userId: string; promise: Promise<AdminProfile | null> } | null>(null);
  // Mirror of adminProfile so fetchAdminProfile can stay referentially stable.
  // (Depending on adminProfile directly re-created the callback on every profile change,
  // which tore down and re-subscribed the auth listener and re-fired INITIAL_SESSION.)
  const adminProfileRef = React.useRef<AdminProfile | null>(null);
  adminProfileRef.current = adminProfile;

  // Helper to fetch matching admin profile from public.admins
  const fetchAdminProfile = useCallback(
    async (authUser: User | null, force = false): Promise<AdminProfile | null> => {
      if (!authUser) {
        fetchedUserRef.current = null;
        inFlightFetchRef.current = null;
        setAdminProfile(null);
        return null;
      }

      if (!force && fetchedUserRef.current === authUser.id && adminProfileRef.current) {
        return adminProfileRef.current;
      }

      // Deduplicate concurrent fetches for the same user so signInWithEmail and
      // onAuthStateChange wait on the same query instead of returning a stale null.
      if (!force && inFlightFetchRef.current?.userId === authUser.id) {
        return inFlightFetchRef.current.promise;
      }

      const promise = (async (): Promise<AdminProfile | null> => {
        try {
          const emailFilter = authUser.email ? `,email.ilike.${authUser.email}` : "";
          const { data, error } = await supabase
            .from("admins")
            .select("id, auth_user_id, name, email, phone, role, avatar, is_active, last_login")
            .or(`auth_user_id.eq.${authUser.id},id.eq.${authUser.id}${emailFilter}`)
            .maybeSingle();

          if (error) {
            console.warn("Notice: Querying public.admins profile:", error.message);
          }

          if (data) {
            fetchedUserRef.current = authUser.id;
            const profile: AdminProfile = {
              id: data.id,
              auth_user_id: data.auth_user_id,
              name: data.name || authUser.user_metadata?.full_name || authUser.email || "Admin",
              email: data.email || authUser.email || "",
              phone: data.phone,
              role: data.role || "admin",
              avatar: data.avatar || authUser.user_metadata?.avatar_url,
              is_active: Boolean(data.is_active),
              last_login: data.last_login,
            };
            setAdminProfile(profile);
            return profile;
          } else {
            fetchedUserRef.current = null;
            setAdminProfile(null);
            return null;
          }
        } catch (err) {
          console.error("Failed to fetch admin profile:", err);
          fetchedUserRef.current = null;
          setAdminProfile(null);
          return null;
        } finally {
          if (inFlightFetchRef.current?.userId === authUser.id) {
            inFlightFetchRef.current = null;
          }
        }
      })();

      inFlightFetchRef.current = { userId: authUser.id, promise };
      return promise;
    },
    [supabase]
  );

  const refreshAdminProfile = useCallback(async () => {
    const {
      data: { user: currentUser },
    } = await supabase.auth.getUser();
    return await fetchAdminProfile(currentUser, true);
  }, [supabase, fetchAdminProfile]);

  useEffect(() => {
    let cancelled = false;
    // Listen to Auth state changes (handles initial session & updates)
    const {
      data: { subscription },
    } = supabase.auth.onAuthStateChange((event, currentSession) => {
      setSession(currentSession);
      const authUser = currentSession?.user ?? null;
      setUser(authUser);

      if (authUser) {
        // Never await Supabase calls inside onAuthStateChange: the callback runs while the
        // auth lock is held, and a nested query can deadlock (app stuck "loading", often
        // after switching tabs). Defer the profile lookup to the next tick instead.
        const force = event === "SIGNED_IN" || event === "USER_UPDATED";
        setTimeout(() => {
          if (cancelled) return;
          fetchAdminProfile(authUser, force).finally(() => {
            if (!cancelled) setLoading(false);
          });
        }, 0);
      } else {
        fetchedUserRef.current = null;
        setAdminProfile(null);
        setLoading(false);
      }
    });

    return () => {
      cancelled = true;
      subscription.unsubscribe();
    };
  }, [supabase, fetchAdminProfile]);

  // Google OAuth Trigger
  const signInWithGoogle = async () => {
    const origin = typeof window !== "undefined" ? window.location.origin : "";
    const { error } = await supabase.auth.signInWithOAuth({
      provider: "google",
      options: {
        redirectTo: `${origin}/`,
        queryParams: {
          access_type: "offline",
          prompt: "consent",
        },
      },
    });

    if (error) {
      throw error;
    }
  };

  // Email Sign In with Supabase Auth + Admin Authorization
  const signInWithEmail = async (email: string, password: string) => {
    const cleanEmail = email.trim().toLowerCase();

    // 1. Supabase Authentication
    const { data: authData, error: authError } = await supabase.auth.signInWithPassword({
      email: cleanEmail,
      password,
    });

    if (authError || !authData.user) {
      return { error: authError || new Error("Authentication failed."), adminCode: undefined };
    }

    // 2. Query public.admins profile (force fresh check on login)
    const profile = await fetchAdminProfile(authData.user, true);

    if (!profile) {
      return {
        error: new Error("Your account is authenticated but is not authorized as an administrator. Please contact the system administrator."),
        adminCode: "not_found" as const,
      };
    }

    if (!profile.is_active) {
      return {
        error: new Error("Your admin account is inactive. Please contact the system administrator."),
        adminCode: "inactive" as const,
      };
    }

    // Update last_login timestamp in background if column exists
    try {
      await supabase
        .from("admins")
        .update({ last_login: new Date().toISOString() })
        .eq("id", profile.id);
    } catch {
      // Ignore background timestamp update error
    }

    return { error: null, adminCode: "ok" as const };
  };

  // Email Sign Up
  const signUpWithEmail = async (
    email: string,
    password: string,
    fullName: string,
    phone?: string
  ) => {
    const { error } = await supabase.auth.signUp({
      email,
      password,
      options: {
        data: {
          full_name: fullName,
          phone: phone || "",
        },
      },
    });

    return { error };
  };

  // Sign Out
  const signOut = async () => {
    await supabase.auth.signOut();
    setUser(null);
    setSession(null);
    setAdminProfile(null);
    router.push("/admin/login");
  };

  // Reset Password for Email
  const resetPasswordForEmail = async (email: string) => {
    const origin = typeof window !== "undefined" ? window.location.origin : "";
    const { error } = await supabase.auth.resetPasswordForEmail(email, {
      redirectTo: `${origin}/reset-password`,
    });
    return { error };
  };

  // Update Password
  const updatePassword = async (newPassword: string) => {
    const { error } = await supabase.auth.updateUser({
      password: newPassword,
    });
    return { error };
  };

  // Resend Email Confirmation Link
  const resendConfirmationEmail = async (email: string) => {
    const origin = typeof window !== "undefined" ? window.location.origin : "";
    const { error } = await supabase.auth.resend({
      type: "signup",
      email,
      options: {
        emailRedirectTo: `${origin}/`,
      },
    });
    return { error };
  };

  const isAdmin = Boolean(user && adminProfile && adminProfile.is_active === true);

  // Action functions only close over stable values (supabase client, router, stable
  // callbacks), so keep them in a ref and memoize the context value on real state only.
  // This stops every consumer (Navbar, MobileNav, NotificationBell, ...) re-rendering
  // whenever the provider re-renders for unrelated reasons.
  const actions = {
    signInWithGoogle,
    signInWithEmail,
    signUpWithEmail,
    signOut,
    resetPasswordForEmail,
    updatePassword,
    resendConfirmationEmail,
    refreshAdminProfile,
  };
  const actionsRef = React.useRef(actions);
  actionsRef.current = actions;

  const value = useMemo<AuthContextType>(
    () => ({
      user,
      adminProfile,
      isAdmin,
      session,
      loading,
      signInWithGoogle: (...a) => actionsRef.current.signInWithGoogle(...a),
      signInWithEmail: (...a) => actionsRef.current.signInWithEmail(...a),
      signUpWithEmail: (...a) => actionsRef.current.signUpWithEmail(...a),
      signOut: (...a) => actionsRef.current.signOut(...a),
      resetPasswordForEmail: (...a) => actionsRef.current.resetPasswordForEmail(...a),
      updatePassword: (...a) => actionsRef.current.updatePassword(...a),
      resendConfirmationEmail: (...a) => actionsRef.current.resendConfirmationEmail(...a),
      refreshAdminProfile: (...a) => actionsRef.current.refreshAdminProfile(...a),
    }),
    [user, adminProfile, isAdmin, session, loading]
  );

  return (
    <AuthContext.Provider value={value}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const context = useContext(AuthContext);
  if (context === undefined) {
    throw new Error("useAuth must be used within an AuthProvider");
  }
  return context;
}

