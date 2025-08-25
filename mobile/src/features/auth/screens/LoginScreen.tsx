import React from "react";
import { View, Text, Alert } from "react-native";
import { Button, Input } from "@/components/ui";
import { useForm, Controller } from "react-hook-form";
import { z } from "zod";
import { zodResolver } from "@hookform/resolvers/zod";
import { useAuth } from "@/features/auth/AuthContext";

const schema = z.object({
  email: z.string().email({ message: "Email invalide" }),
  password: z.string().min(6, { message: "Le mot de passe doit contenir au moins 6 caractères" }),
});

type FormValues = z.infer<typeof schema>;

export function LoginScreen() {
  const { login } = useAuth();
  const { control, handleSubmit, formState } = useForm<FormValues>({ resolver: zodResolver(schema), defaultValues: { email: "", password: "" } });

  const onSubmit = async (values: FormValues) => {
    try {
      await login(values.email, values.password);
    } catch (e: unknown) {
      const message = (e as any)?.message || "Échec de connexion";
      Alert.alert("Erreur", message);
    }
  };

  return (
    <View style={{ flex: 1, padding: 16, justifyContent: "center" }}>
      <Text style={{ fontSize: 24, fontWeight: "600", marginBottom: 16 }}>Connexion</Text>
      <Controller
        control={control}
        name="email"
        render={({ field: { onChange, value } , fieldState }) => (
          <>
            <Input
              placeholder="Email"
              autoCapitalize="none"
              keyboardType="email-address"
              value={value}
              onChangeText={onChange}
              style={{ marginBottom: 8 }}
              accessibilityLabel="email"
            />
            {fieldState.error ? <Text style={{ color: "red", marginBottom: 8 }}>{fieldState.error.message}</Text> : null}
          </>
        )}
      />

      <Controller
        control={control}
        name="password"
        render={({ field: { onChange, value }, fieldState }) => (
          <>
            <Input
              placeholder="Mot de passe"
              secureTextEntry
              value={value}
              onChangeText={onChange}
              style={{ marginBottom: 8 }}
              accessibilityLabel="password"
            />
            {fieldState.error ? <Text style={{ color: "red", marginBottom: 8 }}>{fieldState.error.message}</Text> : null}
          </>
        )}
      />

      <Button title={formState.isSubmitting ? "Connexion..." : "Se connecter"} onPress={handleSubmit(onSubmit)} disabled={formState.isSubmitting} />
    </View>
  );
}


