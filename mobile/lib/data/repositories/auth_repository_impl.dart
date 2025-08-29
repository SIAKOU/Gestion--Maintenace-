import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/exceptions.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/network/network_info.dart';
import 'package:maintenance_pro/data/datasources/local/local_datasource.dart';
import 'package:maintenance_pro/data/datasources/remote/auth_remote_datasource.dart';
import 'package:maintenance_pro/data/models/auth/login_request_model.dart';
import 'package:maintenance_pro/data/models/auth/login_response_model.dart';
import 'package:maintenance_pro/data/models/auth/user_model.dart';
import 'package:maintenance_pro/domain/entities/auth_entity.dart';
import 'package:maintenance_pro/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final LocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, UserEntity>> login(String email, String password) async {
    try {
      if (!await networkInfo.isConnected) {
        return Left(NetworkFailure('Aucune connexion internet'));
      }

      final loginRequest = LoginRequestModel(
        email: email,
        password: password,
      );

      final loginResponse = await remoteDataSource.login(loginRequest);
      
      // Sauvegarder le token et les infos utilisateur
      await localDataSource.saveToken(loginResponse.token);
      await localDataSource.saveUser(loginResponse.user);
      
      return Right(loginResponse.user.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Une erreur inconnue s\'est produite: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> getCurrentUser() async {
    try {
      // Essayer de récupérer depuis le cache local d'abord
      final cachedUser = await localDataSource.getCurrentUser();
      if (cachedUser != null) {
        return Right(cachedUser.toEntity());
      }

      // Si pas de cache, faire un appel API
      if (!await networkInfo.isConnected) {
        return Left(NetworkFailure('Aucune connexion internet'));
      }

      final user = await remoteDataSource.getProfile();
      await localDataSource.saveUser(user);
      
      return Right(user.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on UnauthorizedException catch (e) {
      // En cas d'expiration du token, nettoyer le cache
      await localDataSource.clearAllData();
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Une erreur inconnue s\'est produite: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      // Essayer de faire un logout API si connecté
      if (await networkInfo.isConnected) {
        await remoteDataSource.logout();
      }
      
      // Nettoyer les données locales dans tous les cas
      await localDataSource.clearAllData();
      
      return const Right(null);
    } on ServerException catch (e) {
      // Même en cas d'erreur API, on nettoie le cache local
      await localDataSource.clearAllData();
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      // Même sans connexion, on nettoie le cache local
      await localDataSource.clearAllData();
      return Left(NetworkFailure(e.message));
    } catch (e) {
      await localDataSource.clearAllData();
      return Left(UnknownFailure('Une erreur inconnue s\'est produite: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, bool>> hasActiveSession() async {
    try {
      final token = await localDataSource.getToken();
      final user = await localDataSource.getCurrentUser();
      
      return Right(token != null && user != null);
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la vérification de la session: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> updateUserProfile(UserModel user) async {
    try {
      if (!await networkInfo.isConnected) {
        return Left(NetworkFailure('Aucune connexion internet'));
      }

      // Mettre à jour le profil via l'API
      final updatedUser = await remoteDataSource.updateProfile(user);
      
      // Mettre à jour le cache local
      await localDataSource.saveUser(updatedUser);
      
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la mise à jour du profil: ${e.toString()}'));
    }
  }
}
