import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/exceptions.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/models/paginated_response.dart';
import 'package:maintenance_pro/core/network/network_info.dart';
import 'package:maintenance_pro/data/datasources/local/local_datasource.dart';
import 'package:maintenance_pro/data/datasources/remote/machine_remote_datasource.dart';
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
    String? department,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        // Retourner les données en cache si disponible
        final cachedMachines = await localDataSource.getCachedMachines();
        if (cachedMachines.isNotEmpty) {
          return Right(cachedMachines.map((e) => e.toEntity()).toList());
        }
        return const Left(NetworkFailure('Aucune connexion internet'));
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
      return Left(ServerFailure(e.message, 500));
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
  Future<Either<Failure, PaginatedResponse<MachineEntity>>> searchMachines({
    required String query,
    int page = 1,
    int limit = 20,
    String? department,
    String? status,
    String? location,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        // Rechercher dans le cache local
        final cachedMachines = await localDataSource.getCachedMachines();
        final filteredMachines = cachedMachines.where((machine) {
          final matchesQuery = machine.name.toLowerCase().contains(query.toLowerCase()) ||
                              machine.reference.toLowerCase().contains(query.toLowerCase());
          final matchesDepartment = department == null || machine.department == department;
          final matchesStatus = status == null || machine.status == status;
          final matchesLocation = location == null || machine.location.toLowerCase().contains(location.toLowerCase());
          
          return matchesQuery && matchesDepartment && matchesStatus && matchesLocation;
        }).toList();
        
        final entities = filteredMachines.map((e) => e.toEntity()).toList();
        final totalItems = entities.length;
        final totalPages = (totalItems / limit).ceil();
        final paginatedResponse = PaginatedResponse<MachineEntity>(
          data: entities,
          currentPage: page,
          totalPages: totalPages,
          totalItems: totalItems,
          itemsPerPage: limit,
        );
        
        return Right(paginatedResponse);
      }

      // Utiliser la méthode getMachines avec le paramètre search pour simuler la recherche
      final machines = await remoteDataSource.getMachines(
        page: page,
        limit: limit,
        status: status,
        search: query,
      );

      final entities = machines.map((e) => e.toEntity()).toList();
      // Pour une vraie implémentation, ces valeurs viendraient de l'API
      final totalItems = entities.length;
      final totalPages = (totalItems / limit).ceil();
      final paginatedResponse = PaginatedResponse<MachineEntity>(
        data: entities,
        currentPage: page,
        totalPages: totalPages,
        totalItems: totalItems,
        itemsPerPage: limit,
      );

      return Right(paginatedResponse);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException {
      // Rechercher dans le cache en cas d'erreur réseau
      final cachedMachines = await localDataSource.getCachedMachines();
      final filteredMachines = cachedMachines.where((machine) {
        return machine.name.toLowerCase().contains(query.toLowerCase()) ||
               machine.reference.toLowerCase().contains(query.toLowerCase());
      }).toList();
      
      final entities = filteredMachines.map((e) => e.toEntity()).toList();
      final totalItems = entities.length;
      final totalPages = (totalItems / limit).ceil();
      final paginatedResponse = PaginatedResponse<MachineEntity>(
        data: entities,
        currentPage: page,
        totalPages: totalPages,
        totalItems: totalItems,
        itemsPerPage: limit,
      );
      
      return Right(paginatedResponse);
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la recherche des machines: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, MachineEntity>> getMachineById(String machineId) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      final machine = await remoteDataSource.getMachineDetail(machineId);
      return Right(machine.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, 500));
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
  Future<Either<Failure, MachineEntity>> updateMachineStatus({
    required String machineId,
    required String status,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      final machine = await remoteDataSource.updateMachineStatus(machineId, status);
      
      // Mettre à jour le cache local
      await localDataSource.updateCachedMachine(machine);
      
      return Right(machine.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la mise à jour du statut: ${e.toString()}'));
    }
  }

  @override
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
    String status = 'inactive',
    String priority = 'medium',
    String? maintenanceSchedule,
    String? image,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      // Note: Cette méthode devrait être ajoutée au MachineRemoteDataSource
      // Pour l'instant, on simule un appel avec les données suivantes :
      // name: $name, reference: $reference, location: $location, department: $department
      throw UnimplementedError('createMachine method needs to be implemented in MachineRemoteDataSource');
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la création de la machine: ${e.toString()}'));
    }
  }

  @override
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
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      final updateData = <String, dynamic>{};
      if (name != null) updateData['name'] = name;
      if (reference != null) updateData['reference'] = reference;
      if (location != null) updateData['location'] = location;
      if (department != null) updateData['department'] = department;
      if (brand != null) updateData['brand'] = brand;
      if (model != null) updateData['model'] = model;
      if (serialNumber != null) updateData['serialNumber'] = serialNumber;
      if (description != null) updateData['description'] = description;
      if (installationDate != null) updateData['installationDate'] = installationDate.toIso8601String();
      if (warrantyEndDate != null) updateData['warrantyEndDate'] = warrantyEndDate.toIso8601String();
      if (status != null) updateData['status'] = status;
      if (priority != null) updateData['priority'] = priority;
      if (maintenanceSchedule != null) updateData['maintenanceSchedule'] = maintenanceSchedule;
      if (image != null) updateData['image'] = image;

      // Note: Cette méthode devrait être ajoutée au MachineRemoteDataSource
      throw UnimplementedError('updateMachine method needs to be implemented in MachineRemoteDataSource');
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la mise à jour de la machine: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMachine(String machineId) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      // Note: Cette méthode devrait être ajoutée au MachineRemoteDataSource
      throw UnimplementedError('deleteMachine method needs to be implemented in MachineRemoteDataSource');
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la suppression de la machine: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<dynamic>>> getMachineHistory(String machineId) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      final history = await remoteDataSource.getMachineMaintenanceHistory(machineId);
      return Right(history);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la récupération de l\'historique: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getMachineStats() async {
    try {
      if (!await networkInfo.isConnected) {
        // Calculer les stats depuis le cache
        final cachedMachines = await localDataSource.getCachedMachines();
        final stats = <String, dynamic>{};
        
        for (var machine in cachedMachines) {
          stats[machine.status] = (stats[machine.status] ?? 0) + 1;
        }
        
        return Right(stats);
      }

      // Note: Cette méthode devrait être ajoutée au MachineRemoteDataSource
      throw UnimplementedError('getMachineStats method needs to be implemented in MachineRemoteDataSource');
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la récupération des statistiques: ${e.toString()}'));
    }
  }
}
