import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/usecases/usecase.dart';
import 'package:maintenance_pro/domain/entities/maintenance_entity.dart';
import 'package:maintenance_pro/domain/repositories/maintenance_repository.dart';

class CompleteInterventionUseCase implements UseCase<MaintenanceEntity, CompleteInterventionParams> {
  final MaintenanceRepository repository;

  CompleteInterventionUseCase(this.repository);

  @override
  Future<Either<Failure, MaintenanceEntity>> call(CompleteInterventionParams params) async {
    return await repository.completeMaintenance(
      maintenanceId: params.interventionId,
      actualDuration: params.actualDuration.toInt(),
      solution: params.solution,
      partsUsed: {for (var part in params.partsUsed) part: 1},
      cost: params.cost,
    );
  }

  // Call method with parameters for backward compatibility
  Future<Either<Failure, MaintenanceEntity>> callWithParams(
    String interventionId,
    String diagnosis,
    String solution,
    double actualDuration,
    List<String> partsUsed,
    double cost,
  ) {
    return call(CompleteInterventionParams(
      interventionId: interventionId,
      diagnosis: diagnosis,
      solution: solution,
      actualDuration: actualDuration,
      partsUsed: partsUsed,
      cost: cost,
    ));
  }
}

class CompleteInterventionParams {
  final String interventionId;
  final String diagnosis;
  final String solution;
  final double actualDuration;
  final List<String> partsUsed;
  final double cost;

  const CompleteInterventionParams({
    required this.interventionId,
    required this.diagnosis,
    required this.solution,
    required this.actualDuration,
    required this.partsUsed,
    required this.cost,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CompleteInterventionParams &&
        other.interventionId == interventionId &&
        other.diagnosis == diagnosis &&
        other.solution == solution &&
        other.actualDuration == actualDuration &&
        _listEquals(other.partsUsed, partsUsed) &&
        other.cost == cost;
  }

  @override
  int get hashCode {
    return interventionId.hashCode ^
        diagnosis.hashCode ^
        solution.hashCode ^
        actualDuration.hashCode ^
        partsUsed.hashCode ^
        cost.hashCode;
  }

  @override
  String toString() {
    return 'CompleteInterventionParams(interventionId: $interventionId, diagnosis: $diagnosis, solution: $solution, actualDuration: $actualDuration, partsUsed: $partsUsed, cost: $cost)';
  }

  bool _listEquals<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (int index = 0; index < a.length; index++) {
      if (a[index] != b[index]) return false;
    }
    return true;
  }
}
