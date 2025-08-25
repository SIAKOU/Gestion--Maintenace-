# Architecture du Système Gestion Maintenance

## Vue d'ensemble

```mermaid
graph TB
    subgraph "Frontend (React + TypeScript)"
        UI[Interface Utilisateur]
        Components[Composants UI]
        State[État Global]
    end
    
    subgraph "Mobile (Expo RN)"
        MobileUI[Interface Mobile]
        MobileAuth[Authentification]
        OfflineCache[Cache Offline]
    end
    
    subgraph "Backend (Express + Sequelize)"
        API[API REST]
        Auth[Authentification JWT]
        Upload[Gestion Uploads]
        Validation[Validation Joi]
    end
    
    subgraph "Base de Données"
        PG[(PostgreSQL)]
        Users[Users]
        Machines[Machines]
        Maintenance[Maintenance Schedules]
        Reports[Reports]
        Files[File Attachments]
        Audit[Audit Logs]
    end
    
    UI --> API
    MobileUI --> API
    API --> Auth
    API --> Validation
    API --> Upload
    API --> PG
    Upload --> Files
    Auth --> Users
```

## Flux d'authentification

```mermaid
sequenceDiagram
    participant U as Utilisateur
    participant F as Frontend/Mobile
    participant B as Backend
    participant DB as Base de Données
    
    U->>F: Saisie email/password
    F->>B: POST /api/auth/login
    B->>DB: Vérification credentials
    DB-->>B: Utilisateur + hash
    B->>B: Validation bcrypt
    B->>B: Génération JWT
    B-->>F: Token + user data
    F->>F: Stockage token (localStorage/SecureStore)
    F->>B: Requêtes avec Authorization: Bearer
    B->>B: Vérification JWT
    B-->>F: Données protégées
```

## Structure de la base de données

```mermaid
erDiagram
    USERS ||--o{ INTERVENTIONS : "technician_id"
    USERS ||--o{ INTERVENTIONS : "requester_id"
    USERS ||--o{ REPORTS : "technician_id"
    USERS ||--o{ REPORTS : "reviewed_by"
    USERS ||--o{ FILE_ATTACHMENTS : "uploaded_by"
    USERS ||--o{ AUDIT_LOGS : "user_id"
    USERS ||--o{ MAINTENANCE_SCHEDULES : "technician_id"
    USERS ||--o{ MAINTENANCE_SCHEDULES : "completed_by"

    MACHINES ||--o{ INTERVENTIONS : "machine_id"
    MACHINES ||--o{ REPORTS : "machine_id"
    MACHINES ||--o{ MAINTENANCE_SCHEDULES : "machine_id"

    REPORTS ||--o{ FILE_ATTACHMENTS : "report_id"
    INTERVENTIONS ||--o{ FILE_ATTACHMENTS : "intervention_id"
    MAINTENANCE_SCHEDULES ||--o{ FILE_ATTACHMENTS : "maintenance_schedule_id"

    USERS {
        int id PK
        string firstName
        string lastName
        string email UK
        string role
        boolean isActive
        string avatar
        timestamp lastLogin
        timestamp updatedAt
    }

    MACHINES {
        int id PK
        string name
        string reference UK
        string status
        string priority
        string image
        timestamp updatedAt
    }

    MAINTENANCE_SCHEDULES {
        int id PK
        string title
        int machineId FK
        int technicianId FK
        date scheduledDate
        string status
        string frequency
        timestamp updatedAt
    }

    REPORTS {
        int id PK
        string title
        int machineId FK
        int technicianId FK
        string status
        timestamp updatedAt
    }
```

## Sécurité et Middleware

```mermaid
graph LR
    subgraph "Requête HTTP"
        Request[Requête]
        Headers[Headers]
        Body[Body]
    end
    
    subgraph "Pipeline de Sécurité"
        CORS[CORS]
        Helmet[Helmet]
        RateLimit[Rate Limiting]
        Auth[Authentification JWT]
        Validation[Validation Joi]
        Upload[Upload Multer]
    end
    
    subgraph "Contrôleur"
        Controller[Logique Métier]
        Database[Base de Données]
    end
    
    Request --> CORS
    CORS --> Helmet
    Helmet --> RateLimit
    RateLimit --> Auth
    Auth --> Validation
    Validation --> Upload
    Upload --> Controller
    Controller --> Database
```

## Gestion des uploads

```mermaid
flowchart TD
    A[Fichier uploadé] --> B{Validation type}
    B -->|Image| C[Sharp - Redimensionnement]
    B -->|PDF/Doc| D[Validation taille]
    C --> E[Stockage local]
    D --> E
    E --> F[Enregistrement DB]
    F --> G[URL publique]
    
    H[Suppression] --> I{Type fichier}
    I -->|Image| J[Suppression fichier]
    I -->|Document| J
    J --> K[Suppression DB]
```

## Configuration par environnement

| Variable | Dev | Test | Prod |
|----------|-----|------|------|
| NODE_ENV | development | test | production |
| JWT_EXPIRES | 24h | 1h | 8h |
| LOG_LEVEL | debug | info | warn |
| CORS_ORIGIN | * | localhost | FRONTEND_URL |
| DB_LOGGING | true | false | false |
