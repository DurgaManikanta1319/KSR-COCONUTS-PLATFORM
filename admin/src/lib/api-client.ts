export async function apiFetch<T = Record<string, unknown>>(
  url: string,
  options?: RequestInit
): Promise<T> {
  const method = (options?.method || 'GET').toUpperCase();
  const maxAttempts = method === 'GET' ? 2 : 1;

  let lastError: unknown;
  for (let attempt = 1; attempt <= maxAttempts; attempt++) {
    try {
      const res = await fetch(url, options);
      const data = await res.json().catch(() => ({}));
      if (!res.ok) {
        if (attempt < maxAttempts && (res.status === 502 || res.status === 503)) {
          await new Promise((r) => setTimeout(r, 300));
          continue;
        }
        const msg =
          typeof data?.error === 'string' && data.error
            ? data.error
            : `Request failed (${res.status})`;
        throw new Error(msg);
      }
      return data as T;
    } catch (err) {
      if (err instanceof DOMException && err.name === 'AbortError') {
        throw err;
      }
      lastError = err;
      if (attempt < maxAttempts) {
        await new Promise((r) => setTimeout(r, 300));
        continue;
      }
    }
  }

  throw lastError instanceof Error ? lastError : new Error('Network request failed');
}
