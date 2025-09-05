part of 'report_bloc.dart';

@immutable
abstract class ReportState extends Equatable {
  const ReportState();

  // Propriété optionnelle pour accéder au rapport depuis n'importe quel état
  ReportEntity? get report => null;
  
  // Propriété optionnelle pour accéder aux rapports depuis n'importe quel état
  List<ReportEntity> get reports => const [];

  @override
  List<Object> get props => [];
}

class ReportInitial extends ReportState {}

class ReportLoading extends ReportState {
  final List<ReportEntity> _reports;
  
  const ReportLoading({List<ReportEntity> reports = const []}) : _reports = reports;
  
  @override
  List<ReportEntity> get reports => _reports;
  
  @override
  List<Object> get props => [_reports];
}

class ReportDetailLoading extends ReportState {}
@override
class ReportsLoaded extends ReportState {
  @override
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
  final ReportEntity _report;

  const ReportDetailLoaded(this._report);

  @override
  ReportEntity get report => _report;

  @override
  List<Object> get props => [_report];
}

class ReportOperationSuccess extends ReportState {
  final String message;
  final String? operation;

  const ReportOperationSuccess(this.message, {this.operation});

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
  final ReportEntity? _report;
  final List<ReportEntity> _reports;

  const ReportError(this.message, {ReportEntity? report, List<ReportEntity> reports = const []}) : _report = report, _reports = reports;

  @override
  ReportEntity? get report => _report;
  
  @override
  List<ReportEntity> get reports => _reports;

  @override
  List<Object> get props => [message];
}

// Alias pour la compatibilité avec le dashboard
class ReportLoaded extends ReportsLoaded {
  const ReportLoaded({
    required super.reports,
    required super.currentPage,
    required super.totalPages,
    required super.hasMore,
  });
}

// Extension des states pour inclure les reports dans les états d'erreur et de chargement
class ReportLoadingWithReports extends ReportState {
  @override
  final List<ReportEntity> reports;
  
  const ReportLoadingWithReports(this.reports);
  
  @override
  List<Object> get props => [reports];
}
