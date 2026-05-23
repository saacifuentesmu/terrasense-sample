import 'package:terrasense/core/backend/ports/data_store.dart';
import 'package:terrasense/features/devices/models/cycle.dart';

/// REST adapter stub for [DataStore].
///
/// Fully typed against the port so the composition root compiles when
/// `AppConstants.backend.data == Backend.rest` — proves a second backend
/// drops in with zero consumer changes. Replace each method body with
/// real HTTP calls (axios/Dio against your service) when going live.
class RestDataStore implements DataStore {
  @override
  Future<Map<int, Cycle>> getCycles(String deviceName) {
    throw UnimplementedError('RestDataStore.getCycles: not implemented');
  }

  @override
  Future<bool> createOrUpdateCycle(String deviceName, Cycle cycle) {
    throw UnimplementedError(
      'RestDataStore.createOrUpdateCycle: not implemented',
    );
  }

  @override
  Future<Map<String, Cycle>> getLatestCycles() {
    throw UnimplementedError('RestDataStore.getLatestCycles: not implemented');
  }

  @override
  Future<List<int>> getAvailableCycleNumbers(String deviceName) {
    throw UnimplementedError(
      'RestDataStore.getAvailableCycleNumbers: not implemented',
    );
  }

  @override
  Future<int?> getLatestCycleNumber(String deviceName) {
    throw UnimplementedError(
      'RestDataStore.getLatestCycleNumber: not implemented',
    );
  }
}
