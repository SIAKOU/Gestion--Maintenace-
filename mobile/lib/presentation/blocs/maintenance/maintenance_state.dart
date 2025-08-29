part of 'maintenance_bloc.dart';

@immutable
abstract class MaintenanceState extends Equatable {
  const MaintenanceState();

  @override
  List<Object> get props => [];
}

class MaintenanceInitial extends MaintenanceState {}

class MaintenanceLoading extends MaintenanceState {}

class MaintenanceSchedulesLoaded extends MaintenanceState {
  final List<MaintenanceScheduleEntity> schedules;
  final int currentPage;
  final int totalPages;
  final bool hasMore;

  const MaintenanceSchedulesLoaded({
    required this.schedules,
    required this.currentPage,
    required this.totalPages,
    required this.hasMore,
  });

  @override
  List<Object> get props => [schedules, currentPage, totalPages, hasMore];
}

class MaintenanceScheduleDetailLoaded extends MaintenanceState {
  final MaintenanceScheduleEntity schedule;

  const MaintenanceScheduleDetailLoaded(this.schedule);

  @override
  List<Object> get props => [schedule];
}

class InterventionsLoaded extends MaintenanceState {
  final List<InterventionEntity> interventions;
  final int currentPage;
  final int totalPages;
  final bool hasMore;

  const InterventionsLoaded({
    required this.interventions,
    required this.currentPage,
    required this.totalPages,
    required this.hasMore,
  });

  @override
  List<Object> get props => [interventions, currentPage, totalPages, hasMore];
}

class InterventionDetailLoaded extends MaintenanceState {
  final InterventionEntity intervention;

  const InterventionDetailLoaded(this.intervention);

  @override
  List<Object> get props => [intervention];
}

class MaintenanceOperationSuccess extends MaintenanceState {
  final String message;

  const MaintenanceOperationSuccess(this.message);

  @override
  List<Object> get props => [message];
}

class MaintenanceError extends MaintenanceState {
  final String message;

  const MaintenanceError(this.message);

  @override
  List<Object> get props => [message];
}
