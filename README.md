# # 🛠️ Système de Gestion de Maintenance

Application complète de gestion de maintenance avec backend Node.js, frontend React et application mobile Expo.

## 📋 Structure du Projet

```bash
.
├── backend/          # API Node.js + Express
├── frontend/         # Application web React + Vite
├── mobile/          # Application mobile Expo/React Native
└── rapport/         # Documentation et rapports
```

## 🚀 Démarrage Rapide

### Prérequis

- Node.js v18 ou supérieur
- PostgreSQL 14 ou supérieur
- Expo CLI pour le mobile
- Git

### Installation

1. **Cloner le repository**

```bash
git clone https://github.com/SIAKOU/Gestion--Maintenace-.git
cd Gestion--Maintenace-
```

2. **Backend**

```bash
cd backend
cp .env.example .env     # Configurer vos variables d'environnement
npm install
npm run dev
```

Le serveur démarre sur http://localhost:5000

3. **Frontend Web**

```bash
cd frontend
cp .env.example .env     # Configurer vos variables d'environnement
npm install
npm run dev
```

L'application web est accessible sur http://localhost:5173

4. **Application Mobile**

```bash
cd mobile
cp .env.example .env     # Configurer vos variables d'environnement
npm install

# Pour développement sur appareil physique via USB :
adb reverse tcp:5000 tcp:5000

# Pour développement sur LAN :
# Modifier EXPO_PUBLIC_BACKEND_URL dans .env avec l'IP locale du serveur

npm start
```

Scanner le QR code avec l'app Expo Go ou appuyer sur 'a' pour Android.

## 📱 Configuration Mobile

### Développement sur Appareil USB

1. Activer le Mode Développeur sur Android
2. Activer le Débogage USB
3. Brancher l'appareil et autoriser le débogage
4. Vérifier la connexion :
```bash
adb devices
```
5. Configurer le port forwarding :
```bash
adb reverse tcp:5000 tcp:5000
```

### Développement sur LAN

1. Trouver l'adresse IP locale du serveur :
```bash
# Windows
ipconfig

# Sur le réseau local, utiliser l'adresse IPv4
# Exemple : 192.168.1.100
```

2. Modifier `.env` du mobile :
```
EXPO_PUBLIC_BACKEND_URL=http://192.168.1.100:5000
```

## 🔧 Scripts Disponibles

### Backend

- `npm run dev` : Démarre le serveur en mode développement
- `npm test` : Lance les tests
- `npm run lint` : Vérifie le code avec ESLint
- `npm start` : Démarre le serveur en production

### Frontend

- `npm run dev` : Démarre le serveur de développement Vite
- `npm run build` : Compile l'application pour la production
- `npm run lint` : Vérifie le code avec ESLint
- `npm run typecheck` : Vérifie les types TypeScript

### Mobile

- `npm start` : Démarre le serveur de développement Expo
- `npm run android` : Lance l'application sur Android
- `npm run ios` : Lance l'application sur iOS
- `npm run lint` : Vérifie le code avec ESLint
- `npm run typecheck` : Vérifie les types TypeScript

## 📚 Documentation Technique

Voir les fichiers README spécifiques dans chaque dossier pour plus de détails :
- [Backend](./backend/README.md)
- [Frontend](./frontend/README.md)
- [Mobile](./mobile/README.md)

## 🔒 Sécurité

- Backend : JWT + CORS + Rate Limiting + Helmet
- Frontend : HTTPS uniquement en production
- Mobile : Secure Store pour les tokens

## 📋 Tests

Le projet est configuré avec GitHub Actions pour les tests automatiques :
- Backend : Tests Jest
- Frontend : ESLint + TypeScript
- Mobile : ESLint + TypeScript

## 🤝 Contribution

1. Fork le projet
2. Créer une branche feature (`git checkout -b feature/AmazingFeature`)
3. Commit les changements (`git commit -m 'feat: Add AmazingFeature'`)
4. Push sur la branche (`git push origin feature/AmazingFeature`)
5. Créer une Pull Request

## 📜 Licence

Ce projet est sous licence MIT - voir le fichier [LICENSE](LICENSE) pour plus de détails.estion Maintenance - Monorepo

Système complet de gestion de maintenance industrielle avec backend Express/Sequelize, frontend React et application mobile Expo.

## Architecture

```
gestion-maintenance/
├── backend/          # API Express + Sequelize + PostgreSQL
├── frontend/         # Interface React + Vite + TypeScript
├── mobile/           # App Expo React Native
└── docker-compose.yml # Orchestration des services
```

## Prérequis

- Node.js 18+ et npm
- PostgreSQL 16+
- Docker et Docker Compose (optionnel)

## Configuration Rapide

### 1. Variables d'environnement

**Backend** (copier `backend/env.example` vers `.env`) :
```bash
DB_HOST=localhost
DB_USER=maint_user
DB_PASSWORD=maint_pass
DB_NAME=maintenance
JWT_SECRET=your_super_secret_jwt_key_min_32_chars
```

**Frontend** (copier `frontend/env.example` vers `.env`) :
```bash
VITE_API_URL=http://localhost:5000/api
VITE_BACKEND_URL=http://localhost:5000
```

**Mobile** (copier `mobile/env.example` vers `.env`) :
```bash
EXPO_PUBLIC_BACKEND_URL=http://192.168.1.10:3000
```

### 2. Base de données

```sql
CREATE DATABASE maintenance;
CREATE USER maint_user WITH PASSWORD 'maint_pass';
GRANT ALL PRIVILEGES ON DATABASE maintenance TO maint_user;
```

### 3. Installation et démarrage

```bash
# Backend
cd backend
npm ci
npm run migrate
npm run dev

# Frontend (nouveau terminal)
cd frontend
npm ci
npm run dev

# Mobile (nouveau terminal)
cd mobile
npm install
npm run dev
```

## Services

### Backend (Port 5000)
- **API REST** : Machines, Maintenance, Rapports, Utilisateurs
- **Sécurité** : JWT, Helmet, CORS, Rate Limiting, Validation Joi
- **Upload** : Images avec Sharp, validation des types/tailles
- **Base de données** : Sequelize + PostgreSQL, migrations automatiques

### Frontend (Port 5173)
- **Interface** : React + TypeScript + Tailwind + shadcn/ui
- **Fonctionnalités** : Dashboard, CRUD Machines/Maintenance/Rapports
- **Export** : PDF (jsPDF) et Excel (xlsx) via Web Workers

### Mobile (Expo)
- **Plateforme** : React Native + Expo + TypeScript
- **Fonctionnalités** : Auth, Liste Machines, Maintenance, Rapports
- **Sécurité** : JWT en SecureStore, uploads compressés

## Développement

### Scripts utiles

```bash
# Backend
npm run test          # Tests Jest
npm run migrate       # Migrations DB
npm run seed          # Données de test

# Frontend
npm run lint          # ESLint
npm run type-check    # TypeScript
npm run build         # Build production

# Mobile
npm run dev           # Démarrage Expo
npm run android       # Build Android natif
```

### Structure des données

- **Users** : Rôles (admin, technician, administration)
- **Machines** : Statut, priorité, localisation, images
- **Maintenance** : Planification, récurrence, checklist
- **Reports** : Interventions, pièces utilisées, fichiers
- **FileAttachments** : Gestion centralisée des uploads

## Sécurité

- JWT avec expiration configurable par environnement
- Validation stricte des entrées (Joi/Zod)
- Rate limiting sur auth et uploads
- CORS configuré pour réseau local
- Uploads sécurisés (types/tailles validés)

## Production

### Variables critiques
- `JWT_SECRET` : Clé secrète forte (32+ caractères)
- `DB_PASSWORD` : Mot de passe base de données
- `NODE_ENV=production`
- `FRONTEND_URL` : URL frontend en production

### Docker
```bash
docker-compose up -d
```

## Support

- **Logs** : `backend/logs/` (Winston)
- **Tests** : Jest (backend), ESLint (frontend)
- **Migrations** : `backend/migrations/`
- **Documentation** : READMEs dans chaque module
