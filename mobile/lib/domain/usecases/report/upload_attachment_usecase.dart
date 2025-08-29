import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/domain/entities/report_attachment_entity.dart';
import 'package:maintenance_pro/domain/repositories/report_repository.dart';

class UploadAttachmentUseCase {
  final ReportRepository repository;

  UploadAttachmentUseCase({required this.repository});

  Future<Either<Failure, ReportAttachmentEntity>> call({
    required String reportId,
    required String filePath,
    required String fileName,
    required String fileType,
    String? description,
    String? category,
  }) async {
    // Validation des paramètres
    if (reportId.isEmpty) {
      return Left(ValidationFailure('L\'ID du rapport est requis'));
    }

    if (filePath.isEmpty) {
      return Left(ValidationFailure('Le chemin du fichier est requis'));
    }

    if (fileName.isEmpty) {
      return Left(ValidationFailure('Le nom du fichier est requis'));
    }

    if (fileType.isEmpty) {
      return Left(ValidationFailure('Le type de fichier est requis'));
    }

    // Validation des types de fichiers autorisés
    final validFileTypes = ['image', 'video', 'document', 'audio', 'other'];
    if (!validFileTypes.contains(fileType)) {
      return Left(ValidationFailure('Type de fichier invalide'));
    }

    // Validation de la catégorie si fournie
    if (category != null) {
      final validCategories = ['avatar', 'machine', 'report'];
      if (!validCategories.contains(category)) {
        return Left(ValidationFailure('Catégorie invalide'));
      }
    }

    return await repository.uploadAttachment(
      reportId: reportId,
      filePath: filePath,
      fileName: fileName,
      fileType: fileType,
      description: description,
      category: category,
    );
  }
}
