import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/domain/entities/machine_entity.dart';
import 'package:maintenance_pro/domain/repositories/machine_repository.dart';

class GetMachineDetailUseCase {
  final MachineRepository repository;

  GetMachineDetailUseCase({required this.repository});

  Future<Either<Failure, MachineEntity>> call(String machineId) async {
    // Validation de l'ID
    if (machineId.isEmpty) {
      return const Left(ValidationFailure('L\'ID de la machine est requis'));
    }

    return await repository.getMachineById(machineId);
  }
}
