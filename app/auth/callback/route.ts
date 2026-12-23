import { NextResponse } from "next/server";
import { createClient } from "@/lib/supabase/server";
import { safeInternalPath } from "@/lib/safe-redirect";

export async function GET(request: Request) {
  const { searchParams, origin } = new URL(request.url);
  const code = searchParams.get("code");
  const next = safeInternalPath(searchParams.get("next"));

  if (code) {
    try {
      const supabase = await createClient();
      const { data } = await supabase.auth.exchangeCodeForSession(code);
      const user = data?.user;

      if (user && next === "/") {
        const emailFilter = user.email ? `,email.ilike.${user.email}` : "";
        const { data: adminRecord } = await supabase
          .from("admins")
          .select("id, is_active")
          .or(`auth_user_id.eq.${user.id},id.eq.${user.id}${emailFilter}`)
          .maybeSingle();

        if (adminRecord?.is_active === true) {
          return NextResponse.redirect(`${origin}/admin/dashboard`);
        }
      }
    } catch (err) {
      console.error("OAuth callback exchange error:", err);
    }
  }

  // Always safely redirect back home or next page
  return NextResponse.redirect(`${origin}${next}`);
}
