import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/domain/entities/maintenance_entity.dart';
import 'package:maintenance_pro/domain/repositories/maintenance_repository.dart';

class CreateMaintenanceUseCase {
  final MaintenanceRepository repository;

  CreateMaintenanceUseCase({required this.repository});

  Future<Either<Failure, MaintenanceEntity>> call({
    required String title,
    required String description,
    required String urgency,
    required String type,
    required String machineId,
    required String requesterId,
    int? estimatedDuration,
    String? notes,
  }) async {
    // Validation des champs obligatoires
    if (title.isEmpty) {
      return const Left(ValidationFailure('Le titre est requis'));
    }

    if (description.isEmpty) {
      return const Left(ValidationFailure('La description est requise'));
    }

    if (machineId.isEmpty) {
      return const Left(ValidationFailure('La machine est requise'));
    }

    if (requesterId.isEmpty) {
      return const Left(ValidationFailure('Le demandeur est requis'));
    }

    if (estimatedDuration != null && estimatedDuration <= 0) {
      return const Left(ValidationFailure('La durée estimée doit être positive'));
    }

    // Validation des types de maintenance
    final validTypes = ['preventive', 'corrective', 'emergency', 'inspection'];
    if (!validTypes.contains(type)) {
      return const Left(ValidationFailure('Type de maintenance invalide'));
    }

    // Validation des niveaux d'urgence
    final validUrgencies = ['low', 'medium', 'high', 'critical'];
    if (!validUrgencies.contains(urgency)) {
      return const Left(ValidationFailure('Niveau d\'urgence invalide'));
    }

    return await repository.createMaintenance(
      title: title,
      description: description,
      urgency: urgency,
      type: type,
      machineId: machineId,
      requesterId: requesterId,
      estimatedDuration: estimatedDuration,
      notes: notes,
    );
  }
}
