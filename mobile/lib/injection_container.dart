import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:logger/logger.dart';

// Core
import 'core/network/api_client.dart';
import 'core/network/dio_interceptor.dart';
import 'core/network/network_info.dart';

// Data sources
import 'data/datasources/local/secure_storage.dart';
import 'data/datasources/local/shared_preferences.dart';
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

// Use cases
import 'domain/usecases/auth/login_usecase.dart';
import 'domain/usecases/auth/logout_usecase.dart';
import 'domain/usecases/auth/get_current_user_usecase.dart';
import 'domain/usecases/machine/get_machines_usecase.dart';
import 'domain/usecases/machine/get_machine_detail_usecase.dart';
import 'domain/usecases/machine/update_machine_status_usecase.dart';
import 'domain/usecases/maintenance/get_maintenance_list_usecase.dart';
import 'domain/usecases/maintenance/create_maintenance_usecase.dart';
import 'domain/usecases/maintenance/update_maintenance_usecase.dart';
import 'domain/usecases/report/get_reports_usecase.dart';
import 'domain/usecases/report/create_report_usecase.dart';
import 'domain/usecases/report/upload_attachment_usecase.dart';

// BLoCs
import 'presentation/blocs/auth/auth_bloc.dart';
import 'presentation/blocs/machine/machine_bloc.dart';
import 'presentation/blocs/maintenance/maintenance_bloc.dart';
import 'presentation/blocs/report/report_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //! Features - Auth
  // Bloc
  sl.registerFactory(
    () => AuthBloc(
      loginUsecase: sl(),
      logoutUsecase: sl(),
      getCurrentUserUsecase: sl(),
    ),
  );
  
  // Use cases
  sl.registerLazySingleton(() => LoginUsecase(sl()));
  sl.registerLazySingleton(() => LogoutUsecase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUsecase(sl()));
  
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
    () => AuthRemoteDataSourceImpl(client: sl()),
  );
  
  //! Features - Machine
  // Bloc
  sl.registerFactory(
    () => MachineBloc(
      getMachinesUsecase: sl(),
      getMachineDetailUsecase: sl(),
      updateMachineStatusUsecase: sl(),
    ),
  );
  
  // Use cases
  sl.registerLazySingleton(() => GetMachinesUsecase(sl()));
  sl.registerLazySingleton(() => GetMachineDetailUsecase(sl()));
  sl.registerLazySingleton(() => UpdateMachineStatusUsecase(sl()));
  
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
    () => MachineRemoteDataSourceImpl(client: sl()),
  );
  
  //! Features - Maintenance
  // Bloc
  sl.registerFactory(
    () => MaintenanceBloc(
      getMaintenanceListUsecase: sl(),
      createMaintenanceUsecase: sl(),
      updateMaintenanceUsecase: sl(),
    ),
  );
  
  // Use cases
  sl.registerLazySingleton(() => GetMaintenanceListUsecase(sl()));
  sl.registerLazySingleton(() => CreateMaintenanceUsecase(sl()));
  sl.registerLazySingleton(() => UpdateMaintenanceUsecase(sl()));
  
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
    () => MaintenanceRemoteDataSourceImpl(client: sl()),
  );
  
  //! Features - Report
  // Bloc
  sl.registerFactory(
    () => ReportBloc(
      getReportsUsecase: sl(),
      createReportUsecase: sl(),
      uploadAttachmentUsecase: sl(),
    ),
  );
  
  // Use cases
  sl.registerLazySingleton(() => GetReportsUsecase(sl()));
  sl.registerLazySingleton(() => CreateReportUsecase(sl()));
  sl.registerLazySingleton(() => UploadAttachmentUsecase(sl()));
  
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
    () => ReportRemoteDataSourceImpl(client: sl()),
  );
  
  //! Core
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));
  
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
  
  // API Client
  sl.registerLazySingleton<ApiClient>(
    () => ApiClientImpl(
      dio: sl(),
      logger: sl(),
    ),
  );
  
  // Dio
  final dio = Dio();
  dio.interceptors.add(DioInterceptor());
  sl.registerLazySingleton(() => dio);
}

