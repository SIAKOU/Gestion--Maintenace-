part of 'report_bloc.dart';

@immutable
abstract class ReportEvent extends Equatable {
  const ReportEvent();

  @override
  List<Object> get props => [];
}

class LoadReports extends ReportEvent {
  final int page;
  final int limit;
  final String? status;
  final String? workType;
  final String? search;

  const LoadReports({
    this.page = 1,
    this.limit = 20,
    this.status,
    this.workType,
    this.search,
  });

  @override
  List<Object> get props => [page, limit];
}

class LoadReportDetail extends ReportEvent {
  final String reportId;

  const LoadReportDetail(this.reportId);

  @override
  List<Object> get props => [reportId];
}

class CreateReport extends ReportEvent {
  final ReportEntity report;
  final List<String>? attachmentPaths;

  const CreateReport(this.report, {this.attachmentPaths});

  @override
  List<Object> get props => [report];
}

class UpdateReport extends ReportEvent {
  final String reportId;
  final ReportEntity report;
  final List<String>? newAttachmentPaths;
  final List<String>? attachmentsToDelete;

  const UpdateReport(
    this.reportId,
    this.report, {
    this.newAttachmentPaths,
    this.attachmentsToDelete,
  });

  @override
  List<Object> get props => [reportId, report];
}

class DeleteReport extends ReportEvent {
  final String reportId;

  const DeleteReport(this.reportId);

  @override
  List<Object> get props => [reportId];
}

class SubmitReport extends ReportEvent {
  final String reportId;

  const SubmitReport(this.reportId);

  @override
  List<Object> get props => [reportId];
}

class ReviewReport extends ReportEvent {
  final String reportId;
  final String reviewNotes;
  final String status;

  const ReviewReport(this.reportId, this.reviewNotes, this.status);

  @override
  List<Object> get props => [reportId, reviewNotes, status];
}

class UploadReportAttachment extends ReportEvent {
  final String reportId;
  final String filePath;
  final String description;

  const UploadReportAttachment(
    this.reportId,
    this.filePath,
    this.description,
  );

  @override
  List<Object> get props => [reportId, filePath, description];
}

class DeleteReportAttachment extends ReportEvent {
  final String reportId;
  final String attachmentId;

  const DeleteReportAttachment(this.reportId, this.attachmentId);

  @override
  List<Object> get props => [reportId, attachmentId];
}

class ExportReports extends ReportEvent {
  final DateTime startDate;
  final DateTime endDate;
  final String format; // 'pdf' or 'excel'

  const ExportReports(this.startDate, this.endDate, this.format);

  @override
  List<Object> get props => [startDate, endDate, format];
}

class ResetReportState extends ReportEvent {}

// Charger plus de rapports (pagination)
class LoadMoreReports extends ReportEvent {}
