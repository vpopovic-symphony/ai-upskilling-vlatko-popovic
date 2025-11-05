import 'package:json_annotation/json_annotation.dart';

part 'condition_dto.g.dart';

@JsonSerializable()
class ConditionDto {
  final String text;
  final String icon;
  final int code;

  ConditionDto({
    required this.text,
    required this.icon,
    required this.code,
  });

  factory ConditionDto.fromJson(Map<String, dynamic> json) =>
      _$ConditionDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ConditionDtoToJson(this);
}
