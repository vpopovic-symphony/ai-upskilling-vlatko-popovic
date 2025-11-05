import 'package:get_it/get_it.dart';
import 'package:weather_app/core/network/dio_client.dart';
import 'package:weather_app/data/datasource/remote/api/weather_api.dart';
import 'package:weather_app/data/datasource/remote/weather_remote_datasource.dart';
import 'package:weather_app/data/repository/weather_repository_impl.dart';
import 'package:weather_app/domain/repository/weather_repository.dart';
import 'package:weather_app/domain/use_case/get_current_weather_use_case.dart';
import 'package:weather_app/presentation/bloc/weather_bloc.dart';

final getIt = GetIt.instance;

/// Initialize dependency injection
/// Call this before runApp()
Future<void> setupDI() async {
  // Register Network (Singleton)
  getIt.registerSingleton<DioClient>(
    DioClient(),
  );

  // Register API Clients (Singleton with dependencies)
  getIt.registerSingleton<WeatherApi>(
    WeatherApi(getIt<DioClient>().dio),
  );

  // Register Remote DataSources (Singleton with dependencies)
  getIt.registerSingleton<WeatherRemoteDataSource>(
    WeatherRemoteDataSourceImpl(
      getIt<WeatherApi>(),
    ),
  );

  // Register Repositories (Singleton with dependencies)
  getIt.registerSingleton<WeatherRepository>(
    WeatherRepositoryImpl(
      remoteDataSource: getIt<WeatherRemoteDataSource>(),
    ),
  );

  // Register UseCases (Factory - prevents state sharing)
  getIt.registerFactory<GetCurrentWeatherUseCase>(
    () => GetCurrentWeatherUseCase(getIt<WeatherRepository>()),
  );

  // Register BLoCs (Factory - one per screen)
  getIt.registerFactory<WeatherBloc>(
    () => WeatherBloc(
      getIt<GetCurrentWeatherUseCase>(),
    ),
  );

  // Wait for all async dependencies to be ready
  await getIt.allReady();
}
