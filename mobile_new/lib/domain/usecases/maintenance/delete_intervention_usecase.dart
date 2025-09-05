import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/usecases/usecase.dart';
import 'package:maintenance_pro/domain/repositories/maintenance_repository.dart';

class DeleteInterventionUseCase 
    implements UseCase<void, String> {
  final MaintenanceRepository repository;

  DeleteInterventionUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String interventionId) async {
    return await repository.deleteMaintenance(interventionId);
  }
}
