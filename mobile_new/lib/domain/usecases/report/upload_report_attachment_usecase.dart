import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/domain/entities/report_attachment_entity.dart' as attachment;
import 'package:maintenance_pro/domain/repositories/report_repository.dart';
import 'dart:io';

/// Use case pour ajouter une pièce jointe à un rapport
class UploadReportAttachmentUseCase {
  final ReportRepository repository;

  UploadReportAttachmentUseCase({required this.repository});

  /// Ajoute une pièce jointe à un rapport
  Future<Either<Failure, attachment.ReportAttachmentEntity>> call(
    String reportId,
    String filePath,
    String description,
  ) async {
    // Validation de l'ID du rapport
    if (reportId.isEmpty) {
      return const Left(ValidationFailure('L\'ID du rapport ne peut pas être vide'));
    }

    // Validation du chemin du fichier
    if (filePath.isEmpty) {
      return const Left(ValidationFailure('Le chemin du fichier ne peut pas être vide'));
    }

    // Vérifier que le fichier existe
    final file = File(filePath);
    if (!await file.exists()) {
      return const Left(FileFailure('Le fichier spécifié n\'existe pas'));
    }

    // Vérifier la taille du fichier (limite: 50MB)
    final fileSizeInBytes = await file.length();
    const maxSizeInBytes = 50 * 1024 * 1024; // 50MB
    if (fileSizeInBytes > maxSizeInBytes) {
      return const Left(ValidationFailure('La taille du fichier ne peut pas dépasser 50MB'));
    }

    // Vérifier l'extension du fichier
    final allowedExtensions = ['.jpg', '.jpeg', '.png', '.pdf', '.doc', '.docx', '.xls', '.xlsx', '.txt'];
    final fileExtension = filePath.toLowerCase().substring(filePath.lastIndexOf('.'));
    if (!allowedExtensions.contains(fileExtension)) {
      return Left(ValidationFailure('Type de fichier non autorisé. Extensions autorisées: ${allowedExtensions.join(', ')}'));
    }

    try {
      // Vérifier d'abord si le rapport existe
      final reportResult = await repository.getReportById(reportId);
      
      return await reportResult.fold(
        (failure) => Left(failure),
        (report) async {
          // Vérification du statut - ne pas permettre l'ajout de pièces jointes aux rapports archivés
          if (report.status == 'archived') {
            return const Left(ValidationFailure('Impossible d\'ajouter des pièces jointes à un rapport archivé'));
          }

          // Vérifier le nombre de pièces jointes existantes (limite: 10)
          final existingAttachments = report.attachments ?? [];
          if (existingAttachments.length >= 10) {
            return const Left(ValidationFailure('Un rapport ne peut pas avoir plus de 10 pièces jointes'));
          }

          // Extraire le nom et le type de fichier depuis le chemin
          final fileName = filePath.split('/').last;
          String fileType = 'other';
          
          if (['.jpg', '.jpeg', '.png'].contains(fileExtension)) {
            fileType = 'image';
          } else if (['.pdf', '.doc', '.docx'].contains(fileExtension)) {
            fileType = 'document';
          } else if (['.xls', '.xlsx'].contains(fileExtension)) {
            fileType = 'document';
          }
          
          // Procéder à l'upload
          return await repository.uploadAttachment(
            reportId: reportId,
            filePath: filePath,
            fileName: fileName,
            fileType: fileType,
            description: description,
            category: 'report',
          );
        },
      );
    } catch (e, stackTrace) {
      return Left(UnknownFailure('Erreur lors de l\'upload de la pièce jointe: ${e.toString()}', stackTrace));
    }
  }
}
