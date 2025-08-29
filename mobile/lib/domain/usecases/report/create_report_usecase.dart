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
    required String startTime,
    required String endTime,
    required int duration,
    required String machineId,
    required String workType,
    required String problemDescription,
    required String actionsTaken,
    String? observations,
    String? recommendations,
    List<Map<String, dynamic>>? partsUsed,
    List<Map<String, dynamic>>? toolsUsed,
    String? priority,
  }) async {
    // Validation des champs obligatoires
    if (title.isEmpty) {
      return Left(ValidationFailure('Le titre est requis'));
    }

    if (workDate.isAfter(DateTime.now())) {
      return Left(ValidationFailure('La date de travail ne peut pas être dans le futur'));
    }

    if (duration <= 0) {
      return Left(ValidationFailure('La durée doit être positive'));
    }

    if (machineId.isEmpty) {
      return Left(ValidationFailure('La machine est requise'));
    }

    // Validation du type de travail
    final validWorkTypes = ['maintenance', 'repair', 'inspection', 'installation', 'other'];
    if (!validWorkTypes.contains(workType)) {
      return Left(ValidationFailure('Type de travail invalide'));
    }

    if (problemDescription.isEmpty) {
      return Left(ValidationFailure('La description du problème est requise'));
    }

    if (actionsTaken.isEmpty) {
      return Left(ValidationFailure('Les actions prises sont requises'));
    }

    // Validation des heures
    if (!_isValidTime(startTime) || !_isValidTime(endTime)) {
      return Left(ValidationFailure('Format d\'heure invalide (HH:MM)'));
    }

    // Validation de la priorité si fournie
    if (priority != null) {
      final validPriorities = ['low', 'medium', 'high', 'critical'];
      if (!validPriorities.contains(priority)) {
        return Left(ValidationFailure('Priorité invalide'));
      }
    }

    return await repository.createReport(
      title: title,
      workDate: workDate,
      startTime: startTime,
      endTime: endTime,
      duration: duration,
      machineId: machineId,
      workType: workType,
      problemDescription: problemDescription,
      actionsTaken: actionsTaken,
      observations: observations,
      recommendations: recommendations,
      partsUsed: partsUsed,
      toolsUsed: toolsUsed,
      priority: priority,
    );
  }

  bool _isValidTime(String time) {
    final timeRegex = RegExp(r'^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$');
    return timeRegex.hasMatch(time);
  }
}
