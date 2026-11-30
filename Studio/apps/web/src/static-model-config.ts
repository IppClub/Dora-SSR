export type StaticModelConfig = {endpoint: string; model: string; apiKey: string; vision?: boolean};

export function normalizeStaticModelEndpoint(value: string): string | null {
  const input = value.trim();
  if (!/^https?:\/\//i.test(input) || /[\s\\]/.test(input)) return null;
  let url: URL;
  try { url = new URL(input); } catch { return null; }
  const host = url.hostname.toLowerCase().replace(/\.$/, '');
  const loopback = host === 'localhost' || host.endsWith('.localhost') ||
    host === '[::1]' || /^127(?:\.\d{1,3}){3}$/.test(host);
  if ((url.protocol !== 'https:' && !loopback) || url.username || url.password || url.hash) return null;
  const base = url.pathname.replace(/\/+$/, '');
  url.pathname = base.endsWith('/chat/completions') ? base : (base || '/v1') + '/chat/completions';
  return url.href;
}
