import 'package:flutter_test/flutter_test.dart';
import 'package:terrasense/features/devices/models/cycle.dart';
import 'package:terrasense/features/devices/models/device.dart';

void main() {
  group('Device', () {
    test('fromJson and toJson roundtrip', () {
      const device = Device(id: 'iglu_1', name: 'Iglú 1');
      final json = device.toJson();
      final restored = Device.fromJson(json);
      expect(restored, device);
    });

    test('equality by value', () {
      const a = Device(id: 'iglu_1', name: 'Iglú 1');
      const b = Device(id: 'iglu_1', name: 'Iglú 1');
      expect(a, b);
    });
  });

  group('Cycle', () {
    test('fromJson and toJson roundtrip', () {
      final cycle = Cycle(
        number: 1314,
        startDate: DateTime(2026, 1, 15),
        bags: 750,
      );
      final json = cycle.toJson();
      final restored = Cycle.fromJson(json);
      expect(restored, cycle);
    });

    test('default bags is 0', () {
      final cycle = Cycle(
        number: 1,
        startDate: DateTime(2026),
      );
      expect(cycle.bags, 0);
    });

    test('equality by value', () {
      final a = Cycle(
        number: 1314,
        startDate: DateTime(2026, 1, 15),
        bags: 750,
      );
      final b = Cycle(
        number: 1314,
        startDate: DateTime(2026, 1, 15),
        bags: 750,
      );
      expect(a, b);
    });
  });
}
