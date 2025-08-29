import 'dart:convert';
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
    } on ServerException catch (e) {
      throw ServerException(e.message);
    } on NetworkException catch (e) {
      throw NetworkException(e.message);
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la connexion');
    }
  }

  @override
  Future<UserModel> getProfile() async {
    try {
      final response = await apiClient.get<dynamic>(ApiEndpoints.profile);
      return UserModel.fromJson(response.data);
    } on ServerException catch (e) {
      throw ServerException(e.message);
    } on NetworkException catch (e) {
      throw NetworkException(e.message);
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la récupération du profil');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await apiClient.post<dynamic>(ApiEndpoints.logout);
    } on ServerException catch (e) {
      throw ServerException(e.message);
    } on NetworkException catch (e) {
      throw NetworkException(e.message);
    } catch (e) {
      throw UnknownException('Erreur inconnue lors de la déconnexion');
    }
  }
}
