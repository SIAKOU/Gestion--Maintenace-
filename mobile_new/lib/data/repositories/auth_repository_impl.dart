import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/exceptions.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/core/network/network_info.dart';
import 'package:maintenance_pro/data/datasources/local/local_datasource.dart';
import 'package:maintenance_pro/data/datasources/remote/auth_remote_datasource.dart';
import 'package:maintenance_pro/data/models/auth/login_request_model.dart';
import 'package:maintenance_pro/data/models/auth/user_model.dart';
import 'package:maintenance_pro/domain/entities/auth_entity.dart';
import 'package:maintenance_pro/domain/entities/user_entity.dart';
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
  Future<Either<Failure, AuthEntity>> login(String email, String password) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      final loginRequest = LoginRequestModel(
        email: email,
        password: password,
      );

      final loginResponse = await remoteDataSource.login(loginRequest);
      
      // Sauvegarder le token et les infos utilisateur
      await localDataSource.saveToken(loginResponse.token);
      await localDataSource.saveUser(loginResponse.user);
      
      final authEntity = AuthEntity(
        token: loginResponse.token,
        user: loginResponse.user.toEntity(),
      );
      
      return Right(authEntity);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, 500));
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
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      final user = await remoteDataSource.getProfile();
      await localDataSource.saveUser(user);
      
      return Right(user.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, 500));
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
      return Left(ServerFailure(e.message, 500));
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
  Future<bool> isLoggedIn() async {
    try {
      final token = await localDataSource.getToken();
      final user = await localDataSource.getCurrentUser();
      
      return token != null && user != null;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<Either<Failure, UserEntity>> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? avatar,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      // Récupérer l'utilisateur actuel
      final currentUser = await localDataSource.getCurrentUser();
      if (currentUser == null) {
        return const Left(UnauthorizedFailure('Utilisateur non connecté'));
      }

      // Créer un UserModel mis à jour
      final updatedUserModel = UserModel(
        id: currentUser.id,
        firstName: firstName ?? currentUser.firstName,
        lastName: lastName ?? currentUser.lastName,
        email: currentUser.email,
        role: currentUser.role,
        phone: phone ?? currentUser.phone,
        isActive: currentUser.isActive,
        lastLogin: currentUser.lastLogin,
        avatar: avatar ?? currentUser.avatar,
      );

      // Mettre à jour le profil via l'API
      final updatedUser = await remoteDataSource.updateProfile(updatedUserModel);
      
      // Mettre à jour le cache local
      await localDataSource.saveUser(updatedUser);
      
      return Right(updatedUserModel.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la mise à jour du profil: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, String>> refreshToken() async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      final newToken = await remoteDataSource.refreshToken();
      await localDataSource.saveToken(newToken);
      
      return Right(newToken);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, 500));
    } on UnauthorizedException catch (e) {
      await localDataSource.clearAllData();
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors du rafraîchissement du token: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      await remoteDataSource.changePassword(currentPassword, newPassword);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, 500));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors du changement de mot de passe: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> requestPasswordReset(String email) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      await remoteDataSource.requestPasswordReset(email);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, 500));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la demande de réinitialisation: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure('Aucune connexion internet'));
      }

      await remoteDataSource.resetPassword(token, newPassword);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, 500));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Erreur lors de la réinitialisation du mot de passe: ${e.toString()}'));
    }
  }
}
