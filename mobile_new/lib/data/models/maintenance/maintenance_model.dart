import 'package:json_annotation/json_annotation.dart';
import 'maintenance_type.dart';
import 'maintenance_task_model.dart';
import '../machine/machine_model.dart';
import '../auth/user_model.dart';
import 'package:maintenance_pro/domain/entities/maintenance_entity.dart';
part 'maintenance_model.g.dart';

@JsonSerializable()
class MaintenanceModel {
  final int id;
  final String title;
  final String description;
  final String urgency;
  final String status;
  final String type;
  final int machineId;
  final int requesterId;
  final int? technicianId;
  final DateTime requestDate;
  final DateTime? assignedDate;
  final DateTime? startDate;
  final DateTime? completedDate;
  final int? estimatedDuration;
  final int? actualDuration;
  final String? diagnosis;
  final String? solution;
  final Map<String, dynamic>? partsUsed;
  final double cost;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Relations (peuvent être chargées séparément)
  final MachineModel? machine;
  final UserModel? requester;
  final UserModel? technician;
  final List<MaintenanceTaskModel>? tasks;

  MaintenanceModel({
    required this.id,
    required this.title,
    required this.description,
    required this.urgency,
    required this.status,
    required this.type,
    required this.machineId,
    required this.requesterId,
    this.technicianId,
    required this.requestDate,
    this.assignedDate,
    this.startDate,
    this.completedDate,
    this.estimatedDuration,
    this.actualDuration,
    this.diagnosis,
    this.solution,
    this.partsUsed,
    required this.cost,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.machine,
    this.requester,
    this.technician,
    this.tasks,
  });

  MaintenanceType get typeEnum => MaintenanceType.fromString(type);

  bool get isCompleted => status == 'completed';
  bool get isInProgress => status == 'in_progress';
  bool get isAssigned => status == 'assigned';
  bool get isPending => status == 'pending';

  factory MaintenanceModel.fromJson(Map<String, dynamic> json) =>
      _$MaintenanceModelFromJson(json);

  Map<String, dynamic> toJson() => _$MaintenanceModelToJson(this);

  MaintenanceEntity toEntity() {
    return MaintenanceEntity(
      id: id.toString(),
      title: title,
      description: description,
      urgency: urgency,
      status: status,
      type: type,
      machineId: machineId.toString(),
      requesterId: requesterId.toString(),
      technicianId: technicianId?.toString(),
      requestDate: requestDate,
      assignedDate: assignedDate,
      startDate: startDate,
      completedDate: completedDate,
      estimatedDuration: estimatedDuration,
      actualDuration: actualDuration,
      diagnosis: diagnosis,
      solution: solution,
      partsUsed: partsUsed,
      cost: cost,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt,
      machine: machine?.toEntity(),
      requester: requester?.toEntity(),
      technician: technician?.toEntity(),
    );
  }

  @override
  String toString() {
    return 'MaintenanceModel(id: $id, title: $title, status: $status, type: $type)';
  }
}
