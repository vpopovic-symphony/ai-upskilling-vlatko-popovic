import 'package:weather_app/domain/error/app_error.dart';
import 'package:weather_app/domain/model/current_weather.dart';
import 'package:weather_app/domain/model/get_current_weather_params.dart';
import 'package:weather_app/domain/repository/weather_repository.dart';
import 'package:weather_app/domain/util/result.dart';

export 'package:weather_app/domain/error/app_error.dart';

import '../datasource/remote/weather_remote_datasource.dart';

/// Implementation of [WeatherRepository]
/// Handles data fetching from remote sources and error handling
class WeatherRepositoryImpl implements WeatherRepository {
  final WeatherRemoteDataSource _remoteDataSource;

  WeatherRepositoryImpl({required WeatherRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  @override
  Future<Result<CurrentWeather, AppError>> getCurrentWeather(
    GetCurrentWeatherParams params,
  ) async {
    try {
      final weather = await _remoteDataSource.getCurrentWeather(params.location);
      return Result.success(weather);
    } catch (e) {
      return Result.failure(
        NetworkError(message: 'Failed to fetch weather for ${params.location}: $e'),
      );
    }
  }
}
