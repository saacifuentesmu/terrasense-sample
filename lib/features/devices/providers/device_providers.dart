import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrasense/core/backend/backend_providers.dart';
import 'package:terrasense/core/constants/app_constants.dart';
import 'package:terrasense/features/devices/data/csv_utils.dart';
import 'package:terrasense/features/devices/models/cycle.dart';
import 'package:terrasense/features/devices/models/device.dart';

// ---------------------------------------------------------------------------
// Device list — configurable, not hardcoded
// ---------------------------------------------------------------------------

final deviceListProvider = Provider<List<Device>>((ref) {
  return List.generate(
    AppConstants.defaultDeviceCount,
    (i) => Device(
      id: AppConstants.deviceId(i + 1),
      name: AppConstants.deviceName(i + 1),
    ),
  );
});

// ---------------------------------------------------------------------------
// Cycles for a specific device
// ---------------------------------------------------------------------------

final deviceCyclesProvider = FutureProvider.family<Map<int, Cycle>, String>((
  ref,
  deviceName,
) {
  final store = ref.watch(dataStoreProvider);
  return store.getCycles(deviceName);
});

// ---------------------------------------------------------------------------
// Latest cycle per device — single backend read via summary doc
// ---------------------------------------------------------------------------

final allDevicesLatestCycleProvider = FutureProvider<Map<String, Cycle>>((
  ref,
) async {
  // Guard: don't query the backend before the user is authenticated.
  final auth = ref.watch(authStateProvider);
  if (auth.valueOrNull == null) return {};

  final store = ref.watch(dataStoreProvider);

  // Try the fast path: single summary doc.
  final summary = await store.getLatestCycles();
  if (summary.isNotEmpty) return summary;

  // Fallback: read all devices individually and seed the summary.
  final devices = ref.watch(deviceListProvider);
  final results = await Future.wait(
    devices.map((d) => store.getCycles(d.name)),
  );

  final migrated = <String, Cycle>{};
  for (var i = 0; i < devices.length; i++) {
    final cycles = results[i];
    if (cycles.isEmpty) continue;
    final sorted = cycles.keys.toList()..sort((a, b) => b.compareTo(a));
    final latest = cycles[sorted.first]!;
    migrated[devices[i].name] = latest;
    // Seed the summary doc for next time.
    await store.createOrUpdateCycle(devices[i].name, latest);
  }

  return migrated;
});

// ---------------------------------------------------------------------------
// CSV data for a specific device + cycle
// ---------------------------------------------------------------------------

final csvDataProvider =
    FutureProvider.family<List<List<String>>, ({String device, int cycle})>(
      (ref, params) => CsvUtils.readAll(params.device, params.cycle),
    );
