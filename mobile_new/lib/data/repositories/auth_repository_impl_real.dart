// lib/data/repositories/auth_repository_impl_real.dart

import 'package:dartz/dartz.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/errors/failures_extended.dart';
import '../../core/services/api_service.dart';
import '../../domain/entities/auth_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/auth/user_model.dart';

/// Implémentation réelle du repository d'authentification
/// Communique avec le backend Node.js/Express
class AuthRepositoryImpl implements AuthRepository {
  final ApiService _apiService;

  AuthRepositoryImpl(this._apiService);

  @override
  Future<Either<Failure, AuthEntity>> login(String email, String password) async {
    try {
      // Préparer les données de connexion
      final loginData = {
        'email': email,
        'password': password,
      };

      // Effectuer la requête de connexion
      final response = await _apiService.post<Map<String, dynamic>>(
        ApiEndpoints.login,
        data: loginData,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        // Parser la réponse du backend
        final data = response.data!;
        
        // Extraire le token et les données utilisateur
        final token = data['token'] as String?;
        final userData = data['user'] as Map<String, dynamic>?;
        
        if (token == null || userData == null) {
          return Left(ServerFailure('Réponse de connexion invalide', 400));
        }

        // Créer le modèle utilisateur depuis les données reçues
        final userModel = UserModel.fromJson(userData);
        
        // Sauvegarder le token d'authentification
        await _apiService.saveAuthToken(token);
        
        // Créer le résultat d'authentification
        final authEntity = AuthEntity(
          user: userModel.toEntity(),
          token: token,
        );
        
        return Right(authEntity);
      } else {
        return Left(ServerFailure(
          response.message.isNotEmpty 
              ? response.message 
              : 'Erreur de connexion',
          400
        ));
      }
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, 500));
    } on ClientException catch (e) {
      if (e.statusCode == 401) {
        return Left(AuthFailure('Identifiants incorrects'));
      } else if (e.statusCode == 400) {
        return Left(ValidationFailure(e.message));
      }
      return Left(ServerFailure(e.message, 500));
    } catch (e) {
      return Left(UnexpectedFailure('Erreur inattendue: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      // Effectuer la requête de déconnexion
      await _apiService.post<void>(
        ApiEndpoints.logout,
        data: {},
      );
      
      // Supprimer le token local même si la requête échoue
      await _apiService.clearAuthToken();
      
      return const Right(null);
    } on NetworkException catch (e) {
      // Même en cas d'erreur réseau, on supprime le token local
      await _apiService.clearAuthToken();
      return Left(NetworkFailure(e.message));
    } catch (e) {
      // Même en cas d'erreur, on supprime le token local
      await _apiService.clearAuthToken();
      return Left(UnexpectedFailure('Erreur lors de la déconnexion: $e'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> getCurrentUser() async {
    try {
      // Charger le token depuis le stockage local
      await _apiService.loadAuthToken();
      
      // Effectuer la requête pour récupérer le profil utilisateur
      final response = await _apiService.get<Map<String, dynamic>>(
        ApiEndpoints.profile,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        // Le backend retourne {success: true, user: {...}}
        final userData = response.data!['user'] as Map<String, dynamic>?;
        
        if (userData == null) {
          return Left(ServerFailure('Données utilisateur manquantes', 400));
        }
        
        final userModel = UserModel.fromJson(userData);
        return Right(userModel.toEntity());
      } else {
        return Left(ServerFailure(
          response.message.isNotEmpty 
              ? response.message 
              : 'Erreur lors de la récupération du profil',
          400
        ));
      }
    } on AuthException catch (e) {
      // Token expiré ou invalide
      await _apiService.clearAuthToken();
      return Left(AuthFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, 500));
    } catch (e) {
      return Left(UnexpectedFailure('Erreur inattendue: $e'));
    }
  }

  Future<Either<Failure, bool>> isAuthenticated() async {
    try {
      // Charger le token depuis le stockage local
      await _apiService.loadAuthToken();
      
      // Tenter de récupérer le profil utilisateur pour vérifier le token
      final userResult = await getCurrentUser();
      
      return Right(userResult.isRight());
    } catch (e) {
      return const Right(false);
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    try {
      await _apiService.loadAuthToken();
      final userResult = await getCurrentUser();
      return userResult.isRight();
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
      final updateData = <String, dynamic>{};
      if (firstName != null) updateData['firstName'] = firstName;
      if (lastName != null) updateData['lastName'] = lastName;
      if (phone != null) updateData['phone'] = phone;
      if (avatar != null) updateData['avatar'] = avatar;

      final response = await _apiService.put<Map<String, dynamic>>(
        '/auth/profile',
        data: updateData,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final userData = response.data!['user'] as Map<String, dynamic>?;
        if (userData == null) {
          return Left(ServerFailure('Données utilisateur manquantes', 400));
        }
        
        final userModel = UserModel.fromJson(userData);
        return Right(userModel.toEntity());
      } else {
        return Left(ServerFailure(
          response.message.isNotEmpty 
              ? response.message 
              : 'Erreur lors de la mise à jour du profil',
          400
        ));
      }
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, 500));
    } catch (e) {
      return Left(UnexpectedFailure('Erreur inattendue: $e'));
    }
  }

  @override
  Future<Either<Failure, String>> refreshToken() async {
    try {
      // Effectuer la requête de rafraîchissement du token
      final response = await _apiService.post<Map<String, dynamic>>(
        ApiEndpoints.refreshToken,
        data: {},
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final newToken = response.data!['token'] as String?;
        
        if (newToken != null) {
          await _apiService.saveAuthToken(newToken);
          return Right(newToken);
        } else {
          return Left(ServerFailure('Token manquant dans la réponse', 400));
        }
      } else {
        return Left(ServerFailure(
          response.message.isNotEmpty 
              ? response.message 
              : 'Erreur lors du rafraîchissement du token',
          400
        ));
      }
    } on AuthException catch (e) {
      await _apiService.clearAuthToken();
      return Left(AuthFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnexpectedFailure('Erreur lors du rafraîchissement: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> requestPasswordReset(String email) async {
    try {
      await _apiService.post<void>(
        ApiEndpoints.requestPasswordReset,
        data: {'email': email},
      );
      
      return const Right(null);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ClientException catch (e) {
      if (e.statusCode == 404) {
        return Left(NotFoundFailure('Email non trouvé'));
      }
      return Left(ServerFailure(e.message, e.statusCode));
    } catch (e) {
      return Left(UnexpectedFailure('Erreur lors de la demande: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      await _apiService.post<void>(
        ApiEndpoints.resetPassword,
        data: {
          'token': token,
          'password': newPassword,
        },
      );
      
      return const Right(null);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ClientException catch (e) {
      if (e.statusCode == 400) {
        return Left(ValidationFailure('Token invalide ou expiré'));
      }
      return Left(ServerFailure(e.message, e.statusCode));
    } catch (e) {
      return Left(UnexpectedFailure('Erreur lors de la réinitialisation: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _apiService.post<void>(
        ApiEndpoints.changePassword,
        data: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
      );
      
      return const Right(null);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ClientException catch (e) {
      if (e.statusCode == 400) {
        return Left(ValidationFailure('Mot de passe actuel incorrect'));
      }
      return Left(ServerFailure(e.message, e.statusCode));
    } catch (e) {
      return Left(UnexpectedFailure('Erreur lors du changement: $e'));
    }
  }

}
