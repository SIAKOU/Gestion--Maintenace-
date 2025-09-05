
import 'package:maintenance_pro/core/constants/api_endpoints.dart';
import 'package:maintenance_pro/core/network/api_client.dart';
import 'package:maintenance_pro/core/errors/exceptions.dart';
import 'package:maintenance_pro/data/models/auth/login_request_model.dart';
import 'package:maintenance_pro/data/models/auth/login_response_model.dart';
import 'package:maintenance_pro/data/models/auth/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<LoginResponseModel> login(LoginRequestModel loginRequest);
  Future<UserModel> getProfile();
  Future<void> logout();
  Future<UserModel> updateProfile(UserModel user);
  Future<String> refreshToken();
  Future<void> changePassword(String currentPassword, String newPassword);
  Future<void> requestPasswordReset(String email);
  Future<void> resetPassword(String token, String newPassword);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;

  AuthRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<LoginResponseModel> login(LoginRequestModel loginRequest) async {
    try {
      final response = await apiClient.post<dynamic>(
        ApiEndpoints.login,
        data: loginRequest.toJson(),
      );

      return LoginResponseModel.fromJson(response.data);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la connexion');
    }
  }

  @override
  Future<UserModel> getProfile() async {
    try {
      final response = await apiClient.get<dynamic>(ApiEndpoints.profile);
      return UserModel.fromJson(response.data);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la récupération du profil');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await apiClient.post<dynamic>(ApiEndpoints.logout);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la déconnexion');
    }
  }

  @override
  Future<UserModel> updateProfile(UserModel user) async {
    try {
      final response = await apiClient.put<dynamic>(
        ApiEndpoints.profile,
        data: user.toJson(),
      );
      return UserModel.fromJson(response.data);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la mise à jour du profil');
    }
  }

  @override
  Future<String> refreshToken() async {
    try {
      final response = await apiClient.post<dynamic>(ApiEndpoints.refreshToken);
      return response.data['token'] as String;
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors du rafraîchissement du token');
    }
  }

  @override
  Future<void> changePassword(String currentPassword, String newPassword) async {
    try {
      await apiClient.put<dynamic>(
        ApiEndpoints.changePassword,
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      );
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors du changement de mot de passe');
    }
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    try {
      await apiClient.post<dynamic>(
        ApiEndpoints.requestPasswordReset,
        data: {'email': email},
      );
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la demande de réinitialisation');
    }
  }

  @override
  Future<void> resetPassword(String token, String newPassword) async {
    try {
      await apiClient.post<dynamic>(
        ApiEndpoints.resetPassword,
        data: {
          'token': token,
          'new_password': newPassword,
        },
      );
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la réinitialisation du mot de passe');
    }
  }
}
