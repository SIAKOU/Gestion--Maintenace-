import 'package:dartz/dartz.dart';
import '../entities/report_entity.dart';
import '../entities/report_attachment_entity.dart' as attachment;
import '../../core/errors/failures.dart';

abstract class ReportRepository {
  /// Récupère la liste des rapports avec pagination et filtres
  Future<Either<Failure, List<ReportEntity>>> getReports({
    int page = 1,
    int limit = 20,
    String? status,
    String? workType,
    String? technicianId,
    String? machineId,
    String? search,
    DateTime? startDate,
    DateTime? endDate,
  });

  /// Récupère les détails d'un rapport spécifique
  Future<Either<Failure, ReportEntity>> getReportById(String reportId);

  /// Crée un nouveau rapport
  Future<Either<Failure, ReportEntity>> createReport({
    required String title,
    required DateTime workDate,
    required DateTime startTime,
    required DateTime endTime,
    required int duration,
    required String machineId,
    required String technicianId,
    required String workType,
    required String problemDescription,
    required String actionsTaken,
    Map<String, dynamic>? partsUsed,
    Map<String, dynamic>? toolsUsed,
    String? observations,
    String? recommendations,
    String priority,
  });

  /// Met à jour un rapport existant
  Future<Either<Failure, ReportEntity>> updateReport({
    required String reportId,
    String? title,
    DateTime? workDate,
    DateTime? startTime,
    DateTime? endTime,
    int? duration,
    String? machineId,
    String? workType,
    String? problemDescription,
    String? actionsTaken,
    Map<String, dynamic>? partsUsed,
    Map<String, dynamic>? toolsUsed,
    String? observations,
    String? recommendations,
    String? priority,
  });

  /// Soumet un rapport pour revue
  Future<Either<Failure, ReportEntity>> submitReport(String reportId);

  /// Revoit un rapport
  Future<Either<Failure, ReportEntity>> reviewReport({
    required String reportId,
    required String reviewNotes,
    bool approved = true,
  });

  /// Supprime un rapport
  Future<Either<Failure, void>> deleteReport(String reportId);

  /// Récupère les rapports d'un technicien
  Future<Either<Failure, List<ReportEntity>>> getTechnicianReports({
    required String technicianId,
    String? status,
  });

  /// Récupère les statistiques des rapports
  Future<Either<Failure, Map<String, dynamic>>> getReportStats();

  /// Exporte les rapports dans un format spécifique
  Future<Either<Failure, String>> exportReports({
    required String format,
    DateTime? startDate,
    DateTime? endDate,
    String? technicianId,
    String? machineId,
  });

  /// Upload un attachement pour un rapport
  Future<Either<Failure, attachment.ReportAttachmentEntity>> uploadAttachment({
    required String reportId,
    required String filePath,
    required String fileName,
    required String fileType,
    String? description,
    String? category,
  });

  /// Supprime un attachement d'un rapport
  Future<Either<Failure, void>> deleteAttachment(
    String reportId,
    String attachmentId,
  );
}
