import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:maintenance_pro/domain/entities/maintenance_entity.dart';
import 'package:maintenance_pro/domain/entities/maintenance_schedule_entity.dart';
import 'package:maintenance_pro/domain/entities/intervention_entity.dart';
import 'package:maintenance_pro/domain/usecases/maintenance/get_maintenance_schedules_usecase.dart';
import 'package:maintenance_pro/domain/usecases/maintenance/get_maintenance_schedule_detail_usecase.dart';
import 'package:maintenance_pro/domain/usecases/maintenance/create_maintenance_schedule_usecase.dart';
import 'package:maintenance_pro/domain/usecases/maintenance/update_maintenance_schedule_usecase.dart';
import 'package:maintenance_pro/domain/usecases/maintenance/delete_maintenance_schedule_usecase.dart';
import 'package:maintenance_pro/domain/usecases/maintenance/start_maintenance_usecase.dart';
import 'package:maintenance_pro/domain/usecases/maintenance/complete_maintenance_usecase.dart';
import 'package:maintenance_pro/domain/usecases/maintenance/cancel_maintenance_usecase.dart';
import 'package:maintenance_pro/domain/usecases/maintenance/get_interventions_usecase.dart';
import 'package:maintenance_pro/domain/usecases/maintenance/get_intervention_detail_usecase.dart';
import 'package:maintenance_pro/domain/usecases/maintenance/create_intervention_usecase.dart';
import 'package:maintenance_pro/domain/usecases/maintenance/update_intervention_usecase.dart';
import 'package:maintenance_pro/domain/usecases/maintenance/delete_intervention_usecase.dart';
import 'package:maintenance_pro/domain/usecases/maintenance/assign_intervention_usecase.dart';
import 'package:maintenance_pro/domain/usecases/maintenance/start_intervention_usecase.dart';
import 'package:maintenance_pro/domain/usecases/maintenance/complete_intervention_usecase.dart';
import 'package:maintenance_pro/domain/usecases/maintenance/cancel_intervention_usecase.dart';

part 'maintenance_event.dart';
part 'maintenance_state.dart';

class MaintenanceBloc extends Bloc<MaintenanceEvent, MaintenanceState> {
  final GetMaintenanceSchedulesUseCase? getMaintenanceSchedulesUseCase;
  final GetMaintenanceScheduleDetailUseCase? getMaintenanceScheduleDetailUseCase;
  final CreateMaintenanceScheduleUseCase? createMaintenanceScheduleUseCase;
  final UpdateMaintenanceScheduleUseCase? updateMaintenanceScheduleUseCase;
  final DeleteMaintenanceScheduleUseCase? deleteMaintenanceScheduleUseCase;
  final StartMaintenanceUseCase? startMaintenanceUseCase;
  final CompleteMaintenanceUseCase? completeMaintenanceUseCase;
  final CancelMaintenanceUseCase? cancelMaintenanceUseCase;
  final GetInterventionsUseCase? getInterventionsUseCase;
  final GetInterventionDetailUseCase? getInterventionDetailUseCase;
  final CreateInterventionUseCase? createInterventionUseCase;
  final UpdateInterventionUseCase? updateInterventionUseCase;
  final DeleteInterventionUseCase? deleteInterventionUseCase;
  final AssignInterventionUseCase? assignInterventionUseCase;
  final StartInterventionUseCase? startInterventionUseCase;
  final CompleteInterventionUseCase? completeInterventionUseCase;
  final CancelInterventionUseCase? cancelInterventionUseCase;

  MaintenanceBloc({
    this.getMaintenanceSchedulesUseCase,
    this.getMaintenanceScheduleDetailUseCase,
    this.createMaintenanceScheduleUseCase,
    this.updateMaintenanceScheduleUseCase,
    this.deleteMaintenanceScheduleUseCase,
    this.startMaintenanceUseCase,
    this.completeMaintenanceUseCase,
    this.cancelMaintenanceUseCase,
    this.getInterventionsUseCase,
    this.getInterventionDetailUseCase,
    this.createInterventionUseCase,
    this.updateInterventionUseCase,
    this.deleteInterventionUseCase,
    this.assignInterventionUseCase,
    this.startInterventionUseCase,
    this.completeInterventionUseCase,
    this.cancelInterventionUseCase,
  }) : super(MaintenanceInitial()) {
    on<LoadMaintenanceSchedules>(_onLoadMaintenanceSchedules);
    on<LoadMaintenanceScheduleDetail>(_onLoadMaintenanceScheduleDetail);
    on<CreateMaintenanceSchedule>(_onCreateMaintenanceSchedule);
    on<UpdateMaintenanceSchedule>(_onUpdateMaintenanceSchedule);
    on<DeleteMaintenanceSchedule>(_onDeleteMaintenanceSchedule);
    on<StartMaintenance>(_onStartMaintenance);
    on<CompleteMaintenance>(_onCompleteMaintenance);
    on<CancelMaintenance>(_onCancelMaintenance);
    on<LoadInterventions>(_onLoadInterventions);
    on<LoadInterventionDetail>(_onLoadInterventionDetail);
    on<CreateIntervention>(_onCreateIntervention);
    on<UpdateIntervention>(_onUpdateIntervention);
    on<DeleteIntervention>(_onDeleteIntervention);
    on<AssignIntervention>(_onAssignIntervention);
    on<StartIntervention>(_onStartIntervention);
    on<CompleteIntervention>(_onCompleteIntervention);
    on<CancelIntervention>(_onCancelIntervention);
    on<LoadMaintenanceTasks>(_onLoadMaintenanceTasks);
    on<LoadMoreMaintenanceTasks>(_onLoadMoreMaintenanceTasks);
    on<ResetMaintenanceState>(_onResetMaintenanceState);
  }

  // Constructeur par défaut pour les tests ou initialisation simple
  MaintenanceBloc.initial() : 
    getMaintenanceSchedulesUseCase = null,
    getMaintenanceScheduleDetailUseCase = null,
    createMaintenanceScheduleUseCase = null,
    updateMaintenanceScheduleUseCase = null,
    deleteMaintenanceScheduleUseCase = null,
    startMaintenanceUseCase = null,
    completeMaintenanceUseCase = null,
    cancelMaintenanceUseCase = null,
    getInterventionsUseCase = null,
    getInterventionDetailUseCase = null,
    createInterventionUseCase = null,
    updateInterventionUseCase = null,
    deleteInterventionUseCase = null,
    assignInterventionUseCase = null,
    startInterventionUseCase = null,
    completeInterventionUseCase = null,
    cancelInterventionUseCase = null,
    super(MaintenanceInitial()) {
    on<LoadMaintenanceSchedules>(_onLoadMaintenanceSchedules);
    on<LoadMaintenanceScheduleDetail>(_onLoadMaintenanceScheduleDetail);
    on<CreateMaintenanceSchedule>(_onCreateMaintenanceSchedule);
    on<UpdateMaintenanceSchedule>(_onUpdateMaintenanceSchedule);
    on<DeleteMaintenanceSchedule>(_onDeleteMaintenanceSchedule);
    on<StartMaintenance>(_onStartMaintenance);
    on<CompleteMaintenance>(_onCompleteMaintenance);
    on<CancelMaintenance>(_onCancelMaintenance);
    on<LoadInterventions>(_onLoadInterventions);
    on<LoadInterventionDetail>(_onLoadInterventionDetail);
    on<CreateIntervention>(_onCreateIntervention);
    on<UpdateIntervention>(_onUpdateIntervention);
    on<DeleteIntervention>(_onDeleteIntervention);
    on<AssignIntervention>(_onAssignIntervention);
    on<StartIntervention>(_onStartIntervention);
    on<CompleteIntervention>(_onCompleteIntervention);
    on<CancelIntervention>(_onCancelIntervention);
    on<LoadMaintenanceTasks>(_onLoadMaintenanceTasks);
    on<LoadMoreMaintenanceTasks>(_onLoadMoreMaintenanceTasks);
    on<ResetMaintenanceState>(_onResetMaintenanceState);
  }

  Future<void> _onLoadMaintenanceSchedules(
    LoadMaintenanceSchedules event,
    Emitter<MaintenanceState> emit,
  ) async {
    if (getMaintenanceSchedulesUseCase == null) {
      emit(const MaintenanceError('Service de planifications de maintenance non disponible'));
      return;
    }
    
    emit(const MaintenanceLoading(isInitial: true));
    
    final result = await getMaintenanceSchedulesUseCase!.callWithParams(
      page: event.page,
      limit: event.limit,
      status: event.status,
      maintenanceType: event.maintenanceType,
      search: event.search,
    );

    result.fold(
      (failure) => emit(MaintenanceError((failure as dynamic)?.message ?? 'Erreur inconnue')),
      (paginatedResponse) => emit(
        MaintenanceSchedulesLoaded(
          schedules: (paginatedResponse as dynamic)?.data ?? [],
          currentPage: (paginatedResponse as dynamic)?.currentPage ?? 1,
          totalPages: (paginatedResponse as dynamic)?.totalPages ?? 1,
          hasMore: (paginatedResponse as dynamic)?.hasMore ?? false,
        ),
      ),
    );
  }

  Future<void> _onLoadMaintenanceScheduleDetail(
    LoadMaintenanceScheduleDetail event,
    Emitter<MaintenanceState> emit,
  ) async {
    if (getMaintenanceScheduleDetailUseCase == null) {
      emit(const MaintenanceError('Service de détails de maintenance non disponible'));
      return;
    }
    
    emit(const MaintenanceLoading());
    
    final result = await getMaintenanceScheduleDetailUseCase!(event.scheduleId);

    result.fold(
      (failure) => emit(MaintenanceError((failure as dynamic)?.message ?? 'Erreur inconnue')),
      (schedule) => emit(MaintenanceScheduleDetailLoaded(schedule)),
    );
  }

  Future<void> _onCreateMaintenanceSchedule(
    CreateMaintenanceSchedule event,
    Emitter<MaintenanceState> emit,
  ) async {
    if (createMaintenanceScheduleUseCase == null) {
      emit(const MaintenanceError('Service de création de maintenance non disponible'));
      return;
    }
    
    emit(const MaintenanceLoading());
    
    // Convertir l'entité en paramètres pour le use case
    final params = CreateMaintenanceScheduleParams(
      title: event.schedule.title,
      description: event.schedule.description,
      machineId: event.schedule.machineId,
      type: event.schedule.type,
      priority: event.schedule.priority,
      scheduledDate: event.schedule.scheduledDate,
      frequency: event.schedule.frequency,
      recurrencePattern: event.schedule.recurrencePattern,
      checklist: event.schedule.checklist,
      requiredParts: event.schedule.requiredParts,
      estimatedCost: event.schedule.estimatedCost,
      createdBy: event.schedule.createdBy,
      assignedTo: event.schedule.assignedTo,
    );
    
    final result = await createMaintenanceScheduleUseCase!(params);

    result.fold(
      (failure) => emit(MaintenanceError((failure as dynamic)?.message ?? 'Erreur inconnue')),
      (schedule) => emit(
        const MaintenanceOperationSuccess('Maintenance planifiée créée avec succès'),
      ),
    );
  }

  Future<void> _onUpdateMaintenanceSchedule(
    UpdateMaintenanceSchedule event,
    Emitter<MaintenanceState> emit,
  ) async {
    if (updateMaintenanceScheduleUseCase == null) {
      emit(const MaintenanceError('Service de mise à jour de maintenance non disponible'));
      return;
    }
    
    emit(const MaintenanceLoading());
    
    final result = await updateMaintenanceScheduleUseCase!.callWithParams(
      event.scheduleId,
      event.schedule,
    );

    result.fold(
      (failure) => emit(MaintenanceError((failure as dynamic)?.message ?? 'Erreur inconnue')),
      (schedule) => emit(
        const MaintenanceOperationSuccess('Maintenance planifiée mise à jour avec succès'),
      ),
    );
  }

  Future<void> _onDeleteMaintenanceSchedule(
    DeleteMaintenanceSchedule event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(const MaintenanceLoading());
    
    if (deleteMaintenanceScheduleUseCase == null) {
      emit(const MaintenanceError('Service de suppression de maintenance non disponible'));
      return;
    }
    
    final result = await deleteMaintenanceScheduleUseCase!(event.scheduleId);

    result.fold(
      (failure) => emit(MaintenanceError((failure as dynamic)?.message ?? 'Erreur inconnue')),
      (_) => emit(
        const MaintenanceOperationSuccess('Maintenance planifiée supprimée avec succès'),
      ),
    );
  }

  Future<void> _onStartMaintenance(
    StartMaintenance event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(const MaintenanceLoading());
    
    if (startMaintenanceUseCase == null) {
      emit(const MaintenanceError('Service de démarrage de maintenance non disponible'));
      return;
    }
    
    final result = await startMaintenanceUseCase!(event.scheduleId);

    result.fold(
      (failure) => emit(MaintenanceError((failure as dynamic)?.message ?? 'Erreur inconnue')),
      (_) => emit(
        const MaintenanceOperationSuccess('Maintenance démarrée avec succès'),
      ),
    );
  }

  Future<void> _onCompleteMaintenance(
    CompleteMaintenance event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(const MaintenanceLoading());
    
    if (completeMaintenanceUseCase == null) {
      emit(const MaintenanceError('Service de clôture de maintenance non disponible'));
      return;
    }
    
    final result = await completeMaintenanceUseCase!.callWithParams(
      event.scheduleId,
      event.completionNotes,
      event.actualCost,
      event.partsUsed.cast<String>(),
    );

    result.fold(
      (failure) => emit(MaintenanceError((failure as dynamic)?.message ?? 'Erreur inconnue')),
      (_) => emit(
        const MaintenanceOperationSuccess('Maintenance terminée avec succès'),
      ),
    );
  }

  Future<void> _onCancelMaintenance(
    CancelMaintenance event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(const MaintenanceLoading());
    
    if (cancelMaintenanceUseCase == null) {
      emit(const MaintenanceError('Service d\'annulation de maintenance non disponible'));
      return;
    }
    
    final result = await cancelMaintenanceUseCase!.callWithParams(
      event.scheduleId,
      event.reason,
    );

    result.fold(
      (failure) => emit(MaintenanceError((failure as dynamic)?.message ?? 'Erreur inconnue')),
      (_) => emit(
        const MaintenanceOperationSuccess('Maintenance annulée avec succès'),
      ),
    );
  }

  Future<void> _onLoadInterventions(
    LoadInterventions event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(const MaintenanceLoading());
    
    if (getInterventionsUseCase == null) {
      emit(const MaintenanceError('Service de récupération des interventions non disponible'));
      return;
    }
    
    final result = await getInterventionsUseCase!.callWithParams(
      page: event.page,
      limit: event.limit,
      status: event.status,
      type: event.type,
      urgency: event.urgency,
      search: event.search,
    );

    result.fold(
      (failure) => emit(MaintenanceError((failure as dynamic)?.message ?? 'Erreur inconnue')),
      (paginatedResponse) => emit(
        InterventionsLoaded(
          interventions: (paginatedResponse as dynamic)?.data ?? [],
          currentPage: (paginatedResponse as dynamic)?.currentPage ?? 1,
          totalPages: (paginatedResponse as dynamic)?.totalPages ?? 1,
          hasMore: (paginatedResponse as dynamic)?.hasMore ?? false,
        ),
      ),
    );
  }

  Future<void> _onLoadInterventionDetail(
    LoadInterventionDetail event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(const MaintenanceLoading());
    
    if (getInterventionDetailUseCase == null) {
      emit(const MaintenanceError('Service de détail d\'intervention non disponible'));
      return;
    }
    
    final result = await getInterventionDetailUseCase!(event.interventionId);

    result.fold(
      (failure) => emit(MaintenanceError((failure as dynamic)?.message ?? 'Erreur inconnue')),
      (intervention) => emit(InterventionDetailLoaded(intervention)),
    );
  }

  Future<void> _onCreateIntervention(
    CreateIntervention event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(const MaintenanceLoading());
    
    // Convertir l'entité en paramètres pour le use case
    final params = CreateInterventionParams(
      title: event.intervention.title,
      description: event.intervention.description,
      urgency: event.intervention.urgency,
      type: event.intervention.type,
      machineId: event.intervention.machineId,
      requesterId: event.intervention.requesterId,
      estimatedDuration: event.intervention.estimatedDuration,
      notes: event.intervention.notes,
      priority: event.intervention.priority,
      responseTime: event.intervention.responseTime,
      isEmergency: event.intervention.isEmergency,
    );
    
    if (createInterventionUseCase == null) {
      emit(const MaintenanceError('Service de création d\'intervention non disponible'));
      return;
    }
    
    final result = await createInterventionUseCase!(params);

    result.fold(
      (failure) => emit(MaintenanceError((failure as dynamic)?.message ?? 'Erreur inconnue')),
      (intervention) => emit(
        const MaintenanceOperationSuccess('Intervention créée avec succès'),
      ),
    );
  }

  Future<void> _onUpdateIntervention(
    UpdateIntervention event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(const MaintenanceLoading());
    
    if (updateInterventionUseCase == null) {
      emit(const MaintenanceError('Service de mise à jour d\'intervention non disponible'));
      return;
    }
    
    final result = await updateInterventionUseCase!.callWithParams(
      event.interventionId,
      event.intervention,
    );

    result.fold(
      (failure) => emit(MaintenanceError((failure as dynamic)?.message ?? 'Erreur inconnue')),
      (intervention) => emit(
        const MaintenanceOperationSuccess('Intervention mise à jour avec succès'),
      ),
    );
  }

  Future<void> _onDeleteIntervention(
    DeleteIntervention event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(const MaintenanceLoading());
    
    if (deleteInterventionUseCase == null) {
      emit(const MaintenanceError('Service de suppression d\'intervention non disponible'));
      return;
    }
    
    final result = await deleteInterventionUseCase!(event.interventionId);

    result.fold(
      (failure) => emit(MaintenanceError((failure as dynamic)?.message ?? 'Erreur inconnue')),
      (_) => emit(
        const MaintenanceOperationSuccess('Intervention supprimée avec succès'),
      ),
    );
  }

  Future<void> _onAssignIntervention(
    AssignIntervention event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(const MaintenanceLoading());
    
    if (assignInterventionUseCase == null) {
      emit(const MaintenanceError('Service d\'assignation d\'intervention non disponible'));
      return;
    }
    
    final result = await assignInterventionUseCase!.callWithParams(
      event.interventionId,
      event.technicianId,
    );

    result.fold(
      (failure) => emit(MaintenanceError((failure as dynamic)?.message ?? 'Erreur inconnue')),
      (_) => emit(
        const MaintenanceOperationSuccess('Intervention assignée avec succès'),
      ),
    );
  }

  Future<void> _onStartIntervention(
    StartIntervention event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(const MaintenanceLoading());
    
    if (startInterventionUseCase == null) {
      emit(const MaintenanceError('Service de démarrage d\'intervention non disponible'));
      return;
    }
    
    final result = await startInterventionUseCase!(event.interventionId);

    result.fold(
      (failure) => emit(MaintenanceError((failure as dynamic)?.message ?? 'Erreur inconnue')),
      (_) => emit(
        const MaintenanceOperationSuccess('Intervention démarrée avec succès'),
      ),
    );
  }

  Future<void> _onCompleteIntervention(
    CompleteIntervention event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(const MaintenanceLoading());
    
    if (completeInterventionUseCase == null) {
      emit(const MaintenanceError('Service de clôture d\'intervention non disponible'));
      return;
    }
    
    final result = await completeInterventionUseCase!.callWithParams(
      event.interventionId,
      event.diagnosis,
      event.solution,
      event.actualDuration.toDouble(),
      event.partsUsed.cast<String>(),
      event.cost,
    );

    result.fold(
      (failure) => emit(MaintenanceError((failure as dynamic)?.message ?? 'Erreur inconnue')),
      (_) => emit(
        const MaintenanceOperationSuccess('Intervention terminée avec succès'),
      ),
    );
  }

  Future<void> _onCancelIntervention(
    CancelIntervention event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(const MaintenanceLoading());
    
    if (cancelInterventionUseCase == null) {
      emit(const MaintenanceError('Service d\'annulation d\'intervention non disponible'));
      return;
    }
    
    final result = await cancelInterventionUseCase!.callWithParams(
      event.interventionId,
      event.reason,
    );

    result.fold(
      (failure) => emit(MaintenanceError((failure as dynamic)?.message ?? 'Erreur inconnue')),
      (_) => emit(
        const MaintenanceOperationSuccess('Intervention annulée avec succès'),
      ),
    );
  }

  Future<void> _onLoadMaintenanceTasks(
    LoadMaintenanceTasks event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(const MaintenanceLoading());
    
    // Pour l'instant, on utilise les même use cases que les schedules
    // Dans une implémentation réelle, il faudrait avoir des use cases spécifiques
    if (getMaintenanceSchedulesUseCase == null) {
      emit(const MaintenanceError('Service de récupération des tâches non disponible'));
      return;
    }
    
    final result = await getMaintenanceSchedulesUseCase!.callWithParams(
      page: event.page,
      limit: event.limit,
      status: event.status,
      search: event.searchQuery,
    );

    result.fold(
      (failure) => emit(MaintenanceError((failure as dynamic)?.message ?? 'Erreur inconnue')),
      (paginatedResponse) => emit(
        MaintenanceTasksLoaded(
          maintenanceTasks: (paginatedResponse as dynamic)?.data?.map<MaintenanceEntity>((schedule) => 
            MaintenanceEntity(
              id: schedule?.id ?? '',
              title: schedule?.title ?? '',
              description: schedule?.description ?? '',
              urgency: schedule?.priority ?? 'medium',
              type: schedule?.type ?? 'maintenance',
              priority: schedule?.priority ?? 'medium',
              status: schedule?.status ?? 'pending',
              scheduledDate: schedule?.scheduledDate,
              estimatedDuration: schedule?.estimatedDuration,
              machineId: schedule?.machineId ?? '',
              requesterId: schedule?.createdBy ?? 'unknown',
              requestDate: schedule?.createdAt ?? DateTime.now(),
              cost: schedule?.estimatedCost?.toDouble() ?? 0.0,
              technicianId: schedule?.assignedTo,
              machineName: schedule?.machineName,
              technicianName: schedule?.technicianName,
              createdAt: schedule?.createdAt ?? DateTime.now(),
              updatedAt: schedule?.updatedAt ?? DateTime.now(),
            )
          )?.toList() ?? <MaintenanceEntity>[],
          currentPage: (paginatedResponse as dynamic)?.currentPage ?? 1,
          totalPages: (paginatedResponse as dynamic)?.totalPages ?? 1,
          hasReachedMax: !((paginatedResponse as dynamic)?.hasMore ?? false),
        ),
      ),
    );
  }

  Future<void> _onLoadMoreMaintenanceTasks(
    LoadMoreMaintenanceTasks event,
    Emitter<MaintenanceState> emit,
  ) async {
    final currentState = state;
    if (currentState is! MaintenanceTasksLoaded || currentState.hasReachedMax) {
      return;
    }
    
    final nextPage = currentState.currentPage + 1;
    if (getMaintenanceSchedulesUseCase == null) {
      emit(const MaintenanceError('Service de pagination des tâches non disponible'));
      return;
    }
    
    final result = await getMaintenanceSchedulesUseCase!.callWithParams(
      page: nextPage,
      limit: 20,
      status: event.status,
      search: event.searchQuery,
    );

    result.fold(
      (failure) => emit(MaintenanceError((failure as dynamic)?.message ?? 'Erreur inconnue')),
      (paginatedResponse) => emit(
        MaintenanceTasksLoaded(
          maintenanceTasks: currentState.maintenanceTasks,  // On garde les tâches existantes et on ajoute les nouvelles
          currentPage: (paginatedResponse as dynamic)?.currentPage ?? nextPage,
          totalPages: (paginatedResponse as dynamic)?.totalPages ?? currentState.totalPages,
          hasReachedMax: !((paginatedResponse as dynamic)?.hasMore ?? false),
        ),
      ),
    );
  }

  void _onResetMaintenanceState(
    ResetMaintenanceState event,
    Emitter<MaintenanceState> emit,
  ) {
    emit(MaintenanceInitial());
  }
}
