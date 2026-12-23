import { NextResponse } from "next/server";
import { getSupabaseAdmin } from "@/lib/supabase/admin";
import { createClient } from "@/lib/supabase/server";

export async function PATCH(
  request: Request,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const { id } = await params;
    if (!id) {
      return NextResponse.json({ success: false, error: "Notification ID is required" }, { status: 400 });
    }

    // Must be signed in, and may only mark (and see) their own notifications.
    // Previously any caller could mark any notification read and receive its contents.
    const supabaseServer = await createClient();
    const {
      data: { user },
    } = await supabaseServer.auth.getUser();
    if (!user) {
      return NextResponse.json({ success: false, error: "Unauthorized" }, { status: 401 });
    }

    const supabaseAdmin = getSupabaseAdmin();
    if (!supabaseAdmin) {
      return NextResponse.json({ success: false, error: "Database unavailable" }, { status: 500 });
    }

    // Same ownership rule as /api/notifications/read-all: user_id, or a participant
    // record with the user's email.
    let participantIds: string[] = [];
    if (user.email) {
      const { data: parts } = await supabaseAdmin
        .from("participants")
        .select("id")
        .ilike("email", user.email.toLowerCase());
      participantIds = (parts || []).map((p: { id: string }) => p.id);
    }
    const ownerFilter = [`user_id.eq.${user.id}`, ...(participantIds.length ? [`participant_id.in.(${participantIds.join(",")})`] : [])].join(",");

    const { data: updated, error } = await supabaseAdmin
      .from("notifications")
      .update({ is_read: true })
      .eq("id", id)
      .or(ownerFilter)
      .select()
      .maybeSingle();

    if (error) {
      console.error("PATCH /api/notifications/[id]/read error:", error);
      return NextResponse.json({ success: false, error: "Could not update notification" }, { status: 500 });
    }
    if (!updated) {
      return NextResponse.json({ success: false, error: "Notification not found" }, { status: 404 });
    }

    return NextResponse.json({ success: true, notification: updated });
  } catch (err: any) {
    console.error("PATCH /api/notifications/[id]/read exception:", err);
    return NextResponse.json({ success: false, error: "Internal server error" }, { status: 500 });
  }
}
