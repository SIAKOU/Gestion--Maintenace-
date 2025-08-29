import 'package:shared_preferences/shared_preferences.dart';

abstract class AppSharedPreferences {
  Future<SharedPreferences> getInstance();
}

class AppSharedPreferencesImpl implements AppSharedPreferences {
  @override
  Future<SharedPreferences> getInstance() async {
    return await SharedPreferences.getInstance();
  }
}
