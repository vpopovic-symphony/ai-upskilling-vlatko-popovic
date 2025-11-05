part of 'weather_bloc.dart';

/// Base class for all weather events
sealed class WeatherEvent {}

/// Fetch weather for a specific location
class GetWeatherEvent extends WeatherEvent {
  final String location;

  GetWeatherEvent({required this.location});
}

/// Refresh weather data for the current location
class RefreshWeatherEvent extends WeatherEvent {}
