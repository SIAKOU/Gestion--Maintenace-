// lib/presentation/blocs/machine/machine_bloc.dart

import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:maintenance_pro/domain/entities/machine_entity.dart';
import 'package:maintenance_pro/domain/usecases/machine/get_machines_usecase.dart';
import 'package:maintenance_pro/domain/usecases/machine/get_machine_detail_usecase.dart';
import 'package:maintenance_pro/domain/usecases/machine/update_machine_status_usecase.dart';
import 'package:maintenance_pro/domain/usecases/machine/search_machines_usecase.dart';

part 'machine_event.dart';
part 'machine_state.dart';

class MachineBloc extends Bloc<MachineEvent, MachineState> {
  final GetMachinesUseCase? getMachinesUseCase;
  final GetMachineDetailUseCase? getMachineDetailUseCase;
  final UpdateMachineStatusUseCase? updateMachineStatusUseCase;
  final SearchMachinesUseCase? searchMachinesUseCase;

  MachineBloc({
    this.getMachinesUseCase,
    this.getMachineDetailUseCase,
    this.updateMachineStatusUseCase,
    this.searchMachinesUseCase,
  }) : super(MachineInitial()) {
    on<LoadMachines>(_onLoadMachines);
    on<LoadMachineDetail>(_onLoadMachineDetail);
    on<UpdateMachineStatus>(_onUpdateMachineStatus);
    on<SearchMachines>(_onSearchMachines);
    on<FilterMachinesByStatus>(_onFilterMachinesByStatus);
    on<ResetMachineFilters>(_onResetMachineFilters);
    on<RefreshMachines>(_onRefreshMachines);
  }

  // Constructeur par défaut pour les tests ou initialisation simple
  MachineBloc.initial() : 
    getMachinesUseCase = null,
    getMachineDetailUseCase = null,
    updateMachineStatusUseCase = null,
    searchMachinesUseCase = null,
    super(MachineInitial()) {
    on<LoadMachines>(_onLoadMachines);
    on<LoadMachineDetail>(_onLoadMachineDetail);
    on<UpdateMachineStatus>(_onUpdateMachineStatus);
    on<SearchMachines>(_onSearchMachines);
    on<FilterMachinesByStatus>(_onFilterMachinesByStatus);
    on<ResetMachineFilters>(_onResetMachineFilters);
    on<RefreshMachines>(_onRefreshMachines);
  }

  Future<void> _onLoadMachines(
    LoadMachines event,
    Emitter<MachineState> emit,
  ) async {
    try {
      // Vérifier si le use case est disponible
      if (getMachinesUseCase == null) {
        emit(const MachineError('Service de machines non disponible'));
        return;
      }
      
      // Si c'est la première page, afficher l'état de chargement
      if (event.page == 1) {
        emit(const MachineLoading());
      }

      final result = await getMachinesUseCase!(
        page: event.page,
        limit: event.limit,
        status: event.status,
        search: event.search,
      );

      result.fold(
        (failure) => emit(MachineError(failure.message)),
        (machines) {
          if (state is MachineLoaded) {
            final currentState = state as MachineLoaded;
            if (event.page == 1) {
              // Nouvelle recherche/filtre - remplacer la liste
              emit(MachineLoaded(
                machines: machines,
                hasReachedMax: machines.length < event.limit,
                currentPage: event.page,
                currentFilter: event.status,
                currentSearch: event.search,
              ));
            } else {
              // Chargement de plus de données - ajouter à la liste existante
              final allMachines = [...currentState.machines, ...machines];
              emit(currentState.copyWith(
                machines: allMachines,
                hasReachedMax: machines.length < event.limit,
                currentPage: event.page,
              ));
            }
          } else {
            // Premier chargement
            emit(MachineLoaded(
              machines: machines,
              hasReachedMax: machines.length < event.limit,
              currentPage: event.page,
              currentFilter: event.status,
              currentSearch: event.search,
            ));
          }
        },
      );
    } catch (e) {
        emit(const MachineError('Erreur lors du chargement des machines'));
    }
  }

  Future<void> _onLoadMachineDetail(
    LoadMachineDetail event,
    Emitter<MachineState> emit,
  ) async {
    if (getMachineDetailUseCase == null) {
      emit(const MachineError('Service de détails des machines non disponible'));
      return;
    }
    
    emit(const MachineLoading());
    
    final result = await getMachineDetailUseCase!(event.machineId);
    
    result.fold(
      (failure) => emit(MachineError(failure.message)),
      (machine) => emit(MachineDetailLoaded(machine)),
    );
  }

  Future<void> _onUpdateMachineStatus(
    UpdateMachineStatus event,
    Emitter<MachineState> emit,
  ) async {
    if (updateMachineStatusUseCase == null) {
      emit(const MachineError('Service de mise à jour du statut des machines non disponible'));
      return;
    }
    
    final result = await updateMachineStatusUseCase!(
      event.machineId,
      event.status,
    );
    
    result.fold(
      (failure) => emit(MachineError(failure.message)),
      (machine) => emit(MachineStatusUpdated(machine)),
    );
  }

  Future<void> _onSearchMachines(
    SearchMachines event,
    Emitter<MachineState> emit,
  ) async {
    if (searchMachinesUseCase == null) {
      emit(const MachineError('Service de recherche des machines non disponible'));
      return;
    }
    
    if (event.query.isEmpty) {
      add(ResetMachineFilters());
      return;
    }

    emit(MachineSearching());
    
    final result = await searchMachinesUseCase!(
      query: event.query,
    );
    
    result.fold(
      (failure) => emit(MachineError(failure.message)),
      (paginatedMachines) => emit(MachineLoaded(
        machines: paginatedMachines.data,
        hasReachedMax: paginatedMachines.currentPage >= paginatedMachines.totalPages,
        currentSearch: event.query,
      )),
    );
  }

  Future<void> _onFilterMachinesByStatus(
    FilterMachinesByStatus event,
    Emitter<MachineState> emit,
  ) async {
    emit(MachineFiltering());
    add(LoadMachines(status: event.status, page: 1));
  }

  Future<void> _onResetMachineFilters(
    ResetMachineFilters event,
    Emitter<MachineState> emit,
  ) async {
      add(const LoadMachines(page: 1));
  }

  Future<void> _onRefreshMachines(
    RefreshMachines event,
    Emitter<MachineState> emit,
  ) async {
    if (state is MachineLoaded) {
      final currentState = state as MachineLoaded;
      add(LoadMachines(
        page: 1,
        limit: currentState.machines.length,
        status: currentState.currentFilter,
        search: currentState.currentSearch,
      ));
    } else {
      add(const LoadMachines(page: 1));
    }
  }
}
