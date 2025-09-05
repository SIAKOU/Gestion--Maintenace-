abstract class SecureStorageDataSource {
  Future<void> saveToken(String key, String token);
  Future<String?> getToken(String key);
  Future<void> deleteToken(String key);
  Future<void> saveUserData(String key, String data);
  Future<String?> getUserData(String key);
  Future<void> deleteUserData(String key);
  Future<void> clearAll();
}
