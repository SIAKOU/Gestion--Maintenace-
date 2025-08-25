// Build expo config and set backendUrl to EXPO_PUBLIC_BACKEND_URL or the local machine IPv4 (port 5000)
// This file runs on the dev machine (Node), so we can compute the machine IP here.
import os from 'os';

function getLocalIPv4() {
  const ifaces = os.networkInterfaces();
  for (const name of Object.keys(ifaces)) {
    for (const iface of ifaces[name] || []) {
      if (iface.family === 'IPv4' && !iface.internal) return iface.address;
    }
  }
  return 'localhost';
}

const envUrl = (globalThis as any).process?.env?.EXPO_PUBLIC_BACKEND_URL as string | undefined;
const detectedIp = getLocalIPv4();
const BACKEND_URL = envUrl || `http://${detectedIp}:5000`;

export default () => ({
  name: 'Gestion Maintenance',
  slug: 'gestion-maintenance',
  version: '0.1.0',
  scheme: 'gestionmaintenance',
  icon: './assets/icone.png',
  extra: {
    backendUrl: BACKEND_URL,
    eas: {
      projectId: '00000000-0000-0000-0000-000000000000',
    },
  },
  experiments: {
    typedRoutes: false
  },
  ios: {
    supportsTablet: true
  },
  android: {
    icon: "./assets/icone.png",
    adaptiveIcon: {
      foregroundImage: "./assets/icone.png",
      backgroundColor: "#ffffff"
    }
  },
  web: {
    bundler: "metro",
    output: "single"
  }
});
