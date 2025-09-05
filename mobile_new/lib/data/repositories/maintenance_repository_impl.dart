import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/exceptions.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/network/network_info.dart';
import 'package:maintenance_pro/data/datasources/local/local_datasource.dart';
import 'package:maintenance_pro/data/datasources/remote/maintenance_remote_datasource.dart';
import 'package:maintenance_pro/domain/entities/maintenance_entity.dart';
import 'package:maintenance_pro/domain/repositories/maintenance_repository.dart';

class MaintenanceRepositoryImpl implements MaintenanceRepository {
  final MaintenanceRemoteDataSource remoteDataSource;
  final LocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  MaintenanceRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<MaintenanceEntity>>> getMaintenances({
    int page = 1,
    int limit = 20,
    String? status,
    String? type,
    String? urgency,
    String? technicianId,
    String? machineId,
    String? search,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        // Retourner les données en cache si disponible
        final cachedTasks = await localDataSource.getCachedMaintenanceTasks();
        if (cachedTasks.isNotEmpty) {
          return Right(cachedTasks.map((e) => e.toEntity()).toList());
        }
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      final tasks = await remoteDataSource.getMaintenanceList(
        page: page,
        limit: limit,
        status: status,
        priority: urgency,
        technicianId: technicianId,
      );

      // Mettre en cache si c'est la première page
      if (page == 1) {
        await localDataSource.cacheMaintenanceTasks(tasks);
      }

      return Right(tasks.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      // Retourner le cache en cas d'erreur réseau
      final cachedTasks = await localDataSource.getCachedMaintenanceTasks();
      if (cachedTasks.isNotEmpty) {
        return Right(cachedTasks.map((e) => e.toEntity()).toList());
      }
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la récupération des tâches de maintenance: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, MaintenanceEntity>> getMaintenanceById(String maintenanceId) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      final task = await remoteDataSource.getMaintenanceDetail(maintenanceId);
      return Right(task.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la récupération des détails de la maintenance: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, MaintenanceEntity>> createMaintenance({
    required String title,
    required String description,
    required String urgency,
    required String type,
    required String machineId,
    required String requesterId,
    int? estimatedDuration,
    String? notes,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      final maintenanceData = {
        'title': title,
        'description': description,
        'urgency': urgency,
        'type': type,
        'machineId': int.parse(machineId),
        'requesterId': int.parse(requesterId),
        if (estimatedDuration != null) 'estimatedDuration': estimatedDuration,
        if (notes != null) 'notes': notes,
      };

      final createdTask = await remoteDataSource.createMaintenance(maintenanceData);
      
      // Ajouter au cache local
      await localDataSource.addCachedMaintenanceTask(createdTask);
      
      return Right(createdTask.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la création de la tâche de maintenance: ${e.toString()}'));
    }
  }

  @override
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
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      final maintenanceData = <String, dynamic>{};
      if (title != null) maintenanceData['title'] = title;
      if (description != null) maintenanceData['description'] = description;
      if (urgency != null) maintenanceData['urgency'] = urgency;
      if (status != null) maintenanceData['status'] = status;
      if (type != null) maintenanceData['type'] = type;
      if (technicianId != null) maintenanceData['technicianId'] = int.parse(technicianId);
      if (estimatedDuration != null) maintenanceData['estimatedDuration'] = estimatedDuration;
      if (actualDuration != null) maintenanceData['actualDuration'] = actualDuration;
      if (diagnosis != null) maintenanceData['diagnosis'] = diagnosis;
      if (solution != null) maintenanceData['solution'] = solution;
      if (partsUsed != null) maintenanceData['partsUsed'] = partsUsed;
      if (cost != null) maintenanceData['cost'] = cost;
      if (notes != null) maintenanceData['notes'] = notes;

      final updatedTask = await remoteDataSource.updateMaintenance(maintenanceId, maintenanceData);
      
      // Mettre à jour le cache local
      await localDataSource.updateCachedMaintenanceTask(updatedTask);
      
      return Right(updatedTask.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la mise à jour de la tâche de maintenance: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, MaintenanceEntity>> assignTechnician({
    required String maintenanceId,
    required String technicianId,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      final maintenanceData = {
        'technicianId': int.parse(technicianId),
        'status': 'assigned',
      };

      final updatedTask = await remoteDataSource.updateMaintenance(maintenanceId, maintenanceData);
      
      // Mettre à jour le cache local
      await localDataSource.updateCachedMaintenanceTask(updatedTask);
      
      return Right(updatedTask.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de l\'assignation du technicien: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, MaintenanceEntity>> startMaintenance(String maintenanceId) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      final maintenanceData = {
        'status': 'in_progress',
        'startDate': DateTime.now().toIso8601String(),
      };

      final updatedTask = await remoteDataSource.updateMaintenance(maintenanceId, maintenanceData);
      
      // Mettre à jour le cache local
      await localDataSource.updateCachedMaintenanceTask(updatedTask);
      
      return Right(updatedTask.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors du démarrage de la maintenance: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, MaintenanceEntity>> completeMaintenance({
    required String maintenanceId,
    required int actualDuration,
    required String solution,
    Map<String, dynamic>? partsUsed,
    double cost = 0.0,
    String? notes,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      final maintenanceData = {
        'status': 'completed',
        'completedDate': DateTime.now().toIso8601String(),
        'actualDuration': actualDuration,
        'solution': solution,
        'cost': cost,
        if (partsUsed != null) 'partsUsed': partsUsed,
        if (notes != null) 'notes': notes,
      };

      final completedTask = await remoteDataSource.updateMaintenance(maintenanceId, maintenanceData);
      
      // Mettre à jour le cache local
      await localDataSource.updateCachedMaintenanceTask(completedTask);
      
      return Right(completedTask.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la complétion de la maintenance: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, MaintenanceEntity>> cancelMaintenance({
    required String maintenanceId,
    required String reason,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      final maintenanceData = {
        'status': 'cancelled',
        'notes': reason,
      };

      final cancelledTask = await remoteDataSource.updateMaintenance(maintenanceId, maintenanceData);
      
      // Mettre à jour le cache local
      await localDataSource.updateCachedMaintenanceTask(cancelledTask);
      
      return Right(cancelledTask.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de l\'annulation de la maintenance: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMaintenance(String maintenanceId) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      // Note: La méthode delete n'existe pas encore dans le remote datasource
      // Pour l'instant, on va juste marquer comme supprimé
      final maintenanceData = {
        'status': 'deleted',
      };

      await remoteDataSource.updateMaintenance(maintenanceId, maintenanceData);
      
      // Supprimer du cache local
      await localDataSource.removeCachedMaintenanceTask(maintenanceId);
      
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la suppression de la maintenance: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<MaintenanceEntity>>> getTechnicianMaintenances({
    required String technicianId,
    String? status,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        // Filtrer depuis le cache
        final cachedTasks = await localDataSource.getCachedMaintenanceTasks();
        final technicianTasks = cachedTasks.where((task) {
          if (task.technicianId?.toString() != technicianId) return false;
          if (status != null && task.status != status) return false;
          return true;
        }).toList();
        
        return Right(technicianTasks.map((e) => e.toEntity()).toList());
      }

      final tasks = await remoteDataSource.getMaintenanceList(
        technicianId: technicianId,
        status: status,
      );
      return Right(tasks.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la récupération des maintenances du technicien: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getMaintenanceStats() async {
    try {
      if (!await networkInfo.isConnected) {
        // Calculer les stats depuis le cache
        final cachedTasks = await localDataSource.getCachedMaintenanceTasks();
        final stats = <String, dynamic>{
          'total': cachedTasks.length,
          'pending': 0,
          'assigned': 0,
          'in_progress': 0,
          'completed': 0,
          'cancelled': 0,
        };
        
        for (var task in cachedTasks) {
          final status = task.status;
          if (stats.containsKey(status)) {
            stats[status] = (stats[status] as int) + 1;
          }
        }
        
        return Right(stats);
      }

      // Note: La méthode getMaintenanceStats n'existe pas encore dans le remote datasource
      // Pour l'instant, on va calculer depuis getMaintenanceList
      final tasks = await remoteDataSource.getMaintenanceList();
      final stats = <String, dynamic>{
        'total': tasks.length,
        'pending': 0,
        'assigned': 0,
        'in_progress': 0,
        'completed': 0,
        'cancelled': 0,
      };
      
      for (var task in tasks) {
        final status = task.status;
        if (stats.containsKey(status)) {
          stats[status] = (stats[status] as int) + 1;
        }
      }
      
      return Right(stats);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode ?? 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la récupération des statistiques de maintenance: ${e.toString()}'));
    }
  }
}
