import 'package:weather_app/domain/model/condition.dart';
import 'package:weather_app/domain/model/current_weather.dart';
import 'package:weather_app/domain/model/location.dart';

import '../dto/current_weather_dto.dart';
import '../dto/location_dto.dart' as api;
import '../dto/condition_dto.dart' as api;

/// Extension to map API response directly to domain model CurrentWeather
extension CurrentWeatherApiMapper on CurrentWeatherDto {
  CurrentWeather toDomain() {
    return CurrentWeather(
      location: location.toDomain(),
      lastUpdated: DateTime.parse(current.lastUpdated),
      temperatureCelsius: current.tempC,
      temperatureFahrenheit: current.tempF,
      isDay: current.isDay == 1,
      condition: current.condition.toDomain(),
      windMph: current.windMph,
      windKph: current.windKph,
      windDegree: current.windDegree,
      windDirection: current.windDir,
      pressureMb: current.pressureMb,
      pressureInch: current.pressureIn,
      precipitationMm: current.precipMm,
      precipitationInch: current.precipIn,
      humidity: current.humidity,
      cloud: current.cloud,
      feelsLikeCelsius: current.feelslikeC,
      feelsLikeFahrenheit: current.feelslikeF,
      windChillCelsius: current.windchillC,
      windChillFahrenheit: current.windchillF,
      heatIndexCelsius: current.heatindexC,
      heatIndexFahrenheit: current.heatindexF,
      dewPointCelsius: current.dewpointC,
      dewPointFahrenheit: current.dewpointF,
      visibilityKm: current.visKm,
      visibilityMiles: current.visMiles,
      uvIndex: current.uv,
      gustMph: current.gustMph,
      gustKph: current.gustKph,
    );
  }
}

/// Extension to map API LocationDto to domain Location
extension LocationApiMapper on api.LocationDto {
  Location toDomain() {
    return Location(
      name: name,
      region: region,
      country: country,
      latitude: lat,
      longitude: lon,
      timeZoneId: tzId,
      localTime: DateTime.parse(localtime),
    );
  }
}

/// Extension to map API ConditionDto to domain Condition
extension ConditionApiMapper on api.ConditionDto {
  Condition toDomain() {
    return Condition(
      text: text,
      icon: icon,
      code: code,
    );
  }
}
