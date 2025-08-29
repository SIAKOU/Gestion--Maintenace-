import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/domain/entities/maintenance_entity.dart';
import 'package:maintenance_pro/domain/repositories/maintenance_repository.dart';

class CreateMaintenanceUseCase {
  final MaintenanceRepository repository;

  CreateMaintenanceUseCase({required this.repository});

  Future<Either<Failure, MaintenanceEntity>> call({
    required String title,
    required String machineId,
    required DateTime scheduledDate,
    required String maintenanceType,
    required String priority,
    required int estimatedDuration,
    String? description,
    String? frequency,
    Map<String, dynamic>? recurrencePattern,
    List<Map<String, dynamic>>? checklist,
    List<Map<String, dynamic>>? requiredParts,
    double? estimatedCost,
  }) async {
    // Validation des champs obligatoires
    if (title.isEmpty) {
      return Left(ValidationFailure('Le titre est requis'));
    }

    if (machineId.isEmpty) {
      return Left(ValidationFailure('La machine est requise'));
    }

    if (scheduledDate.isBefore(DateTime.now())) {
      return Left(ValidationFailure('La date planifiée doit être dans le futur'));
    }

    if (estimatedDuration <= 0) {
      return Left(ValidationFailure('La durée estimée doit être positive'));
    }

    // Validation des types de maintenance
    final validTypes = ['preventive', 'corrective', 'emergency', 'inspection'];
    if (!validTypes.contains(maintenanceType)) {
      return Left(ValidationFailure('Type de maintenance invalide'));
    }

    // Validation des priorités
    final validPriorities = ['low', 'medium', 'high', 'critical'];
    if (!validPriorities.contains(priority)) {
      return Left(ValidationFailure('Priorité invalide'));
    }

    return await repository.createMaintenance(
      title: title,
      machineId: machineId,
      scheduledDate: scheduledDate,
      maintenanceType: maintenanceType,
      priority: priority,
      estimatedDuration: estimatedDuration,
      description: description,
      frequency: frequency,
      recurrencePattern: recurrencePattern,
      checklist: checklist,
      requiredParts: requiredParts,
      estimatedCost: estimatedCost,
    );
  }
}
