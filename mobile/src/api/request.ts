import Constants from "expo-constants";

const envUrl = (process.env.EXPO_PUBLIC_BACKEND_URL as unknown) as string | undefined;
const BASE_URL: string = (Constants.expoConfig?.extra as any)?.backendUrl || envUrl || "http://192.168.1.10:3000";

export async function requestWithToken(path: string, options: RequestInit = {}, token?: string) {
  const headers: HeadersInit = {
    ...(options.headers || {}),
  };
  if (!(options as any).body || (headers as any)["Content-Type"]) {
    // leave content-type as is when body is not JSON or already set
  }
  if (token) (headers as any)["Authorization"] = `Bearer ${token}`;

  const res = await fetch(`${BASE_URL}${path}`, {
    ...options,
    headers,
  });
  if (res.status === 204) return null;
  const data = await res.json().catch(() => null);
  if (!res.ok) {
    const err = new Error((data && (data.message || data.error)) || `HTTP ${res.status}`) as any;
    err.status = res.status;
    if (res.status === 401 || res.status === 403) {
      // Could trigger a global logout if needed
    }
    throw err;
  }
  return data;
}


