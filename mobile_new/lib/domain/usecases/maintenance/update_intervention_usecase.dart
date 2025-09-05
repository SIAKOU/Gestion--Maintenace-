import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/usecases/usecase.dart';
import 'package:maintenance_pro/domain/entities/intervention_entity.dart';
import 'package:maintenance_pro/domain/repositories/maintenance_repository.dart';

class UpdateInterventionUseCase 
    implements UseCase<InterventionEntity, UpdateInterventionParams> {
  final MaintenanceRepository repository;

  UpdateInterventionUseCase(this.repository);

  @override
  Future<Either<Failure, InterventionEntity>> call(UpdateInterventionParams params) async {
    final maintenance = params.intervention.toMaintenanceEntity();
    final result = await repository.updateMaintenance(
      maintenanceId: params.interventionId,
      title: maintenance.title,
      description: maintenance.description,
      urgency: maintenance.urgency,
      status: maintenance.status,
      type: maintenance.type,
      technicianId: maintenance.technicianId,
      estimatedDuration: maintenance.estimatedDuration,
      actualDuration: maintenance.actualDuration,
      diagnosis: maintenance.diagnosis,
      solution: maintenance.solution,
      partsUsed: maintenance.partsUsed,
      cost: maintenance.cost,
      notes: maintenance.notes,
    );

    return result.map((updatedMaintenance) => 
        InterventionEntity.fromMaintenanceEntity(
          updatedMaintenance,
          priority: params.intervention.priority,
          responseTime: params.intervention.responseTime,
          isEmergency: params.intervention.isEmergency,
        ),
    );
  }

  // Call method with parameters for backward compatibility
  Future<Either<Failure, InterventionEntity>> callWithParams(
    String interventionId,
    InterventionEntity intervention,
  ) {
    return call(UpdateInterventionParams(interventionId, intervention));
  }
}

class UpdateInterventionParams {
  final String interventionId;
  final InterventionEntity intervention;

  const UpdateInterventionParams(this.interventionId, this.intervention);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateInterventionParams &&
        other.interventionId == interventionId &&
        other.intervention == intervention;
  }

  @override
  int get hashCode => interventionId.hashCode ^ intervention.hashCode;

  @override
  String toString() => 'UpdateInterventionParams(interventionId: $interventionId, intervention: $intervention)';
}
