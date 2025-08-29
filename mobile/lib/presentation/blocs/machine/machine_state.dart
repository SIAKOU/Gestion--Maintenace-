// lib/presentation/blocs/machine/machine_state.dart

part of 'machine_bloc.dart';

@immutable
sealed class MachineState extends Equatable {
  const MachineState();

  @override
  List<Object> get props => [];
}

// État initial
class MachineInitial extends MachineState {}

// État de chargement
class MachineLoading extends MachineState {}

// Machines chargées avec succès
class MachineLoaded extends MachineState {
  final List<MachineEntity> machines;
  final bool hasReachedMax;
  final int currentPage;
  final String? currentFilter;
  final String? currentSearch;

  const MachineLoaded({
    required this.machines,
    this.hasReachedMax = false,
    this.currentPage = 1,
    this.currentFilter,
    this.currentSearch,
  });

  MachineLoaded copyWith({
    List<MachineEntity>? machines,
    bool? hasReachedMax,
    int? currentPage,
    String? currentFilter,
    String? currentSearch,
  }) {
    return MachineLoaded(
      machines: machines ?? this.machines,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
      currentFilter: currentFilter ?? this.currentFilter,
      currentSearch: currentSearch ?? this.currentSearch,
    );
  }

  @override
  List<Object> get props => [
        machines,
        hasReachedMax,
        currentPage,
        currentFilter ?? '',
        currentSearch ?? '',
      ];
}

// Détails de la machine chargés
class MachineDetailLoaded extends MachineState {
  final MachineEntity machine;

  const MachineDetailLoaded(this.machine);

  @override
  List<Object> get props => [machine];
}

// Statut de la machine mis à jour
class MachineStatusUpdated extends MachineState {
  final MachineEntity machine;

  const MachineStatusUpdated(this.machine);

  @override
  List<Object> get props => [machine];
}

// État d'erreur
class MachineError extends MachineState {
  final String message;

  const MachineError(this.message);

  @override
  List<Object> get props => [message];
}

// État de recherche
class MachineSearching extends MachineState {}

// État de filtrage
class MachineFiltering extends MachineState {}
