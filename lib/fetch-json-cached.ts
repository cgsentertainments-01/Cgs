/**
 * Client-side GET helper that shares one request per URL between components and
 * re-mounts for a short time. Used where several homepage sections need the same data
 * (e.g. /api/categories), so the page makes one request instead of one per section.
 * Failed requests are not cached.
 */
const cache = new Map<string, { at: number; promise: Promise<any> }>();

export function fetchJsonCached<T = any>(url: string, ttlMs = 60_000): Promise<T> {
  const hit = cache.get(url);
  if (hit && Date.now() - hit.at < ttlMs) return hit.promise as Promise<T>;

  const promise = fetch(url).then(async (res) => {
    if (!res.ok) {
      cache.delete(url);
      const body = await res.json().catch(() => ({}));
      throw new Error(body?.error || `Request to ${url} failed (HTTP ${res.status})`);
    }
    return res.json();
  });
  promise.catch(() => cache.delete(url));

  cache.set(url, { at: Date.now(), promise });
  return promise;
}
