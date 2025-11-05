import 'package:weather_app/domain/error/app_error.dart';
import 'package:weather_app/domain/model/current_weather.dart';
import 'package:weather_app/domain/model/get_current_weather_params.dart';
import 'package:weather_app/domain/repository/weather_repository.dart';
import 'package:weather_app/domain/util/result.dart';

/// UseCase for fetching current weather
/// Encapsulates business logic for weather retrieval
/// Receives [GetCurrentWeatherUseCaseParams] from BLoC
/// Returns [Result<CurrentWeather, AppError>]
class GetCurrentWeatherUseCase {
  final WeatherRepository _repository;

  GetCurrentWeatherUseCase(this._repository);

  /// Fetch current weather for a given location
  ///
  /// Parameters:
  ///   - params: [GetCurrentWeatherUseCaseParams] containing location string
  ///
  /// Returns:
  ///   - Success: [CurrentWeather] with all weather data
  ///   - Failure: [AppError] if weather cannot be fetched
  ///
  /// Usage in BLoC:
  ///   ```dart
  ///   final result = await _getCurrentWeatherUseCase(
  ///     GetCurrentWeatherUseCaseParams(location: 'London'),
  ///   );
  ///   result.fold(
  ///     onSuccess: (weather) => emit(WeatherLoaded(weather)),
  ///     onFailure: (error) => emit(WeatherError(error.message)),
  ///   );
  ///   ```
  Future<Result<CurrentWeather, AppError>> call(
    GetCurrentWeatherUseCaseParams params,
  ) async {
    try {
      // Convert UseCase params to domain params
      final result = await _repository.getCurrentWeather(
        GetCurrentWeatherParams(location: params.location),
      );
      return result;
    } catch (e) {
      return Result.failure(
        UnknownError(message: 'Failed to get current weather: $e'),
      );
    }
  }
}

/// Parameters for GetCurrentWeatherUseCase (UseCase layer)
/// Received directly from BLoC
class GetCurrentWeatherUseCaseParams {
  final String location;

  GetCurrentWeatherUseCaseParams({required this.location});

  @override
  String toString() => 'GetCurrentWeatherUseCaseParams(location: $location)';
}
