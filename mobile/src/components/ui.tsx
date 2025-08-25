import React, { useCallback } from "react";
import { Text as RNText, TextInput as RNInput, Pressable, View, TextInputProps, PressableProps } from "react-native";

type ButtonProps = PressableProps & {
  title: string;
};

export function Button({ title, onPress, disabled, style, ...rest }: ButtonProps) {
  const baseStyle = { backgroundColor: disabled ? "#9ca3af" : "#2563eb", padding: 12, borderRadius: 8, alignItems: "center" } as const;

  // Merge functional style if provided by caller
  const styleProp = typeof style === "function" ? (state: any) => [baseStyle, style(state)] : [baseStyle, style];

  // Keep onPress typed and stable; Pressable accepts undefined when disabled
  const handlePress = useCallback(() => {
    if (disabled) return;
    (onPress as (() => void))?.();
  }, [onPress, disabled]);

  return (
    <Pressable onPress={handlePress} disabled={!!disabled} style={styleProp} {...rest}>
      <RNText style={{ color: "white", fontWeight: "600" }}>{title}</RNText>
    </Pressable>
  );
}

export function Input(props: TextInputProps) {
  const baseStyle = { borderWidth: 1, borderColor: "#d1d5db", padding: 12, borderRadius: 8 } as const;
  return <RNInput {...props} style={[baseStyle, props.style]} />;
}

export function EmptyState({ title, subtitle }: { title: string; subtitle?: string }) {
  return (
    <View style={{ padding: 16, alignItems: "center" }}>
      <RNText style={{ fontSize: 18, fontWeight: "600", marginBottom: 6 }}>{title}</RNText>
      {subtitle ? <RNText style={{ color: "#6b7280" }}>{subtitle}</RNText> : null}
    </View>
  );
}

export function ErrorView({ message }: { message: string }) {
  return (
    <View style={{ padding: 16 }}>
      <RNText style={{ color: "#b91c1c" }}>{message}</RNText>
    </View>
  );
}


