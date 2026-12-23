/**
 * Client-side GET helper that shares one request per URL between components and
 * re-mounts for a short time. Used where several homepage sections need the same data
 * (e.g. /api/categories), so the page makes one request instead of one per section.
 * Failed requests are not cached.
 */
const cache = new Map<string, { at: number; pending: boolean; promise: Promise<any> }>();

/**
 * Clears cached entries whose URL starts with `prefix`, or clears all entries if omitted.
 */
export function invalidateJsonCache(prefix?: string): void {
  if (!prefix) {
    cache.clear();
    return;
  }
  for (const key of cache.keys()) {
    if (key.startsWith(prefix)) {
      cache.delete(key);
    }
  }
}

export function fetchJsonCached<T = any>(url: string, ttlMs = 60_000): Promise<T> {
  const isEventUrl = url.startsWith("/api/events");
  const effectiveTtlMs = isEventUrl ? 0 : ttlMs;
  const hit = cache.get(url);
  if (hit && (hit.pending || Date.now() - hit.at < effectiveTtlMs)) {
    return hit.promise as Promise<T>;
  }

  const entry: { at: number; pending: boolean; promise: Promise<any> } = {
    at: Date.now(),
    pending: true,
    promise: Promise.resolve(),
  };

  const promise = fetch(url, isEventUrl ? { cache: "no-store" } : undefined).then(async (res) => {
    if (!res.ok) {
      cache.delete(url);
      const body = await res.json().catch(() => ({}));
      throw new Error(body?.error || `Request to ${url} failed (HTTP ${res.status})`);
    }
    const data = await res.json();
    entry.pending = false;
    entry.at = Date.now();
    if (effectiveTtlMs === 0) {
      cache.delete(url);
    }
    return data;
  });
  promise.catch(() => cache.delete(url));
  entry.promise = promise;

  cache.set(url, entry);
  return promise;
}
