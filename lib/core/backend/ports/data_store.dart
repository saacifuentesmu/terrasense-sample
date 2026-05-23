/// Backend-neutral data contract (a "port" in ports-and-adapters).
///
/// Screens, providers, and the sync engine depend on THIS interface, never on
/// cloud_firestore, a REST client, or any vendor SDK. Each backend (Firebase,
/// REST, DynamoDB, Cosmos DB, ...) ships an adapter that implements it.
/// Swapping backends = swapping the adapter selected in
/// core/backend/backend_providers.dart, with no change to consumers.
///
/// The methods here are *domain-shaped* (cycle records for the TerraSense
/// product), not generic CRUD. A new product that stores different records
/// keeps the port name `DataStore` and adds methods — same pattern, same
/// composition root.
///
/// MUST NOT import cloud_firestore or any vendor SDK.
library;

import 'package:terrasense/features/devices/models/cycle.dart';

abstract interface class DataStore {
  /// All cycles for a device, keyed by cycle number.
  Future<Map<int, Cycle>> getCycles(String deviceName);

  /// Creates or updates a cycle for a device. Also keeps the latest-cycle
  /// summary in sync so [getLatestCycles] stays a single read.
  /// Returns true on success.
  Future<bool> createOrUpdateCycle(String deviceName, Cycle cycle);

  /// Latest cycle per device, in one round trip. Returns an empty map when
  /// no summary exists yet (consumers should fall back to per-device reads
  /// and re-seed the summary).
  Future<Map<String, Cycle>> getLatestCycles();

  /// Cycle numbers for a device, sorted descending.
  Future<List<int>> getAvailableCycleNumbers(String deviceName);

  /// Highest cycle number for a device, or null if none.
  Future<int?> getLatestCycleNumber(String deviceName);
}
