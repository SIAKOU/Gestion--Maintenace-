import React, { useMemo, useState } from "react";
import { View, Text, FlatList, TextInput, ActivityIndicator, RefreshControl } from "react-native";
import { useQuery } from "@tanstack/react-query";
import { useAuth } from "@/features/auth/AuthContext";
import { listMachines } from "@/api/machines";
import { useDebounce } from "@/hooks/useDebounce";
import { ImageRemote } from "@/components/ImageRemote";

export function MachinesListScreen() {
  const { token } = useAuth();
  const [search, setSearch] = useState("");
  const debounced = useDebounce(search, 400);

  const { data, isLoading, isRefetching, refetch } = useQuery({
    queryKey: ["machines", { search: debounced }],
    queryFn: () => listMachines(token!, { search: debounced, page: 1, limit: 20 }),
    enabled: !!token,
  });

  const machines = data?.machines ?? [];

  return (
    <View style={{ flex: 1 }}>
      <View style={{ padding: 12 }}>
        <Text style={{ fontSize: 22, fontWeight: "700", marginBottom: 8 }}>Machines</Text>
        <TextInput
          placeholder="Rechercher"
          value={search}
          onChangeText={setSearch}
          style={{ borderWidth: 1, borderColor: "#d1d5db", padding: 12, borderRadius: 8 }}
        />
      </View>
      {isLoading ? (
        <View style={{ flex: 1, alignItems: "center", justifyContent: "center" }}>
          <ActivityIndicator />
        </View>
      ) : (
        <FlatList
          data={machines}
          keyExtractor={(item) => String(item.id)}
          refreshControl={<RefreshControl refreshing={!!isRefetching} onRefresh={refetch} />}
          renderItem={({ item }) => (
            <View style={{ flexDirection: "row", gap: 12, padding: 12, borderBottomWidth: 1, borderBottomColor: "#eee" }}>
              <ImageRemote uri={item.image ? item.image : undefined} width={64} height={64} borderRadius={8} />
              <View style={{ flex: 1 }}>
                <Text style={{ fontWeight: "600" }}>{item.name}</Text>
                <Text style={{ color: "#6b7280" }}>{item.reference}</Text>
                <Text style={{ marginTop: 4 }}>Statut: {item.status} • Priorité: {item.priority}</Text>
              </View>
            </View>
          )}
        />
      )}
    </View>
  );
}


