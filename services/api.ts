import { supabase, isSupabaseConfigured } from "@/lib/supabase";
import { Banner, Category, Event, StatItem, WebsiteSettings } from "@/types";

// Fallback Mock Data matching Reference Design EXACTLY
export const MOCK_CATEGORIES: Category[] = [
  {
    id: "cat-1",
    name: "Dance",
    slug: "dance",
    description: "Explore Dance Competitions",
    icon_name: "Footprints",
    color: "from-purple-600 to-indigo-600",
    display_order: 1,
    status: "active",
  },
  {
    id: "cat-2",
    name: "Modeling",
    slug: "modeling",
    description: "Showcase Your Modeling Skills",
    icon_name: "Sparkles",
    color: "from-blue-500 to-cyan-500",
    display_order: 2,
    status: "active",
  },
  {
    id: "cat-3",
    name: "Acting",
    slug: "acting",
    description: "Drama, Theatre & Performances",
    icon_name: "Theater",
    color: "from-amber-500 to-orange-500",
    display_order: 3,
    status: "active",
  },
  {
    id: "cat-4",
    name: "Singing",
    slug: "singing",
    description: "Solo & Group Singing Events",
    icon_name: "Mic",
    color: "from-pink-500 to-rose-500",
    display_order: 4,
    status: "active",
  },
  {
    id: "cat-5",
    name: "Music",
    slug: "music",
    description: "Instrumental & Band Performances",
    icon_name: "Music",
    color: "from-emerald-500 to-teal-500",
    display_order: 5,
    status: "active",
  },
  {
    id: "cat-6",
    name: "Photography",
    slug: "photography",
    description: "Capture Moments, Win Rewards",
    icon_name: "Camera",
    color: "from-orange-500 to-red-500",
    display_order: 6,
    status: "active",
  },
  {
    id: "cat-7",
    name: "More",
    slug: "more",
    description: "Many More Categories",
    icon_name: "MoreHorizontal",
    color: "from-purple-500 to-pink-500",
    display_order: 7,
    status: "active",
  },
];

export const MOCK_EVENTS: Event[] = [];

export const MOCK_STATS: StatItem[] = [
  { id: "s1", label: "Events Organized", count: 150, suffix: "+", icon_name: "Trophy" },
  { id: "s2", label: "Participants", count: 25, suffix: "K+", icon_name: "Users" },
  { id: "s3", label: "Certificates Issued", count: 20, suffix: "K+", icon_name: "Award" },
  { id: "s4", label: "Cities Covered", count: 10, suffix: "+", icon_name: "MapPin" },
];

export const MOCK_SETTINGS: WebsiteSettings = {
  site_name: "CGS Entertainments",
  logo_url: "/images/logos/logo.png",
  tagline: "Show Your Talent. Shine On Stage. Be A Star!",
  contact_email: "contact@cgsentertainments.com",
  phone: "+91 98765 43210",
  address: "Hyderabad, Telangana, India",
  social_links: {
    facebook: "https://facebook.com",
    instagram: "https://instagram.com",
    youtube: "https://youtube.com",
    twitter: "https://twitter.com",
  },
};

// One in-flight/recent request shared by every caller (StrictMode double effects,
// remounts when navigating back to the homepage).
const BANNER_CACHE_MS = 60_000;
let bannersCache: { at: number; promise: Promise<Banner[]> } | null = null;

/**
 * Public homepage banners. Returns [] when there are none or the API fails, and logs
 * the server's error message, so the hero section hides instead of showing placeholder
 * banners or crashing.
 */
export function getBanners(): Promise<Banner[]> {
  if (bannersCache && Date.now() - bannersCache.at < BANNER_CACHE_MS) {
    return bannersCache.promise;
  }

  const promise = (async () => {
    try {
      const res = await fetch("/api/banners?mode=public");
      const data = await res.json().catch(() => ({}));
      if (!res.ok) {
        console.warn(`Banners unavailable (HTTP ${res.status}): ${data?.error || res.statusText}`);
        bannersCache = null; // allow a retry on next mount
        return [];
      }
      return Array.isArray(data?.banners) ? (data.banners as Banner[]) : [];
    } catch (err) {
      console.error("Failed to load banners (network error):", err);
      bannersCache = null;
      return [];
    }
  })();

  bannersCache = { at: Date.now(), promise };
  return promise;
}

export async function getCategories(): Promise<Category[]> {
  if (!isSupabaseConfigured()) return MOCK_CATEGORIES;
  try {
    const { data, error } = await supabase
      .from("categories")
      .select("id, name, slug, description, image, status, display_order")
      .eq("status", "active")
      .order("display_order", { ascending: true });

    if (error || !data || data.length === 0) return MOCK_CATEGORIES;
    return (data as unknown) as Category[];
  } catch {
    return MOCK_CATEGORIES;
  }
}

export async function getEvents(): Promise<Event[]> {
  try {
    const res = await fetch("/api/events?upcoming=true", { cache: "no-store" });
    if (res.ok) {
      const data = await res.json();
      return (data.events || []) as Event[];
    }
  } catch {
    // Return empty array if error occurs - no hardcoded fallback
  }

  if (isSupabaseConfigured()) {
    try {
      const { data, error } = await supabase
        .from("events")
        .select("id, title, slug, short_description, category_id, event_date, venue, city, state, pincode, banner_image, thumbnail_image, registration_fee, max_participants, current_participants, status, is_featured, is_published")
        .eq("is_published", true)
        .order("event_date", { ascending: true });

      if (!error && data) return (data as unknown) as Event[];
    } catch {
      // Return empty array
    }
  }

  return [];
}

export async function getWebsiteSettings(): Promise<WebsiteSettings> {
  if (!isSupabaseConfigured()) return MOCK_SETTINGS;
  try {
    const { data, error } = await supabase
      .from("website_settings")
      .select("id, setting_key, setting_value, setting_type, description")
      .single();

    if (error || !data) return MOCK_SETTINGS;
    return (data as unknown) as WebsiteSettings;
  } catch {
    return MOCK_SETTINGS;
  }
}

export async function subscribeNewsletter(email: string): Promise<{ success: boolean; message: string }> {
  if (!isSupabaseConfigured()) {
    return { success: true, message: "Thank you for subscribing!" };
  }
  try {
    const { error } = await supabase.from("newsletter_subscriptions").insert([{ email }]);
    if (error) {
      if (error.code === "23505") {
        return { success: false, message: "This email is already subscribed." };
      }
      return { success: false, message: "Failed to subscribe. Please try again." };
    }
    return { success: true, message: "Successfully subscribed to newsletter!" };
  } catch {
    return { success: false, message: "An error occurred. Please try again." };
  }
}
