import Constants from "expo-constants";

// Prioritize explicit config from expo extra (app.config), then env, then localhost (adb reverse), then fallback IP
const extra = (Constants.expoConfig?.extra ?? {}) as Record<string, unknown>;
const envUrl = (process.env.EXPO_PUBLIC_BACKEND_URL as unknown) as string | undefined;
const fallbackIp = "http://192.168.1.10:5000";
const BASE_URL: string = (extra.backendUrl as string) || envUrl || "http://localhost:5000" || fallbackIp;

export type AuthUser = {
  id: number;
  firstName: string;
  lastName: string;
  email: string;
  role: "admin" | "technician" | "administration";
  avatar?: string | null;
};

export type LoginResponse = {
  user: AuthUser;
  token: string;
  expiresIn?: number;
};

async function request<T = unknown>(path: string, options: RequestInit = {}, token?: string): Promise<T | null> {
  const headers: HeadersInit = {
    "Content-Type": "application/json",
    ...(options.headers || {}),
  };

  if (token) (headers as any)["Authorization"] = `Bearer ${token}`;

  const res = await fetch(`${BASE_URL}${path}`, {
    ...options,
    headers,
  });

  if (res.status === 204) return null;
  const text = await res.text();
  const data = text ? JSON.parse(text) : null;

  if (!res.ok) {
    const message = (data && ((data as any).message || (data as any).error)) || `HTTP ${res.status}`;
    const err = new Error(message) as any;
    err.status = res.status;
    throw err;
  }
  return data as T;
}

export const api = {
  async login(email: string, password: string): Promise<LoginResponse> {
    return request<LoginResponse>("/api/auth/login", {
      method: "POST",
      body: JSON.stringify({ email, password }),
    }) as Promise<LoginResponse>;
  },
  async getMe(token: string): Promise<AuthUser | null> {
    return request<AuthUser>("/api/auth/me", { method: "GET" }, token);
  },
  async logout(token: string): Promise<null> {
    return request<null>("/api/auth/logout", { method: "POST" }, token);
  },
};


