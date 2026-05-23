/// Backend-neutral device-pairing contract (a "port" in ports-and-adapters).
///
/// Lets the app scan for, connect to, and provision nearby devices without
/// caring whether the transport is BLE, Wi-Fi-direct, or something else.
/// Adding pairing to a cloud-only product = enable `featureFlags.ble`, swap
/// the default `NoopDevicePairing` adapter for a real one (e.g. a
/// `flutter_reactive_ble` adapter), and consumers stay unchanged.
///
/// Kept deliberately small: scan / connect / read / write / provision. Real
/// products usually need more (notify streams, MTU negotiation, OTA), but
/// growing the port is cheap — add a method, implement it in adapters.
///
/// MUST NOT import flutter_reactive_ble or any vendor SDK.
library;

/// A discovered device — vendor-neutral.
class PairableDevice {
  const PairableDevice({required this.id, required this.name, this.rssi});

  /// Transport-specific identifier (BLE MAC/UUID, Wi-Fi BSSID, ...).
  final String id;
  final String name;

  /// Received signal strength, when the transport reports one.
  final int? rssi;
}

/// Thrown when the pairing port is invoked but pairing is disabled
/// (e.g. when `featureFlags.ble` is `false`) — surfaces the misconfiguration
/// explicitly instead of silently no-oping.
class DevicePairingDisabledException implements Exception {
  const DevicePairingDisabledException();
  @override
  String toString() =>
      'DevicePairingDisabledException: enable featureFlags.ble and wire a '
      'real adapter in core/backend/backend_providers.dart';
}

abstract interface class DevicePairing {
  /// Whether the underlying transport is available (permissions granted,
  /// Bluetooth on, ...). Adapters that need permission requests should do
  /// them lazily inside [scan] / [connect], not here.
  Future<bool> get isAvailable;

  /// Emits discovered devices while scanning. Caller cancels the
  /// subscription to stop.
  Stream<PairableDevice> scan({Duration? timeout});

  Future<void> connect(String deviceId);
  Future<void> disconnect(String deviceId);

  /// Read a single characteristic / endpoint value.
  Future<List<int>> read(String deviceId, String characteristicId);
  Future<void> write(String deviceId, String characteristicId, List<int> value);

  /// Hand the device the credentials / IDs it needs to start talking to the
  /// cloud (Wi-Fi SSID/PSK, device-cloud token, ...). The shape of [config]
  /// is product-specific — keep it flat-typed (`Map<String, String>`) at the
  /// port; adapters serialise as appropriate.
  Future<void> provision(String deviceId, Map<String, String> config);
}
