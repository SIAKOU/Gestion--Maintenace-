import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'core/utils/logger.dart';

// Core
import 'core/network/dio_interceptor.dart';
import 'core/network/network_info.dart';

// Data sources
import 'data/datasources/local/secure_storage_data_source.dart';
import 'data/datasources/local/secure_storage_data_source_impl.dart';
import 'data/datasources/local/shared_preferences_data_source.dart';
import 'data/datasources/local/shared_preferences_data_source_impl.dart';
import 'data/datasources/local/local_data_source.dart';
import 'data/datasources/remote/api_client.dart';
import 'data/datasources/remote/api_client_impl.dart';
import 'data/datasources/remote/auth_remote_datasource.dart';
import 'data/datasources/remote/machine_remote_datasource.dart';
import 'data/datasources/remote/maintenance_remote_datasource.dart';
import 'data/datasources/remote/report_remote_datasource.dart';

// Repositories
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/machine_repository_impl.dart';
import 'data/repositories/maintenance_repository_impl.dart';
import 'data/repositories/report_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/machine_repository.dart';
import 'domain/repositories/maintenance_repository.dart';
import 'domain/repositories/report_repository.dart';

// Use cases - Auth
import 'domain/usecases/auth/login_usecase.dart';
import 'domain/usecases/auth/logout_usecase.dart';
import 'domain/usecases/auth/get_current_user_usecase.dart';
import 'domain/usecases/auth/refresh_token_usecase.dart';
import 'domain/usecases/auth/update_profile_usecase.dart';

// Use cases - Machine
import 'domain/usecases/machine/get_machines_usecase.dart';
import 'domain/usecases/machine/get_machine_detail_usecase.dart';
import 'domain/usecases/machine/update_machine_status_usecase.dart';
import 'domain/usecases/machine/search_machines_usecase.dart';

// Use cases - Maintenance (stubs temporaires)
import 'domain/usecases/maintenance/maintenance_usecases_stubs.dart';

// Use cases - Report
import 'domain/usecases/report/get_reports_usecase.dart';
import 'domain/usecases/report/get_report_detail_usecase.dart';
import 'domain/usecases/report/create_report_usecase.dart';
import 'domain/usecases/report/update_report_usecase.dart';
import 'domain/usecases/report/delete_report_usecase.dart';
import 'domain/usecases/report/submit_report_usecase.dart';
import 'domain/usecases/report/review_report_usecase.dart';
import 'domain/usecases/report/upload_report_attachment_usecase.dart';
import 'domain/usecases/report/delete_report_attachment_usecase.dart';
import 'domain/usecases/report/export_reports_usecase.dart';

// BLoCs
import 'presentation/blocs/auth/auth_bloc.dart';
import 'presentation/blocs/user/user_bloc.dart';
import 'presentation/blocs/machine/machine_bloc.dart';
import 'presentation/blocs/maintenance/maintenance_bloc.dart';
import 'presentation/blocs/report/report_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //! Features - Auth
  // Bloc
  sl.registerFactory(
    () => AuthBloc(
      loginUseCase: sl(),
      logoutUseCase: sl(),
      getCurrentUserUseCase: sl(),
      updateProfileUseCase: sl(),
      refreshTokenUseCase: sl(),
    ),
  );
  
  // Use cases
  sl.registerLazySingleton(() => LoginUseCase(repository: sl()));
  sl.registerLazySingleton(() => LogoutUseCase(repository: sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(repository: sl()));
  sl.registerLazySingleton(() => UpdateProfileUseCase(repository: sl()));
  sl.registerLazySingleton(() => RefreshTokenUseCase(repository: sl()));
  
  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  
  // Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(apiClient: sl()),
  );
  
  //! Features - Machine
  // Bloc
  sl.registerFactory(
    () => MachineBloc(
      getMachinesUseCase: sl(),
      getMachineDetailUseCase: sl(),
      updateMachineStatusUseCase: sl(),
      searchMachinesUseCase: sl(),
    ),
  );
  
  // Use cases
  sl.registerLazySingleton(() => GetMachinesUseCase(repository: sl()));
  sl.registerLazySingleton(() => GetMachineDetailUseCase(repository: sl()));
  sl.registerLazySingleton(() => UpdateMachineStatusUseCase(repository: sl()));
  sl.registerLazySingleton(() => SearchMachinesUseCase(repository: sl()));
  
  // Repository
  sl.registerLazySingleton<MachineRepository>(
    () => MachineRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  
  // Data sources
  sl.registerLazySingleton<MachineRemoteDataSource>(
    () => MachineRemoteDataSourceImpl(apiClient: sl()),
  );
  
  //! Features - Maintenance
  // Bloc
  sl.registerFactory(
    () => MaintenanceBloc(
      getMaintenanceSchedulesUseCase: sl(),
      getMaintenanceScheduleDetailUseCase: sl(),
      createMaintenanceScheduleUseCase: sl(),
      updateMaintenanceScheduleUseCase: sl(),
      deleteMaintenanceScheduleUseCase: sl(),
      startMaintenanceUseCase: sl(),
      completeMaintenanceUseCase: sl(),
      cancelMaintenanceUseCase: sl(),
      getInterventionsUseCase: sl(),
      getInterventionDetailUseCase: sl(),
      createInterventionUseCase: sl(),
      updateInterventionUseCase: sl(),
      deleteInterventionUseCase: sl(),
      assignInterventionUseCase: sl(),
      startInterventionUseCase: sl(),
      completeInterventionUseCase: sl(),
      cancelInterventionUseCase: sl(),
    ),
  );
  
  // Use cases
  sl.registerLazySingleton(() => GetMaintenanceSchedulesUseCase(repository: sl()));
  sl.registerLazySingleton(() => GetMaintenanceScheduleDetailUseCase(repository: sl()));
  sl.registerLazySingleton(() => CreateMaintenanceScheduleUseCase(repository: sl()));
  sl.registerLazySingleton(() => UpdateMaintenanceScheduleUseCase(repository: sl()));
  sl.registerLazySingleton(() => DeleteMaintenanceScheduleUseCase(repository: sl()));
  sl.registerLazySingleton(() => StartMaintenanceUseCase(repository: sl()));
  sl.registerLazySingleton(() => CompleteMaintenanceUseCase(repository: sl()));
  sl.registerLazySingleton(() => CancelMaintenanceUseCase(repository: sl()));
  sl.registerLazySingleton(() => GetInterventionsUseCase(repository: sl()));
  sl.registerLazySingleton(() => GetInterventionDetailUseCase(repository: sl()));
  sl.registerLazySingleton(() => CreateInterventionUseCase(repository: sl()));
  sl.registerLazySingleton(() => UpdateInterventionUseCase(repository: sl()));
  sl.registerLazySingleton(() => DeleteInterventionUseCase(repository: sl()));
  sl.registerLazySingleton(() => AssignInterventionUseCase(repository: sl()));
  sl.registerLazySingleton(() => StartInterventionUseCase(repository: sl()));
  sl.registerLazySingleton(() => CompleteInterventionUseCase(repository: sl()));
  sl.registerLazySingleton(() => CancelInterventionUseCase(repository: sl()));
  
  // Repository
  sl.registerLazySingleton<MaintenanceRepository>(
    () => MaintenanceRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  
  // Data sources
  sl.registerLazySingleton<MaintenanceRemoteDataSource>(
    () => MaintenanceRemoteDataSourceImpl(apiClient: sl()),
  );
  
  //! Features - Report
  // Bloc
  sl.registerFactory(
    () => ReportBloc(
      getReportsUseCase: sl(),
      getReportDetailUseCase: sl(),
      createReportUseCase: sl(),
      updateReportUseCase: sl(),
      deleteReportUseCase: sl(),
      submitReportUseCase: sl(),
      reviewReportUseCase: sl(),
      uploadReportAttachmentUseCase: sl(),
      deleteReportAttachmentUseCase: sl(),
      exportReportsUseCase: sl(),
    ),
  );
  
  // Use cases
  sl.registerLazySingleton(() => GetReportsUseCase(repository: sl()));
  sl.registerLazySingleton(() => GetReportDetailUseCase(repository: sl()));
  sl.registerLazySingleton(() => CreateReportUseCase(repository: sl()));
  sl.registerLazySingleton(() => UpdateReportUseCase(repository: sl()));
  sl.registerLazySingleton(() => DeleteReportUseCase(repository: sl()));
  sl.registerLazySingleton(() => SubmitReportUseCase(repository: sl()));
  sl.registerLazySingleton(() => ReviewReportUseCase(repository: sl()));
  sl.registerLazySingleton(() => UploadReportAttachmentUseCase(repository: sl()));
  sl.registerLazySingleton(() => DeleteReportAttachmentUseCase(repository: sl()));
  sl.registerLazySingleton(() => ExportReportsUseCase(repository: sl()));
  
  // Repository
  sl.registerLazySingleton<ReportRepository>(
    () => ReportRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  
  // Data sources
  sl.registerLazySingleton<ReportRemoteDataSource>(
    () => ReportRemoteDataSourceImpl(apiClient: sl()),
  );
  
  //! Core
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(connectivity: sl()));
  
  //! External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  
  const secureStorage = FlutterSecureStorage();
  sl.registerLazySingleton(() => secureStorage);
  
  sl.registerLazySingleton(() => Connectivity());
  sl.registerLazySingleton(() => Logger());
  
  // Data sources - Local
  sl.registerLazySingleton<SecureStorageDataSource>(
    () => SecureStorageDataSourceImpl(secureStorage: sl()),
  );
  
  sl.registerLazySingleton<SharedPreferencesDataSource>(
    () => SharedPreferencesDataSourceImpl(sharedPreferences: sl()),
  );

  // Unified LocalDataSource used by repositories
  sl.registerLazySingleton<LocalDataSource>(
    () => LocalDataSourceImpl(sharedPreferences: sl()),
  );
  
  // API Client
  sl.registerLazySingleton<ApiClient>(
    () => ApiClientImpl(
      dio: sl(),
      logger: sl(),
      secureStorage: sl(),
    ),
  );
  
  // Dio
  final dio = Dio();
  dio.interceptors.add(DioInterceptor(secureStorage: sl()));
  sl.registerLazySingleton(() => dio);
}

// Fonction simplifiée pour l'initialisation des dépendances
Future<void> initializeDependencies() async {
  Logger.info('Initialisation des dépendances simplifiée...', 'DI');
  
  try {
    // Initialisation minimale avec des BLoCs de base fonctionnels
    await _initializeSimpleDependencies();
    Logger.info('Dépendances initialisées avec succès', 'DI');
  } catch (e, stackTrace) {
    Logger.error('Erreur lors de l\'initialisation', 'DI', e, stackTrace);
    
    // Fallback avec des BLoCs mock très basiques
    _initializeMinimalDependencies();
  }
}

// Initialisation simplifiée qui fonctionne
Future<void> _initializeSimpleDependencies() async {
  // Clear existing registrations if any
  await sl.reset();
  
  // External dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  
  const secureStorage = FlutterSecureStorage();
  sl.registerLazySingleton(() => secureStorage);
  
  sl.registerLazySingleton(() => Connectivity());
  sl.registerLazySingleton(() => Logger());
  
  // Simple BLoCs with minimal dependencies
  sl.registerFactory(() => AuthBloc());
  sl.registerFactory(() => UserBloc());
  sl.registerFactory(() => MachineBloc.initial());
  sl.registerFactory(() => MaintenanceBloc.initial());
  sl.registerFactory(() => ReportBloc.initial());
}

// Initialisation minimale d'urgence
void _initializeMinimalDependencies() {
  Logger.warning('Initialisation d\'urgence avec des BLoCs mock...', 'DI');
  
  try {
    // BLoCs les plus basiques possibles
    if (!sl.isRegistered<AuthBloc>()) {
      sl.registerFactory(() => AuthBloc());
    }
    if (!sl.isRegistered<UserBloc>()) {
      sl.registerFactory(() => UserBloc());
    }
    if (!sl.isRegistered<MachineBloc>()) {
      sl.registerFactory(() => MachineBloc.initial());
    }
    if (!sl.isRegistered<MaintenanceBloc>()) {
      sl.registerFactory(() => MaintenanceBloc.initial());
    }
    if (!sl.isRegistered<ReportBloc>()) {
      sl.registerFactory(() => ReportBloc.initial());
    }
  } catch (e) {
    Logger.error('Erreur dans l\'initialisation d\'urgence', 'DI', e);
  }
}

