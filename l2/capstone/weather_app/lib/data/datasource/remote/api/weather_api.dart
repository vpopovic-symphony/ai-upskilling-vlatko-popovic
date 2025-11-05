import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../dto/current_weather_dto.dart';

part 'weather_api.g.dart';

/// Weather API client using Retrofit
/// Base URL is configured in DioClient
@RestApi()
abstract class WeatherApi {
  factory WeatherApi(Dio dio) = _WeatherApi;

  /// Fetch current weather for a given location
  /// Query parameters:
  /// - key: API key
  /// - q: Query location (city name, coordinates, etc.)
  /// - aqi: Include air quality data ('yes' or 'no')
  @GET('/current.json')
  Future<CurrentWeatherDto> getCurrentWeather(
    @Query('key') String apiKey,
    @Query('q') String query,
    @Query('aqi') String aqi,
  );
}
