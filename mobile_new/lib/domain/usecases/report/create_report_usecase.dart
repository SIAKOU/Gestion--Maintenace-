import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/domain/entities/report_entity.dart';
import 'package:maintenance_pro/domain/repositories/report_repository.dart';

class CreateReportUseCase {
  final ReportRepository repository;

  CreateReportUseCase({required this.repository});

  Future<Either<Failure, ReportEntity>> call({
    required String title,
    required DateTime workDate,
    required DateTime startTime,
    required DateTime endTime,
    required int duration,
    required String machineId,
    required String technicianId,
    required String workType,
    required String problemDescription,
    required String actionsTaken,
    Map<String, dynamic>? partsUsed,
    Map<String, dynamic>? toolsUsed,
    String? observations,
    String? recommendations,
    String priority = 'medium',
  }) async {
    // Validation des champs obligatoires
    if (title.isEmpty) {
      return const Left(ValidationFailure('Le titre est requis'));
    }

    if (workDate.isAfter(DateTime.now())) {
      return const Left(ValidationFailure('La date de travail ne peut pas être dans le futur'));
    }

    if (duration <= 0) {
      return const Left(ValidationFailure('La durée doit être positive'));
    }

    if (machineId.isEmpty) {
      return const Left(ValidationFailure('La machine est requise'));
    }

    if (technicianId.isEmpty) {
      return const Left(ValidationFailure('Le technicien est requis'));
    }

    // Validation du type de travail
    final validWorkTypes = ['maintenance', 'repair', 'inspection', 'installation', 'other'];
    if (!validWorkTypes.contains(workType)) {
      return const Left(ValidationFailure('Type de travail invalide'));
    }

    if (problemDescription.isEmpty) {
      return const Left(ValidationFailure('La description du problème est requise'));
    }

    if (actionsTaken.isEmpty) {
      return const Left(ValidationFailure('Les actions prises sont requises'));
    }

    // Validation de la priorité
    final validPriorities = ['low', 'medium', 'high', 'critical'];
    if (!validPriorities.contains(priority)) {
      return const Left(ValidationFailure('Priorité invalide'));
    }

    return await repository.createReport(
      title: title,
      workDate: workDate,
      startTime: startTime,
      endTime: endTime,
      duration: duration,
      machineId: machineId,
      technicianId: technicianId,
      workType: workType,
      problemDescription: problemDescription,
      actionsTaken: actionsTaken,
      partsUsed: partsUsed,
      toolsUsed: toolsUsed,
      observations: observations,
      recommendations: recommendations,
      priority: priority,
    );
  }

}
