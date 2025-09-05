// lib/core/services/service_initializer.dart
import 'package:maintenance_pro/core/services/simple_auth_service.dart';
import '../utils/logger.dart';

/// Classe utilitaire pour initialiser tous les services de l'application
class ServiceInitializer {
  /// Initialise tous les services nécessaires
  /// Doit être appelée au démarrage de l'application
  static Future<void> initialize() async {
    try {
      Logger.info('Initialisation des services...', 'ServiceInit');
      
      // Initialiser le service d'authentification simple
      await SimpleAuthService.instance.init();
      
      Logger.info('Services initialisés avec succès', 'ServiceInit');
    } catch (e) {
      Logger.error('Erreur lors de l\'initialisation des services', 'ServiceInit', e);
    }
    
    // Ici on pourrait initialiser d'autres services :
    // - Service de cache
    // - Service de notifications
    // - Service de base de données locale
    // - Service de géolocalisation
    // - etc.
  }
  
  /// Initialise tous les services nécessaires (alias pour compatibilité)
  static Future<void> initializeServices() async {
    await initialize();
  }
  
  /// Nettoie les services lors de la fermeture de l'app
  static Future<void> cleanupServices() async {
    // Cleanup des services si nécessaire
    // Par exemple : fermer les connexions, sauvegarder l'état, etc.
  }
}
