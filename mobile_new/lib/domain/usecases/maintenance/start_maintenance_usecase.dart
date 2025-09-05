import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/usecases/usecase.dart';
import 'package:maintenance_pro/domain/entities/maintenance_entity.dart';
import 'package:maintenance_pro/domain/repositories/maintenance_repository.dart';

class StartMaintenanceUseCase implements UseCase<MaintenanceEntity, String> {
  final MaintenanceRepository repository;

  StartMaintenanceUseCase(this.repository);

  @override
  Future<Either<Failure, MaintenanceEntity>> call(String maintenanceId) async {
    return await repository.startMaintenance(maintenanceId);
  }
}
