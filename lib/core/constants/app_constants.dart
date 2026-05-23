/// Which backend implements a given capability. Selected at startup by the
/// composition root in core/backend/.
enum Backend { firebase, rest }

class BackendConfig {
  const BackendConfig({
    required this.auth,
    required this.data,
    required this.files,
  });
  final Backend auth;
  final Backend data;
  final Backend files;
}

/// Optional capability flags — gate registration/permission requests, not
/// just UI. A flag set to `false` means the corresponding adapter is not
/// constructed at all (the composition root returns a no-op instead), so
/// the product doesn't ship any of that capability's permissions or deps.
///
/// Mirrors `appConfig.featureFlags` in the RN template.
class FeatureFlags {
  const FeatureFlags({required this.ble, required this.push});
  final bool ble;
  final bool push;
}

abstract final class AppConstants {
  // ---- Branding ----
  static const appName = 'TerraSense';
  static const companyName = 'Seekio';
  static const appId = 'io.seekio.terrasense';

  // ---- Backend selection ----
  static const backend = BackendConfig(
    auth: Backend.firebase,
    data: Backend.firebase,
    files: Backend.firebase,
  );

  // ---- Feature flags ----
  // Cloud-only product: pairing transport not constructed. To enable BLE,
  // flip `ble: true` and wire a real adapter in
  // core/backend/backend_providers.dart.
  static const featureFlags = FeatureFlags(ble: false, push: false);

  // ---- Devices ----

  /// Number of devices shown in the list.
  static const defaultDeviceCount = 9;

  /// Prefix + format for device names (index starts at 1).
  static String deviceName(int index) => 'Iglú $index';

  /// Firestore ID for a device (no spaces, lowercase).
  static String deviceId(int index) => 'iglu_$index';

  // ---- Firebase paths ----
  static const firestoreDevicesCollection = 'igloos';
  static const firestoreCyclesField = 'ciclos';
  static const firestoreMetaCollection = 'meta';
  static const firestoreLatestDoc = 'latest';

  /// Storage path pattern: igloos/{device}/ciclos/{cycle}.csv
  static String storagePath(String deviceName, int cycle) {
    final sanitized = deviceName.replaceAll(' ', '_');
    return 'igloos/$sanitized/ciclos/$cycle.csv';
  }

  // ---- CSV ----
  static const csvHeaders = [
    'Día',
    'T Sala',
    'T1',
    'T2',
    'T3',
    'T4',
    'V',
    'R',
    'CO2',
    '%HR',
    'Riegos (L)',
    'Observaciones',
    'Fecha',
    'Hora',
  ];

  /// Local CSV filename pattern.
  static String csvFileName(String deviceName, int cycle) {
    final sanitized = deviceName.replaceAll(' ', '_');
    return '${sanitized}_Ciclo_$cycle.csv';
  }

  // ---- Sync ----

  /// Skip re-sync if last sync was within this duration.
  static const syncThrottleDuration = Duration(minutes: 2);
}
