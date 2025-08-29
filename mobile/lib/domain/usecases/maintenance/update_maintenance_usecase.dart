import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/domain/entities/maintenance_entity.dart';
import 'package:maintenance_pro/domain/repositories/maintenance_repository.dart';

class UpdateMaintenanceUseCase {
  final MaintenanceRepository repository;

  UpdateMaintenanceUseCase({required this.repository});

  Future<Either<Failure, MaintenanceEntity>> call({
    required String maintenanceId,
    String? title,
    String? machineId,
    DateTime? scheduledDate,
    String? maintenanceType,
    String? priority,
    int? estimatedDuration,
    String? description,
    String? frequency,
    Map<String, dynamic>? recurrencePattern,
    List<Map<String, dynamic>>? checklist,
    List<Map<String, dynamic>>? requiredParts,
    double? estimatedCost,
    double? actualCost,
    String? status,
    DateTime? completedAt,
    String? completionNotes,
  }) async {
    // Validation de l'ID
    if (maintenanceId.isEmpty) {
      return Left(ValidationFailure('L\'ID de la maintenance est requis'));
    }

    // Validation des types si fourni
    if (maintenanceType != null) {
      final validTypes = ['preventive', 'corrective', 'emergency', 'inspection'];
      if (!validTypes.contains(maintenanceType)) {
        return Left(ValidationFailure('Type de maintenance invalide'));
      }
    }

    // Validation des priorités si fourni
    if (priority != null) {
      final validPriorities = ['low', 'medium', 'high', 'critical'];
      if (!validPriorities.contains(priority)) {
        return Left(ValidationFailure('Priorité invalide'));
      }
    }

    // Validation de la durée si fournie
    if (estimatedDuration != null && estimatedDuration <= 0) {
      return Left(ValidationFailure('La durée estimée doit être positive'));
    }

    return await repository.updateMaintenance(
      maintenanceId: maintenanceId,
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
      actualCost: actualCost,
      status: status,
      completedAt: completedAt,
      completionNotes: completionNotes,
    );
  }
}
