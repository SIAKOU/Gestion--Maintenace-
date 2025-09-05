import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/usecases/usecase.dart';
import 'package:maintenance_pro/domain/entities/maintenance_entity.dart';
import 'package:maintenance_pro/domain/repositories/maintenance_repository.dart';

class AssignInterventionUseCase implements UseCase<MaintenanceEntity, AssignInterventionParams> {
  final MaintenanceRepository repository;

  AssignInterventionUseCase(this.repository);

  @override
  Future<Either<Failure, MaintenanceEntity>> call(AssignInterventionParams params) async {
    return await repository.assignTechnician(
      maintenanceId: params.interventionId,
      technicianId: params.technicianId,
    );
  }

  // Call method with parameters for backward compatibility
  Future<Either<Failure, MaintenanceEntity>> callWithParams(
    String interventionId,
    String technicianId,
  ) {
    return call(AssignInterventionParams(interventionId, technicianId));
  }
}

class AssignInterventionParams {
  final String interventionId;
  final String technicianId;

  const AssignInterventionParams(this.interventionId, this.technicianId);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AssignInterventionParams &&
        other.interventionId == interventionId &&
        other.technicianId == technicianId;
  }

  @override
  int get hashCode => interventionId.hashCode ^ technicianId.hashCode;

  @override
  String toString() => 'AssignInterventionParams(interventionId: $interventionId, technicianId: $technicianId)';
}
