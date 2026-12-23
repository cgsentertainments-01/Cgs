import { getSupabaseAdmin } from "@/lib/supabase/admin";
import { supabase as clientSupabase } from "@/lib/supabase";
import { isSupabaseServerConfigured } from "@/lib/supabase/api-helpers";
import { DEFAULT_FALLBACK_EVENTS, DEFAULT_HERO_BANNERS } from "@/lib/default-data";
import { transformDbEvent } from "@/services/event.service";
import { isPublishedEvent, isUpcomingEvent } from "@/lib/event-lifecycle";
import { Banner } from "@/types/banner";

const GENERIC_CATEGORY_IMAGES: Record<string, string> = {
  dance: "https://images.unsplash.com/photo-1547153760-18fc86324498?auto=format&fit=crop&w=1200&q=85",
  modeling: "https://images.unsplash.com/photo-1515886657613-9f3515b0c78f?auto=format&fit=crop&w=1200&q=85",
  acting: "https://images.unsplash.com/photo-1460723237483-7a6dc9d0b212?auto=format&fit=crop&w=1200&q=85",
  singing: "https://images.unsplash.com/photo-1516450360452-9312f5e86fc7?auto=format&fit=crop&w=1200&q=85",
  music: "https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?auto=format&fit=crop&w=1200&q=85",
  photography: "https://images.unsplash.com/photo-1516035069371-29a1b244cc32?auto=format&fit=crop&w=1200&q=85",
  sports: "https://images.unsplash.com/photo-1461896836934-ffe607ba8211?auto=format&fit=crop&w=1200&q=85",
  cultural: "https://images.unsplash.com/photo-1514525253161-7a46d19cd819?auto=format&fit=crop&w=1200&q=85",
  corporate: "https://images.unsplash.com/photo-1511578314322-379afb476865?auto=format&fit=crop&w=1200&q=85",
  entertainment: "https://images.unsplash.com/photo-1470225620780-dba8ba36b745?auto=format&fit=crop&w=1200&q=85",
};

const DEFAULT_CATEGORIES = [
  {
    id: "11111111-1111-1111-1111-111111111111",
    name: "Dance",
    slug: "dance",
    description: "Stage Dance Competitions & Auditions",
    image: GENERIC_CATEGORY_IMAGES.dance,
    is_active: true,
    display_order: 1,
  },
  {
    id: "22222222-2222-2222-2222-222222222222",
    name: "Modeling",
    slug: "modeling",
    description: "Fashion Shows & Runway Competitions",
    image: GENERIC_CATEGORY_IMAGES.modeling,
    is_active: true,
    display_order: 2,
  },
  {
    id: "33333333-3333-3333-3333-333333333333",
    name: "Acting",
    slug: "acting",
    description: "Theatre, Monologues & Acting Awards",
    image: GENERIC_CATEGORY_IMAGES.acting,
    is_active: true,
    display_order: 3,
  },
  {
    id: "44444444-4444-4444-4444-444444444444",
    name: "Singing",
    slug: "singing",
    description: "Vocal & Music Auditions",
    image: GENERIC_CATEGORY_IMAGES.singing,
    is_active: true,
    display_order: 4,
  },
  {
    id: "55555555-5555-5555-5555-555555555555",
    name: "Music",
    slug: "music",
    description: "Instrumental & Band Festivals",
    image: GENERIC_CATEGORY_IMAGES.music,
    is_active: true,
    display_order: 5,
  },
  {
    id: "66666666-6666-6666-6666-666666666666",
    name: "Photography",
    slug: "photography",
    description: "Talent Photo Contests",
    image: GENERIC_CATEGORY_IMAGES.photography,
    is_active: true,
    display_order: 6,
  },
];

export async function getHomePageData() {
  if (!isSupabaseServerConfigured()) {
    const fallbackEvents = DEFAULT_FALLBACK_EVENTS.map(transformDbEvent);
    return {
      banners: DEFAULT_HERO_BANNERS,
      categories: DEFAULT_CATEGORIES.map((c) => ({ ...c, eventsCount: 0 })),
      events: fallbackEvents.filter((e) => isPublishedEvent(e) || isUpcomingEvent(e)),
    };
  }

  const db = getSupabaseAdmin() || clientSupabase;
  const nowIso = new Date().toISOString();

  const [bannersRes, categoriesRes, eventsRes] = await Promise.allSettled([
    db
      .from("banners")
      .select("*")
      .eq("is_active", true)
      .or(`start_date.is.null,start_date.lte.${nowIso}`)
      .or(`end_date.is.null,end_date.gte.${nowIso}`)
      .order("display_order", { ascending: true })
      .order("created_at", { ascending: false }),
    db
      .from("event_categories")
      .select("id, name, slug, description, image, is_active, display_order")
      .eq("is_active", true)
      .order("display_order", { ascending: true }),
    db
      .from("events")
      .select("*, event_categories(name)")
      .order("created_at", { ascending: false }),
  ]);

  // 1. Process banners
  let banners: Banner[] = [];
  if (bannersRes.status === "fulfilled" && !bannersRes.value.error && Array.isArray(bannersRes.value.data)) {
    const raw = bannersRes.value.data as Banner[];
    const heroOrPromo = raw.filter(
      (b) => b.is_active !== false && (!b.banner_type || b.banner_type === "hero" || b.banner_type === "promotional")
    );
    banners = heroOrPromo.length > 0 ? heroOrPromo : raw.filter((b) => b.is_active !== false);
  }
  if (banners.length === 0) {
    banners = DEFAULT_HERO_BANNERS;
  }

  // 2. Process events
  let rawEvents: any[] = [];
  if (eventsRes.status === "fulfilled" && !eventsRes.value.error && Array.isArray(eventsRes.value.data)) {
    rawEvents = eventsRes.value.data;
  } else {
    rawEvents = DEFAULT_FALLBACK_EVENTS;
  }

  const transformedEvents = rawEvents.map(transformDbEvent);
  const homeEvents = transformedEvents
    .filter((e) => isPublishedEvent(e) || isUpcomingEvent(e))
    .sort((a, b) => {
      const dA = new Date(a.rawDate || a.date || "").getTime() || 0;
      const dB = new Date(b.rawDate || b.date || "").getTime() || 0;
      return dB - dA;
    });

  // 3. Process categories with event counts
  let rawCategories: any[] = [];
  if (
    categoriesRes.status === "fulfilled" &&
    !categoriesRes.value.error &&
    Array.isArray(categoriesRes.value.data) &&
    categoriesRes.value.data.length > 0
  ) {
    rawCategories = categoriesRes.value.data;
  } else {
    rawCategories = DEFAULT_CATEGORIES;
  }

  const categories = rawCategories.map((cat) => {
    const catSlug = (cat.slug || cat.name?.toLowerCase() || "").replace(/[^a-z0-9]+/g, "-");
    const fallbackImg =
      GENERIC_CATEGORY_IMAGES[catSlug] ||
      "https://images.unsplash.com/photo-1492684223066-81342ee5ff30?auto=format&fit=crop&w=1200&q=85";

    const count = rawEvents.filter((e) => {
      if (e.category_id && cat.id && String(e.category_id) === String(cat.id)) return true;
      const eCatName = e.category_name || e.category || e.event_categories?.name || e.badge || "";
      return eCatName.toLowerCase() === (cat.name || "").toLowerCase() || eCatName.toLowerCase() === catSlug;
    }).length;

    return {
      ...cat,
      image: cat.image || fallbackImg,
      eventsCount: count,
    };
  });

  return {
    banners,
    categories,
    events: homeEvents,
  };
}
