import 'package:dartz/dartz.dart';
import '../entities/machine_entity.dart';
import '../../core/errors/failures.dart';
import '../../core/models/paginated_response.dart';

abstract class MachineRepository {
  /// Récupère la liste des machines avec pagination et filtres
  Future<Either<Failure, List<MachineEntity>>> getMachines({
    int page = 1,
    int limit = 20,
    String? status,
    String? search,
    String? department,
  });

  /// Récupère les détails d'une machine spécifique
  Future<Either<Failure, MachineEntity>> getMachineById(String machineId);

  /// Recherche des machines avec des critères avancés
  Future<Either<Failure, PaginatedResponse<MachineEntity>>> searchMachines({
    required String query,
    int page = 1,
    int limit = 20,
    String? department,
    String? status,
    String? location,
  });

  /// Crée une nouvelle machine
  Future<Either<Failure, MachineEntity>> createMachine({
    required String name,
    required String reference,
    required String location,
    required String department,
    String? brand,
    String? model,
    String? serialNumber,
    String? description,
    DateTime? installationDate,
    DateTime? warrantyEndDate,
    String status,
    String priority,
    String? maintenanceSchedule,
    String? image,
  });

  /// Met à jour une machine existante
  Future<Either<Failure, MachineEntity>> updateMachine({
    required String machineId,
    String? name,
    String? reference,
    String? location,
    String? department,
    String? brand,
    String? model,
    String? serialNumber,
    String? description,
    DateTime? installationDate,
    DateTime? warrantyEndDate,
    String? status,
    String? priority,
    String? maintenanceSchedule,
    String? image,
  });

  /// Met à jour le statut d'une machine
  Future<Either<Failure, MachineEntity>> updateMachineStatus({
    required String machineId,
    required String status,
  });

  /// Supprime une machine
  Future<Either<Failure, void>> deleteMachine(String machineId);

  /// Récupère l'historique des interventions d'une machine
  Future<Either<Failure, List<dynamic>>> getMachineHistory(String machineId);

  /// Récupère les statistiques des machines
  Future<Either<Failure, Map<String, dynamic>>> getMachineStats();
}
