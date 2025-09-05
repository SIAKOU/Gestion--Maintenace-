/// Configuration des endpoints API pour l'application mobile MaintenancePro
/// Ces endpoints pointent vers le backend Node.js/Express
class ApiEndpoints {
  // URL de base de l'API - configuration dynamique
  static String get baseUrl {
    // En développement, utiliser des configurations flexibles
    const String apiUrl = String.fromEnvironment('API_URL');
    if (apiUrl.isNotEmpty) {
      return apiUrl;
    }
    
    // Configuration par défaut selon la plateforme
    return 'http://10.0.2.2:5000/api'; // Pour émulateur Android
    // return 'http://localhost:5000/api'; // Pour iOS simulator
    // return 'http://192.168.1.100:5000/api'; // Pour appareil physique (à adapter)
  }

  // Endpoints d'authentification
  static const String login = '/auth/login';
  static const String profile = '/auth/profile';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me'; // Alias pour profile
  static const String refreshToken = '/auth/refresh-token';
  static const String changePassword = '/auth/change-password';
  static const String requestPasswordReset = '/auth/request-password-reset';
  static const String resetPassword = '/auth/reset-password';
  
  // Endpoints des machines
  static const String machines = '/machines';
  static String machineDetail(String id) => '/machines/$id';
  static const String machineStatus = '/machines/status';
  static String machineMaintenanceHistory(String id) => '/machines/$id/maintenance-history';
  
  // Endpoints des interventions/maintenance (à implémenter selon le besoin)
  static const String interventions = '/interventions';
  static String interventionDetail(String id) => '/interventions/$id';
  static String interventionAssign(String id) => '/interventions/$id/assign';
  static String interventionComplete(String id) => '/interventions/$id/complete';
  static const String myInterventions = '/interventions/my';
  static const String pendingInterventions = '/interventions/pending';
  
  // Endpoints des plannings de maintenance
  static const String maintenanceSchedules = '/maintenance-schedules';
  static String maintenanceScheduleDetail(String id) => '/maintenance-schedules/$id';
  
  // Endpoints des rapports
  static const String reports = '/reports';
  static String reportDetail(String id) => '/reports/$id';
  static String reportSubmit(String id) => '/reports/$id/submit';
  static String reportApprove(String id) => '/reports/$id/approve';
  static String reportReject(String id) => '/reports/$id/reject';
  static const String myReports = '/reports/my';
  
  // Endpoints des fichiers
  static const String upload = '/upload';
  static String downloadFile(String fileId) => '/files/$fileId';
  static String deleteFile(String fileId) => '/files/$fileId';
  
  // Endpoints des utilisateurs (admin seulement)
  static const String users = '/users';
  static String userDetail(String id) => '/users/$id';
  static String userToggleStatus(String id) => '/users/$id/toggle-status';
  
  // Endpoints des statistiques
  static const String statsOverview = '/stats/overview';
  static const String statsMachineEfficiency = '/stats/machine-efficiency';
  static const String statsInterventionMetrics = '/stats/intervention-metrics';
  
  // Endpoints des audits
  static const String auditLogs = '/audit-logs';
  
  // Méthode utilitaire pour construire une URL complète
  static String buildUrl(String endpoint) {
    return '$baseUrl$endpoint';
  }
  
  // Méthode utilitaire pour ajouter des paramètres de pagination
  static Map<String, dynamic> addPaginationParams(
    Map<String, dynamic> params, {
    int page = 1,
    int limit = 20,
  }) {
    return {
      ...params,
      'page': page,
      'limit': limit,
    };
  }
  
  // Méthode utilitaire pour ajouter des paramètres de filtre
  static Map<String, dynamic> addFilterParams(
    Map<String, dynamic> params, {
    String? status,
    String? search,
    String? technicianId,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    final newParams = {...params};
    
    if (status != null) newParams['status'] = status;
    if (search != null) newParams['search'] = search;
    if (technicianId != null) newParams['technicianId'] = technicianId;
    if (startDate != null) newParams['startDate'] = startDate.toIso8601String();
    if (endDate != null) newParams['endDate'] = endDate.toIso8601String();
    
    return newParams;
  }
}
