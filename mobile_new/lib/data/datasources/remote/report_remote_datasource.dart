import 'package:maintenance_pro/core/constants/api_endpoints.dart';
import 'package:maintenance_pro/core/network/api_client.dart';
import 'package:maintenance_pro/core/errors/exceptions.dart';
import 'package:maintenance_pro/data/models/report/report_model.dart';
import 'package:maintenance_pro/data/models/report/report_attachment_model.dart';

abstract class ReportRemoteDataSource {
  Future<List<ReportModel>> getReports({
    int page = 1,
    int limit = 20,
    String? status,
    String? technicianId,
    DateTime? startDate,
    DateTime? endDate,
  });
  
  Future<ReportModel> getReportDetail(String reportId);
  Future<ReportModel> createReport(Map<String, dynamic> reportData);
  Future<ReportModel> updateReport(String reportId, Map<String, dynamic> reportData);
  Future<ReportModel> submitReport(String reportId);
  Future<List<ReportAttachmentModel>> getReportAttachments(String reportId);
  Future<ReportAttachmentModel> uploadAttachment(String reportId, String filePath);
  Future<void> deleteAttachment(String reportId, String attachmentId);
  
  // Méthodes manquantes
  Future<void> deleteReport(String reportId);
  Future<List<ReportModel>> getMyReports({
    int page = 1,
    int limit = 20,
    String? status,
  });
  Future<Map<String, dynamic>> getReportStats();
  Future<String> uploadReportAttachment(
    String reportId,
    String filePath,
    String description,
  );
}

class ReportRemoteDataSourceImpl implements ReportRemoteDataSource {
  final ApiClient apiClient;

  ReportRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<ReportModel>> getReports({
    int page = 1,
    int limit = 20,
    String? status,
    String? technicianId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final params = {
        'page': page,
        'limit': limit,
        if (status != null) 'status': status,
        if (technicianId != null) 'technicianId': technicianId,
        if (startDate != null) 'startDate': startDate.toIso8601String(),
        if (endDate != null) 'endDate': endDate.toIso8601String(),
      };

      final response = await apiClient.get<dynamic>(
        ApiEndpoints.reports,
        queryParameters: params,
      );

      return (response.data as List)
          .map((json) => ReportModel.fromJson(json))
          .toList();
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la récupération des rapports');
    }
  }

  @override
  Future<ReportModel> getReportDetail(String reportId) async {
    try {
      final response = await apiClient.get<dynamic>(
        ApiEndpoints.reportDetail(reportId),
      );

      return ReportModel.fromJson(response.data);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la récupération des détails du rapport');
    }
  }

  @override
  Future<ReportModel> createReport(Map<String, dynamic> reportData) async {
    try {
      final response = await apiClient.post<dynamic>(
        ApiEndpoints.reports,
        data: reportData,
      );

      return ReportModel.fromJson(response.data);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la création du rapport');
    }
  }

  @override
  Future<ReportModel> updateReport(String reportId, Map<String, dynamic> reportData) async {
    try {
      final response = await apiClient.put<dynamic>(
        ApiEndpoints.reportDetail(reportId),
        data: reportData,
      );

      return ReportModel.fromJson(response.data);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la mise à jour du rapport');
    }
  }

  @override
  Future<ReportModel> submitReport(String reportId) async {
    try {
      final response = await apiClient.patch<dynamic>(
        ApiEndpoints.reportSubmit(reportId),
      );

      return ReportModel.fromJson(response.data);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la soumission du rapport');
    }
  }

  @override
  Future<List<ReportAttachmentModel>> getReportAttachments(String reportId) async {
    try {
      final response = await apiClient.get<dynamic>(
        '${ApiEndpoints.reportDetail(reportId)}/attachments',
      );

      return (response.data as List)
          .map((json) => ReportAttachmentModel.fromJson(json))
          .toList();
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la récupération des pièces jointes');
    }
  }

  @override
  Future<ReportAttachmentModel> uploadAttachment(String reportId, String filePath) async {
    try {
      final response = await apiClient.uploadFile<dynamic>(
        '${ApiEndpoints.reportDetail(reportId)}/attachments',
        filePath,
        fieldName: 'attachment',
      );

      return ReportAttachmentModel.fromJson(response.data);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors du téléchargement de la pièce jointe');
    }
  }

  @override
  Future<void> deleteAttachment(String reportId, String attachmentId) async {
    try {
      await apiClient.delete<dynamic>(
        '${ApiEndpoints.reportDetail(reportId)}/attachments/$attachmentId',
      );
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la suppression de la pièce jointe');
    }
  }

  @override
  Future<void> deleteReport(String reportId) async {
    try {
      await apiClient.delete<dynamic>(
        ApiEndpoints.reportDetail(reportId),
      );
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la suppression du rapport');
    }
  }

  @override
  Future<List<ReportModel>> getMyReports({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    try {
      final params = {
        'page': page,
        'limit': limit,
        'own': 'true',
        if (status != null) 'status': status,
      };

      final response = await apiClient.get<dynamic>(
        ApiEndpoints.reports,
        queryParameters: params,
      );

      return (response.data as List)
          .map((json) => ReportModel.fromJson(json))
          .toList();
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la récupération de mes rapports');
    }
  }

  @override
  Future<Map<String, dynamic>> getReportStats() async {
    try {
      final response = await apiClient.get<dynamic>(
        '${ApiEndpoints.reports}/stats',
      );

      return response.data as Map<String, dynamic>;
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la récupération des statistiques de rapports');
    }
  }

  @override
  Future<String> uploadReportAttachment(
    String reportId,
    String filePath,
    String description,
  ) async {
    try {
      final response = await apiClient.uploadFile<dynamic>(
        '${ApiEndpoints.reportDetail(reportId)}/attachments',
        filePath,
        fieldName: 'attachment',
      );

      // Retourner l'URL de la pièce jointe uploadée
      return response.data['url'] as String? ?? response.data['path'] as String;
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de l\'upload de la pièce jointe');
    }
  }
}
