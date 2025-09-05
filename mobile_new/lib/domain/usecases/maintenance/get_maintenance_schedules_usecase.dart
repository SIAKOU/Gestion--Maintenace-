import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/usecases/usecase.dart';
import 'package:maintenance_pro/domain/entities/maintenance_schedule_entity.dart';
import 'package:maintenance_pro/domain/repositories/maintenance_repository.dart';

class GetMaintenanceSchedulesUseCase 
    implements UseCase<List<MaintenanceScheduleEntity>, GetMaintenanceSchedulesParams> {
  final MaintenanceRepository repository;

  GetMaintenanceSchedulesUseCase(this.repository);

  @override
  Future<Either<Failure, List<MaintenanceScheduleEntity>>> call(
    GetMaintenanceSchedulesParams params,
  ) async {
    // Adapté pour utiliser getMaintenances et filtrer par type 'preventive'
    final result = await repository.getMaintenances(
      page: params.page,
      limit: params.limit,
      status: params.status,
      type: 'preventive', // Filtrer les maintenances préventives
      search: params.search,
    );

    return result.map((maintenances) => 
      maintenances.map((maintenance) => MaintenanceScheduleEntity(
        id: maintenance.id,
        title: maintenance.title,
        description: maintenance.description,
        machineId: maintenance.machineId,
        type: maintenance.type,
        priority: _urgencyToPriority(maintenance.urgency),
        scheduledDate: maintenance.requestDate,
        frequency: 'once', // Valeur par défaut
        status: _mapStatus(maintenance.status),
        createdBy: maintenance.requesterId,
        assignedTo: maintenance.technicianId,
        createdAt: maintenance.createdAt,
        updatedAt: maintenance.updatedAt,
        linkedMaintenance: maintenance,
      )).toList(),
    );
  }

  String _urgencyToPriority(String urgency) {
    switch (urgency) {
      case 'critical':
        return 'critical';
      case 'high':
        return 'high';
      case 'medium':
        return 'medium';
      case 'low':
      default:
        return 'low';
    }
  }

  String _mapStatus(String maintenanceStatus) {
    switch (maintenanceStatus) {
      case 'pending':
        return 'scheduled';
      case 'in_progress':
        return 'in_progress';
      case 'completed':
        return 'completed';
      case 'cancelled':
        return 'cancelled';
      default:
        return 'scheduled';
    }
  }

  // Call method with named parameters for backward compatibility
  Future<Either<Failure, List<MaintenanceScheduleEntity>>> callWithParams({
    int page = 1,
    int limit = 10,
    String? status,
    String? maintenanceType,
    String? search,
  }) {
    return call(GetMaintenanceSchedulesParams(
      page: page,
      limit: limit,
      status: status,
      maintenanceType: maintenanceType,
      search: search,
    ));
  }
}

class GetMaintenanceSchedulesParams {
  final int page;
  final int limit;
  final String? status;
  final String? maintenanceType;
  final String? search;

  const GetMaintenanceSchedulesParams({
    this.page = 1,
    this.limit = 10,
    this.status,
    this.maintenanceType,
    this.search,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetMaintenanceSchedulesParams &&
        other.page == page &&
        other.limit == limit &&
        other.status == status &&
        other.maintenanceType == maintenanceType &&
        other.search == search;
  }

  @override
  int get hashCode {
    return page.hashCode ^
        limit.hashCode ^
        status.hashCode ^
        maintenanceType.hashCode ^
        search.hashCode;
  }

  @override
  String toString() {
    return 'GetMaintenanceSchedulesParams(page: $page, limit: $limit, status: $status, maintenanceType: $maintenanceType, search: $search)';
  }
}
