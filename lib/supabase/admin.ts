import { createClient, type SupabaseClient } from "@supabase/supabase-js";

let adminClientSingleton: SupabaseClient | null = null;

export function getSupabaseAdmin(): SupabaseClient {
  if (adminClientSingleton) {
    return adminClientSingleton;
  }

  const supabaseUrl =
    process.env.NEXT_PUBLIC_SUPABASE_URL ||
    "https://placeholder-supabase-url.supabase.co";
  // Prefer service role key if present, fallback to anon key for development
  const serviceKey =
    process.env.SUPABASE_SERVICE_ROLE_KEY ||
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY ||
    "placeholder-service-key";

  adminClientSingleton = createClient(supabaseUrl, serviceKey, {
    auth: {
      persistSession: false,
      autoRefreshToken: false,
      detectSessionInUrl: false,
    },
  });

  return adminClientSingleton;
}
