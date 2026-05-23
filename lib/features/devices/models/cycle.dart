import 'package:freezed_annotation/freezed_annotation.dart';

part 'cycle.freezed.dart';
part 'cycle.g.dart';

@freezed
abstract class Cycle with _$Cycle {
  const factory Cycle({
    required int number,
    required DateTime startDate,
    @Default(0) int bags,
  }) = _Cycle;

  factory Cycle.fromJson(Map<String, dynamic> json) =>
      _$CycleFromJson(json);
}
