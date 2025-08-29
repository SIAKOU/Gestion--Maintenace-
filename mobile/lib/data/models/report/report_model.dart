import 'package:json_annotation/json_annotation.dart';
import 'report_status.dart';
import 'report_attachment_model.dart';
import '../machine/machine_model.dart';
import '../auth/user_model.dart';

part 'report_model.g.dart';

@JsonSerializable()
class ReportModel {
  final int id;
  final String title;
  final DateTime workDate;
  final String startTime;
  final String endTime;
  final int duration;
  final int machineId;
  final int technicianId;
  final String workType;
  final String problemDescription;
  final String actionsTaken;
  final Map<String, dynamic>? partsUsed;
  final Map<String, dynamic>? toolsUsed;
  final String? observations;
  final String? recommendations;
  final String status;
  final int? reviewedBy;
  final DateTime? reviewedAt;
  final String? reviewNotes;
  final String priority;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Relations (peuvent être chargées séparément)
  final MachineModel? machine;
  final UserModel? technician;
  final UserModel? reviewer;
  final List<ReportAttachmentModel>? attachments;

  ReportModel({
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
    this.machine,
    this.technician,
    this.reviewer,
    this.attachments,
  });

  ReportStatus get statusEnum => ReportStatus.fromString(status);

  bool get isDraft => status == 'draft';
  bool get isSubmitted => status == 'submitted';
  bool get isReviewed => status == 'reviewed';
  bool get isApproved => status == 'approved';

  factory ReportModel.fromJson(Map<String, dynamic> json) =>
      _$ReportModelFromJson(json);

  Map<String, dynamic> toJson() => _$ReportModelToJson(this);

  @override
  String toString() {
    return 'ReportModel(id: $id, title: $title, status: $status, workDate: $workDate)';
  }
}
