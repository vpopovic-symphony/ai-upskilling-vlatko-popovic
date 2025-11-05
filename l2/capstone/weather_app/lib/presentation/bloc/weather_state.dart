part of 'weather_bloc.dart';

/// Base class for all weather states
sealed class WeatherState {}

/// Initial state before any weather is fetched
class WeatherInitial extends WeatherState {}

/// Loading state when fetching weather data
class WeatherLoading extends WeatherState {}

/// Loaded state with weather data
class WeatherLoaded extends WeatherState {
  final CurrentWeather weather;

  WeatherLoaded({required this.weather});
}

/// Error state when weather fetch fails
class WeatherError extends WeatherState {
  final String message;

  WeatherError({required this.message});
}
