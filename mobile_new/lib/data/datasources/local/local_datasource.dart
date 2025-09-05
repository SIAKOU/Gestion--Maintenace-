import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:maintenance_pro/data/models/auth/user_model.dart';
import 'package:maintenance_pro/data/models/machine/machine_model.dart';
import 'package:maintenance_pro/data/models/maintenance/maintenance_model.dart';
import 'package:maintenance_pro/data/models/report/report_model.dart';
import 'package:maintenance_pro/core/errors/exceptions.dart';

abstract class LocalDataSource {
  // Auth/token operations
  Future<void> saveToken(String token);
  Future<String?> getToken();
  Future<void> deleteToken();

  // User operations
  Future<void> saveUser(UserModel user);
  Future<UserModel?> getCurrentUser();
  Future<void> deleteUser();
  
  // Cache operations - Machines
  Future<void> cacheMachines(List<MachineModel> machines);
  Future<List<MachineModel>> getCachedMachines();
  Future<void> updateCachedMachine(MachineModel machine);

  // Cache operations - Maintenance
  Future<void> cacheMaintenanceList(List<MaintenanceModel> maintenanceList);
  Future<List<MaintenanceModel>> getCachedMaintenanceList();
  Future<void> cacheMaintenanceTasks(List<MaintenanceModel> tasks);
  Future<List<MaintenanceModel>> getCachedMaintenanceTasks();
  Future<void> addCachedMaintenanceTask(MaintenanceModel task);
  Future<void> updateCachedMaintenanceTask(MaintenanceModel task);
  Future<void> removeCachedMaintenanceTask(String taskId);
  
  // Cache operations - Reports
  Future<void> cacheReports(List<ReportModel> reports);
  Future<List<ReportModel>> getCachedReports();
  Future<void> addCachedReport(ReportModel report);
  Future<void> updateCachedReport(ReportModel report);
  Future<void> removeCachedReport(String reportId);
  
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

  // Token operations
  @override
  Future<void> saveToken(String token) async {
    try {
      await sharedPreferences.setString('auth_token', token);
    } catch (e) {
      throw CacheException('Erreur lors de la sauvegarde du token');
    }
  }

  @override
  Future<String?> getToken() async {
    try {
      return sharedPreferences.getString('auth_token');
    } catch (e) {
      throw CacheException('Erreur lors de la récupération du token');
    }
  }

  @override
  Future<void> deleteToken() async {
    try {
      await sharedPreferences.remove('auth_token');
    } catch (e) {
      throw CacheException('Erreur lors de la suppression du token');
    }
  }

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

  // Cache operations - Machines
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
        return machinesList
            .map((jsonItem) => MachineModel.fromJson(jsonItem as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      throw CacheException('Erreur lors de la récupération des machines en cache');
    }
  }

  @override
  Future<void> updateCachedMachine(MachineModel machine) async {
    try {
      final machines = await getCachedMachines();
      final index = machines.indexWhere((m) => m.id == machine.id);
      if (index >= 0) {
        machines[index] = machine;
      } else {
        machines.add(machine);
      }
      await cacheMachines(machines);
    } catch (e) {
      throw CacheException('Erreur lors de la mise à jour du cache des machines');
    }
  }

  // Cache operations - Maintenance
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
        return maintenanceList
            .map((jsonItem) => MaintenanceModel.fromJson(jsonItem as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      throw CacheException('Erreur lors de la récupération de la maintenance en cache');
    }
  }

  @override
  Future<void> cacheMaintenanceTasks(List<MaintenanceModel> tasks) async {
    await cacheMaintenanceList(tasks);
  }

  @override
  Future<List<MaintenanceModel>> getCachedMaintenanceTasks() async {
    return getCachedMaintenanceList();
  }

  @override
  Future<void> addCachedMaintenanceTask(MaintenanceModel task) async {
    try {
      final tasks = await getCachedMaintenanceTasks();
      tasks.removeWhere((t) => t.id == task.id);
      tasks.add(task);
      await cacheMaintenanceTasks(tasks);
    } catch (e) {
      throw CacheException('Erreur lors de l\'ajout de la tâche au cache');
    }
  }

  @override
  Future<void> updateCachedMaintenanceTask(MaintenanceModel task) async {
    try {
      final tasks = await getCachedMaintenanceTasks();
      final index = tasks.indexWhere((t) => t.id == task.id);
      if (index >= 0) {
        tasks[index] = task;
      } else {
        tasks.add(task);
      }
      await cacheMaintenanceTasks(tasks);
    } catch (e) {
      throw CacheException('Erreur lors de la mise à jour de la tâche en cache');
    }
  }

  @override
  Future<void> removeCachedMaintenanceTask(String taskId) async {
    try {
      final tasks = await getCachedMaintenanceTasks();
      final idInt = int.tryParse(taskId);
      if (idInt != null) {
        tasks.removeWhere((t) => t.id == idInt);
      }
      await cacheMaintenanceTasks(tasks);
    } catch (e) {
      throw CacheException('Erreur lors de la suppression de la tâche en cache');
    }
  }

  // Cache operations - Reports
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
        return reportsList
            .map((jsonItem) => ReportModel.fromJson(jsonItem as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      throw CacheException('Erreur lors de la récupération des rapports en cache');
    }
  }

  @override
  Future<void> addCachedReport(ReportModel report) async {
    try {
      final reports = await getCachedReports();
      reports.removeWhere((r) => r.id == report.id);
      reports.add(report);
      await cacheReports(reports);
    } catch (e) {
      throw CacheException('Erreur lors de l\'ajout du rapport en cache');
    }
  }

  @override
  Future<void> updateCachedReport(ReportModel report) async {
    try {
      final reports = await getCachedReports();
      final index = reports.indexWhere((r) => r.id == report.id);
      if (index >= 0) {
        reports[index] = report;
      } else {
        reports.add(report);
      }
      await cacheReports(reports);
    } catch (e) {
      throw CacheException('Erreur lors de la mise à jour du rapport en cache');
    }
  }

  @override
  Future<void> removeCachedReport(String reportId) async {
    try {
      final reports = await getCachedReports();
      final idInt = int.tryParse(reportId);
      if (idInt != null) {
        reports.removeWhere((r) => r.id == idInt);
      }
      await cacheReports(reports);
    } catch (e) {
      throw CacheException('Erreur lors de la suppression du rapport en cache');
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
