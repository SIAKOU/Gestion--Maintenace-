import 'package:maintenance_pro/core/constants/api_endpoints.dart';
import 'package:maintenance_pro/core/network/api_client.dart';
import 'package:maintenance_pro/core/errors/exceptions.dart';
import 'package:maintenance_pro/data/models/maintenance/maintenance_model.dart';
import 'package:maintenance_pro/data/models/maintenance/maintenance_task_model.dart';

abstract class MaintenanceRemoteDataSource {
  Future<List<MaintenanceModel>> getMaintenanceList({
    int page = 1,
    int limit = 20,
    String? status,
    String? priority,
    String? technicianId,
  });
  
  Future<MaintenanceModel> getMaintenanceDetail(String maintenanceId);
  Future<MaintenanceModel> createMaintenance(Map<String, dynamic> maintenanceData);
  Future<MaintenanceModel> updateMaintenance(String maintenanceId, Map<String, dynamic> maintenanceData);
  Future<MaintenanceModel> submitMaintenance(String maintenanceId);
  Future<List<MaintenanceTaskModel>> getMaintenanceTasks({
    int page = 1,
    int limit = 20,
    String? status,
    DateTime? startDate,
    DateTime? endDate,
  });
  
  // Nouvelles méthodes
  Future<MaintenanceModel> createMaintenanceTask(MaintenanceModel task);
  Future<MaintenanceModel> updateMaintenanceTask(MaintenanceModel task);
  Future<void> deleteMaintenanceTask(String taskId);
  Future<MaintenanceModel> completeMaintenanceTask(
    String taskId,
    String completionNotes,
    List<String>? attachmentPaths,
  );
  Future<List<MaintenanceModel>> getUpcomingMaintenance();
  Future<Map<String, dynamic>> getMaintenanceStats();
}

class MaintenanceRemoteDataSourceImpl implements MaintenanceRemoteDataSource {
  final ApiClient apiClient;

  MaintenanceRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<MaintenanceModel>> getMaintenanceList({
    int page = 1,
    int limit = 20,
    String? status,
    String? priority,
    String? technicianId,
  }) async {
    try {
      final params = {
        'page': page,
        'limit': limit,
        if (status != null) 'status': status,
        if (priority != null) 'priority': priority,
        if (technicianId != null) 'technicianId': technicianId,
      };

      final response = await apiClient.get<dynamic>(
        ApiEndpoints.interventions,
        queryParameters: params,
      );

      return (response.data as List)
          .map((json) => MaintenanceModel.fromJson(json))
          .toList();
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la récupération de la liste de maintenance');
    }
  }

  @override
  Future<MaintenanceModel> getMaintenanceDetail(String maintenanceId) async {
    try {
      final response = await apiClient.get<dynamic>(
        ApiEndpoints.interventionDetail(maintenanceId),
      );

      return MaintenanceModel.fromJson(response.data);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la récupération des détails de maintenance');
    }
  }

  @override
  Future<MaintenanceModel> createMaintenance(Map<String, dynamic> maintenanceData) async {
    try {
      final response = await apiClient.post<dynamic>(
        ApiEndpoints.interventions,
        data: maintenanceData,
      );

      return MaintenanceModel.fromJson(response.data);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la création de maintenance');
    }
  }

  @override
  Future<MaintenanceModel> updateMaintenance(String maintenanceId, Map<String, dynamic> maintenanceData) async {
    try {
      final response = await apiClient.put<dynamic>(
        ApiEndpoints.interventionDetail(maintenanceId),
        data: maintenanceData,
      );

      return MaintenanceModel.fromJson(response.data);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la mise à jour de maintenance');
    }
  }

  @override
  Future<MaintenanceModel> submitMaintenance(String maintenanceId) async {
    try {
      final response = await apiClient.patch<dynamic>(
        ApiEndpoints.interventionComplete(maintenanceId),
      );

      return MaintenanceModel.fromJson(response.data);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la soumission de maintenance');
    }
  }

  @override
  Future<List<MaintenanceTaskModel>> getMaintenanceTasks({
    int page = 1,
    int limit = 20,
    String? status,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final params = {
        'page': page,
        'limit': limit,
        if (status != null) 'status': status,
        if (startDate != null) 'startDate': startDate.toIso8601String(),
        if (endDate != null) 'endDate': endDate.toIso8601String(),
      };

      final response = await apiClient.get<dynamic>(
        '${ApiEndpoints.interventions}/tasks',
        queryParameters: params,
      );

      return (response.data as List)
          .map((json) => MaintenanceTaskModel.fromJson(json))
          .toList();
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la récupération des tâches de maintenance');
    }
  }

  @override
  Future<MaintenanceModel> createMaintenanceTask(MaintenanceModel task) async {
    try {
      final response = await apiClient.post<dynamic>(
        ApiEndpoints.interventions,
        data: task.toJson(),
      );

      return MaintenanceModel.fromJson(response.data);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la création de la tâche de maintenance');
    }
  }

  @override
  Future<MaintenanceModel> updateMaintenanceTask(MaintenanceModel task) async {
    try {
      final response = await apiClient.put<dynamic>(
        ApiEndpoints.interventionDetail(task.id.toString()),
        data: task.toJson(),
      );

      return MaintenanceModel.fromJson(response.data);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la mise à jour de la tâche de maintenance');
    }
  }

  @override
  Future<void> deleteMaintenanceTask(String taskId) async {
    try {
      await apiClient.delete<dynamic>(
        ApiEndpoints.interventionDetail(taskId),
      );
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la suppression de la tâche de maintenance');
    }
  }

  @override
  Future<MaintenanceModel> completeMaintenanceTask(
    String taskId,
    String completionNotes,
    List<String>? attachmentPaths,
  ) async {
    try {
      final data = {
        'completionNotes': completionNotes,
        if (attachmentPaths != null) 'attachmentPaths': attachmentPaths,
      };

      final response = await apiClient.patch<dynamic>(
        ApiEndpoints.interventionComplete(taskId),
        data: data,
      );

      return MaintenanceModel.fromJson(response.data);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la complétion de la tâche de maintenance');
    }
  }

  @override
  Future<List<MaintenanceModel>> getUpcomingMaintenance() async {
    try {
      final params = {
        'status': 'assigned,pending',
        'upcoming': 'true',
      };

      final response = await apiClient.get<dynamic>(
        ApiEndpoints.interventions,
        queryParameters: params,
      );

      return (response.data as List)
          .map((json) => MaintenanceModel.fromJson(json))
          .toList();
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la récupération des maintenances à venir');
    }
  }

  @override
  Future<Map<String, dynamic>> getMaintenanceStats() async {
    try {
      final response = await apiClient.get<dynamic>(
        '${ApiEndpoints.interventions}/stats',
      );

      return response.data as Map<String, dynamic>;
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la récupération des statistiques de maintenance');
    }
  }
}
