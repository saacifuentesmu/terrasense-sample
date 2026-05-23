// Real BLE adapter scaffold for [DevicePairing], backed by
// flutter_reactive_ble.
//
// Kept as a *stub class* (no flutter_reactive_ble import) so the template
// compiles without the dep. When you want real pairing:
//
//   1. Add `flutter_reactive_ble: ^5.x` to pubspec.yaml.
//   2. Uncomment the imports and the method bodies below.
//   3. Flip `featureFlags.ble = true` in AppConstants.
//   4. Wire this class in core/backend/backend_providers.dart's
//      devicePairingProvider switch.
//
// Consumers depend on the [DevicePairing] port — they don't change.
//
// Required runtime setup (Android):
//   - manifest: BLUETOOTH_SCAN, BLUETOOTH_CONNECT, ACCESS_FINE_LOCATION
//   - request permissions at runtime before first scan.
// iOS:
//   - Info.plist: NSBluetoothAlwaysUsageDescription.

import 'package:terrasense/core/backend/ports/device_pairing.dart';

// import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';

class ReactiveBleDevicePairing implements DevicePairing {
  ReactiveBleDevicePairing();

  // final FlutterReactiveBle _ble = FlutterReactiveBle();

  @override
  Future<bool> get isAvailable async {
    // return _ble.status == BleStatus.ready;
    throw UnimplementedError(
      'ReactiveBleDevicePairing: add flutter_reactive_ble + uncomment body',
    );
  }

  @override
  Stream<PairableDevice> scan({Duration? timeout}) {
    // return _ble
    //     .scanForDevices(withServices: const [])
    //     .map((d) => PairableDevice(id: d.id, name: d.name, rssi: d.rssi));
    throw UnimplementedError('ReactiveBleDevicePairing.scan');
  }

  @override
  Future<void> connect(String deviceId) {
    throw UnimplementedError('ReactiveBleDevicePairing.connect');
  }

  @override
  Future<void> disconnect(String deviceId) {
    throw UnimplementedError('ReactiveBleDevicePairing.disconnect');
  }

  @override
  Future<List<int>> read(String deviceId, String characteristicId) {
    throw UnimplementedError('ReactiveBleDevicePairing.read');
  }

  @override
  Future<void> write(
    String deviceId,
    String characteristicId,
    List<int> value,
  ) {
    throw UnimplementedError('ReactiveBleDevicePairing.write');
  }

  @override
  Future<void> provision(String deviceId, Map<String, String> config) {
    throw UnimplementedError('ReactiveBleDevicePairing.provision');
  }
}
