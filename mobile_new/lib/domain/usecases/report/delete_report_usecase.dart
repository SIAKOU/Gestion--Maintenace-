import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/domain/repositories/report_repository.dart';

/// Use case pour supprimer un rapport
class DeleteReportUseCase {
  final ReportRepository repository;

  DeleteReportUseCase({required this.repository});

  /// Supprime un rapport par son ID
  Future<Either<Failure, void>> call(String reportId) async {
    // Validation de l'ID
    if (reportId.isEmpty) {
      return const Left(ValidationFailure('L\'ID du rapport ne peut pas être vide'));
    }

    try {
      // Vérifier d'abord si le rapport existe et peut être supprimé
      final reportResult = await repository.getReportById(reportId);
      
      return await reportResult.fold(
        (failure) => Left(failure),
        (report) async {
          // Vérification des permissions - certains statuts ne peuvent pas être supprimés
          final protectedStatuses = ['approved', 'archived'];
          if (protectedStatuses.contains(report.status)) {
            return Left(ValidationFailure('Ce rapport ne peut pas être supprimé car il est ${report.status}'));
          }

          // Procéder à la suppression
          return await repository.deleteReport(reportId);
        },
      );
    } catch (e, stackTrace) {
      return Left(UnknownFailure('Erreur lors de la suppression du rapport: ${e.toString()}', stackTrace));
    }
  }
}
