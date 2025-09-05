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
      return const Left(ValidationFailure('L\'ID de la maintenance est requis'));
    }

    // Validation des types si fourni
    if (maintenanceType != null) {
      final validTypes = ['preventive', 'corrective', 'emergency', 'inspection'];
      if (!validTypes.contains(maintenanceType)) {
        return const Left(ValidationFailure('Type de maintenance invalide'));
      }
    }

    // Validation des priorités si fourni
    if (priority != null) {
      final validPriorities = ['low', 'medium', 'high', 'critical'];
      if (!validPriorities.contains(priority)) {
        return const Left(ValidationFailure('Priorité invalide'));
      }
    }

    // Validation de la durée si fournie
    if (estimatedDuration != null && estimatedDuration <= 0) {
      return const Left(ValidationFailure('La durée estimée doit être positive'));
    }

    // Mapper les paramètres vers ceux disponibles dans updateMaintenance
    String? mappedNotes = completionNotes;
    if (frequency != null || checklist != null || requiredParts != null) {
      final additionalInfo = <String>[];
      if (frequency != null) additionalInfo.add('Fréquence: $frequency');
      if (checklist != null) additionalInfo.add('Checklist: ${checklist.length} tâches');
      if (requiredParts != null) additionalInfo.add('Pièces: ${requiredParts.length} éléments');
      mappedNotes = [mappedNotes, ...additionalInfo].where((e) => e != null).join(' | ');
    }

    return await repository.updateMaintenance(
      maintenanceId: maintenanceId,
      title: title,
      description: description,
      urgency: priority, // Mapper priority vers urgency
      status: status,
      type: maintenanceType,
      estimatedDuration: estimatedDuration,
      cost: estimatedCost,
      notes: mappedNotes,
      // Note: Certains paramètres ne sont pas disponibles dans le repository
      // comme machineId, scheduledDate, actualCost, completedAt, etc.
      // Il faudrait étendre le repository pour supporter ces champs
    );
  }
}
