import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:maintenance_pro/domain/entities/report_entity.dart';
import 'package:maintenance_pro/domain/usecases/report/get_reports_usecase.dart';
import 'package:maintenance_pro/domain/usecases/report/get_report_detail_usecase.dart';
import 'package:maintenance_pro/domain/usecases/report/create_report_usecase.dart';
import 'package:maintenance_pro/domain/usecases/report/update_report_usecase.dart';
import 'package:maintenance_pro/domain/usecases/report/delete_report_usecase.dart';
import 'package:maintenance_pro/domain/usecases/report/submit_report_usecase.dart';
import 'package:maintenance_pro/domain/usecases/report/review_report_usecase.dart';
import 'package:maintenance_pro/domain/usecases/report/upload_report_attachment_usecase.dart';
import 'package:maintenance_pro/domain/usecases/report/delete_report_attachment_usecase.dart';
import 'package:maintenance_pro/domain/usecases/report/export_reports_usecase.dart';

part 'report_event.dart';
part 'report_state.dart';

class ReportBloc extends Bloc<ReportEvent, ReportState> {
  final GetReportsUseCase? getReportsUseCase;
  final GetReportDetailUseCase? getReportDetailUseCase;
  final CreateReportUseCase? createReportUseCase;
  final UpdateReportUseCase? updateReportUseCase;
  final DeleteReportUseCase? deleteReportUseCase;
  final SubmitReportUseCase? submitReportUseCase;
  final ReviewReportUseCase? reviewReportUseCase;
  final UploadReportAttachmentUseCase? uploadReportAttachmentUseCase;
  final DeleteReportAttachmentUseCase? deleteReportAttachmentUseCase;
  final ExportReportsUseCase? exportReportsUseCase;

  ReportBloc({
    this.getReportsUseCase,
    this.getReportDetailUseCase,
    this.createReportUseCase,
    this.updateReportUseCase,
    this.deleteReportUseCase,
    this.submitReportUseCase,
    this.reviewReportUseCase,
    this.uploadReportAttachmentUseCase,
    this.deleteReportAttachmentUseCase,
    this.exportReportsUseCase,
  }) : super(ReportInitial()) {
    on<LoadReports>(_onLoadReports);
    on<LoadReportDetail>(_onLoadReportDetail);
    on<CreateReport>(_onCreateReport);
    on<UpdateReport>(_onUpdateReport);
    on<DeleteReport>(_onDeleteReport);
    on<SubmitReport>(_onSubmitReport);
    on<ReviewReport>(_onReviewReport);
    on<UploadReportAttachment>(_onUploadReportAttachment);
    on<DeleteReportAttachment>(_onDeleteReportAttachment);
    on<ExportReports>(_onExportReports);
    on<ResetReportState>(_onResetReportState);
  }

  // Constructeur par défaut pour les tests ou initialisation simple
  ReportBloc.initial() : 
    getReportsUseCase = null,
    getReportDetailUseCase = null,
    createReportUseCase = null,
    updateReportUseCase = null,
    deleteReportUseCase = null,
    submitReportUseCase = null,
    reviewReportUseCase = null,
    uploadReportAttachmentUseCase = null,
    deleteReportAttachmentUseCase = null,
    exportReportsUseCase = null,
    super(ReportInitial()) {
    on<LoadReports>(_onLoadReports);
    on<LoadReportDetail>(_onLoadReportDetail);
    on<CreateReport>(_onCreateReport);
    on<UpdateReport>(_onUpdateReport);
    on<DeleteReport>(_onDeleteReport);
    on<SubmitReport>(_onSubmitReport);
    on<ReviewReport>(_onReviewReport);
    on<UploadReportAttachment>(_onUploadReportAttachment);
    on<DeleteReportAttachment>(_onDeleteReportAttachment);
    on<ExportReports>(_onExportReports);
    on<ResetReportState>(_onResetReportState);
  }

  Future<void> _onLoadReports(
    LoadReports event,
    Emitter<ReportState> emit,
  ) async {
    if (getReportsUseCase == null) {
      emit(const ReportError('Service de rapports non disponible'));
      return;
    }
    
    emit(const ReportLoading());
    
    final result = await getReportsUseCase!(
      page: event.page,
      limit: event.limit,
      status: event.status,
      workType: event.workType,
      search: event.search,
    );

    result.fold(
      (failure) => emit(ReportError(failure.message)),
      (paginatedResponse) => emit(
        ReportsLoaded(
          reports: paginatedResponse.data,
          currentPage: paginatedResponse.currentPage,
          totalPages: paginatedResponse.totalPages,
          hasMore: paginatedResponse.hasMore,
        ),
      ),
    );
  }

  Future<void> _onLoadReportDetail(
    LoadReportDetail event,
    Emitter<ReportState> emit,
  ) async {
    if (getReportDetailUseCase == null) {
      emit(const ReportError('Service de détail de rapport non disponible'));
      return;
    }
    
    emit(ReportDetailLoading());
    
    final result = await getReportDetailUseCase!(event.reportId);

    result.fold(
      (failure) => emit(ReportError(failure.message)),
      (report) => emit(ReportDetailLoaded(report)),
    );
  }

  Future<void> _onCreateReport(
    CreateReport event,
    Emitter<ReportState> emit,
  ) async {
    if (createReportUseCase == null) {
      emit(const ReportError('Service de création de rapport non disponible'));
      return;
    }
    
    emit(const ReportLoading());
    
    final result = await createReportUseCase!(
      title: event.report.title,
      workDate: event.report.workDate,
      startTime: event.report.startTime,
      endTime: event.report.endTime,
      duration: event.report.duration,
      machineId: event.report.machineId,
      technicianId: event.report.technicianId,
      workType: event.report.workType,
      problemDescription: event.report.problemDescription,
      actionsTaken: event.report.actionsTaken,
      observations: event.report.observations,
      recommendations: event.report.recommendations,
      priority: event.report.priority,
    );

    result.fold(
      (failure) => emit(ReportError(failure.message)),
      (report) => emit(
        const ReportOperationSuccess('Rapport créé avec succès'),
      ),
    );
  }

  Future<void> _onUpdateReport(
    UpdateReport event,
    Emitter<ReportState> emit,
  ) async {
    if (updateReportUseCase == null) {
      emit(const ReportError('Service de mise à jour de rapport non disponible'));
      return;
    }
    
    emit(const ReportLoading());
    
    final result = await updateReportUseCase!(
      event.reportId,
      event.report,
      newAttachmentPaths: event.newAttachmentPaths,
      attachmentsToDelete: event.attachmentsToDelete,
    );

    result.fold(
      (failure) => emit(ReportError(failure.message)),
      (report) => emit(
        const ReportOperationSuccess('Rapport mis à jour avec succès'),
      ),
    );
  }

  Future<void> _onDeleteReport(
    DeleteReport event,
    Emitter<ReportState> emit,
  ) async {
    if (deleteReportUseCase == null) {
      emit(const ReportError('Service de suppression de rapport non disponible'));
      return;
    }
    
    emit(const ReportLoading());
    
    final result = await deleteReportUseCase!(event.reportId);

    result.fold(
      (failure) => emit(ReportError(failure.message)),
      (_) => emit(
        const ReportOperationSuccess('Rapport supprimé avec succès', operation: 'delete'),
      ),
    );
  }

  Future<void> _onSubmitReport(
    SubmitReport event,
    Emitter<ReportState> emit,
  ) async {
    if (submitReportUseCase == null) {
      emit(const ReportError('Service de soumission de rapport non disponible'));
      return;
    }
    
    emit(const ReportLoading());
    
    final result = await submitReportUseCase!(event.reportId);

    result.fold(
      (failure) => emit(ReportError(failure.message)),
      (_) => emit(
        const ReportOperationSuccess('Rapport soumis avec succès'),
      ),
    );
  }

  Future<void> _onReviewReport(
    ReviewReport event,
    Emitter<ReportState> emit,
  ) async {
    if (reviewReportUseCase == null) {
      emit(const ReportError('Service d\'examen de rapport non disponible'));
      return;
    }
    
    emit(const ReportLoading());
    
    final result = await reviewReportUseCase!(
      event.reportId,
      event.reviewNotes,
      event.status,
    );

    result.fold(
      (failure) => emit(ReportError(failure.message)),
      (_) => emit(
        const ReportOperationSuccess('Rapport examiné avec succès'),
      ),
    );
  }

  Future<void> _onUploadReportAttachment(
    UploadReportAttachment event,
    Emitter<ReportState> emit,
  ) async {
    if (uploadReportAttachmentUseCase == null) {
      emit(const ReportError('Service d\'ajout de pièce jointe non disponible'));
      return;
    }
    
    emit(const ReportLoading());
    
    final result = await uploadReportAttachmentUseCase!(
      event.reportId,
      event.filePath,
      event.description,
    );

    result.fold(
      (failure) => emit(ReportError(failure.message)),
      (_) => emit(
        const ReportOperationSuccess('Fichier joint ajouté avec succès'),
      ),
    );
  }

  Future<void> _onDeleteReportAttachment(
    DeleteReportAttachment event,
    Emitter<ReportState> emit,
  ) async {
    if (deleteReportAttachmentUseCase == null) {
      emit(const ReportError('Service de suppression de pièce jointe non disponible'));
      return;
    }
    
    emit(const ReportLoading());
    
    final result = await deleteReportAttachmentUseCase!(
      event.reportId,
      event.attachmentId,
    );

    result.fold(
      (failure) => emit(ReportError(failure.message)),
      (_) => emit(
        const ReportOperationSuccess('Fichier joint supprimé avec succès'),
      ),
    );
  }

  Future<void> _onExportReports(
    ExportReports event,
    Emitter<ReportState> emit,
  ) async {
    if (exportReportsUseCase == null) {
      emit(const ReportError('Service d\'exportation de rapports non disponible'));
      return;
    }
    
    emit( const ReportLoading());
    
    final result = await exportReportsUseCase!(
      event.startDate,
      event.endDate,
      event.format,
    );

    result.fold(
      (failure) => emit(ReportError(failure.message)),
      (filePath) => emit(
        ReportExportSuccess(filePath, event.format),
      ),
    );
  }

  void _onResetReportState(
    ResetReportState event,
    Emitter<ReportState> emit,
  ) {
    emit(ReportInitial());
  }
}
