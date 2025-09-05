import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/domain/entities/machine_entity.dart';
import 'package:maintenance_pro/domain/repositories/machine_repository.dart';

class GetMachinesUseCase {
  final MachineRepository repository;

  GetMachinesUseCase({required this.repository});

  Future<Either<Failure, List<MachineEntity>>> call({
    int page = 1,
    int limit = 20,
    String? status,
    String? search,
  }) async {
    // Validation des paramètres
    if (page < 1) {
      return const Left(ValidationFailure('Le numéro de page doit être supérieur à 0'));
    }

    if (limit < 1 || limit > 100) {
      return const Left(ValidationFailure('La limite doit être entre 1 et 100'));
    }

    return await repository.getMachines(
      page: page,
      limit: limit,
      status: status,
      search: search,
    );
  }
}
