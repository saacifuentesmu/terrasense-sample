import 'package:terrasense/core/backend/ports/device_pairing.dart';

/// Default [DevicePairing] for cloud-only products — every method throws
/// [DevicePairingDisabledException]. Used when `featureFlags.ble == false`
/// so the composition root can still satisfy the type without dragging in
/// any transport package.
///
/// When you want real pairing: enable the flag, add `flutter_reactive_ble`
/// (or your chosen transport) to pubspec, ship a real adapter beside this
/// one, and wire it in the composition root.
class NoopDevicePairing implements DevicePairing {
  const NoopDevicePairing();

  @override
  Future<bool> get isAvailable async => false;

  @override
  Stream<PairableDevice> scan({Duration? timeout}) {
    throw const DevicePairingDisabledException();
  }

  @override
  Future<void> connect(String deviceId) {
    throw const DevicePairingDisabledException();
  }

  @override
  Future<void> disconnect(String deviceId) {
    throw const DevicePairingDisabledException();
  }

  @override
  Future<List<int>> read(String deviceId, String characteristicId) {
    throw const DevicePairingDisabledException();
  }

  @override
  Future<void> write(
    String deviceId,
    String characteristicId,
    List<int> value,
  ) {
    throw const DevicePairingDisabledException();
  }

  @override
  Future<void> provision(String deviceId, Map<String, String> config) {
    throw const DevicePairingDisabledException();
  }
}
