import React, { createContext, useContext, useEffect, useMemo, useRef, useState, useCallback } from "react";
import * as SecureStore from "expo-secure-store";
import { api, AuthUser as APIUser } from "@/api/client";

export type AuthUser = APIUser;

type AuthContextValue = {
  isAuthenticated: boolean;
  token: string | null;
  user: AuthUser | null;
  login: (email: string, password: string) => Promise<void>;
  logout: () => Promise<void>;
};

const AuthContext = createContext<AuthContextValue | undefined>(undefined);

const TOKEN_KEY = "gm_token";

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const mountedRef = useRef(true);
  const [token, setToken] = useState<string | null>(null);
  const [user, setUser] = useState<AuthUser | null>(null);

  useEffect(() => {
    mountedRef.current = true;
    (async () => {
      try {
        const stored = await SecureStore.getItemAsync(TOKEN_KEY);
        if (stored) {
          setToken(stored);
          try {
            const me = await api.getMe(stored);
            if (mountedRef.current) setUser(me || null);
          } catch {
            await SecureStore.deleteItemAsync(TOKEN_KEY);
            if (mountedRef.current) {
              setToken(null);
              setUser(null);
            }
          }
        }
      } catch (_e) {
        // ignore
      }
    })();

    return () => {
      mountedRef.current = false;
    };
  }, []);

  const login = useCallback(async (email: string, password: string) => {
    const res = await api.login(email, password);
    await SecureStore.setItemAsync(TOKEN_KEY, res.token);
    if (mountedRef.current) {
      setToken(res.token);
      setUser(res.user || null);
    }
  }, []);

  const logout = useCallback(async () => {
    try {
      if (token) await api.logout(token);
    } catch (_e) {
      // ignore
    } finally {
      await SecureStore.deleteItemAsync(TOKEN_KEY);
      if (mountedRef.current) {
        setToken(null);
        setUser(null);
      }
    }
  }, [token]);

  const isAuthenticated = Boolean(token && user);

  const value = useMemo<AuthContextValue>(() => ({ isAuthenticated, token, user, login, logout }), [isAuthenticated, token, user, login, logout]);

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error("useAuth must be used within AuthProvider");
  return ctx;
}


