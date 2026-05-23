import 'package:flutter_test/flutter_test.dart';
import 'package:terrasense/core/backend/adapters/noop_device_pairing.dart';
import 'package:terrasense/core/backend/ports/device_pairing.dart';

void main() {
  group('NoopDevicePairing', () {
    const adapter = NoopDevicePairing();

    test('isAvailable is false', () async {
      expect(await adapter.isAvailable, isFalse);
    });

    test('scan throws DevicePairingDisabledException', () {
      expect(
        () => adapter.scan(),
        throwsA(isA<DevicePairingDisabledException>()),
      );
    });

    test('connect throws DevicePairingDisabledException', () {
      expect(
        () => adapter.connect('any'),
        throwsA(isA<DevicePairingDisabledException>()),
      );
    });

    test('provision throws DevicePairingDisabledException', () {
      expect(
        () => adapter.provision('any', const {}),
        throwsA(isA<DevicePairingDisabledException>()),
      );
    });
  });
}
