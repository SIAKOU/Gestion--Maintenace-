import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/domain/entities/report_entity.dart';
import 'package:maintenance_pro/domain/repositories/report_repository.dart';

class GetReportsUseCase {
  final ReportRepository repository;

  GetReportsUseCase({required this.repository});

  Future<Either<Failure, List<ReportEntity>>> call({
    int page = 1,
    int limit = 20,
    String? status,
    String? workType,
    String? priority,
    DateTime? startDate,
    DateTime? endDate,
    String? technicianId,
    String? machineId,
  }) async {
    // Validation des paramètres
    if (page < 1) {
      return Left(ValidationFailure('Le numéro de page doit être supérieur à 0'));
    }

    if (limit < 1 || limit > 100) {
      return Left(ValidationFailure('La limite doit être entre 1 et 100'));
    }

    // Validation des dates
    if (startDate != null && endDate != null && startDate.isAfter(endDate)) {
      return Left(ValidationFailure('La date de début doit être avant la date de fin'));
    }

    return await repository.getReports(
      page: page,
      limit: limit,
      status: status,
      workType: workType,
      priority: priority,
      startDate: startDate,
      endDate: endDate,
      technicianId: technicianId,
      machineId: machineId,
    );
  }
}
