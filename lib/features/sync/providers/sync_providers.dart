import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:terrasense/core/backend/backend_providers.dart';
import 'package:terrasense/core/constants/app_constants.dart';
import 'package:terrasense/core/utils/app_logger.dart';
import 'package:terrasense/features/devices/providers/device_providers.dart';
import 'package:terrasense/features/sync/data/sync_service.dart';

/// Provides the app's [SharedPreferences] instance.
///
/// This MUST be overridden at the [ProviderScope] root with an eagerly
/// resolved instance (done in `main.dart`). Read synchronously by
/// [syncServiceProvider].
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden at ProviderScope root',
  );
});

/// Singleton [SyncService] — eagerly constructed with a resolved prefs
/// instance. No separate `initialize()` step.
final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    fileStore: ref.watch(fileStoreProvider),
    dataStore: ref.watch(dataStoreProvider),
    prefs: ref.watch(sharedPreferencesProvider),
  );
});

/// Mutable sync state exposed to the UI.
final syncStateProvider = StateNotifierProvider<SyncStateNotifier, SyncState>((
  ref,
) {
  return SyncStateNotifier(ref);
});

/// Lightweight state for the sync indicator.
///
/// `isSyncing` is a snapshot of [SyncService.isSyncing] — refreshed at sync
/// start/end so the UI can rebuild reactively, but the service owns the
/// authoritative flag and is the one that short-circuits re-entrant calls.
class SyncState {
  const SyncState({
    this.isSyncing = false,
    this.pendingUploads = 0,
    this.lastSyncTime,
    this.lastResult,
  });

  final bool isSyncing;
  final int pendingUploads;
  final DateTime? lastSyncTime;
  final SyncResult? lastResult;

  SyncState copyWith({
    bool? isSyncing,
    int? pendingUploads,
    DateTime? lastSyncTime,
    SyncResult? lastResult,
  }) {
    return SyncState(
      isSyncing: isSyncing ?? this.isSyncing,
      pendingUploads: pendingUploads ?? this.pendingUploads,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      lastResult: lastResult ?? this.lastResult,
    );
  }
}

class SyncStateNotifier extends StateNotifier<SyncState> {
  SyncStateNotifier(this._ref) : super(const SyncState());

  final Ref _ref;

  /// Triggers a full sync cycle (upload pending + download changed).
  ///
  /// Re-entrancy is guarded by the service, not by [SyncState.isSyncing] —
  /// that way there's only one flag to keep in sync.
  ///
  /// Throttled by [AppConstants.syncThrottleDuration] — automatic triggers
  /// (app resume, connectivity restored, initial startup) can fire frequently,
  /// so we skip if we just synced. Pass `force: true` for user-initiated
  /// syncs (the manual icon tap) or post-login.
  Future<void> sync({bool force = false}) async {
    if (!force) {
      final last = state.lastSyncTime;
      if (last != null &&
          DateTime.now().difference(last) < AppConstants.syncThrottleDuration) {
        appLogger.d(
          'Sync: Throttled — last sync was '
          '${DateTime.now().difference(last).inSeconds}s ago',
        );
        return;
      }
    }

    final service = _ref.read(syncServiceProvider);
    final devices = _ref.read(deviceListProvider);

    // Mirror the service flag into state so the UI rebuilds when sync starts.
    state = state.copyWith(isSyncing: true);
    final result = await service.sync(devices);

    // Service returns null when it short-circuited (already syncing or
    // offline). Refresh the pending count but don't clobber lastResult /
    // lastSyncTime — nothing actually ran.
    if (result == null) {
      state = state.copyWith(
        isSyncing: service.isSyncing,
        pendingUploads: service.pendingUploadCount,
      );
      return;
    }

    state = state.copyWith(
      isSyncing: service.isSyncing,
      pendingUploads: service.pendingUploadCount,
      lastSyncTime: DateTime.now(),
      lastResult: result,
    );
  }

  /// Call after a local data entry to mark a file for upload,
  /// refresh the pending count, and immediately attempt a sync.
  Future<void> markForUpload(String deviceName, int cycle) async {
    final service = _ref.read(syncServiceProvider);
    await service.markForUpload(deviceName, cycle);
    state = state.copyWith(pendingUploads: service.pendingUploadCount);
    // Force-sync immediately on new data; skip the throttle and don't wait
    // for a connectivity event.
    unawaited(sync(force: true));
  }

  /// Refreshes the pending count from SharedPreferences (e.g. on init).
  void refreshPendingCount() {
    final service = _ref.read(syncServiceProvider);
    state = state.copyWith(pendingUploads: service.pendingUploadCount);
  }
}
