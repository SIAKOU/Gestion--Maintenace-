import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/usecases/usecase.dart';
import 'package:maintenance_pro/domain/entities/maintenance_schedule_entity.dart';
import 'package:maintenance_pro/domain/repositories/maintenance_repository.dart';

class UpdateMaintenanceScheduleUseCase 
    implements UseCase<MaintenanceScheduleEntity, UpdateMaintenanceScheduleParams> {
  final MaintenanceRepository repository;

  UpdateMaintenanceScheduleUseCase(this.repository);

  @override
  Future<Either<Failure, MaintenanceScheduleEntity>> call(UpdateMaintenanceScheduleParams params) async {
    // Convertir MaintenanceScheduleEntity vers les paramètres de updateMaintenance
    final schedule = params.schedule;
    
    final result = await repository.updateMaintenance(
      maintenanceId: params.scheduleId,
      title: schedule.title,
      description: schedule.description,
      urgency: _priorityToUrgency(schedule.priority),
      type: schedule.type,
      notes: 'Planification: ${schedule.frequency}',
    );

    return result.map((updatedMaintenance) => schedule.copyWith(
      updatedAt: updatedMaintenance.updatedAt,
      linkedMaintenance: updatedMaintenance,
    ));
  }

  String _priorityToUrgency(String priority) {
    switch (priority) {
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

  // Call method with parameters for backward compatibility
  Future<Either<Failure, MaintenanceScheduleEntity>> callWithParams(
    String scheduleId,
    MaintenanceScheduleEntity schedule,
  ) {
    return call(UpdateMaintenanceScheduleParams(scheduleId, schedule));
  }
}

class UpdateMaintenanceScheduleParams {
  final String scheduleId;
  final MaintenanceScheduleEntity schedule;

  const UpdateMaintenanceScheduleParams(this.scheduleId, this.schedule);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateMaintenanceScheduleParams &&
        other.scheduleId == scheduleId &&
        other.schedule == schedule;
  }

  @override
  int get hashCode => scheduleId.hashCode ^ schedule.hashCode;

  @override
  String toString() => 'UpdateMaintenanceScheduleParams(scheduleId: $scheduleId, schedule: $schedule)';
}
