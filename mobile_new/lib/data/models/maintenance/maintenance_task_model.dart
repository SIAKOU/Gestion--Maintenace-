import 'package:json_annotation/json_annotation.dart';
import 'package:maintenance_pro/domain/entities/maintenance_task_entity.dart';

part 'maintenance_task_model.g.dart';

@JsonSerializable()
class MaintenanceTaskModel {
  final int id;
  final String title;
  final String description;
  final bool completed;
  final DateTime? completedAt;

  MaintenanceTaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.completed,
    this.completedAt,
  });

  factory MaintenanceTaskModel.fromJson(Map<String, dynamic> json) =>
      _$MaintenanceTaskModelFromJson(json);

  Map<String, dynamic> toJson() => _$MaintenanceTaskModelToJson(this);

  MaintenanceTaskEntity toEntity() {
    // Map minimal fields with sensible defaults for missing domain fields
    return MaintenanceTaskEntity(
      id: id.toString(),
      maintenanceId: '',
      title: title,
      description: description,
      order: 0,
      status: completed ? MaintenanceTaskEntity.statusCompleted : MaintenanceTaskEntity.statusPending,
      priority: MaintenanceTaskEntity.priorityMedium,
      assignedTo: null,
      scheduledDate: null,
      startedAt: null,
      completedAt: completedAt,
      estimatedDuration: 0,
      actualDuration: null,
      requiredTools: const [],
      requiredParts: const [],
      skills: const [],
      instructions: null,
      completionNotes: null,
      attachments: const [],
      checklist: const {},
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      createdBy: '',
      updatedBy: null,
    );
  }
}
