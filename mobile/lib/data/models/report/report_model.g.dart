// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportModel _$ReportModelFromJson(Map<String, dynamic> json) => ReportModel(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      workDate: DateTime.parse(json['workDate'] as String),
      startTime: json['startTime'] as String,
      endTime: json['endTime'] as String,
      duration: (json['duration'] as num).toInt(),
      machineId: (json['machineId'] as num).toInt(),
      technicianId: (json['technicianId'] as num).toInt(),
      workType: json['workType'] as String,
      problemDescription: json['problemDescription'] as String,
      actionsTaken: json['actionsTaken'] as String,
      partsUsed: json['partsUsed'] as Map<String, dynamic>?,
      toolsUsed: json['toolsUsed'] as Map<String, dynamic>?,
      observations: json['observations'] as String?,
      recommendations: json['recommendations'] as String?,
      status: json['status'] as String,
      reviewedBy: (json['reviewedBy'] as num?)?.toInt(),
      reviewedAt: json['reviewedAt'] == null
          ? null
          : DateTime.parse(json['reviewedAt'] as String),
      reviewNotes: json['reviewNotes'] as String?,
      priority: json['priority'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      machine: json['machine'] == null
          ? null
          : MachineModel.fromJson(json['machine'] as Map<String, dynamic>),
      technician: json['technician'] == null
          ? null
          : UserModel.fromJson(json['technician'] as Map<String, dynamic>),
      reviewer: json['reviewer'] == null
          ? null
          : UserModel.fromJson(json['reviewer'] as Map<String, dynamic>),
      attachments: (json['attachments'] as List<dynamic>?)
          ?.map(
              (e) => ReportAttachmentModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ReportModelToJson(ReportModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'workDate': instance.workDate.toIso8601String(),
      'startTime': instance.startTime,
      'endTime': instance.endTime,
      'duration': instance.duration,
      'machineId': instance.machineId,
      'technicianId': instance.technicianId,
      'workType': instance.workType,
      'problemDescription': instance.problemDescription,
      'actionsTaken': instance.actionsTaken,
      'partsUsed': instance.partsUsed,
      'toolsUsed': instance.toolsUsed,
      'observations': instance.observations,
      'recommendations': instance.recommendations,
      'status': instance.status,
      'reviewedBy': instance.reviewedBy,
      'reviewedAt': instance.reviewedAt?.toIso8601String(),
      'reviewNotes': instance.reviewNotes,
      'priority': instance.priority,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'machine': instance.machine,
      'technician': instance.technician,
      'reviewer': instance.reviewer,
      'attachments': instance.attachments,
    };
