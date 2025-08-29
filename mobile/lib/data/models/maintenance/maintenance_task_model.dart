import 'package:json_annotation/json_annotation.dart';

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
}
