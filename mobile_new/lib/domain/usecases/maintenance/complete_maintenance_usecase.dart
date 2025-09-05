import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/usecases/usecase.dart';
import 'package:maintenance_pro/domain/entities/maintenance_entity.dart';
import 'package:maintenance_pro/domain/repositories/maintenance_repository.dart';

class CompleteMaintenanceUseCase implements UseCase<MaintenanceEntity, CompleteMaintenanceParams> {
  final MaintenanceRepository repository;

  CompleteMaintenanceUseCase(this.repository);

  @override
  Future<Either<Failure, MaintenanceEntity>> call(CompleteMaintenanceParams params) async {
    return await repository.completeMaintenance(
      maintenanceId: params.scheduleId,
      actualDuration: 60, // valeur par défaut, à adapter selon les besoins
      solution: params.completionNotes ?? 'Maintenance terminée',
      partsUsed: params.partsUsed != null 
        ? {for (var part in params.partsUsed!) part: 1}
        : null,
      cost: params.actualCost ?? 0.0,
    );
  }

  // Call method with parameters for backward compatibility
  Future<Either<Failure, MaintenanceEntity>> callWithParams(
    String scheduleId,
    String? completionNotes,
    double? actualCost,
    List<String>? partsUsed,
  ) {
    return call(CompleteMaintenanceParams(
      scheduleId: scheduleId,
      completionNotes: completionNotes,
      actualCost: actualCost,
      partsUsed: partsUsed,
    ));
  }
}

class CompleteMaintenanceParams {
  final String scheduleId;
  final String? completionNotes;
  final double? actualCost;
  final List<String>? partsUsed;

  const CompleteMaintenanceParams({
    required this.scheduleId,
    this.completionNotes,
    this.actualCost,
    this.partsUsed,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CompleteMaintenanceParams &&
        other.scheduleId == scheduleId &&
        other.completionNotes == completionNotes &&
        other.actualCost == actualCost &&
        _listEquals(other.partsUsed, partsUsed);
  }

  @override
  int get hashCode {
    return scheduleId.hashCode ^
        completionNotes.hashCode ^
        actualCost.hashCode ^
        partsUsed.hashCode;
  }

  @override
  String toString() {
    return 'CompleteMaintenanceParams(scheduleId: $scheduleId, completionNotes: $completionNotes, actualCost: $actualCost, partsUsed: $partsUsed)';
  }

  bool _listEquals<T>(List<T>? a, List<T>? b) {
    if (a == null) return b == null;
    if (b == null || a.length != b.length) return false;
    for (int index = 0; index < a.length; index++) {
      if (a[index] != b[index]) return false;
    }
    return true;
  }
}
