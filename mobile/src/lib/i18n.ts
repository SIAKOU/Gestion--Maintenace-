import i18n from "i18next";
import { initReactI18next } from "react-i18next";

const resources = {
  fr: {
    translation: {
      login: {
        title: "Connexion",
        email: "Email",
        password: "Mot de passe",
        submit: "Se connecter"
      },
      profile: {
        title: "Profil",
        logout: "Se déconnecter"
      }
    }
  },
  en: {
    translation: {
      login: { title: "Login", email: "Email", password: "Password", submit: "Sign in" },
      profile: { title: "Profile", logout: "Logout" }
    }
  }
};

export function setupI18n() {
  if (!i18n.isInitialized) {
    i18n.use(initReactI18next).init({
      resources,
      lng: "fr",
      fallbackLng: "en",
      interpolation: { escapeValue: false },
    });
  }
}


