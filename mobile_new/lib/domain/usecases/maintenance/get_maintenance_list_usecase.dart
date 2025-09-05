import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/domain/entities/maintenance_entity.dart';
import 'package:maintenance_pro/domain/repositories/maintenance_repository.dart';

class GetMaintenanceListUseCase {
  final MaintenanceRepository repository;

  GetMaintenanceListUseCase({required this.repository});

  Future<Either<Failure, List<MaintenanceEntity>>> call({
    int page = 1,
    int limit = 20,
    String? status,
    String? type,
    String? priority,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    // Validation des paramètres
    if (page < 1) {
      return const Left(ValidationFailure('Le numéro de page doit être supérieur à 0'));
    }

    if (limit < 1 || limit > 100) {
      return const Left(ValidationFailure('La limite doit être entre 1 et 100'));
    }

    // Validation des dates
    if (startDate != null && endDate != null && startDate.isAfter(endDate)) {
      return const Left(ValidationFailure('La date de début doit être avant la date de fin'));
    }

    return await repository.getMaintenances(
      page: page,
      limit: limit,
      status: status,
      type: type,
      urgency: priority, // Mapper priority vers urgency
      // Note: startDate et endDate ne sont pas disponibles dans getMaintenances
      // Il faudrait les ajouter au repository ou filtrer après
    );
  }
}
