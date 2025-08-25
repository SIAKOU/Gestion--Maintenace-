import * as ImagePicker from "expo-image-picker";
import * as ImageManipulator from "expo-image-manipulator";

export async function pickAndCompressImage(options?: { quality?: number; maxWidth?: number }) {
  const perm = await ImagePicker.requestMediaLibraryPermissionsAsync();
  if (!perm.granted) throw new Error("Permission refusée");

  const result = await ImagePicker.launchImageLibraryAsync({ mediaTypes: ImagePicker.MediaTypeOptions.Images, quality: 1 });
  if (result.canceled) return null;
  const asset = result.assets?.[0];
  if (!asset || !asset.uri) return null;

  const maxWidth = options?.maxWidth ?? 1600;
  const quality = options?.quality ?? 0.7;

  const manip = await ImageManipulator.manipulateAsync(
  asset.uri,
  [{ resize: { width: Math.min(asset.width ?? maxWidth, maxWidth) } }],
    { compress: quality, format: ImageManipulator.SaveFormat.JPEG }
  );

  return { uri: manip.uri, name: `upload_${Date.now()}.jpg`, type: "image/jpeg" };
}


