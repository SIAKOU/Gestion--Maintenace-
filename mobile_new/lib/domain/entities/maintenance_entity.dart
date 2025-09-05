import 'package:equatable/equatable.dart';
import 'user_entity.dart';
import 'machine_entity.dart';

class MaintenanceEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final String urgency;
  final String status;
  final String type;
  final String machineId;
  final String requesterId;
  final String? technicianId;
  final String? priority;
  final DateTime requestDate;
  final DateTime? assignedDate;
  final DateTime? startDate;
  final DateTime? completedDate;
  final DateTime? scheduledDate;
  
  // Propriétés dénormalisées pour l'affichage
  final String? machineName;
  final String? technicianName;
  final int? estimatedDuration;
  final int? actualDuration;
  final String? diagnosis;
  final String? solution;
  final Map<String, dynamic>? partsUsed;
  final double cost;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Relations (optionnelles, chargées selon besoin)
  final MachineEntity? machine;
  final UserEntity? requester;
  final UserEntity? technician;

  const MaintenanceEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.urgency,
    required this.status,
    required this.type,
    required this.machineId,
    required this.requesterId,
    this.technicianId,
    this.priority,
    required this.requestDate,
    this.assignedDate,
    this.startDate,
    this.completedDate,
    this.scheduledDate,
    this.machineName,
    this.technicianName,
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
  });

  bool get isPending => status == 'pending';
  bool get isAssigned => status == 'assigned';
  bool get isInProgress => status == 'in_progress';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';

  bool get isPreventive => type == 'preventive';
  bool get isCorrective => type == 'corrective';
  bool get isEmergency => type == 'emergency';

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        urgency,
        status,
        type,
        machineId,
        requesterId,
        technicianId,
        priority,
        requestDate,
        assignedDate,
        startDate,
        completedDate,
        scheduledDate,
        machineName,
        technicianName,
        estimatedDuration,
        actualDuration,
        diagnosis,
        solution,
        partsUsed,
        cost,
        notes,
        createdAt,
        updatedAt,
        machine,
        requester,
        technician,
      ];

  MaintenanceEntity copyWith({
    String? id,
    String? title,
    String? description,
    String? urgency,
    String? status,
    String? type,
    String? machineId,
    String? requesterId,
    String? technicianId,
    String? priority,
    DateTime? requestDate,
    DateTime? assignedDate,
    DateTime? startDate,
    DateTime? completedDate,
    DateTime? scheduledDate,
    String? machineName,
    String? technicianName,
    int? estimatedDuration,
    int? actualDuration,
    String? diagnosis,
    String? solution,
    Map<String, dynamic>? partsUsed,
    double? cost,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    MachineEntity? machine,
    UserEntity? requester,
    UserEntity? technician,
  }) {
    return MaintenanceEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      urgency: urgency ?? this.urgency,
      status: status ?? this.status,
      type: type ?? this.type,
      machineId: machineId ?? this.machineId,
      requesterId: requesterId ?? this.requesterId,
      technicianId: technicianId ?? this.technicianId,
      priority: priority ?? this.priority,
      requestDate: requestDate ?? this.requestDate,
      assignedDate: assignedDate ?? this.assignedDate,
      startDate: startDate ?? this.startDate,
      completedDate: completedDate ?? this.completedDate,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      machineName: machineName ?? this.machineName,
      technicianName: technicianName ?? this.technicianName,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      actualDuration: actualDuration ?? this.actualDuration,
      diagnosis: diagnosis ?? this.diagnosis,
      solution: solution ?? this.solution,
      partsUsed: partsUsed ?? this.partsUsed,
      cost: cost ?? this.cost,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      machine: machine ?? this.machine,
      requester: requester ?? this.requester,
      technician: technician ?? this.technician,
    );
  }
}
