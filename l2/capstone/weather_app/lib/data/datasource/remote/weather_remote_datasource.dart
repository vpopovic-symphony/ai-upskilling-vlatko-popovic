import 'package:dio/dio.dart';
import 'package:weather_app/domain/model/current_weather.dart';

import 'api/weather_api.dart';
import 'mapper/weather_dto_mapper.dart';

/// Interface for remote weather data source
abstract interface class WeatherRemoteDataSource {
  /// Fetch current weather for a given location
  /// Returns [CurrentWeather] domain model on success
  /// Throws [Exception] on failure (caught and mapped to AppError by repository)
  Future<CurrentWeather> getCurrentWeather(String location);
}

/// Implementation of remote weather data source
class WeatherRemoteDataSourceImpl implements WeatherRemoteDataSource {
  static const String _apiKey = '2f859ab43a084727823124711250411';
  static const String _aqi = 'no'; // Air quality data: 'yes' or 'no'

  final WeatherApi _weatherApi;

  WeatherRemoteDataSourceImpl(this._weatherApi);

  @override
  Future<CurrentWeather> getCurrentWeather(String location) async {
    try {
      // Fetch current weather from API
      final response = await _weatherApi.getCurrentWeather(
        _apiKey,
        location,
        _aqi,
      );

      // Map API response directly to domain model
      return response.toDomain();
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to fetch weather: $e');
    }
  }
}
