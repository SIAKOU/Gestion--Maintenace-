import React from "react";
import { Image as RNImage, View } from "react-native";
import Constants from "expo-constants";

type Props = {
  uri?: string | null;
  width?: number;
  height?: number;
  borderRadius?: number;
  placeholderColor?: string;
};

const backendUrl = ((Constants.expoConfig?.extra as any)?.backendUrl as string) || "http://192.168.1.10:3000";

export function ImageRemote({ uri, width = 96, height = 96, borderRadius = 8, placeholderColor = "#eee" }: Props) {
  if (!uri) return <View style={{ width, height, backgroundColor: placeholderColor, borderRadius }} />;
  const src = uri.startsWith("http") ? uri : `${backendUrl}${uri.startsWith("/") ? "" : "/"}${uri}`;
  return <RNImage source={{ uri: src }} style={{ width, height, borderRadius }} />;
}


