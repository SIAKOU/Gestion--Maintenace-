# 🚀 GUIDE DE DÉMARRAGE RAPIDE

## ✅ **Étapes Post-Audit**

Votre projet a été audité et corrigé. Suivez ces étapes pour le démarrer :

### **1. Configuration de la Base de Données PostgreSQL**

```bash
# Connectez-vous à PostgreSQL
psql -U postgres

# Créez l'utilisateur et la base de données
CREATE USER maintenance_user WITH PASSWORD 'SIAKOU2006';
CREATE DATABASE maintenance_db OWNER maintenance_user;
GRANT ALL PRIVILEGES ON DATABASE maintenance_db TO maintenance_user;

# Quitter PostgreSQL
\q
```

### **2. Configuration du Backend**

```bash
cd backend

# Copier le fichier d'environnement
cp .env.example .env

# Modifier les variables dans .env si nécessaire
# Les principales sont déjà configurées
```

### **3. Démarrer le Backend**

```bash
cd backend

# Installer les dépendances (si pas déjà fait)
npm install

# Démarrer en mode développement
npm run dev
```

✅ **Le backend sera accessible sur** : `http://localhost:5000`

### **4. Démarrer le Frontend**

```bash
cd frontend

# Installer les dépendances (si pas déjà fait)
npm install

# Démarrer en mode développement
npm run dev
```

✅ **Le frontend sera accessible sur** : `http://localhost:5173`

### **5. Configurer l'Application Mobile**

```bash
cd mobile

# Copier le fichier d'environnement
cp .env.example .env

# Installer les dépendances Flutter
flutter pub get

# Générer les fichiers de modèles (si nécessaire)
flutter packages pub run build_runner build
```

### **6. Démarrer l'Application Mobile**

```bash
cd mobile

# Pour émulateur Android
flutter run

# Pour iOS Simulator
flutter run -d ios

# Pour appareil physique
# Modifiez l'URL dans .env selon votre IP locale
flutter run -d [device-id]
```

---

## 🧪 **Tests de Validation**

### **Test Automatique des API**
```bash
# Exécuter le script de test (backend doit être démarré)
node test_api_communication.js
```

### **Tests Manuels**

#### **Frontend**
1. Ouvrez `http://localhost:5173`
2. Testez la connexion avec des identifiants de test
3. Vérifiez que les pages se chargent

#### **Mobile**
1. Lancez l'émulateur/simulateur
2. Exécutez `flutter run`
3. Testez la navigation entre les écrans

---

## 🔧 **Endpoints API Disponibles**

### **Authentification**
- `POST /api/auth/login` - Connexion
- `GET /api/auth/profile` - Profil utilisateur
- `POST /api/auth/logout` - Déconnexion

### **Gestion**
- `GET /api/machines` - Liste des machines
- `GET /api/reports` - Liste des rapports
- `GET /api/maintenance-schedules` - Plannings
- `GET /api/users` - Utilisateurs (admin seulement)

### **Utilitaires**
- `GET /api/health` - Santé du serveur
- `GET /api/config-check` - Vérification config

---

## 🐛 **Résolution de Problèmes**

### **Backend ne démarre pas**
- Vérifiez PostgreSQL : `pg_ctl status`
- Vérifiez les variables d'environnement dans `.env`
- Vérifiez les logs : `npm run dev`

### **Frontend ne se connecte pas**
- Vérifiez que le backend fonctionne sur le port 5000
- Vérifiez les erreurs CORS dans la console
- Vérifiez `VITE_API_URL` dans `.env`

### **Mobile ne se connecte pas**
- **Android Émulateur** : Utilisez `http://10.0.2.2:5000`
- **iOS Simulateur** : Utilisez `http://localhost:5000`
- **Appareil physique** : Utilisez votre IP locale `http://192.168.x.x:5000`

---

## 📋 **Checklist de Validation**

- [ ] PostgreSQL démarré et base créée
- [ ] Backend accessible sur `:5000`
- [ ] Frontend accessible sur `:5173`
- [ ] Mobile compile sans erreur
- [ ] Test API réussi
- [ ] Login/logout fonctionnel
- [ ] Navigation entre pages OK

---

## 🎯 **Prochaines Fonctionnalités à Implémenter**

1. **Données de démonstration** - Créer des utilisateurs/machines de test
2. **Pages mobiles complètes** - Implémenter les vrais écrans
3. **Synchronisation offline** - Mode hors ligne pour mobile
4. **Notifications** - Push notifications et alertes
5. **Rapports PDF** - Génération et export
6. **Tests automatisés** - Tests d'intégration complets

---

## 📚 **Documentation Utile**

- `README.md` - Documentation complète
- `ARCHITECTURE.md` - Diagrammes et structure
- `AUDIT_RAPPORT_FINAL.md` - Détails de l'audit
- Backend API : `http://localhost:5000/api/config-check`

**🎉 Votre projet est maintenant fonctionnel et prêt pour le développement !**
