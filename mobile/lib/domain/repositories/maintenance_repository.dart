import 'package:dartz/dartz.dart';
import '../entities/maintenance_entity.dart';
import '../../core/errors/failures.dart';

abstract class MaintenanceRepository {
  /// Récupère la liste des interventions avec pagination et filtres
  Future<Either<Failure, List<MaintenanceEntity>>> getMaintenances({
    int page = 1,
    int limit = 20,
    String? status,
    String? type,
    String? urgency,
    String? technicianId,
    String? machineId,
    String? search,
  });

  /// Récupère les détails d'une intervention spécifique
  Future<Either<Failure, MaintenanceEntity>> getMaintenanceById(String maintenanceId);

  /// Crée une nouvelle intervention
  Future<Either<Failure, MaintenanceEntity>> createMaintenance({
    required String title,
    required String description,
    required String urgency,
    required String type,
    required String machineId,
    required String requesterId,
    int? estimatedDuration,
    String? notes,
  });

  /// Met à jour une intervention existante
  Future<Either<Failure, MaintenanceEntity>> updateMaintenance({
    required String maintenanceId,
    String? title,
    String? description,
    String? urgency,
    String? status,
    String? type,
    String? technicianId,
    int? estimatedDuration,
    int? actualDuration,
    String? diagnosis,
    String? solution,
    Map<String, dynamic>? partsUsed,
    double? cost,
    String? notes,
  });

  /// Affecte un technicien à une intervention
  Future<Either<Failure, MaintenanceEntity>> assignTechnician({
    required String maintenanceId,
    required String technicianId,
  });

  /// Démarre une intervention
  Future<Either<Failure, MaintenanceEntity>> startMaintenance(String maintenanceId);

  /// Termine une intervention
  Future<Either<Failure, MaintenanceEntity>> completeMaintenance({
    required String maintenanceId,
    required int actualDuration,
    required String solution,
    Map<String, dynamic>? partsUsed,
    double cost,
    String? notes,
  });

  /// Annule une intervention
  Future<Either<Failure, MaintenanceEntity>> cancelMaintenance({
    required String maintenanceId,
    required String reason,
  });

  /// Supprime une intervention
  Future<Either<Failure, void>> deleteMaintenance(String maintenanceId);

  /// Récupère les interventions assignées à un technicien
  Future<Either<Failure, List<MaintenanceEntity>>> getTechnicianMaintenances({
    required String technicianId,
    String? status,
  });

  /// Récupère les statistiques des interventions
  Future<Either<Failure, Map<String, dynamic>>> getMaintenanceStats();
}
