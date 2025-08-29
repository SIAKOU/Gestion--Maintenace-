// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'maintenance_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MaintenanceModel _$MaintenanceModelFromJson(Map<String, dynamic> json) =>
    MaintenanceModel(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      description: json['description'] as String,
      urgency: json['urgency'] as String,
      status: json['status'] as String,
      type: json['type'] as String,
      machineId: (json['machineId'] as num).toInt(),
      requesterId: (json['requesterId'] as num).toInt(),
      technicianId: (json['technicianId'] as num?)?.toInt(),
      requestDate: DateTime.parse(json['requestDate'] as String),
      assignedDate: json['assignedDate'] == null
          ? null
          : DateTime.parse(json['assignedDate'] as String),
      startDate: json['startDate'] == null
          ? null
          : DateTime.parse(json['startDate'] as String),
      completedDate: json['completedDate'] == null
          ? null
          : DateTime.parse(json['completedDate'] as String),
      estimatedDuration: (json['estimatedDuration'] as num?)?.toInt(),
      actualDuration: (json['actualDuration'] as num?)?.toInt(),
      diagnosis: json['diagnosis'] as String?,
      solution: json['solution'] as String?,
      partsUsed: json['partsUsed'] as Map<String, dynamic>?,
      cost: (json['cost'] as num).toDouble(),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      machine: json['machine'] == null
          ? null
          : MachineModel.fromJson(json['machine'] as Map<String, dynamic>),
      requester: json['requester'] == null
          ? null
          : UserModel.fromJson(json['requester'] as Map<String, dynamic>),
      technician: json['technician'] == null
          ? null
          : UserModel.fromJson(json['technician'] as Map<String, dynamic>),
      tasks: (json['tasks'] as List<dynamic>?)
          ?.map((e) => MaintenanceTaskModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$MaintenanceModelToJson(MaintenanceModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'urgency': instance.urgency,
      'status': instance.status,
      'type': instance.type,
      'machineId': instance.machineId,
      'requesterId': instance.requesterId,
      'technicianId': instance.technicianId,
      'requestDate': instance.requestDate.toIso8601String(),
      'assignedDate': instance.assignedDate?.toIso8601String(),
      'startDate': instance.startDate?.toIso8601String(),
      'completedDate': instance.completedDate?.toIso8601String(),
      'estimatedDuration': instance.estimatedDuration,
      'actualDuration': instance.actualDuration,
      'diagnosis': instance.diagnosis,
      'solution': instance.solution,
      'partsUsed': instance.partsUsed,
      'cost': instance.cost,
      'notes': instance.notes,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'machine': instance.machine,
      'requester': instance.requester,
      'technician': instance.technician,
      'tasks': instance.tasks,
    };
