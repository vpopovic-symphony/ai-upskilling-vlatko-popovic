import 'package:json_annotation/json_annotation.dart';
import 'location_dto.dart';
import 'current_weather_data_dto.dart';

part 'current_weather_dto.g.dart';

@JsonSerializable()
class CurrentWeatherDto {
  final LocationDto location;
  final CurrentWeatherDataDto current;

  CurrentWeatherDto({
    required this.location,
    required this.current,
  });

  factory CurrentWeatherDto.fromJson(Map<String, dynamic> json) =>
      _$CurrentWeatherDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CurrentWeatherDtoToJson(this);
}
