// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_attachment_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportAttachmentModel _$ReportAttachmentModelFromJson(
        Map<String, dynamic> json) =>
    ReportAttachmentModel(
      id: (json['id'] as num).toInt(),
      filename: json['filename'] as String,
      originalName: json['originalName'] as String,
      path: json['path'] as String,
      mimetype: json['mimetype'] as String,
      size: (json['size'] as num).toInt(),
      category: json['category'] as String,
      fileType: json['fileType'] as String,
      description: json['description'] as String?,
      reportId: (json['reportId'] as num).toInt(),
      uploadedBy: (json['uploadedBy'] as num).toInt(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$ReportAttachmentModelToJson(
        ReportAttachmentModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'filename': instance.filename,
      'originalName': instance.originalName,
      'path': instance.path,
      'mimetype': instance.mimetype,
      'size': instance.size,
      'category': instance.category,
      'fileType': instance.fileType,
      'description': instance.description,
      'reportId': instance.reportId,
      'uploadedBy': instance.uploadedBy,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
