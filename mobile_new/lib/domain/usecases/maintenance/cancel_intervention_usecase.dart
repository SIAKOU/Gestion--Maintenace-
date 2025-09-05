import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/usecases/usecase.dart';
import 'package:maintenance_pro/domain/entities/maintenance_entity.dart';
import 'package:maintenance_pro/domain/repositories/maintenance_repository.dart';

class CancelInterventionUseCase implements UseCase<MaintenanceEntity, CancelInterventionParams> {
  final MaintenanceRepository repository;

  CancelInterventionUseCase(this.repository);

  @override
  Future<Either<Failure, MaintenanceEntity>> call(CancelInterventionParams params) async {
    return await repository.cancelMaintenance(
      maintenanceId: params.interventionId,
      reason: params.reason,
    );
  }

  // Call method with parameters for backward compatibility
  Future<Either<Failure, MaintenanceEntity>> callWithParams(
    String interventionId,
    String reason,
  ) {
    return call(CancelInterventionParams(interventionId, reason));
  }
}

class CancelInterventionParams {
  final String interventionId;
  final String reason;

  const CancelInterventionParams(this.interventionId, this.reason);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CancelInterventionParams &&
        other.interventionId == interventionId &&
        other.reason == reason;
  }

  @override
  int get hashCode => interventionId.hashCode ^ reason.hashCode;

  @override
  String toString() => 'CancelInterventionParams(interventionId: $interventionId, reason: $reason)';
}
