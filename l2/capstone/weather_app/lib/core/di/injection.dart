import 'package:get_it/get_it.dart';
// Note: AppError is imported from domain layer in actual implementations
// import 'package:weather_app/domain/error/app_error.dart';

final getIt = GetIt.instance;

/// Initialize dependency injection
/// Call this before runApp()
Future<void> setupDI() async {
  // Register Remote DataSources
  // Example:
  // getIt.registerLazySingleton<WeatherRemoteDataSource>(
  //   () => WeatherRemoteDataSourceImpl(),
  // );

  // Register Repositories (Singleton with dependencies)
  // Example:
  // getIt.registerSingletonWithDependencies<WeatherRepository>(
  //   () => WeatherRepositoryImpl(
  //     remoteDataSource: getIt<WeatherRemoteDataSource>(),
  //   ),
  //   dependsOn: [WeatherRemoteDataSource],
  // );

  // Register UseCases (Factory - prevents state sharing)
  // Example:
  // getIt.registerFactory<GetCurrentWeatherUseCase>(
  //   () => GetCurrentWeatherUseCase(getIt<WeatherRepository>()),
  // );

  // Register BLoCs (Factory - one per screen)
  // Example:
  // getIt.registerFactory<WeatherBloc>(
  //   () => WeatherBloc(
  //     getCurrentWeatherUseCase: getIt<GetCurrentWeatherUseCase>(),
  //   ),
  // );

  // Wait for all async dependencies to be ready
  await getIt.allReady();
}
