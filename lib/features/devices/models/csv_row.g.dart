// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'csv_row.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CsvRowImpl _$$CsvRowImplFromJson(Map<String, dynamic> json) => _$CsvRowImpl(
  day: json['day'] as String? ?? '',
  roomTemp: json['roomTemp'] as String? ?? '',
  temp1: json['temp1'] as String? ?? '',
  temp2: json['temp2'] as String? ?? '',
  temp3: json['temp3'] as String? ?? '',
  temp4: json['temp4'] as String? ?? '',
  ventilation: json['ventilation'] as String? ?? '',
  watering: json['watering'] as String? ?? '',
  co2: json['co2'] as String? ?? '',
  humidity: json['humidity'] as String? ?? '',
  irrigations: json['irrigations'] as String? ?? '',
  observations: json['observations'] as String? ?? '',
  date: json['date'] as String? ?? '',
  time: json['time'] as String? ?? '',
);

Map<String, dynamic> _$$CsvRowImplToJson(_$CsvRowImpl instance) =>
    <String, dynamic>{
      'day': instance.day,
      'roomTemp': instance.roomTemp,
      'temp1': instance.temp1,
      'temp2': instance.temp2,
      'temp3': instance.temp3,
      'temp4': instance.temp4,
      'ventilation': instance.ventilation,
      'watering': instance.watering,
      'co2': instance.co2,
      'humidity': instance.humidity,
      'irrigations': instance.irrigations,
      'observations': instance.observations,
      'date': instance.date,
      'time': instance.time,
    };
