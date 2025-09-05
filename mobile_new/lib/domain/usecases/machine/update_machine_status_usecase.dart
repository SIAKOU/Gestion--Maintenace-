import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/domain/entities/machine_entity.dart';
import 'package:maintenance_pro/domain/repositories/machine_repository.dart';

class UpdateMachineStatusUseCase {
  final MachineRepository repository;

  UpdateMachineStatusUseCase({required this.repository});

  Future<Either<Failure, MachineEntity>> call(
    String machineId,
    String status,
  ) async {
    // Validation des entrées
    if (machineId.isEmpty) {
      return const Left(ValidationFailure('L\'ID de la machine est requis'));
    }

    if (status.isEmpty) {
      return const Left(ValidationFailure('Le statut est requis'));
    }

    // Validation des statuts valides
    final validStatuses = ['operational', 'maintenance', 'breakdown', 'retired'];
    if (!validStatuses.contains(status)) {
      return const Left(ValidationFailure('Statut invalide'));
    }

    return await repository.updateMachineStatus(
      machineId: machineId,
      status: status,
    );
  }
}
