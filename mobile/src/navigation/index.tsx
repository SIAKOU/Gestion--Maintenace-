import React from "react";
import { createNativeStackNavigator } from "@react-navigation/native-stack";
import { createBottomTabNavigator } from "@react-navigation/bottom-tabs";
import { useAuth } from "@/features/auth/AuthContext";
import { LoginScreen } from "@/features/auth/screens/LoginScreen";
import { ProfileScreen } from "@/features/auth/screens/ProfileScreen";
import { View, Text } from "react-native";
import { MachinesListScreen } from "@/features/machines/screens/MachinesListScreen";

const Stack = createNativeStackNavigator();
const Tabs = createBottomTabNavigator();

function Placeholder({ title }: { title: string }) {
  return (
    <View style={{ flex: 1, alignItems: "center", justifyContent: "center" }}>
      <Text>{title}</Text>
    </View>
  );
}

function AppTabs() {
  return (
    <Tabs.Navigator>
      <Tabs.Screen name="Dashboard" children={() => <Placeholder title="Dashboard" />} />
      <Tabs.Screen name="Machines" component={MachinesListScreen} />
      <Tabs.Screen name="Maintenance" children={() => <Placeholder title="Maintenance" />} />
      <Tabs.Screen name="Reports" children={() => <Placeholder title="Reports" />} />
      <Tabs.Screen name="Profile" component={ProfileScreen} />
    </Tabs.Navigator>
  );
}

export function RootNavigator() {
  const { isAuthenticated } = useAuth();

  return (
    <Stack.Navigator screenOptions={{ headerShown: false }}>
      {isAuthenticated ? (
        <Stack.Screen name="App" component={AppTabs} />
      ) : (
        <Stack.Screen name="Auth" component={LoginScreen} />
      )}
    </Stack.Navigator>
  );
}


