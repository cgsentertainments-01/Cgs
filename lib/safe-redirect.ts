/**
 * Returns `value` only if it is a same-site path ("/events", "/my-events?x=1"),
 * otherwise `fallback`. Blocks open redirects such as "https://evil.com",
 * "//evil.com", "/\\evil.com" and "@evil.com" (which turns `${origin}${next}` into
 * "https://site@evil.com").
 */
export function safeInternalPath(value: string | null | undefined, fallback = "/"): string {
  if (!value || typeof value !== "string") return fallback;
  const v = value.trim();
  if (!v.startsWith("/")) return fallback;
  if (v.startsWith("//") || v.startsWith("/\\")) return fallback;
  if (/[\u0000-\u001f\u007f]/.test(v)) return fallback;
  return v;
}
