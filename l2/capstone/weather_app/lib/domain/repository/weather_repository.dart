import '../error/app_error.dart';
import '../model/current_weather.dart';
import '../model/get_current_weather_params.dart';
import '../util/result.dart';

/// Repository interface for weather operations
/// Defines contract for weather data access
abstract interface class WeatherRepository {
  /// Get current weather for a location
  ///
  /// Parameters:
  ///   - params: [GetCurrentWeatherParams] containing location
  ///
  /// Returns:
  ///   - Success: [CurrentWeather] with current conditions
  ///   - Failure: [AppError] if weather data cannot be fetched
  Future<Result<CurrentWeather, AppError>> getCurrentWeather(
    GetCurrentWeatherParams params,
  );
}
