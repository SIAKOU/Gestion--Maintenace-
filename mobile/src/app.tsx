import React from "react";
import { NavigationContainer } from "@react-navigation/native";
import { createNativeStackNavigator } from "@react-navigation/native-stack";
import { QueryClientProvider } from "@tanstack/react-query";
import { StatusBar } from "expo-status-bar";
import { AuthProvider, useAuth } from "@/features/auth/AuthContext";
import { queryClient } from "@/lib/queryClient";
import { RootNavigator } from "@/navigation";
import { useEffect } from "react";
import { setupQueryPersistence } from "@/lib/persist";
import { setupI18n } from "@/lib/i18n";

export function AppRoot() {
  useEffect(() => {
    setupQueryPersistence();
    setupI18n();
  }, []);

  return (
    <AuthProvider>
      <QueryClientProvider client={queryClient}>
        <NavigationContainer>
          <RootNavigator />
          <StatusBar style="auto" />
        </NavigationContainer>
      </QueryClientProvider>
    </AuthProvider>
  );
}


