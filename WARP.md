# WARP.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

## Common Commands

### Database Setup
```bash
# Create PostgreSQL database (Windows)
psql -U postgres -c "CREATE USER maintenance_user WITH PASSWORD 'SIAKOU2006';"
psql -U postgres -c "CREATE DATABASE maintenance_db OWNER maintenance_user;"
psql -U postgres -c "GRANT ALL PRIVILEGES ON DATABASE maintenance_db TO maintenance_user;"
```

### Backend Development
```bash
# Install dependencies and start development server
cd backend
npm install
npm run dev

# Run tests
npm test

# Database operations
npm run migrate          # Run migrations
npm run seed            # Seed database
npm run reset-db        # Reset database with fresh migrations and seeds

# Production build
npm start
```

### Frontend Development
```bash
# Install dependencies and start development server
cd frontend
npm install
npm run dev

# Build for production
npm run build

# Linting and type checking
npm run lint
npm run lint:fix
npm run type-check

# Bundle analysis
npm run analyze
```

### Mobile Development (Flutter)
```bash
# Setup and dependencies
cd mobile
flutter pub get
flutter packages pub run build_runner build

# Development
flutter run                    # Default device
flutter run -d android        # Android emulator
flutter run -d ios           # iOS simulator

# Build for release
flutter build apk             # Android APK
flutter build ipa             # iOS IPA

# Testing
flutter test
```

### Full Stack Development
```bash
# Start all services with Docker
docker-compose up -d

# Test API connectivity
node test_api_communication.js

# Create test users
node backend/create-test-users.js
```

## Code Architecture

### Three-Tier Architecture
This is a full-stack maintenance management system with three main components:

1. **Backend (Node.js/Express)**: REST API server with PostgreSQL database
2. **Frontend (React/TypeScript)**: Web application using Vite, Tailwind CSS, and ShadCN UI
3. **Mobile (Flutter/Dart)**: Cross-platform mobile app with Clean Architecture

### Backend Architecture (Node.js/Express)
- **Database**: PostgreSQL with Sequelize ORM
- **Authentication**: JWT tokens with role-based access control (admin, technicien, administration)
- **File Management**: Multer for uploads, served from `uploads/` directory
- **Logging**: Winston for structured logging
- **Security**: Helmet, CORS, rate limiting, bcrypt password hashing

**Core Models**: User → Machine → Intervention → Report → FileAttachment → AuditLog → MaintenanceSchedule

**Key Relations**: 
- Users can be assigned multiple Interventions and create Reports
- Machines have multiple Interventions and Reports
- Reports belong to a Technician and a Machine
- FileAttachments can be linked to Reports, Interventions, or MaintenanceSchedules

### Frontend Architecture (React/TypeScript)
- **Build System**: Vite with TypeScript, SWC for fast compilation
- **UI Framework**: React with Radix UI components and Tailwind CSS
- **Routing**: React Router with protected routes and role-based layouts
- **State Management**: React Query for server state, React Hook Form for forms
- **Authentication**: Context-based auth with automatic token refresh

**Key Components**:
- `ProtectedRoute`: Handles authentication and role-based access
- `Layout`: Main application shell with navigation
- Page components in `src/pages/` (Dashboard, Reports, Machines, etc.)

### Mobile Architecture (Flutter/Dart)
- **Pattern**: Clean Architecture with BLoC state management
- **Structure**: 
  - `core/`: Configuration, services, utilities
  - `data/`: Repository implementations, data sources
  - `domain/`: Business logic, entities, use cases
  - `presentation/`: UI, BLoCs, widgets
- **Dependency Injection**: GetIt for service location
- **API Communication**: Dio HTTP client with automatic platform-specific URL resolution
- **Authentication**: Secure storage for tokens, biometric authentication support

**Platform-Specific API URLs**:
- Android Emulator: `http://10.0.2.2:5000/api`
- iOS Simulator: `http://localhost:5000/api`
- Physical devices: Uses local network IP automatically

### Database Schema Overview
```sql
-- Core entities with their relationships
Users (admin, technicien, administration roles)
  ├── Interventions (technician_id, requester_id)
  ├── Reports (technician_id, reviewed_by)
  └── AuditLogs (user_id)

Machines
  ├── Interventions (machine_id)
  ├── Reports (machine_id)
  └── MaintenanceSchedules (machine_id)

FileAttachments (polymorphic)
  ├── Interventions (intervention_id)
  ├── Reports (report_id)
  └── MaintenanceSchedules (maintenance_schedule_id)
```

### Development Workflow
1. Backend must be running first (port 5000)
2. Frontend connects via proxy configuration to backend API
3. Mobile apps auto-detect platform and configure API endpoints accordingly
4. All components share the same PostgreSQL database
5. CORS is configured to allow local network access for mobile development

### API Endpoints Structure
- `/api/auth/*` - Authentication and user management
- `/api/reports/*` - Maintenance reports CRUD
- `/api/machines/*` - Industrial equipment management
- `/api/users/*` - User management (admin only)
- `/api/maintenance-schedules/*` - Scheduled maintenance
- `/api/health` - Server health check
- `/api/config-check` - Configuration validation

### Environment Configuration
Each component has specific environment requirements:
- **Backend**: Database credentials, JWT secret, CORS origins
- **Frontend**: API URLs for development/production proxy
- **Mobile**: Platform-specific backend URLs, feature flags
