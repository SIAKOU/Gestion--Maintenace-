// lib/presentation/blocs/machine/machine_event.dart

part of 'machine_bloc.dart';

@immutable
sealed class MachineEvent extends Equatable {
  const MachineEvent();

  @override
  List<Object> get props => [];
}

// Charger toutes les machines
class LoadMachines extends MachineEvent {
  final int page;
  final int limit;
  final String? status;
  final String? search;

  const LoadMachines({
    this.page = 1,
    this.limit = 20,
    this.status,
    this.search,
  });

  @override
  List<Object> get props => [page, limit];
}

// Charger les détails d'une machine spécifique
class LoadMachineDetail extends MachineEvent {
  final String machineId;

  const LoadMachineDetail(this.machineId);

  @override
  List<Object> get props => [machineId];
}

// Mettre à jour le statut d'une machine
class UpdateMachineStatus extends MachineEvent {
  final String machineId;
  final String status;

  const UpdateMachineStatus(this.machineId, this.status);

  @override
  List<Object> get props => [machineId, status];
}

// Rechercher des machines
class SearchMachines extends MachineEvent {
  final String query;

  const SearchMachines(this.query);

  @override
  List<Object> get props => [query];
}

// Filtrer les machines par statut
class FilterMachinesByStatus extends MachineEvent {
  final String status;

  const FilterMachinesByStatus(this.status);

  @override
  List<Object> get props => [status];
}

// Réinitialiser les filtres
class ResetMachineFilters extends MachineEvent {}

// Rafraîchir la liste des machines
class RefreshMachines extends MachineEvent {}
