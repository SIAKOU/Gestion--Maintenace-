// lib/core/constants/storage_keys.dart

/// Clés de stockage pour le stockage local sécurisé et les préférences partagées
/// Ces clés sont utilisées pour persister les données de l'application localement
class StorageKeys {
  // Clés pour le stockage sécurisé (SecureStorage)
  static const String authToken = 'auth_token';
  static const String refreshToken = 'refresh_token';
  static const String tokenExpiry = 'token_expiry';
  static const String userId = 'user_id';
  static const String userEmail = 'user_email';
  static const String fcmToken = 'fcm_token';
  
  // Clés pour les préférences partagées (SharedPreferences)
  static const String appTheme = 'app_theme';
  static const String appLanguage = 'app_language';
  static const String firstLaunch = 'first_launch';
  static const String lastSyncDate = 'last_sync_date';
  static const String userPreferences = 'user_preferences';
  static const String appSettings = 'app_settings';
  static const String cachedMachines = 'cached_machines';
  static const String cachedInterventions = 'cached_interventions';
  static const String cachedReports = 'cached_reports';
  static const String cachedUserData = 'cached_user_data';
  
  // Clés pour le cache des données métier
  static const String machineListCache = 'machine_list_cache';
  static const String interventionListCache = 'intervention_list_cache';
  static const String reportListCache = 'report_list_cache';
  static const String userListCache = 'user_list_cache';
  static const String statsCache = 'stats_cache';
  
  // Clés pour les préférences utilisateur
  static const String notificationsEnabled = 'notifications_enabled';
  static const String biometricAuthEnabled = 'biometric_auth_enabled';
  static const String offlineModeEnabled = 'offline_mode_enabled';
  static const String autoSyncEnabled = 'auto_sync_enabled';
  static const String syncFrequency = 'sync_frequency';
  static const String imageQuality = 'image_quality';
  static const String videoQuality = 'video_quality';
  
  // Clés pour l'état de l'application
  static const String lastAppVersion = 'last_app_version';
  static const String migrationVersion = 'migration_version';
  static const String appCrashLogs = 'app_crash_logs';
  static const String appAnalyticsConsent = 'app_analytics_consent';
  
  // Clés pour la navigation et l'UI
  static const String lastVisitedRoute = 'last_visited_route';
  static const String dashboardLayout = 'dashboard_layout';
  static const String listViewType = 'list_view_type';
  static const String mapViewType = 'map_view_type';
  
  // Clés pour les données temporaires
  static const String tempUploadQueue = 'temp_upload_queue';
  static const String tempFormData = 'temp_form_data';
  static const String tempSessionData = 'temp_session_data';
  
  // Méthodes utilitaires pour construire des clés spécifiques
  static String machineDetailKey(String machineId) {
    return 'machine_detail_$machineId';
  }
  
  static String interventionDetailKey(String interventionId) {
    return 'intervention_detail_$interventionId';
  }
  
  static String reportDetailKey(String reportId) {
    return 'report_detail_$reportId';
  }
  
  static String userDetailKey(String userId) {
    return 'user_detail_$userId';
  }
  
  static String cacheKeyWithTimestamp(String baseKey) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '${baseKey}_$timestamp';
  }
  
  // Méthode pour obtenir toutes les clés de cache de données
  static List<String> getDataCacheKeys() {
    return [
      machineListCache,
      interventionListCache,
      reportListCache,
      userListCache,
      statsCache,
    ];
  }
  
  // Méthode pour obtenir toutes les clés de préférences utilisateur
  static List<String> getUserPreferenceKeys() {
    return [
      notificationsEnabled,
      biometricAuthEnabled,
      offlineModeEnabled,
      autoSyncEnabled,
      syncFrequency,
      imageQuality,
      videoQuality,
    ];
  }
  
  // Méthode pour obtenir toutes les clés d'état de l'application
  static List<String> getAppStateKeys() {
    return [
      lastAppVersion,
      migrationVersion,
      appCrashLogs,
      appAnalyticsConsent,
    ];
  }
}
