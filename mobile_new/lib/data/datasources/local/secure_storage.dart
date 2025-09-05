import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:maintenance_pro/core/errors/exceptions.dart';

abstract class SecureStorage {
  Future<void> saveToken(String token);
  Future<String?> getToken();
  Future<void> deleteToken();
  Future<void> saveRefreshToken(String refreshToken);
  Future<String?> getRefreshToken();
  Future<void> deleteRefreshToken();
  Future<void> clearAll();
}

class SecureStorageImpl implements SecureStorage {
  final FlutterSecureStorage storage;

  SecureStorageImpl({required this.storage});

  @override
  Future<void> saveToken(String token) async {
    try {
      await storage.write(key: 'auth_token', value: token);
    } catch (e) {
      throw SecureStorageException('Erreur lors de la sauvegarde du token');
    }
  }

  @override
  Future<String?> getToken() async {
    try {
      return await storage.read(key: 'auth_token');
    } catch (e) {
      throw SecureStorageException('Erreur lors de la récupération du token');
    }
  }

  @override
  Future<void> deleteToken() async {
    try {
      await storage.delete(key: 'auth_token');
    } catch (e) {
      throw SecureStorageException('Erreur lors de la suppression du token');
    }
  }

  @override
  Future<void> saveRefreshToken(String refreshToken) async {
    try {
      await storage.write(key: 'refresh_token', value: refreshToken);
    } catch (e) {
      throw SecureStorageException('Erreur lors de la sauvegarde du refresh token');
    }
  }

  @override
  Future<String?> getRefreshToken() async {
    try {
      return await storage.read(key: 'refresh_token');
    } catch (e) {
      throw SecureStorageException('Erreur lors de la récupération du refresh token');
    }
  }

  @override
  Future<void> deleteRefreshToken() async {
    try {
      await storage.delete(key: 'refresh_token');
    } catch (e) {
      throw SecureStorageException('Erreur lors de la suppression du refresh token');
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      await storage.deleteAll();
    } catch (e) {
      throw SecureStorageException('Erreur lors de la suppression de toutes les données sécurisées');
    }
  }
}
