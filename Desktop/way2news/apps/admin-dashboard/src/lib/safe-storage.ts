/**
 * SSR-safe storage helpers. LocalStorage access during initial render or on
 * the server crashes some embed contexts (preview iframes, prerendering).
 *
 * Callers must guard against `null` — these helpers return null when storage
 * isn't available rather than throwing.
 */
const storageAvailable = (): boolean => {
  try {
    return typeof window !== 'undefined' && !!window.localStorage;
  } catch {
    return false;
  }
};

export const safeStorage = {
  get(key: string): string | null {
    if (!storageAvailable()) return null;
    try {
      return window.localStorage.getItem(key);
    } catch {
      return null;
    }
  },
  set(key: string, value: string): void {
    if (!storageAvailable()) return;
    try {
      window.localStorage.setItem(key, value);
    } catch {
      /* quota / privacy mode — silently ignore */
    }
  },
  remove(key: string): void {
    if (!storageAvailable()) return;
    try {
      window.localStorage.removeItem(key);
    } catch {
      /* ignore */
    }
  },
};