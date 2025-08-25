import React from "react";
import { View, Text, Image } from "react-native";
import { Button } from "@/components/ui";
import { useAuth } from "@/features/auth/AuthContext";
import Constants from "expo-constants";

export function ProfileScreen() {
  const { user, logout } = useAuth();
  const backendUrl = ((Constants.expoConfig?.extra as any)?.backendUrl as string) || "http://192.168.1.10:3000";

  return (
    <View style={{ flex: 1, padding: 16 }}>
      <Text style={{ fontSize: 22, fontWeight: "700", marginBottom: 8 }}>Profil</Text>
      {user?.avatar ? (
        <Image source={{ uri: `${backendUrl}${user.avatar}` }} style={{ width: 96, height: 96, borderRadius: 48, marginBottom: 16 }} accessibilityLabel="avatar" />
      ) : null}
      <Text>{user?.firstName} {user?.lastName}</Text>
      <Text>{user?.email}</Text>
      <Text>Rôle: {user?.role}</Text>
      <View style={{ height: 24 }} />
      <Button title="Se déconnecter" onPress={logout} />
    </View>
  );
}


