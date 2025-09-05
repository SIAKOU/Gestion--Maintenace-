// lib/domain/entities/maintenance_task_entity.dart

import 'package:equatable/equatable.dart';

/// Entité pour une tâche de maintenance individuelle
class MaintenanceTaskEntity extends Equatable {
  final String id;
  final String maintenanceId;
  final String title;
  final String description;
  final int order;
  final String status;
  final String priority;
  final String? assignedTo;
  final DateTime? scheduledDate;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final int estimatedDuration; // en minutes
  final int? actualDuration; // en minutes
  final List<String>? requiredTools;
  final List<String>? requiredParts;
  final List<String>? skills;
  final String? instructions;
  final String? completionNotes;
  final List<String>? attachments;
  final Map<String, dynamic>? checklist;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String createdBy;
  final String? updatedBy;

  const MaintenanceTaskEntity({
    required this.id,
    required this.maintenanceId,
    required this.title,
    required this.description,
    required this.order,
    required this.status,
    required this.priority,
    this.assignedTo,
    this.scheduledDate,
    this.startedAt,
    this.completedAt,
    required this.estimatedDuration,
    this.actualDuration,
    this.requiredTools,
    this.requiredParts,
    this.skills,
    this.instructions,
    this.completionNotes,
    this.attachments,
    this.checklist,
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
    this.updatedBy,
  });

  /// Statuts de tâche possibles
  static const String statusPending = 'pending';
  static const String statusInProgress = 'in_progress';
  static const String statusCompleted = 'completed';
  static const String statusOnHold = 'on_hold';
  static const String statusCancelled = 'cancelled';

  /// Priorités possibles
  static const String priorityLow = 'low';
  static const String priorityMedium = 'medium';
  static const String priorityHigh = 'high';
  static const String priorityCritical = 'critical';

  /// Vérifie si la tâche est en retard
  bool get isOverdue {
    if (status == statusCompleted || scheduledDate == null) {
      return false;
    }
    return DateTime.now().isAfter(scheduledDate!);
  }

  /// Vérifie si la tâche est en cours
  bool get isInProgress {
    return status == statusInProgress;
  }

  /// Vérifie si la tâche est terminée
  bool get isCompleted {
    return status == statusCompleted;
  }

  /// Vérifie si la tâche est en attente
  bool get isPending {
    return status == statusPending;
  }

  /// Calcule le temps restant estimé
  Duration? get estimatedTimeRemaining {
    if (scheduledDate == null || isCompleted) {
      return null;
    }
    
    final now = DateTime.now();
    if (now.isAfter(scheduledDate!)) {
      return Duration.zero;
    }
    
    return scheduledDate!.difference(now);
  }

  /// Durée estimée sous forme de Duration
  Duration get estimatedDurationDuration {
    return Duration(minutes: estimatedDuration);
  }

  /// Durée réelle sous forme de Duration
  Duration? get actualDurationDuration {
    return actualDuration != null ? Duration(minutes: actualDuration!) : null;
  }

  /// Formate la durée estimée en format lisible
  String get formattedEstimatedDuration {
    return _formatDuration(estimatedDurationDuration);
  }

  /// Formate la durée réelle en format lisible
  String get formattedActualDuration {
    final duration = actualDurationDuration;
    return duration != null ? _formatDuration(duration) : 'N/A';
  }

  /// Calcule le pourcentage de completion basé sur la checklist
  double get completionPercentage {
    if (checklist == null || checklist!.isEmpty) {
      return isCompleted ? 1.0 : 0.0;
    }

    int totalItems = 0;
    int completedItems = 0;

    checklist!.forEach((key, value) {
      if (value is bool) {
        totalItems++;
        if (value) completedItems++;
      }
    });

    return totalItems > 0 ? completedItems / totalItems : 0.0;
  }

  /// Obtient la liste des éléments de la checklist
  Map<String, bool> get checklistItems {
    if (checklist == null) return {};
    
    final items = <String, bool>{};
    checklist!.forEach((key, value) {
      if (value is bool) {
        items[key] = value;
      }
    });
    
    return items;
  }

  /// Formate une durée en format lisible
  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}min';
    } else {
      return '${minutes}min';
    }
  }

  /// Crée une copie avec des modifications
  MaintenanceTaskEntity copyWith({
    String? id,
    String? maintenanceId,
    String? title,
    String? description,
    int? order,
    String? status,
    String? priority,
    String? assignedTo,
    DateTime? scheduledDate,
    DateTime? startedAt,
    DateTime? completedAt,
    int? estimatedDuration,
    int? actualDuration,
    List<String>? requiredTools,
    List<String>? requiredParts,
    List<String>? skills,
    String? instructions,
    String? completionNotes,
    List<String>? attachments,
    Map<String, dynamic>? checklist,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
  }) {
    return MaintenanceTaskEntity(
      id: id ?? this.id,
      maintenanceId: maintenanceId ?? this.maintenanceId,
      title: title ?? this.title,
      description: description ?? this.description,
      order: order ?? this.order,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      assignedTo: assignedTo ?? this.assignedTo,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      actualDuration: actualDuration ?? this.actualDuration,
      requiredTools: requiredTools ?? this.requiredTools,
      requiredParts: requiredParts ?? this.requiredParts,
      skills: skills ?? this.skills,
      instructions: instructions ?? this.instructions,
      completionNotes: completionNotes ?? this.completionNotes,
      attachments: attachments ?? this.attachments,
      checklist: checklist ?? this.checklist,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }

  @override
  List<Object?> get props => [
        id,
        maintenanceId,
        title,
        description,
        order,
        status,
        priority,
        assignedTo,
        scheduledDate,
        startedAt,
        completedAt,
        estimatedDuration,
        actualDuration,
        requiredTools,
        requiredParts,
        skills,
        instructions,
        completionNotes,
        attachments,
        checklist,
        createdAt,
        updatedAt,
        createdBy,
        updatedBy,
      ];

  @override
  String toString() {
    return 'MaintenanceTaskEntity('
        'id: $id, '
        'title: $title, '
        'status: $status, '
        'priority: $priority'
        ')';
  }
}
