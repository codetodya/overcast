export async function register() {
  if (typeof window === "undefined" && typeof localStorage !== "undefined") {
    delete (globalThis as any).localStorage;
  }
}
