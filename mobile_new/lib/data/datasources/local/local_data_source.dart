// Interface et implémentation pour LocalDataSource unifiée
import 'package:shared_preferences/shared_preferences.dart';

abstract class LocalDataSource {
  Future<void> storeString(String key, String value);
  Future<String?> getString(String key);
  Future<void> storeBool(String key, bool value);
  Future<bool?> getBool(String key);
  Future<void> storeInt(String key, int value);
  Future<int?> getInt(String key);
  Future<void> removeKey(String key);
  Future<void> clear();
}

class LocalDataSourceImpl implements LocalDataSource {
  final SharedPreferences sharedPreferences;

  LocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<void> storeString(String key, String value) async {
    await sharedPreferences.setString(key, value);
  }

  @override
  Future<String?> getString(String key) async {
    return sharedPreferences.getString(key);
  }

  @override
  Future<void> storeBool(String key, bool value) async {
    await sharedPreferences.setBool(key, value);
  }

  @override
  Future<bool?> getBool(String key) async {
    return sharedPreferences.getBool(key);
  }

  @override
  Future<void> storeInt(String key, int value) async {
    await sharedPreferences.setInt(key, value);
  }

  @override
  Future<int?> getInt(String key) async {
    return sharedPreferences.getInt(key);
  }

  @override
  Future<void> removeKey(String key) async {
    await sharedPreferences.remove(key);
  }

  @override
  Future<void> clear() async {
    await sharedPreferences.clear();
  }
}
