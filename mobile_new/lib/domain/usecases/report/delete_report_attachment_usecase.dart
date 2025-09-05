import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/domain/repositories/report_repository.dart';

/// Use case pour supprimer une pièce jointe d'un rapport
class DeleteReportAttachmentUseCase {
  final ReportRepository repository;

  DeleteReportAttachmentUseCase({required this.repository});

  /// Supprime une pièce jointe d'un rapport
  Future<Either<Failure, void>> call(
    String reportId,
    String attachmentId,
  ) async {
    // Validation de l'ID du rapport
    if (reportId.isEmpty) {
      return const Left(ValidationFailure('L\'ID du rapport ne peut pas être vide'));
    }

    // Validation de l'ID de la pièce jointe
    if (attachmentId.isEmpty) {
      return const Left(ValidationFailure('L\'ID de la pièce jointe ne peut pas être vide'));
    }

    try {
      // Vérifier d'abord si le rapport existe
      final reportResult = await repository.getReportById(reportId);
      
      return await reportResult.fold(
        (failure) => Left(failure),
        (report) async {
          // Vérification du statut - ne pas permettre la suppression de pièces jointes pour les rapports archivés
          if (report.status == 'archived') {
            return const Left(ValidationFailure('Impossible de supprimer des pièces jointes d\'un rapport archivé'));
          }

          // Vérifier que la pièce jointe existe
          final attachments = report.attachments ?? [];
          final attachmentExists = attachments.any((attachment) => attachment.id == attachmentId);
          
          if (!attachmentExists) {
            return const Left(NotFoundFailure('La pièce jointe spécifiée n\'existe pas'));
          }

          // Procéder à la suppression
          return await repository.deleteAttachment(reportId, attachmentId);
        },
      );
    } catch (e, stackTrace) {
      return Left(UnknownFailure('Erreur lors de la suppression de la pièce jointe: ${e.toString()}', stackTrace));
    }
  }
}
