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
        ApiEndpoints.maintenance,
        queryParameters: params,
      );

      return (response.data as List)
          .map((json) => MaintenanceModel.fromJson(json))
          .toList();
    } on ServerException catch (e) {
      throw ServerException(e.message);
    } on NetworkException catch (e) {
      throw NetworkException(e.message);
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la récupération de la liste de maintenance');
    }
  }

  @override
  Future<MaintenanceModel> getMaintenanceDetail(String maintenanceId) async {
    try {
      final response = await apiClient.get<dynamic>(
        ApiEndpoints.maintenanceDetail(maintenanceId),
      );

      return MaintenanceModel.fromJson(response.data);
    } on ServerException catch (e) {
      throw ServerException(e.message);
    } on NetworkException catch (e) {
      throw NetworkException(e.message);
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la récupération des détails de maintenance');
    }
  }

  @override
  Future<MaintenanceModel> createMaintenance(Map<String, dynamic> maintenanceData) async {
    try {
      final response = await apiClient.post<dynamic>(
        ApiEndpoints.maintenance,
        data: maintenanceData,
      );

      return MaintenanceModel.fromJson(response.data);
    } on ServerException catch (e) {
      throw ServerException(e.message);
    } on NetworkException catch (e) {
      throw NetworkException(e.message);
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la création de maintenance');
    }
  }

  @override
  Future<MaintenanceModel> updateMaintenance(String maintenanceId, Map<String, dynamic> maintenanceData) async {
    try {
      final response = await apiClient.put<dynamic>(
        ApiEndpoints.maintenanceDetail(maintenanceId),
        data: maintenanceData,
      );

      return MaintenanceModel.fromJson(response.data);
    } on ServerException catch (e) {
      throw ServerException(e.message);
    } on NetworkException catch (e) {
      throw NetworkException(e.message);
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la mise à jour de maintenance');
    }
  }

  @override
  Future<MaintenanceModel> submitMaintenance(String maintenanceId) async {
    try {
      final response = await apiClient.patch<dynamic>(
        ApiEndpoints.maintenanceSubmit(maintenanceId),
      );

      return MaintenanceModel.fromJson(response.data);
    } on ServerException catch (e) {
      throw ServerException(e.message);
    } on NetworkException catch (e) {
      throw NetworkException(e.message);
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
        '${ApiEndpoints.maintenance}/tasks',
        queryParameters: params,
      );

      return (response.data as List)
          .map((json) => MaintenanceTaskModel.fromJson(json))
          .toList();
    } on ServerException catch (e) {
      throw ServerException(e.message);
    } on NetworkException catch (e) {
      throw NetworkException(e.message);
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la récupération des tâches de maintenance');
    }
  }
}
