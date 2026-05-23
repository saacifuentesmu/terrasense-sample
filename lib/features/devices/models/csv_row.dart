import 'package:freezed_annotation/freezed_annotation.dart';

part 'csv_row.freezed.dart';
part 'csv_row.g.dart';

/// Represents a single row of sensor/observation data in a cycle CSV.
@freezed
abstract class CsvRow with _$CsvRow {
  const factory CsvRow({
    @Default('') String day,
    @Default('') String roomTemp,
    @Default('') String temp1,
    @Default('') String temp2,
    @Default('') String temp3,
    @Default('') String temp4,
    @Default('') String ventilation,
    @Default('') String watering,
    @Default('') String co2,
    @Default('') String humidity,
    @Default('') String irrigations,
    @Default('') String observations,
    @Default('') String date,
    @Default('') String time,
  }) = _CsvRow;

  factory CsvRow.fromJson(Map<String, dynamic> json) =>
      _$CsvRowFromJson(json);
}

/// Extension to convert between [CsvRow] and `List<String>` for CSV I/O.
extension CsvRowListConversion on CsvRow {
  List<String> toList() => [
        day,
        roomTemp,
        temp1,
        temp2,
        temp3,
        temp4,
        ventilation,
        watering,
        co2,
        humidity,
        irrigations,
        observations,
        date,
        time,
      ];

  static CsvRow fromList(List<String> row) {
    String at(int i) => i < row.length ? row[i] : '';
    return CsvRow(
      day: at(0),
      roomTemp: at(1),
      temp1: at(2),
      temp2: at(3),
      temp3: at(4),
      temp4: at(5),
      ventilation: at(6),
      watering: at(7),
      co2: at(8),
      humidity: at(9),
      irrigations: at(10),
      observations: at(11),
      date: at(12),
      time: at(13),
    );
  }
}
