import 'package:shared_preferences/shared_preferences.dart';
import 'package:maintenance_pro/data/models/auth/user_model.dart';
import 'package:maintenance_pro/data/models/machine/machine_model.dart';
import 'package:maintenance_pro/data/models/maintenance/maintenance_model.dart';
import 'package:maintenance_pro/data/models/report/report_model.dart';
import 'package:maintenance_pro/core/errors/exceptions.dart';

abstract class LocalDataSource {
  // User operations
  Future<void> saveUser(UserModel user);
  Future<UserModel?> getCurrentUser();
  Future<void> deleteUser();
  
  // Cache operations
  Future<void> cacheMachines(List<MachineModel> machines);
  Future<List<MachineModel>> getCachedMachines();
  Future<void> cacheMaintenanceList(List<MaintenanceModel> maintenanceList);
  Future<List<MaintenanceModel>> getCachedMaintenanceList();
  Future<void> cacheReports(List<ReportModel> reports);
  Future<List<ReportModel>> getCachedReports();
  
  // Settings operations
  Future<void> saveSetting(String key, String value);
  Future<String?> getSetting(String key);
  Future<void> deleteSetting(String key);
  
  // Clear all data
  Future<void> clearAllData();
}

class LocalDataSourceImpl implements LocalDataSource {
  final SharedPreferences sharedPreferences;

  LocalDataSourceImpl({required this.sharedPreferences});

  // User operations
  @override
  Future<void> saveUser(UserModel user) async {
    try {
      final userJson = user.toJson();
      await sharedPreferences.setString('current_user', json.encode(userJson));
    } catch (e) {
      throw CacheException('Erreur lors de la sauvegarde de l\'utilisateur');
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      final userJson = sharedPreferences.getString('current_user');
      if (userJson != null) {
        final userMap = json.decode(userJson) as Map<String, dynamic>;
        return UserModel.fromJson(userMap);
      }
      return null;
    } catch (e) {
      throw CacheException('Erreur lors de la récupération de l\'utilisateur');
    }
  }

  @override
  Future<void> deleteUser() async {
    try {
      await sharedPreferences.remove('current_user');
    } catch (e) {
      throw CacheException('Erreur lors de la suppression de l\'utilisateur');
    }
  }

  // Cache operations
  @override
  Future<void> cacheMachines(List<MachineModel> machines) async {
    try {
      final machinesJson = machines.map((machine) => machine.toJson()).toList();
      await sharedPreferences.setString('cached_machines', json.encode(machinesJson));
    } catch (e) {
      throw CacheException('Erreur lors de la mise en cache des machines');
    }
  }

  @override
  Future<List<MachineModel>> getCachedMachines() async {
    try {
      final machinesJson = sharedPreferences.getString('cached_machines');
      if (machinesJson != null) {
        final machinesList = json.decode(machinesJson) as List;
        return machinesList.map((json) => MachineModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw CacheException('Erreur lors de la récupération des machines en cache');
    }
  }

  @override
  Future<void> cacheMaintenanceList(List<MaintenanceModel> maintenanceList) async {
    try {
      final maintenanceJson = maintenanceList.map((maintenance) => maintenance.toJson()).toList();
      await sharedPreferences.setString('cached_maintenance', json.encode(maintenanceJson));
    } catch (e) {
      throw CacheException('Erreur lors de la mise en cache de la maintenance');
    }
  }

  @override
  Future<List<MaintenanceModel>> getCachedMaintenanceList() async {
    try {
      final maintenanceJson = sharedPreferences.getString('cached_maintenance');
      if (maintenanceJson != null) {
        final maintenanceList = json.decode(maintenanceJson) as List;
        return maintenanceList.map((json) => MaintenanceModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw CacheException('Erreur lors de la récupération de la maintenance en cache');
    }
  }

  @override
  Future<void> cacheReports(List<ReportModel> reports) async {
    try {
      final reportsJson = reports.map((report) => report.toJson()).toList();
      await sharedPreferences.setString('cached_reports', json.encode(reportsJson));
    } catch (e) {
      throw CacheException('Erreur lors de la mise en cache des rapports');
    }
  }

  @override
  Future<List<ReportModel>> getCachedReports() async {
    try {
      final reportsJson = sharedPreferences.getString('cached_reports');
      if (reportsJson != null) {
        final reportsList = json.decode(reportsJson) as List;
        return reportsList.map((json) => ReportModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw CacheException('Erreur lors de la récupération des rapports en cache');
    }
  }

  // Settings operations
  @override
  Future<void> saveSetting(String key, String value) async {
    try {
      await sharedPreferences.setString(key, value);
    } catch (e) {
      throw CacheException('Erreur lors de la sauvegarde du paramètre');
    }
  }

  @override
  Future<String?> getSetting(String key) async {
    try {
      return sharedPreferences.getString(key);
    } catch (e) {
      throw CacheException('Erreur lors de la récupération du paramètre');
    }
  }

  @override
  Future<void> deleteSetting(String key) async {
    try {
      await sharedPreferences.remove(key);
    } catch (e) {
      throw CacheException('Erreur lors de la suppression du paramètre');
    }
  }

  // Clear all data
  @override
  Future<void> clearAllData() async {
    try {
      await sharedPreferences.clear();
    } catch (e) {
      throw CacheException('Erreur lors de la suppression de toutes les données');
    }
  }
}
