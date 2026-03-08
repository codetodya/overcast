// Safe localStorage wrapper that works in SSR (including Node 22+ which
// has an experimental global localStorage that isn't a real Storage).

function isBrowserStorage(): boolean {
  try {
    if (typeof window === "undefined") return false;
    const storage = window.localStorage;
    const key = "__overcast_test__";
    storage.setItem(key, "1");
    storage.removeItem(key);
    return true;
  } catch {
    return false;
  }
}

export function getItem(key: string): string | null {
  if (!isBrowserStorage()) return null;
  return window.localStorage.getItem(key);
}

export function setItem(key: string, value: string): void {
  if (!isBrowserStorage()) return;
  window.localStorage.setItem(key, value);
}

export function removeItem(key: string): void {
  if (!isBrowserStorage()) return;
  window.localStorage.removeItem(key);
}
