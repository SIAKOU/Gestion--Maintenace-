import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:maintenance_pro/domain/entities/maintenance_entity.dart';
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
  final GetMaintenanceSchedulesUseCase getMaintenanceSchedulesUseCase;
  final GetMaintenanceScheduleDetailUseCase getMaintenanceScheduleDetailUseCase;
  final CreateMaintenanceScheduleUseCase createMaintenanceScheduleUseCase;
  final UpdateMaintenanceScheduleUseCase updateMaintenanceScheduleUseCase;
  final DeleteMaintenanceScheduleUseCase deleteMaintenanceScheduleUseCase;
  final StartMaintenanceUseCase startMaintenanceUseCase;
  final CompleteMaintenanceUseCase completeMaintenanceUseCase;
  final CancelMaintenanceUseCase cancelMaintenanceUseCase;
  final GetInterventionsUseCase getInterventionsUseCase;
  final GetInterventionDetailUseCase getInterventionDetailUseCase;
  final CreateInterventionUseCase createInterventionUseCase;
  final UpdateInterventionUseCase updateInterventionUseCase;
  final DeleteInterventionUseCase deleteInterventionUseCase;
  final AssignInterventionUseCase assignInterventionUseCase;
  final StartInterventionUseCase startInterventionUseCase;
  final CompleteInterventionUseCase completeInterventionUseCase;
  final CancelInterventionUseCase cancelInterventionUseCase;

  MaintenanceBloc({
    required this.getMaintenanceSchedulesUseCase,
    required this.getMaintenanceScheduleDetailUseCase,
    required this.createMaintenanceScheduleUseCase,
    required this.updateMaintenanceScheduleUseCase,
    required this.deleteMaintenanceScheduleUseCase,
    required this.startMaintenanceUseCase,
    required this.completeMaintenanceUseCase,
    required this.cancelMaintenanceUseCase,
    required this.getInterventionsUseCase,
    required this.getInterventionDetailUseCase,
    required this.createInterventionUseCase,
    required this.updateInterventionUseCase,
    required this.deleteInterventionUseCase,
    required this.assignInterventionUseCase,
    required this.startInterventionUseCase,
    required this.completeInterventionUseCase,
    required this.cancelInterventionUseCase,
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
    on<ResetMaintenanceState>(_onResetMaintenanceState);
  }

  Future<void> _onLoadMaintenanceSchedules(
    LoadMaintenanceSchedules event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(MaintenanceLoading());
    
    final result = await getMaintenanceSchedulesUseCase(
      page: event.page,
      limit: event.limit,
      status: event.status,
      maintenanceType: event.maintenanceType,
      search: event.search,
    );

    result.fold(
      (failure) => emit(MaintenanceError(failure.message)),
      (paginatedResponse) => emit(
        MaintenanceSchedulesLoaded(
          schedules: paginatedResponse.data,
          currentPage: paginatedResponse.currentPage,
          totalPages: paginatedResponse.totalPages,
          hasMore: paginatedResponse.hasMore,
        ),
      ),
    );
  }

  Future<void> _onLoadMaintenanceScheduleDetail(
    LoadMaintenanceScheduleDetail event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(MaintenanceLoading());
    
    final result = await getMaintenanceScheduleDetailUseCase(event.scheduleId);

    result.fold(
      (failure) => emit(MaintenanceError(failure.message)),
      (schedule) => emit(MaintenanceScheduleDetailLoaded(schedule)),
    );
  }

  Future<void> _onCreateMaintenanceSchedule(
    CreateMaintenanceSchedule event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(MaintenanceLoading());
    
    final result = await createMaintenanceScheduleUseCase(event.schedule);

    result.fold(
      (failure) => emit(MaintenanceError(failure.message)),
      (schedule) => emit(
        MaintenanceOperationSuccess('Maintenance planifiée créée avec succès'),
      ),
    );
  }

  Future<void> _onUpdateMaintenanceSchedule(
    UpdateMaintenanceSchedule event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(MaintenanceLoading());
    
    final result = await updateMaintenanceScheduleUseCase(
      event.scheduleId,
      event.schedule,
    );

    result.fold(
      (failure) => emit(MaintenanceError(failure.message)),
      (schedule) => emit(
        MaintenanceOperationSuccess('Maintenance planifiée mise à jour avec succès'),
      ),
    );
  }

  Future<void> _onDeleteMaintenanceSchedule(
    DeleteMaintenanceSchedule event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(MaintenanceLoading());
    
    final result = await deleteMaintenanceScheduleUseCase(event.scheduleId);

    result.fold(
      (failure) => emit(MaintenanceError(failure.message)),
      (_) => emit(
        MaintenanceOperationSuccess('Maintenance planifiée supprimée avec succès'),
      ),
    );
  }

  Future<void> _onStartMaintenance(
    StartMaintenance event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(MaintenanceLoading());
    
    final result = await startMaintenanceUseCase(event.scheduleId);

    result.fold(
      (failure) => emit(MaintenanceError(failure.message)),
      (_) => emit(
        MaintenanceOperationSuccess('Maintenance démarrée avec succès'),
      ),
    );
  }

  Future<void> _onCompleteMaintenance(
    CompleteMaintenance event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(MaintenanceLoading());
    
    final result = await completeMaintenanceUseCase(
      event.scheduleId,
      event.completionNotes,
      event.actualCost,
      event.partsUsed,
    );

    result.fold(
      (failure) => emit(MaintenanceError(failure.message)),
      (_) => emit(
        MaintenanceOperationSuccess('Maintenance terminée avec succès'),
      ),
    );
  }

  Future<void> _onCancelMaintenance(
    CancelMaintenance event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(MaintenanceLoading());
    
    final result = await cancelMaintenanceUseCase(
      event.scheduleId,
      event.reason,
    );

    result.fold(
      (failure) => emit(MaintenanceError(failure.message)),
      (_) => emit(
        MaintenanceOperationSuccess('Maintenance annulée avec succès'),
      ),
    );
  }

  Future<void> _onLoadInterventions(
    LoadInterventions event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(MaintenanceLoading());
    
    final result = await getInterventionsUseCase(
      page: event.page,
      limit: event.limit,
      status: event.status,
      type: event.type,
      urgency: event.urgency,
      search: event.search,
    );

    result.fold(
      (failure) => emit(MaintenanceError(failure.message)),
      (paginatedResponse) => emit(
        InterventionsLoaded(
          interventions: paginatedResponse.data,
          currentPage: paginatedResponse.currentPage,
          totalPages: paginatedResponse.totalPages,
          hasMore: paginatedResponse.hasMore,
        ),
      ),
    );
  }

  Future<void> _onLoadInterventionDetail(
    LoadInterventionDetail event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(MaintenanceLoading());
    
    final result = await getInterventionDetailUseCase(event.interventionId);

    result.fold(
      (failure) => emit(MaintenanceError(failure.message)),
      (intervention) => emit(InterventionDetailLoaded(intervention)),
    );
  }

  Future<void> _onCreateIntervention(
    CreateIntervention event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(MaintenanceLoading());
    
    final result = await createInterventionUseCase(event.intervention);

    result.fold(
      (failure) => emit(MaintenanceError(failure.message)),
      (intervention) => emit(
        MaintenanceOperationSuccess('Intervention créée avec succès'),
      ),
    );
  }

  Future<void> _onUpdateIntervention(
    UpdateIntervention event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(MaintenanceLoading());
    
    final result = await updateInterventionUseCase(
      event.interventionId,
      event.intervention,
    );

    result.fold(
      (failure) => emit(MaintenanceError(failure.message)),
      (intervention) => emit(
        MaintenanceOperationSuccess('Intervention mise à jour avec succès'),
      ),
    );
  }

  Future<void> _onDeleteIntervention(
    DeleteIntervention event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(MaintenanceLoading());
    
    final result = await deleteInterventionUseCase(event.interventionId);

    result.fold(
      (failure) => emit(MaintenanceError(failure.message)),
      (_) => emit(
        MaintenanceOperationSuccess('Intervention supprimée avec succès'),
      ),
    );
  }

  Future<void> _onAssignIntervention(
    AssignIntervention event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(MaintenanceLoading());
    
    final result = await assignInterventionUseCase(
      event.interventionId,
      event.technicianId,
    );

    result.fold(
      (failure) => emit(MaintenanceError(failure.message)),
      (_) => emit(
        MaintenanceOperationSuccess('Intervention assignée avec succès'),
      ),
    );
  }

  Future<void> _onStartIntervention(
    StartIntervention event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(MaintenanceLoading());
    
    final result = await startInterventionUseCase(event.interventionId);

    result.fold(
      (failure) => emit(MaintenanceError(failure.message)),
      (_) => emit(
        MaintenanceOperationSuccess('Intervention démarrée avec succès'),
      ),
    );
  }

  Future<void> _onCompleteIntervention(
    CompleteIntervention event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(MaintenanceLoading());
    
    final result = await completeInterventionUseCase(
      event.interventionId,
      event.diagnosis,
      event.solution,
      event.actualDuration,
      event.partsUsed,
      event.cost,
    );

    result.fold(
      (failure) => emit(MaintenanceError(failure.message)),
      (_) => emit(
        MaintenanceOperationSuccess('Intervention terminée avec succès'),
      ),
    );
  }

  Future<void> _onCancelIntervention(
    CancelIntervention event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(MaintenanceLoading());
    
    final result = await cancelInterventionUseCase(
      event.interventionId,
      event.reason,
    );

    result.fold(
      (failure) => emit(MaintenanceError(failure.message)),
      (_) => emit(
        MaintenanceOperationSuccess('Intervention annulée avec succès'),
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
