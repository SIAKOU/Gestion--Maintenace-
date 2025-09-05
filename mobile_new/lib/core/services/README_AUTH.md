# Service d'Authentification - Documentation

## Vue d'ensemble

Ce service d'authentification est une solution basique qui utilise `SharedPreferences` pour stocker localement les informations de l'utilisateur connecté. Il est conçu pour être facilement remplaçable par un système d'authentification plus robuste en production.

## Architecture

### AuthService
- **Pattern**: Singleton
- **Stockage**: SharedPreferences (local)
- **Scope**: Application globale

### ServiceInitializer
- Classe utilitaire pour initialiser tous les services de l'app
- À appeler au démarrage de l'application

## Utilisation

### 1. Initialisation (dans main.dart)
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialiser tous les services
  await ServiceInitializer.initializeServices();
  
  runApp(MyApp());
}
```

### 2. Utilisation dans les pages/widgets
```dart
// Obtenir l'ID de l'utilisateur connecté
String userId = AuthService.instance.getCurrentUserId();

// Obtenir le nom de l'utilisateur
String userName = AuthService.instance.getCurrentUserName();

// Obtenir le rôle de l'utilisateur
String role = AuthService.instance.getCurrentUserRole();

// Vérifier si l'utilisateur est connecté
bool isLoggedIn = AuthService.instance.isLoggedIn;
```

### 3. Connexion/Déconnexion
```dart
// Connexion avec des données personnalisées
await AuthService.instance.login(
  userId: 'user123',
  userName: 'John Doe',
  role: 'technician',
);

// Connexion avec des utilisateurs prédéfinis
await AuthService.instance.loginAsDefaultUser();
await AuthService.instance.loginAsAdmin();
await AuthService.instance.loginAsSupervisor();

// Déconnexion
await AuthService.instance.logout();
```

## Utilisateurs de démonstration

Le service inclut 3 utilisateurs de test :

1. **Technicien** (par défaut)
   - ID: `tech_001`
   - Nom: `Jean Dupont`
   - Rôle: `technician`

2. **Administrateur**
   - ID: `admin_001`
   - Nom: `Marie Martin`
   - Rôle: `admin`

3. **Superviseur**
   - ID: `super_001`
   - Nom: `Pierre Durand`
   - Rôle: `supervisor`

## Gestion d'erreurs

Le service inclut une gestion d'erreurs basique :
- Si aucun utilisateur n'est connecté, un utilisateur par défaut est généré
- En cas d'erreur lors de la récupération des données, des valeurs par défaut sont retournées
- Les erreurs sont loggées en mode développement via `debugPrint`

## Migration vers un système d'authentification réel

Pour remplacer ce système par une vraie authentification (JWT, OAuth, etc.) :

1. **Remplacer AuthService** par votre implémentation
2. **Garder la même interface** pour éviter de casser le code existant
3. **Modifier ServiceInitializer** pour initialiser votre nouveau service
4. **Supprimer les méthodes de démonstration** (`loginAsDefaultUser`, etc.)

### Exemple d'interface à maintenir :
```dart
abstract class IAuthService {
  Future<void> init();
  String getCurrentUserId();
  String getCurrentUserName();
  String getCurrentUserRole();
  bool get isLoggedIn;
  Future<void> login({required String token});
  Future<void> logout();
}
```

## Sécurité

⚠️ **IMPORTANT** : Ce service est prévu pour le développement et les démonstrations.

En production, vous devez :
- Utiliser un système d'authentification sécurisé (JWT, OAuth2, etc.)
- Stocker les tokens de manière sécurisée (`flutter_secure_storage`)
- Implémenter l'expiration et le rafraîchissement des tokens
- Valider les permissions côté serveur
- Chiffrer les données sensibles

## Intégration avec l'état global

Si vous utilisez des gestionnaires d'état comme BLoC ou Provider, vous pouvez :

1. **Créer un AuthBloc/AuthCubit** qui utilise ce service
2. **Écouter les changements d'état** d'authentification
3. **Synchroniser avec l'état global** de l'application

### Exemple avec BLoC :
```dart
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService = AuthService.instance;
  
  AuthBloc() : super(AuthInitial()) {
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<Login>(_onLogin);
    on<Logout>(_onLogout);
  }
  
  Future<void> _onCheckAuthStatus(
    CheckAuthStatus event,
    Emitter<AuthState> emit,
  ) async {
    if (_authService.isLoggedIn) {
      emit(AuthAuthenticated(
        userId: _authService.getCurrentUserId(),
        userName: _authService.getCurrentUserName(),
        role: _authService.getCurrentUserRole(),
      ));
    } else {
      emit(AuthUnauthenticated());
    }
  }
}
```

## Tests

Pour tester ce service :

```dart
// Dans vos tests unitaires
void main() {
  group('AuthService Tests', () {
    late AuthService authService;
    
    setUp(() async {
      authService = AuthService.instance;
      await authService.init();
    });
    
    test('should login user successfully', () async {
      await authService.login(
        userId: 'test_user',
        userName: 'Test User',
        role: 'technician',
      );
      
      expect(authService.isLoggedIn, true);
      expect(authService.getCurrentUserId(), 'test_user');
      expect(authService.getCurrentUserName(), 'Test User');
      expect(authService.getCurrentUserRole(), 'technician');
    });
  });
}
```
