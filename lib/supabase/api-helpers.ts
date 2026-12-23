import { NextResponse } from "next/server";
import { verifyAdminApi } from "@/lib/supabase/server";

/**
 * Guard for admin-only API handlers. Returns a 401/403 JSON response when the caller
 * is not an active admin, or null when the request may proceed.
 *
 *   const denied = await requireAdmin();
 *   if (denied) return denied;
 */
export async function requireAdmin(): Promise<NextResponse | null> {
  const auth = await verifyAdminApi();
  if (auth.authorized) return null;
  return NextResponse.json({ error: auth.error || "Unauthorized" }, { status: auth.status || 401 });
}

/** True when the server has the env vars needed to reach Supabase. */
export function isSupabaseServerConfigured(): boolean {
  return Boolean(
    process.env.NEXT_PUBLIC_SUPABASE_URL &&
      (process.env.SUPABASE_SERVICE_ROLE_KEY || process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY)
  );
}

type SupabaseLikeError = { message?: string; code?: string; details?: string; hint?: string } | null | undefined;

/**
 * Turns a Supabase/PostgREST error into an HTTP status and an actionable message, so a
 * failing query says *why* it failed (in the server log and the JSON body) instead of a
 * bare 500.
 */
export function describeSupabaseError(error: SupabaseLikeError, table: string): { status: number; message: string } {
  const msg = error?.message || "Unknown database error";
  const code = error?.code || "";
  const blob = `${msg} ${error?.details || ""}`;

  if (/fetch failed|ENOTFOUND|ECONNREFUSED|ETIMEDOUT|getaddrinfo/i.test(blob)) {
    return {
      status: 503,
      message:
        "Cannot reach Supabase. Check NEXT_PUBLIC_SUPABASE_URL in .env.local / Vercel env and that the project is not paused.",
    };
  }
  if (/invalid api key|jwt|JWSError|No API key/i.test(blob) || code === "PGRST301") {
    return {
      status: 503,
      message:
        "Supabase rejected the API key. Update SUPABASE_SERVICE_ROLE_KEY / NEXT_PUBLIC_SUPABASE_ANON_KEY (e.g. after rotating keys) and restart the server.",
    };
  }
  if (code === "42P01" || code === "PGRST205" || /could not find the table|relation .* does not exist/i.test(msg)) {
    return {
      status: 500,
      message: `Database table "${table}" does not exist. Run the ${table} section of supabase/full_schema.sql in the Supabase SQL editor.`,
    };
  }
  if (code === "42703" || code === "PGRST204" || /column .* does not exist/i.test(msg)) {
    return {
      status: 500,
      message: `Database table "${table}" is missing a column the app expects (${msg}). Apply the ${table} definition from supabase/full_schema.sql.`,
    };
  }
  return { status: 500, message: msg };
}
