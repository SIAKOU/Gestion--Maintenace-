import AsyncStorage from "@react-native-async-storage/async-storage";
import { persistQueryClient } from "@tanstack/react-query-persist-client";
import { queryClient } from "@/lib/queryClient";

// Small AsyncStorage persister compatible with react-query-persist-client
// Provides persistClient / restoreClient / removeClient and returns Promises.
const STORAGE_KEY = "rn_query_client";

const persister = {
  persistClient: async (clientState: unknown) => {
    try {
      const s = JSON.stringify(clientState);
      await AsyncStorage.setItem(STORAGE_KEY, s);
    } catch (e) {
      // ignore
    }
  },
  restoreClient: async () => {
    try {
      const s = await AsyncStorage.getItem(STORAGE_KEY);
      if (!s) return undefined;
      return JSON.parse(s);
    } catch (e) {
      return undefined;
    }
  },
  removeClient: async () => {
    try {
      await AsyncStorage.removeItem(STORAGE_KEY);
    } catch (e) {
      // ignore
    }
  },
};

export function setupQueryPersistence() {
  // persistQueryClient accepts a persister with async methods
  persistQueryClient({
    queryClient,
    persister: persister as any,
    maxAge: 1000 * 60 * 60 * 24, // 24h
  });
}


