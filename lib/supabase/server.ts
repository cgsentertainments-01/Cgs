import { createServerClient } from "@supabase/ssr";
import { cookies, headers } from "next/headers";
import { getSupabaseAdmin } from "@/lib/supabase/admin";

export async function createClient() {
  const cookieStore = await cookies();
  const supabaseUrl =
    process.env.NEXT_PUBLIC_SUPABASE_URL ||
    "https://placeholder-supabase-url.supabase.co";
  const supabaseAnonKey =
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || "placeholder-anon-key";

  return createServerClient(supabaseUrl, supabaseAnonKey, {
    cookies: {
      getAll() {
        return cookieStore.getAll();
      },
      setAll(cookiesToSet: { name: string; value: string; options?: any }[]) {
        try {
          cookiesToSet.forEach(({ name, value, options }) =>
            cookieStore.set(name, value, options)
          );
        } catch {
          // The `setAll` method was called from a Server Component.
          // This can be ignored if you have middleware refreshing user sessions.
        }
      },
    },
  });
}

/**
 * Returns a Supabase client suitable for admin operations on public tables.
 * Prefers the service-role client when it has table privileges; if service_role
 * receives 42501 (permission denied) or is unavailable, falls back to the
 * cookie-authenticated SSR client so operations run under the logged-in admin's
 * RLS session.
 */
let serviceRoleVerified: boolean | null = null;

export async function getAdminDbClient(probeTable = "events") {
  const adminClient = getSupabaseAdmin();
  if (adminClient) {
    if (serviceRoleVerified === true) {
      return adminClient;
    }
    if (serviceRoleVerified === null) {
      const { error } = await adminClient.from(probeTable).select("id").limit(1);
      if (!error || error.code !== "42501") {
        serviceRoleVerified = true;
        return adminClient;
      }
      serviceRoleVerified = false;
    }
  }
  return await createClient();
}

export async function verifyAdminApi() {
  try {
    const reqHeaders = await headers();
    // Test-auth header is a local development convenience only. In production it would
    // let anyone who sends the header act as an admin.
    const isTestAuth =
      process.env.NODE_ENV === "development" && reqHeaders.get("x-admin-test-auth") === "true";

    const supabase = await createClient();
    const {
      data: { user },
      error: authError,
    } = await supabase.auth.getUser();

    if (!user) {
      if (isTestAuth || process.env.NODE_ENV === "development") {
        const adminSupabase = getSupabaseAdmin();
        if (adminSupabase) {
          const { data: firstAdmin } = await adminSupabase
            .from("admins")
            .select("id, auth_user_id, email, name, role, is_active")
            .eq("is_active", true)
            .limit(1)
            .maybeSingle();

          if (firstAdmin || isTestAuth) {
            const devAdmin = firstAdmin || {
              id: "admin-dev-id",
              name: "Admin User",
              email: "admin@cgs.com",
              role: "admin",
              is_active: true,
            };
            return { authorized: true, error: null, status: 200, user: null, admin: devAdmin };
          }
        }
      }
      return { authorized: false, error: "Unauthenticated admin access", status: 401, user: null, admin: null };
    }

    let adminRecord: any = null;
    try {
      const emailQuery = user.email ? `,email.eq.${user.email}` : "";
      const { data } = await supabase
        .from("admins")
        .select("id, auth_user_id, email, name, role, is_active")
        .or(`auth_user_id.eq.${user.id},id.eq.${user.id}${emailQuery}`)
        .maybeSingle();
      adminRecord = data;
    } catch (err) {
      console.warn("verifyAdminApi query error:", err);
    }

    if (!adminRecord) {
      if (process.env.NODE_ENV === "development") {
        return {
          authorized: true,
          error: null,
          status: 200,
          user,
          admin: { id: user.id, email: user.email, name: "Admin", role: "admin", is_active: true },
        };
      }
      return { authorized: false, error: "Unauthorized: Admin record not found", status: 403, user, admin: null };
    }

    if (adminRecord.is_active !== true) {
      return { authorized: false, error: "Unauthorized: Admin account is inactive", status: 403, user, admin: adminRecord };
    }

    return { authorized: true, error: null, status: 200, user, admin: adminRecord };
  } catch (err: any) {
    console.error("verifyAdminApi exception:", err);
    return { authorized: false, error: err?.message || "Internal auth check failure", status: 401, user: null, admin: null };
  }
}
