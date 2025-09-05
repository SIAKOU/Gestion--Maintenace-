// Stubs temporaires pour les use cases de maintenance
// À implémenter selon les besoins métier

import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/domain/repositories/maintenance_repository.dart';

// Stubs pour les schedules de maintenance
class GetMaintenanceSchedulesUseCase {
  final MaintenanceRepository repository;
  GetMaintenanceSchedulesUseCase({required this.repository});
  Future<Either<Failure, List<dynamic>>> call() async {
    return const Left(UnknownFailure('Not implemented yet'));
  }
}

class GetMaintenanceScheduleDetailUseCase {
  final MaintenanceRepository repository;
  GetMaintenanceScheduleDetailUseCase({required this.repository});
  Future<Either<Failure, dynamic>> call(String id) async {
    return const Left(UnknownFailure('Not implemented yet'));
  }
}

class CreateMaintenanceScheduleUseCase {
  final MaintenanceRepository repository;
  CreateMaintenanceScheduleUseCase({required this.repository});
  Future<Either<Failure, dynamic>> call(dynamic data) async {
    return const Left(UnknownFailure('Not implemented yet'));
  }
}

class UpdateMaintenanceScheduleUseCase {
  final MaintenanceRepository repository;
  UpdateMaintenanceScheduleUseCase({required this.repository});
  Future<Either<Failure, dynamic>> call(String id, dynamic data) async {
    return const Left(UnknownFailure('Not implemented yet'));
  }
}

class DeleteMaintenanceScheduleUseCase {
  final MaintenanceRepository repository;
  DeleteMaintenanceScheduleUseCase({required this.repository});
  Future<Either<Failure, void>> call(String id) async {
    return const Left(UnknownFailure('Not implemented yet'));
  }
}

// Stubs pour les actions de maintenance
class StartMaintenanceUseCase {
  final MaintenanceRepository repository;
  StartMaintenanceUseCase({required this.repository});
  Future<Either<Failure, void>> call(String id) async {
    return const Left(UnknownFailure('Not implemented yet'));
  }
}

class CompleteMaintenanceUseCase {
  final MaintenanceRepository repository;
  CompleteMaintenanceUseCase({required this.repository});
  Future<Either<Failure, void>> call(String id) async {
    return const Left(UnknownFailure('Not implemented yet'));
  }
}

class CancelMaintenanceUseCase {
  final MaintenanceRepository repository;
  CancelMaintenanceUseCase({required this.repository});
  Future<Either<Failure, void>> call(String id) async {
    return const Left(UnknownFailure('Not implemented yet'));
  }
}

// Stubs pour les interventions
class GetInterventionsUseCase {
  final MaintenanceRepository repository;
  GetInterventionsUseCase({required this.repository});
  Future<Either<Failure, List<dynamic>>> call() async {
    return const Left(UnknownFailure('Not implemented yet'));
  }
}

class GetInterventionDetailUseCase {
  final MaintenanceRepository repository;
  GetInterventionDetailUseCase({required this.repository});
  Future<Either<Failure, dynamic>> call(String id) async {
    return const Left(UnknownFailure('Not implemented yet'));
  }
}

class CreateInterventionUseCase {
  final MaintenanceRepository repository;
  CreateInterventionUseCase({required this.repository});
  Future<Either<Failure, dynamic>> call(dynamic data) async {
    return const Left(UnknownFailure('Not implemented yet'));
  }
}

class UpdateInterventionUseCase {
  final MaintenanceRepository repository;
  UpdateInterventionUseCase({required this.repository});
  Future<Either<Failure, dynamic>> call(String id, dynamic data) async {
    return const Left(UnknownFailure('Not implemented yet'));
  }
}

class DeleteInterventionUseCase {
  final MaintenanceRepository repository;
  DeleteInterventionUseCase({required this.repository});
  Future<Either<Failure, void>> call(String id) async {
    return const Left(UnknownFailure('Not implemented yet'));
  }
}

class AssignInterventionUseCase {
  final MaintenanceRepository repository;
  AssignInterventionUseCase({required this.repository});
  Future<Either<Failure, void>> call(String id, String technicianId) async {
    return const Left(UnknownFailure('Not implemented yet'));
  }
}

class StartInterventionUseCase {
  final MaintenanceRepository repository;
  StartInterventionUseCase({required this.repository});
  Future<Either<Failure, void>> call(String id) async {
    return const Left(UnknownFailure('Not implemented yet'));
  }
}

class CompleteInterventionUseCase {
  final MaintenanceRepository repository;
  CompleteInterventionUseCase({required this.repository});
  Future<Either<Failure, void>> call(String id) async {
    return const Left(UnknownFailure('Not implemented yet'));
  }
}

class CancelInterventionUseCase {
  final MaintenanceRepository repository;
  CancelInterventionUseCase({required this.repository});
  Future<Either<Failure, void>> call(String id) async {
    return const Left(UnknownFailure('Not implemented yet'));
  }
}
