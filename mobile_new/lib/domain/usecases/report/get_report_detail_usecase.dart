import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/domain/entities/report_entity.dart';
import 'package:maintenance_pro/domain/repositories/report_repository.dart';

/// Use case pour récupérer les détails d'un rapport
class GetReportDetailUseCase {
  final ReportRepository repository;

  GetReportDetailUseCase({required this.repository});

  /// Récupère un rapport par son ID avec tous ses détails
  Future<Either<Failure, ReportEntity>> call(String reportId) async {
    // Validation de l'ID
    if (reportId.isEmpty) {
      return const Left(ValidationFailure('L\'ID du rapport ne peut pas être vide'));
    }

    try {
      return await repository.getReportById(reportId);
    } catch (e, stackTrace) {
      return Left(UnknownFailure('Erreur lors de la récupération du rapport: ${e.toString()}', stackTrace));
    }
  }
}
