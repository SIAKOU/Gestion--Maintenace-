import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/usecases/usecase.dart';
import 'package:maintenance_pro/domain/entities/intervention_entity.dart';
import 'package:maintenance_pro/domain/repositories/maintenance_repository.dart';

class GetInterventionDetailUseCase 
    implements UseCase<InterventionEntity, String> {
  final MaintenanceRepository repository;

  GetInterventionDetailUseCase(this.repository);

  @override
  Future<Either<Failure, InterventionEntity>> call(String interventionId) async {
    final result = await repository.getMaintenanceById(interventionId);
    return result.map((maintenance) => 
        InterventionEntity.fromMaintenanceEntity(maintenance),
    );
  }
}
