import { createClient } from "@supabase/supabase-js";

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL || "https://placeholder-supabase-url.supabase.co";
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || "placeholder-anon-key";

// Stateless anonymous client for public data reads (services, API routes, sitemap).
// Auth/session handling belongs to lib/supabase/client.ts (browser) and
// lib/supabase/server.ts. Without these options this client also tried to persist
// a session and parse OAuth `?code=` from the URL in the browser, racing the real
// auth client and triggering "Multiple GoTrueClient instances" warnings.
export const supabase = createClient(supabaseUrl, supabaseAnonKey, {
  auth: {
    persistSession: false,
    autoRefreshToken: false,
    detectSessionInUrl: false,
    storageKey: "cgs-public-anon",
  },
});

export const isSupabaseConfigured = () => {
  return Boolean(process.env.NEXT_PUBLIC_SUPABASE_URL && process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY);
};
