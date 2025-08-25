# Gestion Maintenance - Mobile (Expo)

## Prérequis
- Node LTS, npm ou Yarn
- Expo CLI (via `npx expo`)
- Appareil Android branché en USB (Débogage USB activé)

## Configuration
1) Créez un fichier `.env` dans `mobile/` avec:
```
EXPO_PUBLIC_BACKEND_URL=http://192.168.1.10:3000
```
2) Placez les icônes (obligatoire pour un rendu propre):
```
assets/icone.png (1024x1024)
assets/adaptive-icone.png (1024x1024, zones de sûreté respectées)
```

## Installation
```bash
npm install
```

## Lancement en développement (USB)
```bash
npm run dev
```
- Ouvrez Expo Go sur le téléphone, acceptez le débogage USB, scannez le QR ou lancez `npm run android` pour exécuter en natif.

## Structure principale
```
App.tsx
app.config.ts
src/
  app.tsx
  api/
    client.ts
    request.ts
    machines.ts
    maintenance.ts
    reports.ts
  components/
    ImageRemote.tsx
    ui.tsx
  entities/
    dtos.ts
    schemas.ts
  features/
    auth/
      AuthContext.tsx
      screens/
        LoginScreen.tsx
        ProfileScreen.tsx
    machines/
      screens/
        MachinesListScreen.tsx
  hooks/
    useDebounce.ts
  lib/
    queryClient.ts
    persist.ts
    i18n.ts
    images.ts
    notifications.ts
  navigation/
    index.tsx
assets/
  icone.png (à ajouter)
  adaptive-icone.png (à ajouter)
```

## Variables d’environnement
- `EXPO_PUBLIC_BACKEND_URL`: URL du backend (`http://` ou `https://`).

## Sécurité
- JWT stocké en SecureStore et envoyé en `Authorization: Bearer <token>`.
- Évitez de logger des PII ou secrets en production.

## Build Android (développement)
- Avec un appareil USB: `npm run android`
- Pour un APK signé: utiliser EAS Build (hors scope de ce README).

## Dépannage
- Pas d’images: vérifier `EXPO_PUBLIC_BACKEND_URL` et CORS backend.
- Appareil non détecté: `adb devices`, réactiver Débogage USB et autorisation.
- 401/403: reconnectez-vous (le token est régénéré au login).
