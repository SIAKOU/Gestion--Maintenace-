import 'package:equatable/equatable.dart';
import 'maintenance_entity.dart';
import 'user_entity.dart';
import 'machine_entity.dart';

/// Entity pour les plannings de maintenance préventive
class MaintenanceScheduleEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final String machineId;
  final String type; // preventive, corrective, emergency
  final String priority; // low, medium, high, critical
  final DateTime scheduledDate;
  final String frequency; // daily, weekly, monthly, quarterly, yearly, once
  final String? recurrencePattern; // pattern pour la récurrence
  final List<String>? checklist; // checklist des tâches à effectuer
  final List<String>? requiredParts; // pièces requises
  final double? estimatedCost;
  final double? actualCost;
  final String status; // scheduled, in_progress, completed, cancelled, delayed
  final DateTime? completedAt;
  final String? completionNotes;
  final String createdBy;
  final String? assignedTo;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Relations optionnelles
  final MachineEntity? machine;
  final UserEntity? creator;
  final UserEntity? assignee;
  final MaintenanceEntity? linkedMaintenance; // maintenance générée à partir de ce planning

  const MaintenanceScheduleEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.machineId,
    required this.type,
    required this.priority,
    required this.scheduledDate,
    required this.frequency,
    this.recurrencePattern,
    this.checklist,
    this.requiredParts,
    this.estimatedCost,
    this.actualCost,
    required this.status,
    this.completedAt,
    this.completionNotes,
    required this.createdBy,
    this.assignedTo,
    required this.createdAt,
    required this.updatedAt,
    this.machine,
    this.creator,
    this.assignee,
    this.linkedMaintenance,
  });

  /// Getters pour les statuts
  bool get isScheduled => status == 'scheduled';
  bool get isInProgress => status == 'in_progress';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';
  bool get isDelayed => status == 'delayed';

  /// Getters pour les priorités
  bool get isLowPriority => priority == 'low';
  bool get isMediumPriority => priority == 'medium';
  bool get isHighPriority => priority == 'high';
  bool get isCriticalPriority => priority == 'critical';

  /// Getters pour les types
  bool get isPreventive => type == 'preventive';
  bool get isCorrective => type == 'corrective';
  bool get isEmergency => type == 'emergency';

  /// Getters pour les fréquences
  bool get isRecurring => frequency != 'once';
  bool get isOneTime => frequency == 'once';

  /// Vérifie si la maintenance est en retard
  bool get isOverdue => 
      !isCompleted && 
      !isCancelled && 
      DateTime.now().isAfter(scheduledDate);

  /// Convertit ce planning en MaintenanceEntity lors de l'exécution
  MaintenanceEntity toMaintenanceEntity({
    String? technicianId,
    String? requesterId,
  }) {
    return MaintenanceEntity(
      id: '', // Sera généré lors de la création
      title: title,
      description: description,
      urgency: _priorityToUrgency(priority),
      status: 'pending',
      type: type,
      machineId: machineId,
      requesterId: requesterId ?? createdBy,
      technicianId: technicianId ?? assignedTo,
      requestDate: DateTime.now(),
      estimatedDuration: null,
      cost: estimatedCost ?? 0.0,
      notes: 'Maintenance générée à partir du planning: $id',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  /// Convertit la priorité en urgence pour MaintenanceEntity
  String _priorityToUrgency(String priority) {
    switch (priority) {
      case 'critical':
        return 'critical';
      case 'high':
        return 'high';
      case 'medium':
        return 'medium';
      case 'low':
      default:
        return 'low';
    }
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        machineId,
        type,
        priority,
        scheduledDate,
        frequency,
        recurrencePattern,
        checklist,
        requiredParts,
        estimatedCost,
        actualCost,
        status,
        completedAt,
        completionNotes,
        createdBy,
        assignedTo,
        createdAt,
        updatedAt,
        machine,
        creator,
        assignee,
        linkedMaintenance,
      ];

  MaintenanceScheduleEntity copyWith({
    String? id,
    String? title,
    String? description,
    String? machineId,
    String? type,
    String? priority,
    DateTime? scheduledDate,
    String? frequency,
    String? recurrencePattern,
    List<String>? checklist,
    List<String>? requiredParts,
    double? estimatedCost,
    double? actualCost,
    String? status,
    DateTime? completedAt,
    String? completionNotes,
    String? createdBy,
    String? assignedTo,
    DateTime? createdAt,
    DateTime? updatedAt,
    MachineEntity? machine,
    UserEntity? creator,
    UserEntity? assignee,
    MaintenanceEntity? linkedMaintenance,
  }) {
    return MaintenanceScheduleEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      machineId: machineId ?? this.machineId,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      frequency: frequency ?? this.frequency,
      recurrencePattern: recurrencePattern ?? this.recurrencePattern,
      checklist: checklist ?? this.checklist,
      requiredParts: requiredParts ?? this.requiredParts,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      actualCost: actualCost ?? this.actualCost,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      completionNotes: completionNotes ?? this.completionNotes,
      createdBy: createdBy ?? this.createdBy,
      assignedTo: assignedTo ?? this.assignedTo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      machine: machine ?? this.machine,
      creator: creator ?? this.creator,
      assignee: assignee ?? this.assignee,
      linkedMaintenance: linkedMaintenance ?? this.linkedMaintenance,
    );
  }
}
