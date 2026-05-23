import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:terrasense/core/constants/app_constants.dart';
import 'package:terrasense/core/utils/app_logger.dart';
import 'package:terrasense/features/devices/models/cycle.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const _devicesCollection =
      AppConstants.firestoreDevicesCollection;
  static const _cyclesField = AppConstants.firestoreCyclesField;
  static const _metaCollection =
      AppConstants.firestoreMetaCollection;
  static const _latestDoc = AppConstants.firestoreLatestDoc;

  /// Fetches all cycles for a device, returning a map of
  /// cycle number -> [Cycle].
  Future<Map<int, Cycle>> getCycles(String deviceName) async {
    try {
      final doc =
          await _db.collection(_devicesCollection).doc(deviceName).get();

      if (!doc.exists || doc.data() == null) {
        appLogger.d('Firestore: No data for $deviceName');
        return {};
      }

      final cyclesRaw =
          doc.data()![_cyclesField] as Map<String, dynamic>? ?? {};
      final cycles = <int, Cycle>{};

      for (final entry in cyclesRaw.entries) {
        final number = int.tryParse(entry.key);
        if (number == null) continue;

        final details = entry.value;
        if (details is! Map) continue;

        final dateStr = details['startDate'] as String?;
        if (dateStr == null) continue;

        try {
          cycles[number] = Cycle(
            number: number,
            startDate: DateTime.parse(dateStr),
            bags: (details['bolsas'] as int?) ?? 0,
          );
        } on FormatException catch (e, s) {
          appLogger.e(
            'Firestore: Bad date for cycle $number in $deviceName',
            error: e,
            stackTrace: s,
          );
        }
      }

      appLogger.d('Firestore: Fetched ${cycles.length} cycles for '
          '$deviceName');
      return cycles;
    } on Exception catch (e, s) {
      appLogger.e(
        'Firestore: Error fetching cycles for $deviceName',
        error: e,
        stackTrace: s,
      );
      return {};
    }
  }

  /// Creates or updates a cycle in Firestore.
  /// Also updates the summary doc if this is the latest cycle.
  Future<bool> createOrUpdateCycle(
    String deviceName,
    Cycle cycle,
  ) async {
    try {
      final cycleData = {
        'startDate': cycle.startDate.toIso8601String(),
        'bolsas': cycle.bags,
      };

      final docRef =
          _db.collection(_devicesCollection).doc(deviceName);
      await docRef.set(
        {
          _cyclesField: {
            cycle.number.toString(): cycleData,
          },
        },
        SetOptions(merge: true),
      );

      // Update the summary doc (1 read saved per device on startup).
      await _db
          .collection(_metaCollection)
          .doc(_latestDoc)
          .set(
        {
          deviceName: {
            'number': cycle.number,
            ...cycleData,
          },
        },
        SetOptions(merge: true),
      );

      appLogger.i(
        'Firestore: Updated cycle ${cycle.number} for $deviceName',
      );
      return true;
    } on Exception catch (e, s) {
      appLogger.e(
        'Firestore: Error updating cycle ${cycle.number} for '
        '$deviceName',
        error: e,
        stackTrace: s,
      );
      return false;
    }
  }

  // -------------------------------------------------------------------------
  // Summary — single doc with latest cycle per device (1 read total)
  // -------------------------------------------------------------------------

  /// Fetches latest cycle metadata for all devices in a single read.
  Future<Map<String, Cycle>> getLatestCycles() async {
    try {
      final doc = await _db
          .collection(_metaCollection)
          .doc(_latestDoc)
          .get();

      if (!doc.exists || doc.data() == null) return {};

      final data = doc.data()!;
      final result = <String, Cycle>{};

      for (final entry in data.entries) {
        final details = entry.value;
        if (details is! Map) continue;

        final number = details['number'] as int?;
        final dateStr = details['startDate'] as String?;
        if (number == null || dateStr == null) continue;

        try {
          result[entry.key] = Cycle(
            number: number,
            startDate: DateTime.parse(dateStr),
            bags: (details['bolsas'] as int?) ?? 0,
          );
        } on FormatException catch (e, s) {
          appLogger.e(
            'Firestore: Bad date in summary for ${entry.key}',
            error: e,
            stackTrace: s,
          );
        }
      }

      appLogger.d(
        'Firestore: Fetched summary for ${result.length} devices',
      );
      return result;
    } on Exception catch (e, s) {
      appLogger.e(
        'Firestore: Error fetching latest cycles summary',
        error: e,
        stackTrace: s,
      );
      return {};
    }
  }

  /// Returns available cycle numbers for a device, sorted descending.
  Future<List<int>> getAvailableCycleNumbers(
    String deviceName,
  ) async {
    final cycles = await getCycles(deviceName);
    final numbers = cycles.keys.toList()
      ..sort((a, b) => b.compareTo(a));
    return numbers;
  }

  /// Returns the latest (highest) cycle number, or null.
  Future<int?> getLatestCycleNumber(String deviceName) async {
    final numbers = await getAvailableCycleNumbers(deviceName);
    return numbers.isNotEmpty ? numbers.first : null;
  }
}
