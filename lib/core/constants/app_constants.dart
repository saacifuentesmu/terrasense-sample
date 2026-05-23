/// Which backend implements a given capability. Selected at startup by the
/// composition root in core/backend/. Add capabilities (data, files, ...) here
/// as their ports land.
enum Backend { firebase, rest }

class BackendConfig {
  const BackendConfig({required this.auth});
  final Backend auth;
}

abstract final class AppConstants {
  // ---- Branding ----
  static const appName = 'TerraSense';
  static const companyName = 'Seekio';
  static const appId = 'io.seekio.terrasense';

  // ---- Backend selection ----
  static const backend = BackendConfig(auth: Backend.firebase);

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
