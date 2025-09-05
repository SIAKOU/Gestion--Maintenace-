import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/models/paginated_response.dart';
import 'package:maintenance_pro/domain/entities/report_entity.dart';
import 'package:maintenance_pro/domain/repositories/report_repository.dart';

class GetReportsUseCase {
  final ReportRepository repository;

  GetReportsUseCase({required this.repository});

  Future<Either<Failure, PaginatedResponse<ReportEntity>>> call({
    int page = 1,
    int limit = 20,
    String? status,
    String? workType,
    String? priority,
    String? search,
    DateTime? startDate,
    DateTime? endDate,
    String? technicianId,
    String? machineId,
  }) async {
    // Validation des paramètres
    if (page < 1) {
      return const Left(ValidationFailure('Le numéro de page doit être supérieur à 0'));
    }

    if (limit < 1 || limit > 100) {
      return const Left(ValidationFailure('La limite doit être entre 1 et 100'));
    }

    // Validation des dates
    if (startDate != null && endDate != null && startDate.isAfter(endDate)) {
      return const Left(ValidationFailure('La date de début doit être avant la date de fin'));
    }

    // Combiner priority dans search si nécessaire
    String? combinedSearch = search;
    if (priority != null) {
      combinedSearch = search != null ? '$search priority:$priority' : 'priority:$priority';
    }

    final result = await repository.getReports(
      page: page,
      limit: limit,
      status: status,
      workType: workType,
      search: combinedSearch,
      startDate: startDate,
      endDate: endDate,
      technicianId: technicianId,
      machineId: machineId,
    );

    // Convertir List<ReportEntity> en PaginatedResponse<ReportEntity>
    return result.map((reports) {
      final totalItems = reports.length;
      final totalPages = (totalItems / limit).ceil();
      return PaginatedResponse<ReportEntity>(
        data: reports,
        currentPage: page,
        totalPages: totalPages,
        totalItems: totalItems,
        itemsPerPage: limit,
      );
    });
  }
}
