import 'package:equatable/equatable.dart';
import 'user_entity.dart';
import 'machine_entity.dart';

// Entité pour les pièces jointes
class ReportAttachmentEntity extends Equatable {
  final String id;
  final String reportId;
  final String fileName;
  final String fileUrl;
  final String? fileType;
  final String? description;
  final int fileSize;
  final DateTime uploadedAt;

  const ReportAttachmentEntity({
    required this.id,
    required this.reportId,
    required this.fileName,
    required this.fileUrl,
    this.fileType,
    this.description,
    required this.fileSize,
    required this.uploadedAt,
  });

  @override
  List<Object?> get props => [
        id,
        reportId,
        fileName,
        fileUrl,
        fileType,
        description,
        fileSize,
        uploadedAt,
      ];
}

class ReportEntity extends Equatable {
  final String id;
  final String title;
  final DateTime workDate;
  final DateTime startTime;
  final DateTime endTime;
  final int duration;
  final String machineId;
  final String technicianId;
  final String workType;
  final String problemDescription;
  final String actionsTaken;
  final Map<String, dynamic>? partsUsed;
  final Map<String, dynamic>? toolsUsed;
  final String? observations;
  final String? recommendations;
  final String status;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final String? reviewNotes;
  final String priority;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;

  // Relations (optionnelles, chargées selon besoin)
  final MachineEntity? machine;
  final UserEntity? technician;
  final UserEntity? reviewer;
  final List<ReportAttachmentEntity>? attachments;

  // Propriétés calculées pour les getters
  String? get description => problemDescription.isNotEmpty ? problemDescription : null;
  String? get machineName => machine?.name;
  String? get technicianName => technician?.fullName;

  const ReportEntity({
    required this.id,
    required this.title,
    required this.workDate,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.machineId,
    required this.technicianId,
    required this.workType,
    required this.problemDescription,
    required this.actionsTaken,
    this.partsUsed,
    this.toolsUsed,
    this.observations,
    this.recommendations,
    required this.status,
    this.reviewedBy,
    this.reviewedAt,
    this.reviewNotes,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
    this.machine,
    this.technician,
    this.reviewer,
    this.attachments,
  });

  bool get isDraft => status == 'draft';
  bool get isSubmitted => status == 'submitted';
  bool get isReviewed => status == 'reviewed';
  bool get isApproved => status == 'approved';

  bool get isMaintenance => workType == 'maintenance';
  bool get isRepair => workType == 'repair';
  bool get isInspection => workType == 'inspection';
  bool get isInstallation => workType == 'installation';
  bool get isOtherWorkType => workType == 'other';

  @override
  List<Object?> get props => [
        id,
        title,
        workDate,
        startTime,
        endTime,
        duration,
        machineId,
        technicianId,
        workType,
        problemDescription,
        actionsTaken,
        partsUsed,
        toolsUsed,
        observations,
        recommendations,
        status,
        reviewedBy,
        reviewedAt,
        reviewNotes,
        priority,
        createdAt,
        updatedAt,
        completedAt,
        machine,
        technician,
        reviewer,
        attachments,
      ];

  ReportEntity copyWith({
    String? id,
    String? title,
    DateTime? workDate,
    DateTime? startTime,
    DateTime? endTime,
    int? duration,
    String? machineId,
    String? technicianId,
    String? workType,
    String? problemDescription,
    String? actionsTaken,
    Map<String, dynamic>? partsUsed,
    Map<String, dynamic>? toolsUsed,
    String? observations,
    String? recommendations,
    String? status,
    String? reviewedBy,
    DateTime? reviewedAt,
    String? reviewNotes,
    String? priority,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
    MachineEntity? machine,
    UserEntity? technician,
    UserEntity? reviewer,
    List<ReportAttachmentEntity>? attachments,
  }) {
    return ReportEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      workDate: workDate ?? this.workDate,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      duration: duration ?? this.duration,
      machineId: machineId ?? this.machineId,
      technicianId: technicianId ?? this.technicianId,
      workType: workType ?? this.workType,
      problemDescription: problemDescription ?? this.problemDescription,
      actionsTaken: actionsTaken ?? this.actionsTaken,
      partsUsed: partsUsed ?? this.partsUsed,
      toolsUsed: toolsUsed ?? this.toolsUsed,
      observations: observations ?? this.observations,
      recommendations: recommendations ?? this.recommendations,
      status: status ?? this.status,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewNotes: reviewNotes ?? this.reviewNotes,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      machine: machine ?? this.machine,
      technician: technician ?? this.technician,
      reviewer: reviewer ?? this.reviewer,
      attachments: attachments ?? this.attachments,
    );
  }
}
