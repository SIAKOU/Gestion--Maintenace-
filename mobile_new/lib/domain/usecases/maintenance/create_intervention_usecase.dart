import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/usecases/usecase.dart';
import 'package:maintenance_pro/domain/entities/intervention_entity.dart';
import 'package:maintenance_pro/domain/repositories/maintenance_repository.dart';

class CreateInterventionParams {
  final String title;
  final String description;
  final String urgency;
  final String type;
  final String machineId;
  final String requesterId;
  final int? estimatedDuration;
  final String? notes;
  final String? priority;
  final int? responseTime;
  final bool isEmergency;

  const CreateInterventionParams({
    required this.title,
    required this.description,
    required this.urgency,
    required this.type,
    required this.machineId,
    required this.requesterId,
    this.estimatedDuration,
    this.notes,
    this.priority,
    this.responseTime,
    this.isEmergency = false,
  });
}

class CreateInterventionUseCase 
    implements UseCase<InterventionEntity, CreateInterventionParams> {
  final MaintenanceRepository repository;

  CreateInterventionUseCase(this.repository);

  @override
  Future<Either<Failure, InterventionEntity>> call(CreateInterventionParams params) async {
    final result = await repository.createMaintenance(
      title: params.title,
      description: params.description,
      urgency: params.urgency,
      type: params.type,
      machineId: params.machineId,
      requesterId: params.requesterId,
      estimatedDuration: params.estimatedDuration,
      notes: params.notes,
    );

    return result.map((maintenance) => 
        InterventionEntity.fromMaintenanceEntity(
          maintenance,
          priority: params.priority ?? 'medium',
          responseTime: params.responseTime,
          isEmergency: params.isEmergency,
        ),
    );
  }
}
