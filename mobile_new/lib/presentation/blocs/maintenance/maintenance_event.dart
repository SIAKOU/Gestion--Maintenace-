part of 'maintenance_bloc.dart';

@immutable
abstract class MaintenanceEvent extends Equatable {
  const MaintenanceEvent();

  @override
  List<Object> get props => [];
}

// Événements pour la maintenance planifiée
class LoadMaintenanceSchedules extends MaintenanceEvent {
  final int page;
  final int limit;
  final String? status;
  final String? maintenanceType;
  final String? search;

  const LoadMaintenanceSchedules({
    this.page = 1,
    this.limit = 20,
    this.status,
    this.maintenanceType,
    this.search,
  });

  @override
  List<Object> get props => [page, limit];
}

class LoadMaintenanceScheduleDetail extends MaintenanceEvent {
  final String scheduleId;

  const LoadMaintenanceScheduleDetail(this.scheduleId);

  @override
  List<Object> get props => [scheduleId];
}

class CreateMaintenanceSchedule extends MaintenanceEvent {
  final MaintenanceScheduleEntity schedule;

  const CreateMaintenanceSchedule(this.schedule);

  @override
  List<Object> get props => [schedule];
}

class UpdateMaintenanceSchedule extends MaintenanceEvent {
  final String scheduleId;
  final MaintenanceScheduleEntity schedule;

  const UpdateMaintenanceSchedule(this.scheduleId, this.schedule);

  @override
  List<Object> get props => [scheduleId, schedule];
}

class DeleteMaintenanceSchedule extends MaintenanceEvent {
  final String scheduleId;

  const DeleteMaintenanceSchedule(this.scheduleId);

  @override
  List<Object> get props => [scheduleId];
}

class StartMaintenance extends MaintenanceEvent {
  final String scheduleId;

  const StartMaintenance(this.scheduleId);

  @override
  List<Object> get props => [scheduleId];
}

class CompleteMaintenance extends MaintenanceEvent {
  final String scheduleId;
  final String completionNotes;
  final double actualCost;
  final List<Map<String, dynamic>> partsUsed;

  const CompleteMaintenance(
    this.scheduleId,
    this.completionNotes,
    this.actualCost,
    this.partsUsed,
  );

  @override
  List<Object> get props => [scheduleId, completionNotes, actualCost, partsUsed];
}

class CancelMaintenance extends MaintenanceEvent {
  final String scheduleId;
  final String reason;

  const CancelMaintenance(this.scheduleId, this.reason);

  @override
  List<Object> get props => [scheduleId, reason];
}

// Événements pour les interventions
class LoadInterventions extends MaintenanceEvent {
  final int page;
  final int limit;
  final String? status;
  final String? type;
  final String? urgency;
  final String? search;

  const LoadInterventions({
    this.page = 1,
    this.limit = 20,
    this.status,
    this.type,
    this.urgency,
    this.search,
  });

  @override
  List<Object> get props => [page, limit];
}

class LoadInterventionDetail extends MaintenanceEvent {
  final String interventionId;

  const LoadInterventionDetail(this.interventionId);

  @override
  List<Object> get props => [interventionId];
}

class CreateIntervention extends MaintenanceEvent {
  final InterventionEntity intervention;

  const CreateIntervention(this.intervention);

  @override
  List<Object> get props => [intervention];
}

class UpdateIntervention extends MaintenanceEvent {
  final String interventionId;
  final InterventionEntity intervention;

  const UpdateIntervention(this.interventionId, this.intervention);

  @override
  List<Object> get props => [interventionId, intervention];
}

class DeleteIntervention extends MaintenanceEvent {
  final String interventionId;

  const DeleteIntervention(this.interventionId);

  @override
  List<Object> get props => [interventionId];
}

class AssignIntervention extends MaintenanceEvent {
  final String interventionId;
  final String technicianId;

  const AssignIntervention(this.interventionId, this.technicianId);

  @override
  List<Object> get props => [interventionId, technicianId];
}

class StartIntervention extends MaintenanceEvent {
  final String interventionId;

  const StartIntervention(this.interventionId);

  @override
  List<Object> get props => [interventionId];
}

class CompleteIntervention extends MaintenanceEvent {
  final String interventionId;
  final String diagnosis;
  final String solution;
  final int actualDuration;
  final List<Map<String, dynamic>> partsUsed;
  final double cost;

  const CompleteIntervention(
    this.interventionId,
    this.diagnosis,
    this.solution,
    this.actualDuration,
    this.partsUsed,
    this.cost,
  );

  @override
  List<Object> get props => [
        interventionId,
        diagnosis,
        solution,
        actualDuration,
        partsUsed,
        cost,
      ];
}

class CancelIntervention extends MaintenanceEvent {
  final String interventionId;
  final String reason;

  const CancelIntervention(this.interventionId, this.reason);

  @override
  List<Object> get props => [interventionId, reason];
}

// Événements pour la gestion générale des maintenances
class LoadMaintenanceTasks extends MaintenanceEvent {
  final String? status;
  final String? machineId;
  final String? searchQuery;
  final int page;
  final int limit;

  const LoadMaintenanceTasks({
    this.status,
    this.machineId,
    this.searchQuery,
    this.page = 1,
    this.limit = 20,
  });

  @override
  List<Object> get props => [
    status ?? '',
    machineId ?? '',
    searchQuery ?? '',
    page,
    limit,
  ];
}

class LoadMoreMaintenanceTasks extends MaintenanceEvent {
  final String? status;
  final String? machineId;
  final String? searchQuery;

  const LoadMoreMaintenanceTasks({
    this.status,
    this.machineId,
    this.searchQuery,
  });

  @override
  List<Object> get props => [
    status ?? '',
    machineId ?? '',
    searchQuery ?? '',
  ];
}

// Événement de réinitialisation
class ResetMaintenanceState extends MaintenanceEvent {}
