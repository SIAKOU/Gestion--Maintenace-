import 'package:maintenance_pro/core/constants/api_endpoints.dart';
import 'package:maintenance_pro/core/network/api_client.dart';
import 'package:maintenance_pro/core/errors/exceptions.dart';
import 'package:maintenance_pro/data/models/machine/machine_model.dart';
import 'package:maintenance_pro/data/models/maintenance/maintenance_task_model.dart';

abstract class MachineRemoteDataSource {
  Future<List<MachineModel>> getMachines({
    int page = 1,
    int limit = 20,
    String? status,
    String? search,
  });
  
  Future<MachineModel> getMachineDetail(String machineId);
  Future<MachineModel> updateMachineStatus(String machineId, String status);
  Future<List<MaintenanceTaskModel>> getMachineMaintenanceHistory(String machineId);
}

class MachineRemoteDataSourceImpl implements MachineRemoteDataSource {
  final ApiClient apiClient;

  MachineRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<MachineModel>> getMachines({
    int page = 1,
    int limit = 20,
    String? status,
    String? search,
  }) async {
    try {
      final params = {
        'page': page,
        'limit': limit,
        if (status != null) 'status': status,
        if (search != null) 'search': search,
      };

      final response = await apiClient.get<dynamic>(
        ApiEndpoints.machines,
        queryParameters: params,
      );

      return (response.data as List)
          .map((json) => MachineModel.fromJson(json))
          .toList();
    } on ServerException catch (e) {
      throw ServerException(e.message);
    } on NetworkException catch (e) {
      throw NetworkException(e.message);
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la récupération des machines');
    }
  }

  @override
  Future<MachineModel> getMachineDetail(String machineId) async {
    try {
      final response = await apiClient.get<dynamic>(
        ApiEndpoints.machineDetail(machineId),
      );

      return MachineModel.fromJson(response.data);
    } on ServerException catch (e) {
      throw ServerException(e.message);
    } on NetworkException catch (e) {
      throw NetworkException(e.message);
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la récupération des détails de la machine');
    }
  }

  @override
  Future<MachineModel> updateMachineStatus(String machineId, String status) async {
    try {
      final response = await apiClient.put<dynamic>(
        ApiEndpoints.machineStatus,
        data: {
          'machineId': machineId,
          'status': status,
        },
      );

      return MachineModel.fromJson(response.data);
    } on ServerException catch (e) {
      throw ServerException(e.message);
    } on NetworkException catch (e) {
      throw NetworkException(e.message);
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la mise à jour du statut');
    }
  }

  @override
  Future<List<MaintenanceTaskModel>> getMachineMaintenanceHistory(String machineId) async {
    try {
      final response = await apiClient.get<dynamic>(
        '${ApiEndpoints.machineDetail(machineId)}/maintenance-history',
      );

      return (response.data as List)
          .map((json) => MaintenanceTaskModel.fromJson(json))
          .toList();
    } on ServerException catch (e) {
      throw ServerException(e.message);
    } on NetworkException catch (e) {
      throw NetworkException(e.message);
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la récupération de l\'historique de maintenance');
    }
  }
}
