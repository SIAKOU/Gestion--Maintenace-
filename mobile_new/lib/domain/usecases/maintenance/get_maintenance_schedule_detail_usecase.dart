import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/usecases/usecase.dart';
import 'package:maintenance_pro/domain/entities/maintenance_schedule_entity.dart';
import 'package:maintenance_pro/domain/repositories/maintenance_repository.dart';

class GetMaintenanceScheduleDetailUseCase 
    implements UseCase<MaintenanceScheduleEntity, String> {
  final MaintenanceRepository repository;

  GetMaintenanceScheduleDetailUseCase(this.repository);

  @override
  Future<Either<Failure, MaintenanceScheduleEntity>> call(String scheduleId) async {
    // Adapter pour utiliser getMaintenanceById
    final result = await repository.getMaintenanceById(scheduleId);
    return result.map((maintenance) => MaintenanceScheduleEntity(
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
    ));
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
}
