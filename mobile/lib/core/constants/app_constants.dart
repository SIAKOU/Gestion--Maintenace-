// lib/core/constants/app_constants.dart

/// Constantes globales de l'application MaintenancePro Mobile
class AppConstants {
  // Configuration de l'application
  static const String appName = 'MaintenancePro Mobile';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';
  
  // Configuration des timeouts
  static const int apiTimeout = 30000; // 30 secondes
  static const int connectTimeout = 10000; // 10 secondes
  static const int receiveTimeout = 30000; // 30 secondes
  
  // Configuration de la pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  // Configuration des fichiers
  static const int maxFileSize = 10 * 1024 * 1024; // 10MB
  static const List<String> allowedImageTypes = [
    'image/jpeg',
    'image/png',
    'image/gif',
  ];
  static const List<String> allowedDocumentTypes = [
    'application/pdf',
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  ];
  static const List<String> allowedVideoTypes = [
    'video/mp4',
    'video/quicktime',
  ];
  
  // Configuration des dates
  static const String dateFormat = 'dd/MM/yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String apiDateFormat = 'yyyy-MM-dd';
  static const String apiDateTimeFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'";
  
  // Configuration des rôles utilisateurs
  static const String roleAdmin = 'admin';
  static const String roleTechnician = 'technician';
  static const String roleAdministration = 'administration';
  
  // Statuts des interventions
  static const String statusPending = 'pending';
  static const String statusAssigned = 'assigned';
  static const String statusInProgress = 'in_progress';
  static const String statusCompleted = 'completed';
  static const String statusCancelled = 'cancelled';
  
  // Statuts des rapports
  static const String reportStatusDraft = 'draft';
  static const String reportStatusSubmitted = 'submitted';
  static const String reportStatusApproved = 'approved';
  static const String reportStatusRejected = 'rejected';
  
  // Statuts des machines
  static const String machineStatusOperational = 'operational';
  static const String machineStatusMaintenance = 'maintenance';
  static const String machineStatusOutOfService = 'out_of_service';
  static const String machineStatusRetired = 'retired';
  
  // Priorités des interventions
  static const String priorityLow = 'low';
  static const String priorityMedium = 'medium';
  static const String priorityHigh = 'high';
  static const String priorityCritical = 'critical';
  
  // Types de maintenance
  static const String maintenanceTypePreventive = 'preventive';
  static const String maintenanceTypeCorrective = 'corrective';
  static const String maintenanceTypePredictive = 'predictive';
  
  // Chemins des assets
  static const String assetsImages = 'assets/images/';
  static const String assetsIcons = 'assets/icons/';
  static const String assetsFonts = 'assets/fonts/';
  
  // URLs et liens
  static const String privacyPolicyUrl = 'https://votre-domaine.com/privacy';
  static const String termsOfServiceUrl = 'https://votre-domaine.com/terms';
  static const String supportEmail = 'support@maintenancepro.com';
  
  // Messages d'erreur génériques
  static const String networkError = 'Erreur de connexion. Vérifiez votre connexion internet.';
  static const String serverError = 'Erreur serveur. Veuillez réessayer plus tard.';
  static const String unauthorizedError = 'Session expirée. Veuillez vous reconnecter.';
  static const String unknownError = 'Une erreur inattendue s\'est produite.';
  
  // Messages de succès
  static const String loginSuccess = 'Connexion réussie!';
  static const String logoutSuccess = 'Déconnexion réussie!';
  static const String saveSuccess = 'Enregistrement réussi!';
  static const String deleteSuccess = 'Suppression réussie!';
  static const String uploadSuccess = 'Téléchargement réussi!';
  
  // Textes de l'interface
  static const String appTitle = 'MaintenancePro';
  static const String welcomeMessage = 'Bienvenue dans MaintenancePro Mobile';
  static const String loading = 'Chargement...';
  static const String retry = 'Réessayer';
  static const String noData = 'Aucune donnée disponible';
  static const String noInternet = 'Pas de connexion internet';
  
  // Configuration des animations
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration snackbarDuration = Duration(seconds: 3);
  
  // Configuration du cache
  static const Duration cacheDuration = Duration(minutes: 5);
  static const int maxCacheSize = 100; // Nombre maximum d'éléments en cache
  
  // Configuration de la localisation
  static const String defaultLocale = 'fr';
  static const List<String> supportedLocales = ['fr', 'en'];
  
  // Configuration du thème
  static const double defaultBorderRadius = 12.0;
  static const double defaultPadding = 16.0;
  static const double defaultElevation = 2.0;
  
  // Méthodes utilitaires
  static List<String> getAllowedFileTypes() {
    return [
      ...allowedImageTypes,
      ...allowedDocumentTypes,
      ...allowedVideoTypes,
    ];
  }
  
  static Map<String, String> getStatusLabels() {
    return {
      statusPending: 'En attente',
      statusAssigned: 'Assignée',
      statusInProgress: 'En cours',
      statusCompleted: 'Terminée',
      statusCancelled: 'Annulée',
    };
  }
  
  static Map<String, String> getPriorityLabels() {
    return {
      priorityLow: 'Basse',
      priorityMedium: 'Moyenne',
      priorityHigh: 'Haute',
      priorityCritical: 'Critique',
    };
  }
  
  static Map<String, String> getRoleLabels() {
    return {
      roleAdmin: 'Administrateur',
      roleTechnician: 'Technicien',
      roleAdministration: 'Administration',
    };
  }
}
