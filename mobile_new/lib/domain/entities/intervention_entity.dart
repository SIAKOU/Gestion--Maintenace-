
// ignore_for_file: overridden_fields, unnecessary_this

import 'maintenance_entity.dart';
import 'user_entity.dart';
import 'machine_entity.dart';

/// Entity pour les interventions - alias de MaintenanceEntity avec des propriétés spécifiques
class InterventionEntity extends MaintenanceEntity {
  /// Priorité de l'intervention
  @override
  final String priority;
  
  /// Temps de réponse estimé en minutes
  final int? responseTime;
  
  /// Indicateur si c'est une urgence
  @override
  final bool isEmergency;

  const InterventionEntity({
    required super.id,
    required super.title,
    required super.description,
    required super.urgency,
    required super.status,
    required super.type,
    required super.machineId,
    required super.requesterId,
    super.technicianId,
    required super.requestDate,
    super.assignedDate,
    super.startDate,
    super.completedDate,
    super.estimatedDuration,
    super.actualDuration,
    super.diagnosis,
    super.solution,
    super.partsUsed,
    required super.cost,
    super.notes,
    required super.createdAt,
    required super.updatedAt,
    super.machine,
    super.requester,
    super.technician,
    this.priority = 'medium',
    this.responseTime,
    this.isEmergency = false,
  });

  /// Crée une InterventionEntity à partir d'une MaintenanceEntity
  factory InterventionEntity.fromMaintenanceEntity(
    MaintenanceEntity maintenance, {
    String priority = 'medium',
    int? responseTime,
    bool isEmergency = false,
  }) {
    return InterventionEntity(
      id: maintenance.id,
      title: maintenance.title,
      description: maintenance.description,
      urgency: maintenance.urgency,
      status: maintenance.status,
      type: maintenance.type,
      machineId: maintenance.machineId,
      requesterId: maintenance.requesterId,
      technicianId: maintenance.technicianId,
      requestDate: maintenance.requestDate,
      assignedDate: maintenance.assignedDate,
      startDate: maintenance.startDate,
      completedDate: maintenance.completedDate,
      estimatedDuration: maintenance.estimatedDuration,
      actualDuration: maintenance.actualDuration,
      diagnosis: maintenance.diagnosis,
      solution: maintenance.solution,
      partsUsed: maintenance.partsUsed,
      cost: maintenance.cost,
      notes: maintenance.notes,
      createdAt: maintenance.createdAt,
      updatedAt: maintenance.updatedAt,
      machine: maintenance.machine,
      requester: maintenance.requester,
      technician: maintenance.technician,
      priority: priority,
      responseTime: responseTime,
      isEmergency: isEmergency,
    );
  }

  /// Convertit vers MaintenanceEntity
  MaintenanceEntity toMaintenanceEntity() {
    return MaintenanceEntity(
      id: id,
      title: title,
      description: description,
      urgency: urgency,
      status: status,
      type: type,
      machineId: machineId,
      requesterId: requesterId,
      technicianId: technicianId,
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
      machine: machine,
      requester: requester,
      technician: technician,
    );
  }

  @override
  List<Object?> get props => [
        ...super.props,
        priority,
        responseTime,
        isEmergency,
      ];

  @override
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
    return InterventionEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      urgency: urgency ?? this.urgency,
      status: status ?? this.status,
      type: type ?? this.type,
      machineId: machineId ?? this.machineId,
      requesterId: requesterId ?? this.requesterId,
      technicianId: technicianId ?? this.technicianId,
      requestDate: requestDate ?? this.requestDate,
      assignedDate: assignedDate ?? this.assignedDate,
      startDate: startDate ?? this.startDate,
      completedDate: completedDate ?? this.completedDate,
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
      priority: priority ?? this.priority,
      responseTime: responseTime,
      isEmergency: this.isEmergency,
    );
  }
  
  // Méthode spécifique pour copier une InterventionEntity avec ses propriétés
  InterventionEntity copyWithIntervention({
    String? id,
    String? title,
    String? description,
    String? urgency,
    String? status,
    String? type,
    String? machineId,
    String? requesterId,
    String? technicianId,
    DateTime? requestDate,
    DateTime? assignedDate,
    DateTime? startDate,
    DateTime? completedDate,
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
    String? priority,
    int? responseTime,
    bool? isEmergency,
  }) {
    return InterventionEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      urgency: urgency ?? this.urgency,
      status: status ?? this.status,
      type: type ?? this.type,
      machineId: machineId ?? this.machineId,
      requesterId: requesterId ?? this.requesterId,
      technicianId: technicianId ?? this.technicianId,
      requestDate: requestDate ?? this.requestDate,
      assignedDate: assignedDate ?? this.assignedDate,
      startDate: startDate ?? this.startDate,
      completedDate: completedDate ?? this.completedDate,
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
      priority: priority ?? this.priority,
      responseTime: responseTime ?? this.responseTime,
      isEmergency: isEmergency ?? this.isEmergency,
    );
  }
}
