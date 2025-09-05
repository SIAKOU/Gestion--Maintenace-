import 'package:json_annotation/json_annotation.dart';
import 'package:maintenance_pro/domain/entities/report_attachment_entity.dart';

part 'report_attachment_model.g.dart';

@JsonSerializable()
class ReportAttachmentModel {
  final int id;
  final String filename;
  final String originalName;
  final String path;
  final String mimetype;
  final int size;
  final String category;
  final String fileType;
  final String? description;
  final int reportId;
  final int uploadedBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  ReportAttachmentModel({
    required this.id,
    required this.filename,
    required this.originalName,
    required this.path,
    required this.mimetype,
    required this.size,
    required this.category,
    required this.fileType,
    this.description,
    required this.reportId,
    required this.uploadedBy,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isImage => mimetype.startsWith('image/');
  bool get isVideo => mimetype.startsWith('video/');
  bool get isDocument => mimetype.startsWith('application/') || 
                        mimetype == 'text/plain' || 
                        mimetype == 'application/pdf';

  factory ReportAttachmentModel.fromJson(Map<String, dynamic> json) =>
      _$ReportAttachmentModelFromJson(json);

  Map<String, dynamic> toJson() => _$ReportAttachmentModelToJson(this);

  ReportAttachmentEntity toEntity() {
    return ReportAttachmentEntity(
      id: id.toString(),
      reportId: reportId.toString(),
      fileName: filename,
      originalName: originalName,
      description: description,
      mimeType: mimetype,
      fileSize: size,
      filePath: path,
      thumbnailPath: null,
      uploadedBy: uploadedBy.toString(),
      uploadedAt: createdAt,
      metadata: {
        'category': category,
        'fileType': fileType,
      },
    );
  }

  @override
  String toString() {
    return 'ReportAttachmentModel(id: $id, filename: $filename, type: $mimetype)';
  }
}
