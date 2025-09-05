import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/usecases/usecase.dart';
import 'package:maintenance_pro/domain/entities/maintenance_entity.dart';
import 'package:maintenance_pro/domain/repositories/maintenance_repository.dart';

class CancelMaintenanceUseCase implements UseCase<MaintenanceEntity, CancelMaintenanceParams> {
  final MaintenanceRepository repository;

  CancelMaintenanceUseCase(this.repository);

  @override
  Future<Either<Failure, MaintenanceEntity>> call(CancelMaintenanceParams params) async {
    return await repository.cancelMaintenance(
      maintenanceId: params.scheduleId,
      reason: params.reason,
    );
  }

  // Call method with parameters for backward compatibility
  Future<Either<Failure, MaintenanceEntity>> callWithParams(
    String scheduleId,
    String reason,
  ) {
    return call(CancelMaintenanceParams(scheduleId, reason));
  }
}

class CancelMaintenanceParams {
  final String scheduleId;
  final String reason;

  const CancelMaintenanceParams(this.scheduleId, this.reason);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CancelMaintenanceParams &&
        other.scheduleId == scheduleId &&
        other.reason == reason;
  }

  @override
  int get hashCode => scheduleId.hashCode ^ reason.hashCode;

  @override
  String toString() => 'CancelMaintenanceParams(scheduleId: $scheduleId, reason: $reason)';
}
