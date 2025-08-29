// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'machine_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MachineModel _$MachineModelFromJson(Map<String, dynamic> json) => MachineModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      reference: json['reference'] as String,
      brand: json['brand'] as String?,
      model: json['model'] as String?,
      serialNumber: json['serialNumber'] as String?,
      location: json['location'] as String,
      department: json['department'] as String,
      description: json['description'] as String?,
      installationDate: json['installationDate'] == null
          ? null
          : DateTime.parse(json['installationDate'] as String),
      warrantyEndDate: json['warrantyEndDate'] == null
          ? null
          : DateTime.parse(json['warrantyEndDate'] as String),
      status: json['status'] as String,
      priority: json['priority'] as String,
      maintenanceSchedule: json['maintenanceSchedule'] as String?,
      lastMaintenanceDate: json['lastMaintenanceDate'] == null
          ? null
          : DateTime.parse(json['lastMaintenanceDate'] as String),
      nextMaintenanceDate: json['nextMaintenanceDate'] == null
          ? null
          : DateTime.parse(json['nextMaintenanceDate'] as String),
      image: json['image'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$MachineModelToJson(MachineModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'reference': instance.reference,
      'brand': instance.brand,
      'model': instance.model,
      'serialNumber': instance.serialNumber,
      'location': instance.location,
      'department': instance.department,
      'description': instance.description,
      'installationDate': instance.installationDate?.toIso8601String(),
      'warrantyEndDate': instance.warrantyEndDate?.toIso8601String(),
      'status': instance.status,
      'priority': instance.priority,
      'maintenanceSchedule': instance.maintenanceSchedule,
      'lastMaintenanceDate': instance.lastMaintenanceDate?.toIso8601String(),
      'nextMaintenanceDate': instance.nextMaintenanceDate?.toIso8601String(),
      'image': instance.image,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
