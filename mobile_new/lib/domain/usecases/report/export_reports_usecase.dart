import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/domain/repositories/report_repository.dart';

/// Use case pour exporter des rapports vers différents formats
class ExportReportsUseCase {
  final ReportRepository repository;

  ExportReportsUseCase({required this.repository});

  /// Exporte des rapports vers un fichier (PDF ou Excel)
  Future<Either<Failure, String>> call(
    DateTime startDate,
    DateTime endDate,
    String format, // 'pdf' ou 'excel'
  ) async {
    // Validation des dates
    if (startDate.isAfter(endDate)) {
      return const Left(ValidationFailure('La date de début doit être antérieure à la date de fin'));
    }

    // Validation de la période (ne pas permettre des périodes trop longues)
    final difference = endDate.difference(startDate).inDays;
    if (difference > 365) {
      return const Left(ValidationFailure('La période d\'exportation ne peut pas dépasser 365 jours'));
    }

    // Validation du format
    final validFormats = ['pdf', 'excel'];
    if (!validFormats.contains(format.toLowerCase())) {
      return Left(ValidationFailure('Format d\'export invalide. Formats acceptés: ${validFormats.join(', ')}'));
    }

    // Validation que la date de fin n'est pas dans le futur
    final now = DateTime.now();
    if (endDate.isAfter(now)) {
      return const Left(ValidationFailure('La date de fin ne peut pas être dans le futur'));
    }

    try {
      // Procéder à l'exportation
      return await repository.exportReports(
        format: format.toLowerCase(),
        startDate: startDate,
        endDate: endDate,
      );
    } catch (e, stackTrace) {
      return Left(UnknownFailure('Erreur lors de l\'exportation des rapports: ${e.toString()}', stackTrace));
    }
  }
}
