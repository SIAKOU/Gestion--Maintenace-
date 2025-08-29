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
    } on ServerException catch (e) {
      throw ServerException(e.message);
    } on NetworkException catch (e) {
      throw NetworkException(e.message);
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
    } on ServerException catch (e) {
      throw ServerException(e.message);
    } on NetworkException catch (e) {
      throw NetworkException(e.message);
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
    } on ServerException catch (e) {
      throw ServerException(e.message);
    } on NetworkException catch (e) {
      throw NetworkException(e.message);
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
    } on ServerException catch (e) {
      throw ServerException(e.message);
    } on NetworkException catch (e) {
      throw NetworkException(e.message);
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la mise à jour du rapport');
    }
  }

  @override
  Future<ReportModel> submitReport(String reportId) async {
    try {
      final response = await apiClient.patch<dynamic>(
        '${ApiEndpoints.reportDetail(reportId)}/submit',
      );

      return ReportModel.fromJson(response.data);
    } on ServerException catch (e) {
      throw ServerException(e.message);
    } on NetworkException catch (e) {
      throw NetworkException(e.message);
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la soumission du rapport');
    }
  }

  @override
  Future<List<ReportAttachmentModel>> getReportAttachments(String reportId) async {
    try {
      final response = await apiClient.get<dynamic>(
        ApiEndpoints.reportAttachments(reportId),
      );

      return (response.data as List)
          .map((json) => ReportAttachmentModel.fromJson(json))
          .toList();
    } on ServerException catch (e) {
      throw ServerException(e.message);
    } on NetworkException catch (e) {
      throw NetworkException(e.message);
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la récupération des pièces jointes');
    }
  }

  @override
  Future<ReportAttachmentModel> uploadAttachment(String reportId, String filePath) async {
    try {
      final response = await apiClient.uploadFile<dynamic>(
        ApiEndpoints.reportAttachments(reportId),
        filePath,
        fieldName: 'attachment',
      );

      return ReportAttachmentModel.fromJson(response.data);
    } on ServerException catch (e) {
      throw ServerException(e.message);
    } on NetworkException catch (e) {
      throw NetworkException(e.message);
    } catch (e) {
      throw UnknownException('Erreur inconnue lors du téléchargement de la pièce jointe');
    }
  }

  @override
  Future<void> deleteAttachment(String reportId, String attachmentId) async {
    try {
      await apiClient.delete<dynamic>(
        '${ApiEndpoints.reportAttachments(reportId)}/$attachmentId',
      );
    } on ServerException catch (e) {
      throw ServerException(e.message);
    } on NetworkException catch (e) {
      throw NetworkException(e.message);
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la suppression de la pièce jointe');
    }
  }
}
