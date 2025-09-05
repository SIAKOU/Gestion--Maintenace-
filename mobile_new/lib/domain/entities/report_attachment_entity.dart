// lib/domain/entities/report_attachment_entity.dart

import 'package:equatable/equatable.dart';

/// Entité pour les pièces jointes des rapports
class ReportAttachmentEntity extends Equatable {
  final String id;
  final String reportId;
  final String fileName;
  final String originalName;
  final String? description;
  final String mimeType;
  final int fileSize;
  final String filePath;
  final String? thumbnailPath;
  final String uploadedBy;
  final DateTime uploadedAt;
  final Map<String, dynamic>? metadata;

  const ReportAttachmentEntity({
    required this.id,
    required this.reportId,
    required this.fileName,
    required this.originalName,
    this.description,
    required this.mimeType,
    required this.fileSize,
    required this.filePath,
    this.thumbnailPath,
    required this.uploadedBy,
    required this.uploadedAt,
    this.metadata,
  });

  /// Indique si le fichier est une image
  bool get isImage {
    return mimeType.startsWith('image/');
  }

  /// Indique si le fichier est un document PDF
  bool get isPdf {
    return mimeType == 'application/pdf';
  }

  /// Indique si le fichier est un document
  bool get isDocument {
    return mimeType.startsWith('application/') || 
           mimeType.startsWith('text/');
  }

  /// Obtient l'extension du fichier
  String get fileExtension {
    final parts = fileName.split('.');
    return parts.isNotEmpty ? parts.last.toLowerCase() : '';
  }

  /// Formate la taille du fichier en format lisible
  String get formattedFileSize {
    if (fileSize < 1024) {
      return '$fileSize B';
    } else if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    } else if (fileSize < 1024 * 1024 * 1024) {
      return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(fileSize / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }

  /// URL complète du fichier (si applicable)
  String? get fullUrl {
    // Cette méthode pourrait être implémentée pour construire l'URL complète
    // basée sur la configuration du serveur
    return filePath;
  }

  /// URL de la miniature (si applicable)
  String? get fullThumbnailUrl {
    if (thumbnailPath != null) {
      return thumbnailPath;
    }
    return null;
  }

  /// Crée une copie avec des modifications
  ReportAttachmentEntity copyWith({
    String? id,
    String? reportId,
    String? fileName,
    String? originalName,
    String? description,
    String? mimeType,
    int? fileSize,
    String? filePath,
    String? thumbnailPath,
    String? uploadedBy,
    DateTime? uploadedAt,
    Map<String, dynamic>? metadata,
  }) {
    return ReportAttachmentEntity(
      id: id ?? this.id,
      reportId: reportId ?? this.reportId,
      fileName: fileName ?? this.fileName,
      originalName: originalName ?? this.originalName,
      description: description ?? this.description,
      mimeType: mimeType ?? this.mimeType,
      fileSize: fileSize ?? this.fileSize,
      filePath: filePath ?? this.filePath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      uploadedBy: uploadedBy ?? this.uploadedBy,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  List<Object?> get props => [
        id,
        reportId,
        fileName,
        originalName,
        description,
        mimeType,
        fileSize,
        filePath,
        thumbnailPath,
        uploadedBy,
        uploadedAt,
        metadata,
      ];

  @override
  String toString() {
    return 'ReportAttachmentEntity('
        'id: $id, '
        'fileName: $fileName, '
        'fileSize: $formattedFileSize, '
        'mimeType: $mimeType'
        ')';
  }
}
