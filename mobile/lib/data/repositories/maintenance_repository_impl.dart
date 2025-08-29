import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/exceptions.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/network/network_info.dart';
import 'package:maintenance_pro/data/datasources/local/local_datasource.dart';
import 'package:maintenance_pro/data/datasources/remote/maintenance_remote_datasource.dart';
import 'package:maintenance_pro/data/models/maintenance/maintenance_model.dart';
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
  Future<Either<Failure, List<MaintenanceEntity>>> getMaintenanceTasks({
    int page = 1,
    int limit = 20,
    String? status,
    String? type,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        // Retourner les données en cache si disponible
        final cachedTasks = await localDataSource.getCachedMaintenanceTasks();
        if (cachedTasks.isNotEmpty) {
          return Right(cachedTasks.map((e) => e.toEntity()).toList());
        }
        return Left(NetworkFailure('Aucune connexion internet'));
      }

      final tasks = await remoteDataSource.getMaintenanceTasks(
        page: page,
        limit: limit,
        status: status,
        type: type,
        startDate: startDate,
        endDate: endDate,
      );

      // Mettre en cache si c'est la première page
      if (page == 1) {
        await localDataSource.cacheMaintenanceTasks(tasks);
      }

      return Right(tasks.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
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
  Future<Either<Failure, MaintenanceEntity>> getMaintenanceDetail(String taskId) async {
    try {
      if (!await networkInfo.isConnected) {
        return Left(NetworkFailure('Aucune connexion internet'));
      }

      final task = await remoteDataSource.getMaintenanceDetail(taskId);
      return Right(task.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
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
  Future<Either<Failure, MaintenanceEntity>> createMaintenanceTask(MaintenanceModel task) async {
    try {
      if (!await networkInfo.isConnected) {
        return Left(NetworkFailure('Aucune connexion internet'));
      }

      final createdTask = await remoteDataSource.createMaintenanceTask(task);
      
      // Ajouter au cache local
      await localDataSource.addCachedMaintenanceTask(createdTask);
      
      return Right(createdTask.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la création de la tâche de maintenance: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, MaintenanceEntity>> updateMaintenanceTask(MaintenanceModel task) async {
    try {
      if (!await networkInfo.isConnected) {
        return Left(NetworkFailure('Aucune connexion internet'));
      }

      final updatedTask = await remoteDataSource.updateMaintenanceTask(task);
      
      // Mettre à jour le cache local
      await localDataSource.updateCachedMaintenanceTask(updatedTask);
      
      return Right(updatedTask.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la mise à jour de la tâche de maintenance: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMaintenanceTask(String taskId) async {
    try {
      if (!await networkInfo.isConnected) {
        return Left(NetworkFailure('Aucune connexion internet'));
      }

      await remoteDataSource.deleteMaintenanceTask(taskId);
      
      // Supprimer du cache local
      await localDataSource.removeCachedMaintenanceTask(taskId);
      
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la suppression de la tâche de maintenance: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, MaintenanceEntity>> completeMaintenanceTask(
    String taskId,
    String completionNotes,
    List<String>? attachmentPaths,
  ) async {
    try {
      if (!await networkInfo.isConnected) {
        return Left(NetworkFailure('Aucune connexion internet'));
      }

      final completedTask = await remoteDataSource.completeMaintenanceTask(
        taskId,
        completionNotes,
        attachmentPaths,
      );
      
      // Mettre à jour le cache local
      await localDataSource.updateCachedMaintenanceTask(completedTask);
      
      return Right(completedTask.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la complétion de la tâche de maintenance: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<MaintenanceEntity>>> getUpcomingMaintenance() async {
    try {
      if (!await networkInfo.isConnected) {
        // Filtrer les tâches à venir depuis le cache
        final cachedTasks = await localDataSource.getCachedMaintenanceTasks();
        final now = DateTime.now();
        final upcomingTasks = cachedTasks.where((task) =>
          task.scheduledDate.isAfter(now) && task.status != 'completed'
        ).toList();
        
        return Right(upcomingTasks.map((e) => e.toEntity()).toList());
      }

      final tasks = await remoteDataSource.getUpcomingMaintenance();
      return Right(tasks.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la récupération des maintenances à venir: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Map<String, int>>> getMaintenanceStats() async {
    try {
      if (!await networkInfo.isConnected) {
        // Calculer les stats depuis le cache
        final cachedTasks = await localDataSource.getCachedMaintenanceTasks();
        final stats = <String, int>{};
        
        for (var task in cachedTasks) {
          stats[task.status] = (stats[task.status] ?? 0) + 1;
        }
        
        return Right(stats);
      }

      final stats = await remoteDataSource.getMaintenanceStats();
      return Right(stats);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la récupération des statistiques de maintenance: ${e.toString()}'));
    }
  }
}
