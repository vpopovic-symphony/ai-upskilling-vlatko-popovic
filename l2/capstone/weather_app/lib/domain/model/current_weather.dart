import 'condition.dart';
import 'location.dart';

/// Current weather conditions for a location
class CurrentWeather {
  final Location location;
  final DateTime lastUpdated;
  final double temperatureCelsius;
  final double temperatureFahrenheit;
  final bool isDay;
  final Condition condition;
  final double windKph;
  final double windMph;
  final int windDegree;
  final String windDirection;
  final double pressureMb;
  final double pressureInch;
  final double precipitationMm;
  final double precipitationInch;
  final int humidity;
  final int cloud;
  final double feelsLikeCelsius;
  final double feelsLikeFahrenheit;
  final double windChillCelsius;
  final double windChillFahrenheit;
  final double heatIndexCelsius;
  final double heatIndexFahrenheit;
  final double dewPointCelsius;
  final double dewPointFahrenheit;
  final double visibilityKm;
  final double visibilityMiles;
  final double uvIndex;
  final double gustMph;
  final double gustKph;

  const CurrentWeather({
    required this.location,
    required this.lastUpdated,
    required this.temperatureCelsius,
    required this.temperatureFahrenheit,
    required this.isDay,
    required this.condition,
    required this.windKph,
    required this.windMph,
    required this.windDegree,
    required this.windDirection,
    required this.pressureMb,
    required this.pressureInch,
    required this.precipitationMm,
    required this.precipitationInch,
    required this.humidity,
    required this.cloud,
    required this.feelsLikeCelsius,
    required this.feelsLikeFahrenheit,
    required this.windChillCelsius,
    required this.windChillFahrenheit,
    required this.heatIndexCelsius,
    required this.heatIndexFahrenheit,
    required this.dewPointCelsius,
    required this.dewPointFahrenheit,
    required this.visibilityKm,
    required this.visibilityMiles,
    required this.uvIndex,
    required this.gustMph,
    required this.gustKph,
  });

  @override
  String toString() =>
      'CurrentWeather(location: $location, condition: $condition, temp: $temperatureCelsius°C)';
}
