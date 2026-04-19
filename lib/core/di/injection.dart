import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/app_config.dart';
import '../../core/utils/api_key_validator.dart';
import '../../core/utils/api_secure_storage.dart';
import '../../data/datasources/local/session_local_datasource.dart';
import '../../data/datasources/remote/adaptive_chat_remote_datasource.dart';
import '../../data/datasources/remote/chat_remote_datasource.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../data/repositories/session_repository_impl.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/repositories/session_repository.dart';
import '../../domain/usecases/delete_session_usecase.dart';
import '../../domain/usecases/generate_title_usecase.dart';
import '../../domain/usecases/get_sessions_usecase.dart';
import '../../domain/usecases/save_session_usecase.dart';
import '../../domain/usecases/stream_chat_response_usecase.dart';
import '../../presentation/bloc/chat/chat_bloc.dart';
import '../../presentation/bloc/locale/locale_bloc.dart';
import '../../presentation/bloc/api_settings/api_settings_bloc.dart';
import '../../presentation/bloc/session/session_bloc.dart';
import '../../presentation/bloc/theme/theme_bloc.dart';
import '../constants/app_constants.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  final prefs = await SharedPreferences.getInstance();
  final appConfig = AppConfig.fromEnv();

  // External
  sl.registerSingleton<AppConfig>(appConfig);
  sl.registerSingleton<SharedPreferences>(prefs);
  sl.registerSingleton<Dio>(_buildDio());
  sl.registerSingleton<FlutterSecureStorage>(const FlutterSecureStorage());
  sl.registerLazySingleton<ApiSecureStorage>(() => ApiSecureStorage(sl()));
  sl.registerLazySingleton<ApiKeyValidator>(
    () => ApiKeyValidator(dio: sl(), config: sl()),
  );

  // DataSources
  sl.registerLazySingleton<ChatRemoteDatasource>(
    () => AdaptiveChatRemoteDatasource(
      dio: sl(),
      appConfig: sl(),
      secureStorage: sl(),
    ),
  );
  sl.registerLazySingleton<SessionLocalDatasource>(
    () => SessionLocalDatasourceImpl(sl()),
  );

  // Repositories
  sl.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<SessionRepository>(
    () => SessionRepositoryImpl(sl()),
  );

  // UseCases
  sl.registerLazySingleton(() => StreamChatResponseUsecase(sl()));
  sl.registerLazySingleton(() => GenerateTitleUsecase(sl()));
  sl.registerLazySingleton(() => GetSessionsUsecase(sl()));
  sl.registerLazySingleton(() => SaveSessionUsecase(sl()));
  sl.registerLazySingleton(() => DeleteSessionUsecase(sl()));

  // BLoC
  sl.registerFactory(
    () => ChatBloc(
      streamChatResponse: sl(),
      generateTitle: sl(),
      saveSession: sl(),
    ),
  );
  sl.registerFactory(
    () => SessionBloc(
      getSessions: sl(),
      saveSession: sl(),
      deleteSession: sl(),
    ),
  );
  sl.registerFactory(() => ThemeBloc(sl()));
  sl.registerFactory(() => LocaleBloc(sl()));
  sl.registerFactory(
    () => ApiSettingsBloc(
      storage: sl(),
      validator: sl(),
      appConfig: sl(),
    ),
  );
}

Dio _buildDio() => Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: AppConstants.streamTimeout,
      ),
    );
