// lib/presentation/blocs/machine/machine_bloc.dart

import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:maintenance_pro/domain/entities/machine_entity.dart';
import 'package:maintenance_pro/domain/usecases/machine/get_machines_usecase.dart';
import 'package:maintenance_pro/domain/usecases/machine/get_machine_detail_usecase.dart';
import 'package:maintenance_pro/domain/usecases/machine/update_machine_status_usecase.dart';
import 'package:maintenance_pro/domain/usecases/machine/search_machines_usecase.dart';

part 'machine_event.dart';
part 'machine_state.dart';

class MachineBloc extends Bloc<MachineEvent, MachineState> {
  final GetMachinesUseCase getMachinesUseCase;
  final GetMachineDetailUseCase getMachineDetailUseCase;
  final UpdateMachineStatusUseCase updateMachineStatusUseCase;
  final SearchMachinesUseCase searchMachinesUseCase;

  MachineBloc({
    required this.getMachinesUseCase,
    required this.getMachineDetailUseCase,
    required this.updateMachineStatusUseCase,
    required this.searchMachinesUseCase,
  }) : super(MachineInitial()) {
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
      // Si c'est la première page, afficher l'état de chargement
      if (event.page == 1) {
        emit(MachineLoading());
      }

      final result = await getMachinesUseCase(GetMachinesParams(
        page: event.page,
        limit: event.limit,
        status: event.status,
        search: event.search,
      ));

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
      emit(MachineError('Erreur lors du chargement des machines'));
    }
  }

  Future<void> _onLoadMachineDetail(
    LoadMachineDetail event,
    Emitter<MachineState> emit,
  ) async {
    emit(MachineLoading());
    
    final result = await getMachineDetailUseCase(
      GetMachineDetailParams(machineId: event.machineId),
    );
    
    result.fold(
      (failure) => emit(MachineError(failure.message)),
      (machine) => emit(MachineDetailLoaded(machine)),
    );
  }

  Future<void> _onUpdateMachineStatus(
    UpdateMachineStatus event,
    Emitter<MachineState> emit,
  ) async {
    final result = await updateMachineStatusUseCase(
      UpdateMachineStatusParams(
        machineId: event.machineId,
        status: event.status,
      ),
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
    if (event.query.isEmpty) {
      add(ResetMachineFilters());
      return;
    }

    emit(MachineSearching());
    
    final result = await searchMachinesUseCase(
      SearchMachinesParams(query: event.query),
    );
    
    result.fold(
      (failure) => emit(MachineError(failure.message)),
      (machines) => emit(MachineLoaded(
        machines: machines,
        hasReachedMax: true,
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
    add(LoadMachines(page: 1));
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
      add(LoadMachines(page: 1));
    }
  }
}
