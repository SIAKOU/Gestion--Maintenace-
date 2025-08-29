# Structure Complète Flutter pour MaintenancePro avec API Backend

## 📱 Architecture Flutter avec Communication Backend

```
lib/
├── main.dart
├── core/
│   ├── constants/
│   │   ├── api_endpoints.dart
│   │   ├── app_constants.dart
│   │   └── storage_keys.dart
│   ├── network/
│   │   ├── api_client.dart
│   │   ├── dio_interceptor.dart
│   │   ├── network_info.dart
│   │   └── api_response.dart
│   ├── errors/
│   │   ├── exceptions.dart
│   │   └── failures.dart
│   └── utils/
│       ├── validators.dart
│       ├── date_formatter.dart
│       ├── file_picker_utils.dart
│       └── connectivity_utils.dart
├── data/
│   ├── datasources/
│   │   ├── remote/
│   │   │   ├── auth_remote_datasource.dart
│   │   │   ├── machine_remote_datasource.dart
│   │   │   ├── maintenance_remote_datasource.dart
│   │   │   └── report_remote_datasource.dart
│   │   └── local/
│   │       ├── local_datasource.dart
│   │       ├── secure_storage.dart
│   │       └── shared_preferences.dart
│   ├── models/
│   │   ├── auth/
│   │   │   ├── login_request_model.dart
│   │   │   ├── login_response_model.dart
│   │   │   └── user_model.dart
│   │   ├── machine/
│   │   │   ├── machine_model.dart
│   │   │   └── machine_status.dart
│   │   ├── maintenance/
│   │   │   ├── maintenance_model.dart
│   │   │   ├── maintenance_task_model.dart
│   │   │   └── maintenance_type.dart
│   │   └── report/
│   │       ├── report_model.dart
│   │       ├── report_attachment_model.dart
│   │       └── report_status.dart
│   └── repositories/
│       ├── auth_repository_impl.dart
│       ├── machine_repository_impl.dart
│       ├── maintenance_repository_impl.dart
│       └── report_repository_impl.dart
├── domain/
│   ├── entities/
│   │   ├── auth_entity.dart
│   │   ├── machine_entity.dart
│   │   ├── maintenance_entity.dart
│   │   └── report_entity.dart
│   ├── repositories/
│   │   ├── auth_repository.dart
│   │   ├── machine_repository.dart
│   │   ├── maintenance_repository.dart
│   │   └── report_repository.dart
│   └── usecases/
│       ├── auth/
│       │   ├── login_usecase.dart
│       │   ├── logout_usecase.dart
│       │   └── get_current_user_usecase.dart
│       ├── machine/
│       │   ├── get_machines_usecase.dart
│       │   ├── get_machine_detail_usecase.dart
│       │   └── update_machine_status_usecase.dart
│       ├── maintenance/
│       │   ├── get_maintenance_list_usecase.dart
│       │   ├── create_maintenance_usecase.dart
│       │   └── update_maintenance_usecase.dart
│       └── report/
│           ├── get_reports_usecase.dart
│           ├── create_report_usecase.dart
│           └── upload_attachment_usecase.dart
├── presentation/
│   ├── blocs/
│   │   ├── auth/
│   │   │   ├── auth_bloc.dart
│   │   │   ├── auth_event.dart
│   │   │   └── auth_state.dart
│   │   ├── machine/
│   │   │   ├── machine_bloc.dart
│   │   │   ├── machine_event.dart
│   │   │   └── machine_state.dart
│   │   ├── maintenance/
│   │   │   ├── maintenance_bloc.dart
│   │   │   ├── maintenance_event.dart
│   │   │   └── maintenance_state.dart
│   │   └── report/
│   │       ├── report_bloc.dart
│   │       ├── report_event.dart
│   │       └── report_state.dart
│   ├── pages/
│   │   ├── auth/
│   │   │   ├── login_page.dart
│   │   │   └── splash_page.dart
│   │   ├── dashboard/
│   │   │   ├── dashboard_page.dart
│   │   │   ├── stats_card.dart
│   │   │   └── recent_activities.dart
│   │   ├── machines/
│   │   │   ├── machines_list_page.dart
│   │   │   ├── machine_detail_page.dart
│   │   │   └── machine_form_page.dart
│   │   ├── maintenance/
│   │   │   ├── maintenance_list_page.dart
│   │   │   ├── maintenance_calendar_page.dart
│   │   │   └── maintenance_form_page.dart
│   │   ├── reports/
│   │   │   ├── reports_list_page.dart
│   │   │   ├── report_detail_page.dart
│   │   │   └── report_form_page.dart
│   │   ├── users/
│   │   │   ├── users_list_page.dart
│   │   │   └── user_profile_page.dart
│   │   └── settings/
│   │       └── settings_page.dart
│   ├── widgets/
│   │   ├── common/
│   │   │   ├── app_appbar.dart
│   │   │   ├── app_bottom_nav.dart
│   │   │   ├── app_drawer.dart
│   │   │   ├── loading_indicator.dart
│   │   │   └── error_widget.dart
│   │   ├── forms/
│   │   │   ├── text_field.dart
│   │   │   ├── date_picker.dart
│   │   │   └── file_picker.dart
│   │   └── cards/
│   │       ├── machine_card.dart
│   │       ├── maintenance_card.dart
│   │       └── report_card.dart
│   └── theme/
│       ├── app_theme.dart
│       ├── colors.dart
│       └── text_styles.dart
└── injection_container.dart
```

## 🔌 Configuration API Endpoints

```dart
// lib/core/constants/api_endpoints.dart
class ApiEndpoints {
  static const String baseUrl = 'http://localhost:5000/api';
  
  // Authentication
  static const String login = '/auth/login';
  static const String profile = '/auth/profile';
  static const String logout = '/auth/logout';
  
  // Machines
  static const String machines = '/machines';
  static String machineDetail(String id) => '/machines/$id';
  static const String machineStatus = '/machines/status';
  
  // Maintenance
  static const String maintenance = '/maintenance';
  static String maintenanceDetail(String id) => '/maintenance/$id';
  static String maintenanceSubmit(String id) => '/maintenance/$id/submit';
  
  // Reports
  static const String reports = '/reports';
  static String reportDetail(String id) => '/reports/$id';
  static String reportAttachments(String id) => '/reports/$id/attachments';
  
  // Files
  static const String upload = '/upload';
  static String downloadFile(String fileId) => '/files/$fileId';
}
```

## 📦 Modèles de Données Complets

### Modèle Utilisateur
```dart
// lib/data/models/auth/user_model.dart
@JsonSerializable()
class UserModel {
  final String id;
  final String email;
  final String name;
  final String role;
  final String? profileImage;
  final DateTime createdAt;
  final DateTime? lastLogin;
  final bool isActive;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.profileImage,
    required this.createdAt,
    this.lastLogin,
    required this.isActive,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  UserEntity toEntity() => UserEntity(
        id: id,
        email: email,
        name: name,
        role: role,
        profileImage: profileImage,
        createdAt: createdAt,
        lastLogin: lastLogin,
        isActive: isActive,
      );
}
```

### Modèle Machine
```dart
// lib/data/models/machine/machine_model.dart
@JsonSerializable()
class MachineModel {
  final String id;
  final String reference;
  final String name;
  final String description;
  final String status;
  final String location;
  final String? manufacturer;
  final String? model;
  final String? serialNumber;
  final DateTime? installationDate;
  final DateTime? lastMaintenanceDate;
  final DateTime? nextMaintenanceDate;
  final int? maintenanceIntervalDays;
  final List<MaintenanceTaskModel> maintenanceHistory;
  final DateTime createdAt;
  final DateTime updatedAt;

  MachineModel({
    required this.id,
    required this.reference,
    required this.name,
    required this.description,
    required this.status,
    required this.location,
    this.manufacturer,
    this.model,
    this.serialNumber,
    this.installationDate,
    this.lastMaintenanceDate,
    this.nextMaintenanceDate,
    this.maintenanceIntervalDays,
    this.maintenanceHistory = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory MachineModel.fromJson(Map<String, dynamic> json) =>
      _$MachineModelFromJson(json);

  Map<String, dynamic> toJson() => _$MachineModelToJson(this);

  MachineEntity toEntity() => MachineEntity(
        id: id,
        reference: reference,
        name: name,
        description: description,
        status: status,
        location: location,
        manufacturer: manufacturer,
        model: model,
        serialNumber: serialNumber,
        installationDate: installationDate,
        lastMaintenanceDate: lastMaintenanceDate,
        nextMaintenanceDate: nextMaintenanceDate,
        maintenanceIntervalDays: maintenanceIntervalDays,
        maintenanceHistory: maintenanceHistory.map((e) => e.toEntity()).toList(),
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
}
```

## 🌐 API Client avec Authentification JWT

```dart
// lib/core/network/api_client.dart
class ApiClient {
  final Dio _dio;
  final SecureStorage _secureStorage;
  final NetworkInfo _networkInfo;

  ApiClient({
    required Dio dio,
    required SecureStorage secureStorage,
    required NetworkInfo networkInfo,
  })  : _dio = dio,
        _secureStorage = secureStorage,
        _networkInfo = networkInfo {
    _configureDio();
  }

  void _configureDio() {
    _dio.options.baseUrl = ApiEndpoints.baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);
    
    _dio.interceptors.add(DioInterceptor(secureStorage: _secureStorage));
    _dio.interceptors.add(LogInterceptor(
      request: true,
      responseBody: true,
      error: true,
      requestHeader: true,
    ));
  }

  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    if (!await _networkInfo.isConnected) {
      throw NetworkException('No internet connection');
    }

    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
      );
      
      return ApiResponse<T>.fromJson(response.data, fromJson);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<ApiResponse<T>> post<T>(
    String path, {
    dynamic data,
    T Function(dynamic)? fromJson,
  }) async {
    if (!await _networkInfo.isConnected) {
      throw NetworkException('No internet connection');
    }

    try {
      final response = await _dio.post(
        path,
        data: data,
      );
      
      return ApiResponse<T>.fromJson(response.data, fromJson);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<ApiResponse<T>> put<T>(
    String path, {
    dynamic data,
    T Function(dynamic)? fromJson,
  }) async {
    if (!await _networkInfo.isConnected) {
      throw NetworkException('No internet connection');
    }

    try {
      final response = await _dio.put(
        path,
        data: data,
      );
      
      return ApiResponse<T>.fromJson(response.data, fromJson);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<ApiResponse<T>> delete<T>(
    String path, {
    T Function(dynamic)? fromJson,
  }) async {
    if (!await _networkInfo.isConnected) {
      throw NetworkException('No internet connection');
    }

    try {
      final response = await _dio.delete(path);
      return ApiResponse<T>.fromJson(response.data, fromJson);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<ApiResponse<T>> uploadFile<T>(
    String path,
    String filePath, {
    T Function(dynamic)? fromJson,
    String fieldName = 'file',
  }) async {
    if (!await _networkInfo.isConnected) {
      throw NetworkException('No internet connection');
    }

    try {
      final formData = FormData.fromMap({
        fieldName: await MultipartFile.fromFile(filePath),
      });

      final response = await _dio.post(
        path,
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
        ),
      );

      return ApiResponse<T>.fromJson(response.data, fromJson);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  dynamic _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        throw NetworkException('Connection timeout');
      case DioExceptionType.badResponse:
        return _handleBadResponse(e);
      case DioExceptionType.cancel:
        throw NetworkException('Request cancelled');
      case DioExceptionType.unknown:
        throw NetworkException('Unknown network error');
      case DioExceptionType.badCertificate:
        throw NetworkException('Bad certificate');
      case DioExceptionType.connectionError:
        throw NetworkException('Connection error');
    }
  }

  dynamic _handleBadResponse(DioException e) {
    final statusCode = e.response?.statusCode;
    final responseData = e.response?.data;

    switch (statusCode) {
      case 400:
        throw BadRequestException(responseData?['message'] ?? 'Bad request');
      case 401:
        throw UnauthorizedException('Session expired. Please login again.');
      case 403:
        throw ForbiddenException('Access forbidden');
      case 404:
        throw NotFoundException('Resource not found');
      case 500:
        throw ServerException('Internal server error');
      default:
        throw NetworkException('HTTP error: $statusCode');
    }
  }
}
```

## 🔐 Intercepteur JWT pour Dio

```dart
// lib/core/network/dio_interceptor.dart
class DioInterceptor extends Interceptor {
  final SecureStorage secureStorage;

  DioInterceptor({required this.secureStorage});

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Ajouter le token JWT si disponible
    final token = await secureStorage.getToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    // Ajouter les headers communs
    options.headers['Content-Type'] = 'application/json';
    options.headers['Accept'] = 'application/json';

    return super.onRequest(options, handler);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Gérer l'expiration du token
    if (err.response?.statusCode == 401) {
      await secureStorage.deleteToken();
      // Émettre un événement de déconnexion
      // EventBus().fire(LogoutEvent());
    }

    return super.onError(err, handler);
  }
}
```

## 📊 Data Sources pour l'API Backend

### Data Source Authentication
```dart
// lib/data/datasources/remote/auth_remote_datasource.dart
class AuthRemoteDataSource {
  final ApiClient apiClient;

  AuthRemoteDataSource({required this.apiClient});

  Future<LoginResponseModel> login(LoginRequestModel loginRequest) async {
    final response = await apiClient.post<dynamic>(
      ApiEndpoints.login,
      data: loginRequest.toJson(),
    );

    return LoginResponseModel.fromJson(response.data);
  }

  Future<UserModel> getProfile() async {
    final response = await apiClient.get<dynamic>(ApiEndpoints.profile);
    return UserModel.fromJson(response.data);
  }

  Future<void> logout() async {
    await apiClient.post<dynamic>(ApiEndpoints.logout);
  }
}
```

### Data Source Machines
```dart
// lib/data/datasources/remote/machine_remote_datasource.dart
class MachineRemoteDataSource {
  final ApiClient apiClient;

  MachineRemoteDataSource({required this.apiClient});

  Future<List<MachineModel>> getMachines({
    int page = 1,
    int limit = 20,
    String? status,
    String? search,
  }) async {
    final params = {
      'page': page,
      'limit': limit,
      if (status != null) 'status': status,
      if (search != null) 'search': search,
    };

    final response = await apiClient.get<dynamic>(
      ApiEndpoints.machines,
      queryParameters: params,
    );

    return (response.data as List)
        .map((json) => MachineModel.fromJson(json))
        .toList();
  }

  Future<MachineModel> getMachineDetail(String machineId) async {
    final response = await apiClient.get<dynamic>(
      ApiEndpoints.machineDetail(machineId),
    );

    return MachineModel.fromJson(response.data);
  }

  Future<MachineModel> updateMachineStatus(
    String machineId,
    String status,
  ) async {
    final response = await apiClient.put<dynamic>(
      ApiEndpoints.machineStatus,
      data: {
        'machineId': machineId,
        'status': status,
      },
    );

    return MachineModel.fromJson(response.data);
  }
}
```

## 🏗️ Repository Implementations

### Auth Repository
```dart
// lib/data/repositories/auth_repository_impl.dart
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final LocalDataSource localDataSource;
  final SecureStorage secureStorage;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.secureStorage,
  });

  @override
  Future<Either<Failure, UserEntity>> login(
    String email,
    String password,
  ) async {
    try {
      final loginRequest = LoginRequestModel(
        email: email,
        password: password,
      );

      final loginResponse = await remoteDataSource.login(loginRequest);
      
      // Sauvegarder le token
      await secureStorage.saveToken(loginResponse.token);
      
      // Sauvegarder les infos utilisateur
      await localDataSource.saveUser(loginResponse.user);
      
      return Right(loginResponse.user.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('An unknown error occurred'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> getCurrentUser() async {
    try {
      // Essayer de récupérer depuis le cache local d'abord
      final cachedUser = await localDataSource.getCurrentUser();
      if (cachedUser != null) {
        return Right(cachedUser.toEntity());
      }

      // Sinon, faire un appel API
      final user = await remoteDataSource.getProfile();
      await localDataSource.saveUser(user);
      
      return Right(user.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('An unknown error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await remoteDataSource.logout();
      await secureStorage.deleteToken();
      await localDataSource.clearAllData();
      
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('An unknown error occurred'));
    }
  }
}
```

## 🎯 Use Cases

### Login Use Case
```dart
// lib/domain/usecases/auth/login_usecase.dart
class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase({required this.repository});

  Future<Either<Failure, UserEntity>> call(
    String email,
    String password,
  ) async {
    return await repository.login(email, password);
  }
}
```

### Get Machines Use Case
```dart
// lib/domain/usecases/machine/get_machines_usecase.dart
class GetMachinesUseCase {
  final MachineRepository repository;

  GetMachinesUseCase({required this.repository});

  Future<Either<Failure, List<MachineEntity>>> call({
    int page = 1,
    int limit = 20,
    String? status,
    String? search,
  }) async {
    return await repository.getMachines(
      page: page,
      limit: limit,
      status: status,
      search: search,
    );
  }
}
```

## 🎮 BLoC Implementation

### Auth BLoC
```dart
// lib/presentation/blocs/auth/auth_bloc.dart
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final GetCurrentUserUseCase getCurrentUserUseCase;
  final LogoutUseCase logoutUseCase;

  AuthBloc({
    required this.loginUseCase,
    required this.getCurrentUserUseCase,
    required this.logoutUseCase,
  }) : super(AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<LogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    
    final result = await loginUseCase(event.email, event.password);
    
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> _onCheckAuthStatus(
    CheckAuthStatus event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    
    final result = await getCurrentUserUseCase();
    
    result.fold(
      (failure) => emit(Unauthenticated()),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    
    final result = await logoutUseCase();
    
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(Unauthenticated()),
    );
  }
}
```

## 📱 Pages Principales avec Appels API

### Login Page
```dart
// lib/presentation/pages/auth/login_page.dart
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          } else if (state is Authenticated) {
            Navigator.pushReplacementNamed(context, '/dashboard');
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 80),
                Image.asset('assets/images/logo.png', width: 100),
                const SizedBox(height: 40),
                Text(
                  'MaintenancePro',
                  style: Theme.of(context).textTheme.headline4?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 40),
                AppTextField(
                  controller: _emailController,
                  label: 'Email',
                  validator: Validators.email,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _passwordController,
                  label: 'Mot de passe',
                  obscureText: _obscurePassword,
                  validator: Validators.requiredField,
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                const SizedBox(height: 24),
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    if (state is AuthLoading) {
                      return const CircularProgressIndicator();
                    }
                    return ElevatedButton(
                      onPressed: _submitForm,
                      child: const Text('Se connecter'),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthBloc>().add(LoginRequested(
        _emailController.text,
        _passwordController.text,
      ));
    }
  }
}
```

### Dashboard Page avec Données Réelles
```dart
// lib/presentation/pages/dashboard/dashboard_page.dart
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    // Charger les données au démarrage
    _loadDashboardData();
  }

  void _loadDashboardData() {
    context.read<MachineBloc>().add(LoadMachines());
    context.read<MaintenanceBloc>().add(LoadMaintenanceTasks());
    context.read<ReportBloc>().add(LoadReports());
  }

  Future<void> _refreshData() async {
    _loadDashboardData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(title: 'Tableau de bord'),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildWelcomeHeader(),
              const SizedBox(height: 24),
              _buildStatsSection(),
              const SizedBox(height: 24),
              _buildRecentActivities(),
              const SizedBox(height: 24),
              _buildMachinesSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final userName = state is Authenticated ? state.user.name : 'Utilisateur';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bon après-midi, $userName',
              style: Theme.of(context).textTheme.headline5,
            ),
            Text(
              'Voici un aperçu complet de votre activité maintenance.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatsSection() {
    return BlocBuilder<MachineBloc, MachineState>(
      builder: (context, state) {
        if (state is MachineLoaded) {
          final operationalMachines = state.machines
              .where((machine) => machine.status == 'operational')
              .length;
          
          final totalMachines = state.machines.length;
          final efficiency = totalMachines > 0 
              ? (operationalMachines / totalMachines * 100).round() 
              : 0;

          return GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              StatsCard(
                title: 'Efficacité',
                value: '$efficiency%',
                icon: Icons.trending_up,
                color: efficiency >= 80 ? Colors.green : Colors.orange,
              ),
              StatsCard(
                title: 'Machines opérationnelles',
                value: '$operationalMachines/$totalMachines',
                icon: Icons.build,
                color: operationalMachines == totalMachines 
                    ? Colors.green 
                    : Colors.orange,
              ),
            ],
          );
        }
        return const LoadingIndicator();
      },
    );
  }
}
```

## 📦 Fichier pubspec.yaml Complet

```yaml
name: maintenance_pro
description: Application mobile de gestion de maintenance industrielle

version: 1.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.2
  flutter_bloc: ^8.1.3
  equatable: ^2.0.5
  dartz: ^0.10.1
  dio: ^5.3.2
  get_it: ^7.6.0
  injectable: ^2.1.0
  shared_preferences: ^2.2.2
  flutter_secure_storage: ^8.0.0
  image_picker: ^1.0.4
  file_picker: ^5.5.0
  permission_handler: ^10.4.0
  intl: ^0.18.1
  json_annotation: ^4.8.1
  cached_network_image: ^3.3.0
  flutter_localizations:
    sdk: flutter
  connectivity_plus: ^4.0.2
  qr_code_scanner: ^1.0.1
  camera: ^0.10.5
  signature: ^6.0.0
  open_file: ^3.3.1
  path_provider: ^2.1.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  build_runner: ^2.4.4
  json_serializable: ^6.7.0
  injectable_generator: ^2.1.1

flutter:
  uses-material-design: true
  assets:
    - assets/images/
    - assets/icons/
  
  fonts:
    - family: Inter
      fonts:
        - asset: assets/fonts/Inter-Regular.ttf
        - asset: assets/fonts/Inter-Medium.ttf
        - asset: assets/fonts/Inter-SemiBold.ttf
        - asset: assets/fonts/Inter-Bold.ttf
```

## 🔧 Injection de Dépendances

```dart
// lib/injection_container.dart
final getIt = GetIt.instance;

@InjectableInit()
void configureDependencies() => getIt.init();

@module
abstract class AppModule {
  @lazySingleton
  Dio get dio => Dio();
  
  @lazySingleton
  ApiClient get apiClient => ApiClient(
        dio: getIt<Dio>(),
        secureStorage: getIt<SecureStorage>(),
        networkInfo: getIt<NetworkInfo>(),
      );
  
  @lazySingleton
  SecureStorage get secureStorage => SecureStorage();
  
  @lazySingleton
  LocalDataSource get localDataSource => LocalDataSourceImpl();
  
  @lazySingleton
  NetworkInfo get networkInfo => NetworkInfoImpl();
}

@module
abstract class BlocModule {
  @lazySingleton
  AuthBloc get authBloc => AuthBloc(
        loginUseCase: getIt<LoginUseCase>(),
        getCurrentUserUseCase: getIt<GetCurrentUserUseCase>(),
        logoutUseCase: getIt<LogoutUseCase>(),
      );
  
  @lazySingleton
  MachineBloc get machineBloc => MachineBloc(
        getMachinesUseCase: getIt<GetMachinesUseCase>(),
        getMachineDetailUseCase: getIt<GetMachineDetailUseCase>(),
      );
}
```

Cette structure complète Flutter intègre parfaitement avec votre backend existant et fournit toutes les fonctionnalités nécessaires pour une application mobile de gestion de maintenance professionnelle.