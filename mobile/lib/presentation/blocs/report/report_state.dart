part of 'report_bloc.dart';

@immutable
abstract class ReportState extends Equatable {
  const ReportState();

  @override
  List<Object> get props => [];
}

class ReportInitial extends ReportState {}

class ReportLoading extends ReportState {}

class ReportsLoaded extends ReportState {
  final List<ReportEntity> reports;
  final int currentPage;
  final int totalPages;
  final bool hasMore;

  const ReportsLoaded({
    required this.reports,
    required this.currentPage,
    required this.totalPages,
    required this.hasMore,
  });

  @override
  List<Object> get props => [reports, currentPage, totalPages, hasMore];
}

class ReportDetailLoaded extends ReportState {
  final ReportEntity report;

  const ReportDetailLoaded(this.report);

  @override
  List<Object> get props => [report];
}

class ReportOperationSuccess extends ReportState {
  final String message;

  const ReportOperationSuccess(this.message);

  @override
  List<Object> get props => [message];
}

class ReportExportSuccess extends ReportState {
  final String filePath;
  final String format;

  const ReportExportSuccess(this.filePath, this.format);

  @override
  List<Object> get props => [filePath, format];
}

class ReportError extends ReportState {
  final String message;

  const ReportError(this.message);

  @override
  List<Object> get props => [message];
}
