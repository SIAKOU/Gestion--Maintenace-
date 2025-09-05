import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'secure_storage_data_source.dart';

class SecureStorageDataSourceImpl implements SecureStorageDataSource {
  final FlutterSecureStorage secureStorage;

  const SecureStorageDataSourceImpl({required this.secureStorage});

  @override
  Future<void> saveToken(String key, String token) async {
    await secureStorage.write(key: key, value: token);
  }

  @override
  Future<String?> getToken(String key) async {
    return await secureStorage.read(key: key);
  }

  @override
  Future<void> deleteToken(String key) async {
    await secureStorage.delete(key: key);
  }

  @override
  Future<void> saveUserData(String key, String data) async {
    await secureStorage.write(key: key, value: data);
  }

  @override
  Future<String?> getUserData(String key) async {
    return await secureStorage.read(key: key);
  }

  @override
  Future<void> deleteUserData(String key) async {
    await secureStorage.delete(key: key);
  }

  @override
  Future<void> clearAll() async {
    await secureStorage.deleteAll();
  }
}
