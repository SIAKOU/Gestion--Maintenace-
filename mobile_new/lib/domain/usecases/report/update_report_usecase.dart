import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/domain/entities/report_entity.dart';
import 'package:maintenance_pro/domain/repositories/report_repository.dart';

/// Use case pour mettre à jour un rapport existant
class UpdateReportUseCase {
  final ReportRepository repository;

  UpdateReportUseCase({required this.repository});

  /// Met à jour un rapport existant
  Future<Either<Failure, ReportEntity>> call(
    String reportId,
    ReportEntity updatedReport, {
    List<String>? newAttachmentPaths,
    List<String>? attachmentsToDelete,
  }) async {
    // Validations
    if (reportId.isEmpty) {
      return const Left(ValidationFailure('L\'ID du rapport ne peut pas être vide'));
    }

    if (updatedReport.title.isEmpty) {
      return const Left(ValidationFailure('Le titre est requis'));
    }

    if (updatedReport.machineId.isEmpty) {
      return const Left(ValidationFailure('La machine est requise'));
    }

    if (updatedReport.technicianId.isEmpty) {
      return const Left(ValidationFailure('Le technicien est requis'));
    }

    if (updatedReport.problemDescription.isEmpty) {
      return const Left(ValidationFailure('La description du problème est requise'));
    }

    if (updatedReport.actionsTaken.isEmpty) {
      return const Left(ValidationFailure('Les actions effectuées sont requises'));
    }

    if (updatedReport.startTime.isAfter(updatedReport.endTime)) {
      return const Left(ValidationFailure('L\'heure de début doit être antérieure à l\'heure de fin'));
    }

    // Validation du statut - certains statuts ne peuvent pas être modifiés
    final readOnlyStatuses = ['approved', 'archived'];
    if (readOnlyStatuses.contains(updatedReport.status)) {
      return const Left(ValidationFailure('Ce rapport ne peut plus être modifié'));
    }

    try {
      // Mapper les propriétés de updatedReport vers les paramètres du repository
      return await repository.updateReport(
        reportId: reportId,
        title: updatedReport.title,
        workDate: updatedReport.workDate,
        startTime: updatedReport.startTime,
        endTime: updatedReport.endTime,
        duration: updatedReport.duration,
        machineId: updatedReport.machineId,
        workType: updatedReport.workType,
        problemDescription: updatedReport.problemDescription,
        actionsTaken: updatedReport.actionsTaken,
        partsUsed: updatedReport.partsUsed,
        toolsUsed: updatedReport.toolsUsed,
        observations: updatedReport.observations,
        recommendations: updatedReport.recommendations,
        priority: updatedReport.priority,
      );
      // Note: newAttachmentPaths et attachmentsToDelete ne sont pas supportés
      // par la méthode updateReport du repository. Il faudrait des méthodes séparées
      // pour gérer les pièces jointes.
    } catch (e, stackTrace) {
      return Left(UnknownFailure('Erreur lors de la mise à jour du rapport: ${e.toString()}', stackTrace));
    }
  }
}
