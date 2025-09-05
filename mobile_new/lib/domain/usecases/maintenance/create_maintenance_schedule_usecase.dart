import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/usecases/usecase.dart';
import 'package:maintenance_pro/domain/entities/maintenance_schedule_entity.dart';
import 'package:maintenance_pro/domain/repositories/maintenance_repository.dart';

class CreateMaintenanceScheduleParams {
  final String title;
  final String description;
  final String machineId;
  final String type;
  final String priority;
  final DateTime scheduledDate;
  final String frequency;
  final String? recurrencePattern;
  final List<String>? checklist;
  final List<String>? requiredParts;
  final double? estimatedCost;
  final String createdBy;
  final String? assignedTo;

  const CreateMaintenanceScheduleParams({
    required this.title,
    required this.description,
    required this.machineId,
    required this.type,
    required this.priority,
    required this.scheduledDate,
    required this.frequency,
    this.recurrencePattern,
    this.checklist,
    this.requiredParts,
    this.estimatedCost,
    required this.createdBy,
    this.assignedTo,
  });
}

class CreateMaintenanceScheduleUseCase 
    implements UseCase<MaintenanceScheduleEntity, CreateMaintenanceScheduleParams> {
  final MaintenanceRepository repository;

  CreateMaintenanceScheduleUseCase(this.repository);

  @override
  Future<Either<Failure, MaintenanceScheduleEntity>> call(CreateMaintenanceScheduleParams params) async {
    // Pour l'instant, créons une MaintenanceEntity et générons une MaintenanceScheduleEntity fictive
    // Dans une vraie implémentation, il faudrait un MaintenanceScheduleRepository séparé
    final result = await repository.createMaintenance(
      title: params.title,
      description: params.description,
      urgency: _priorityToUrgency(params.priority),
      type: params.type,
      machineId: params.machineId,
      requesterId: params.createdBy,
      notes: 'Planification: ${params.frequency}',
    );

    return result.map((maintenance) => MaintenanceScheduleEntity(
      id: maintenance.id,
      title: maintenance.title,
      description: maintenance.description,
      machineId: maintenance.machineId,
      type: maintenance.type,
      priority: params.priority,
      scheduledDate: params.scheduledDate,
      frequency: params.frequency,
      recurrencePattern: params.recurrencePattern,
      checklist: params.checklist,
      requiredParts: params.requiredParts,
      estimatedCost: params.estimatedCost,
      status: 'scheduled',
      createdBy: params.createdBy,
      assignedTo: params.assignedTo,
      createdAt: maintenance.createdAt,
      updatedAt: maintenance.updatedAt,
      linkedMaintenance: maintenance,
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
}
