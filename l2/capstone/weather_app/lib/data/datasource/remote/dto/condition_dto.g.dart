// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'condition_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConditionDto _$ConditionDtoFromJson(Map<String, dynamic> json) => ConditionDto(
      text: json['text'] as String,
      icon: json['icon'] as String,
      code: (json['code'] as num).toInt(),
    );

Map<String, dynamic> _$ConditionDtoToJson(ConditionDto instance) =>
    <String, dynamic>{
      'text': instance.text,
      'icon': instance.icon,
      'code': instance.code,
    };
