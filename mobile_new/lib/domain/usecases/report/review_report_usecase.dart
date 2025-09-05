import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/domain/repositories/report_repository.dart';

/// Use case pour réviser/approuver/rejeter un rapport
class ReviewReportUseCase {
  final ReportRepository repository;

  ReviewReportUseCase({required this.repository});

  /// Révise un rapport (approuve ou rejette)
  Future<Either<Failure, void>> call(
    String reportId,
    String reviewNotes,
    String status, // 'approved' ou 'rejected'
  ) async {
    // Validation de l'ID
    if (reportId.isEmpty) {
      return const Left(ValidationFailure('L\'ID du rapport ne peut pas être vide'));
    }

    // Validation du statut
    final validStatuses = ['approved', 'rejected'];
    if (!validStatuses.contains(status)) {
      return Left(ValidationFailure('Statut de révision invalide. Valeurs acceptées: ${validStatuses.join(', ')}'));
    }

    // Validation des notes (requises pour le rejet)
    if (status == 'rejected' && reviewNotes.trim().isEmpty) {
      return const Left(ValidationFailure('Les notes de révision sont requises lors du rejet d\'un rapport'));
    }

    try {
      // Vérifier d'abord si le rapport existe et peut être révisé
      final reportResult = await repository.getReportById(reportId);
      
      return await reportResult.fold(
        (failure) => Left(failure),
        (report) async {
          // Vérification du statut - seuls les rapports soumis peuvent être révisés
          if (report.status != 'submitted') {
            return Left(ValidationFailure('Seuls les rapports soumis peuvent être révisés. Statut actuel: ${report.status}'));
          }

          // Vérification que le rapport n'est pas déjà révisé
          if (report.reviewedAt != null) {
            return const Left(ValidationFailure('Ce rapport a déjà été révisé'));
          }

          // Procéder à la révision
          final result = await repository.reviewReport(
            reportId: reportId,
            reviewNotes: reviewNotes,
            approved: status == 'approved',
          );
          return result.map((_) {}); // Convertir ReportEntity en void
        },
      );
    } catch (e, stackTrace) {
      return Left(UnknownFailure('Erreur lors de la révision du rapport: ${e.toString()}', stackTrace));
    }
  }
}
