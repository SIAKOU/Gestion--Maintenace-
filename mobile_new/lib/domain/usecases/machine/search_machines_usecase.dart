import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/models/paginated_response.dart';
import 'package:maintenance_pro/domain/entities/machine_entity.dart';
import 'package:maintenance_pro/domain/repositories/machine_repository.dart';

/// Use case pour rechercher des machines
class SearchMachinesUseCase {
  final MachineRepository repository;

  SearchMachinesUseCase({required this.repository});

  /// Recherche des machines selon différents critères
  Future<Either<Failure, PaginatedResponse<MachineEntity>>> call({
    required String query,
    int page = 1,
    int limit = 20,
    String? department,
    String? status,
    String? location,
  }) async {
    // Validation de la requête de recherche
    if (query.trim().isEmpty) {
      return const Left(ValidationFailure('La requête de recherche ne peut pas être vide'));
    }

    if (query.trim().length < 2) {
      return const Left(ValidationFailure('La requête de recherche doit contenir au moins 2 caractères'));
    }

    // Validation des paramètres de pagination
    if (page < 1) {
      return const Left(ValidationFailure('Le numéro de page doit être supérieur à 0'));
    }

    if (limit < 1 || limit > 100) {
      return const Left(ValidationFailure('La limite doit être entre 1 et 100'));
    }

    try {
      return await repository.searchMachines(
        query: query.trim(),
        page: page,
        limit: limit,
        department: department,
        status: status,
        location: location,
      );
    } catch (e, stackTrace) {
      return Left(UnknownFailure('Erreur lors de la recherche de machines: ${e.toString()}', stackTrace));
    }
  }
}
