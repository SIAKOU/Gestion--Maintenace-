import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/usecases/usecase.dart';
import 'package:maintenance_pro/domain/repositories/maintenance_repository.dart';

class DeleteMaintenanceScheduleUseCase 
    implements UseCase<void, String> {
  final MaintenanceRepository repository;

  DeleteMaintenanceScheduleUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String scheduleId) async {
    // Adapter pour supprimer via deleteMaintenance
    return await repository.deleteMaintenance(scheduleId);
  }
}
