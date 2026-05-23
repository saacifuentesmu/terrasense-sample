// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cycle.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CycleImpl _$$CycleImplFromJson(Map<String, dynamic> json) => _$CycleImpl(
  number: (json['number'] as num).toInt(),
  startDate: DateTime.parse(json['startDate'] as String),
  bags: (json['bags'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$$CycleImplToJson(_$CycleImpl instance) =>
    <String, dynamic>{
      'number': instance.number,
      'startDate': instance.startDate.toIso8601String(),
      'bags': instance.bags,
    };
