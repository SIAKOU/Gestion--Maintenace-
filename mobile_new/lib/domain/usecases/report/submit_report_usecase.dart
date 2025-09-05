import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/domain/repositories/report_repository.dart';

/// Use case pour soumettre un rapport pour approbation
class SubmitReportUseCase {
  final ReportRepository repository;

  SubmitReportUseCase({required this.repository});

  /// Soumet un rapport pour approbation (change le statut de 'draft' à 'submitted')
  Future<Either<Failure, void>> call(String reportId) async {
    // Validation de l'ID
    if (reportId.isEmpty) {
      return const Left(ValidationFailure('L\'ID du rapport ne peut pas être vide'));
    }

    try {
      // Vérifier d'abord si le rapport existe et peut être soumis
      final reportResult = await repository.getReportById(reportId);
      
      return await reportResult.fold(
        (failure) => Left(failure),
        (report) async {
          // Vérification du statut - seuls les brouillons peuvent être soumis
          if (report.status != 'draft') {
            return Left(ValidationFailure('Seuls les rapports en brouillon peuvent être soumis. Statut actuel: ${report.status}'));
          }

          // Validation des champs requis pour la soumission
          if (report.title.isEmpty) {
            return const Left(ValidationFailure('Le titre est requis pour soumettre le rapport'));
          }

          if (report.problemDescription.isEmpty) {
            return const Left(ValidationFailure('La description du problème est requise pour soumettre le rapport'));
          }

          if (report.actionsTaken.isEmpty) {
            return const Left(ValidationFailure('Les actions effectuées sont requises pour soumettre le rapport'));
          }

          if (report.machineId.isEmpty) {
            return const Left(ValidationFailure('La machine doit être spécifiée pour soumettre le rapport'));
          }

          if (report.technicianId.isEmpty) {
            return const Left(ValidationFailure('Le technicien doit être spécifié pour soumettre le rapport'));
          }

          // Validation de la durée
          if (report.duration <= 0) {
            return const Left(ValidationFailure('La durée du travail doit être positive pour soumettre le rapport'));
          }

          // Procéder à la soumission
          return await repository.submitReport(reportId);
        },
      );
    } catch (e, stackTrace) {
      return Left(UnknownFailure('Erreur lors de la soumission du rapport: ${e.toString()}', stackTrace));
    }
  }
}
