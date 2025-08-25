import Constants from "expo-constants";

const BASE_URL: string = (Constants.expoConfig?.extra as any)?.backendUrl || process.env.EXPO_PUBLIC_BACKEND_URL || "http://192.168.1.10:3000";

export async function uploadFiles(token: string, path: string, files: { uri: string; name: string; type: string }[], fieldName: string = "files[]") {
  const form = new FormData();
  for (const f of files) {
    // React Native FormData expects a special file object with uri/name/type.
    // TS's lib.dom.d.ts FormData.append overloads don't match RN, so cast to any.
    form.append(fieldName, ({
      uri: f.uri,
      name: f.name,
      type: f.type,
    } as any));
  }
  const res = await fetch(`${BASE_URL}${path}`, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${token}`,
    },
    body: form as any,
  });
  if (!res.ok) throw new Error(`Upload failed ${res.status}`);
  return res.json().catch(() => null);
}


