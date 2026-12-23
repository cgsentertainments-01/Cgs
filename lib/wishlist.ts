const WISHLIST_KEY = "cgs_wishlist";
const WISHLIST_EVENT = "cgs_wishlist_change";

let memoryCache: Record<string, boolean> | null = null;

/**
 * Reads the wishlist map from localStorage once per session and caches it in memory.
 */
export function getWishlist(): Record<string, boolean> {
  if (memoryCache) return memoryCache;
  if (typeof window === "undefined") return {};
  try {
    const raw = window.localStorage.getItem(WISHLIST_KEY);
    memoryCache = raw ? (JSON.parse(raw) as Record<string, boolean>) : {};
  } catch {
    memoryCache = {};
  }
  return memoryCache;
}

/**
 * Toggles an event ID in the wishlist, persists to localStorage, and notifies listeners.
 */
export function toggleWishlistItem(id: string): Record<string, boolean> {
  const current = getWishlist();
  const updated = { ...current, [id]: !current[id] };
  memoryCache = updated;
  if (typeof window !== "undefined") {
    try {
      window.localStorage.setItem(WISHLIST_KEY, JSON.stringify(updated));
      window.dispatchEvent(new CustomEvent(WISHLIST_EVENT, { detail: updated }));
    } catch {
      // Ignore storage quota / privacy mode errors
    }
  }
  return updated;
}

/**
 * Subscribes to wishlist changes across components and browser tabs.
 */
export function subscribeWishlist(onChange: (wishlist: Record<string, boolean>) => void): () => void {
  if (typeof window === "undefined") return () => {};

  const handleCustom = (e: Event) => {
    const detail = (e as CustomEvent<Record<string, boolean>>).detail;
    onChange(detail || getWishlist());
  };

  const handleStorage = (e: StorageEvent) => {
    if (e.key === WISHLIST_KEY) {
      memoryCache = null;
      onChange(getWishlist());
    }
  };

  window.addEventListener(WISHLIST_EVENT, handleCustom);
  window.addEventListener("storage", handleStorage);
  return () => {
    window.removeEventListener(WISHLIST_EVENT, handleCustom);
    window.removeEventListener("storage", handleStorage);
  };
}
