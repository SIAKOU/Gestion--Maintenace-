import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/exceptions.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/network/network_info.dart';
import 'package:maintenance_pro/data/datasources/local/local_datasource.dart';
import 'package:maintenance_pro/data/datasources/remote/machine_remote_datasource.dart';
import 'package:maintenance_pro/data/models/machine/machine_model.dart';
import 'package:maintenance_pro/domain/entities/machine_entity.dart';
import 'package:maintenance_pro/domain/repositories/machine_repository.dart';

class MachineRepositoryImpl implements MachineRepository {
  final MachineRemoteDataSource remoteDataSource;
  final LocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  MachineRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<MachineEntity>>> getMachines({
    int page = 1,
    int limit = 20,
    String? status,
    String? search,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        // Retourner les données en cache si disponible
        final cachedMachines = await localDataSource.getCachedMachines();
        if (cachedMachines.isNotEmpty) {
          return Right(cachedMachines.map((e) => e.toEntity()).toList());
        }
        return Left(NetworkFailure('Aucune connexion internet'));
      }

      final machines = await remoteDataSource.getMachines(
        page: page,
        limit: limit,
        status: status,
        search: search,
      );

      // Mettre en cache les machines si c'est la première page
      if (page == 1) {
        await localDataSource.cacheMachines(machines);
      }

      return Right(machines.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      // Retourner le cache en cas d'erreur réseau
      final cachedMachines = await localDataSource.getCachedMachines();
      if (cachedMachines.isNotEmpty) {
        return Right(cachedMachines.map((e) => e.toEntity()).toList());
      }
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la récupération des machines: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, MachineEntity>> getMachineDetail(String machineId) async {
    try {
      if (!await networkInfo.isConnected) {
        return Left(NetworkFailure('Aucune connexion internet'));
      }

      final machine = await remoteDataSource.getMachineDetail(machineId);
      return Right(machine.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la récupération des détails de la machine: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, MachineEntity>> updateMachineStatus(
    String machineId,
    String status,
  ) async {
    try {
      if (!await networkInfo.isConnected) {
        return Left(NetworkFailure('Aucune connexion internet'));
      }

      final machine = await remoteDataSource.updateMachineStatus(machineId, status);
      
      // Mettre à jour le cache local
      await localDataSource.updateCachedMachine(machine);
      
      return Right(machine.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la mise à jour du statut: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<MachineEntity>>> searchMachines(String query) async {
    try {
      if (!await networkInfo.isConnected) {
        // Recherche dans le cache local
        final cachedMachines = await localDataSource.getCachedMachines();
        final filteredMachines = cachedMachines.where((machine) =>
          machine.name.toLowerCase().contains(query.toLowerCase()) ||
          machine.reference.toLowerCase().contains(query.toLowerCase()) ||
          machine.location.toLowerCase().contains(query.toLowerCase())
        ).toList();
        
        return Right(filteredMachines.map((e) => e.toEntity()).toList());
      }

      final machines = await remoteDataSource.searchMachines(query);
      return Right(machines.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la recherche des machines: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Map<String, int>>> getMachineStats() async {
    try {
      if (!await networkInfo.isConnected) {
        // Calculer les stats depuis le cache
        final cachedMachines = await localDataSource.getCachedMachines();
        final stats = <String, int>{};
        
        for (var machine in cachedMachines) {
          stats[machine.status] = (stats[machine.status] ?? 0) + 1;
        }
        
        return Right(stats);
      }

      final stats = await remoteDataSource.getMachineStats();
      return Right(stats);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la récupération des statistiques: ${e.toString()}'));
    }
  }
}
