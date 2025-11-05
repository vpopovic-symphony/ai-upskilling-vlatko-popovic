// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'current_weather_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CurrentWeatherDto _$CurrentWeatherDtoFromJson(Map<String, dynamic> json) =>
    CurrentWeatherDto(
      location: LocationDto.fromJson(json['location'] as Map<String, dynamic>),
      current: CurrentWeatherDataDto.fromJson(
          json['current'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CurrentWeatherDtoToJson(CurrentWeatherDto instance) =>
    <String, dynamic>{
      'location': instance.location,
      'current': instance.current,
    };
