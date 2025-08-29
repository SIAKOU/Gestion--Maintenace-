// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'maintenance_task_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MaintenanceTaskModel _$MaintenanceTaskModelFromJson(
        Map<String, dynamic> json) =>
    MaintenanceTaskModel(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      description: json['description'] as String,
      completed: json['completed'] as bool,
      completedAt: json['completedAt'] == null
          ? null
          : DateTime.parse(json['completedAt'] as String),
    );

Map<String, dynamic> _$MaintenanceTaskModelToJson(
        MaintenanceTaskModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'completed': instance.completed,
      'completedAt': instance.completedAt?.toIso8601String(),
    };
