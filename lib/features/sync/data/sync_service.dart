import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:terrasense/core/utils/app_logger.dart';
import 'package:terrasense/features/devices/data/csv_utils.dart';
import 'package:terrasense/features/devices/data/firestore_service.dart';
import 'package:terrasense/features/devices/data/storage_service.dart';
import 'package:terrasense/features/devices/models/device.dart';

/// A single device+cycle waiting to be uploaded.
///
/// Persisted as a list of these objects in SharedPreferences (see
/// [SyncService]) so device names can safely contain `_<digits>` — the old
/// `"${deviceName}_${cycle}"` flat-key encoding was ambiguous.
@immutable
class PendingUpload {
  const PendingUpload({required this.deviceName, required this.cycle});

  factory PendingUpload.fromJson(Map<String, dynamic> json) {
    return PendingUpload(
      deviceName: json['deviceName'] as String,
      cycle: json['cycle'] as int,
    );
  }

  final String deviceName;
  final int cycle;

  Map<String, dynamic> toJson() => {
        'deviceName': deviceName,
        'cycle': cycle,
      };

  @override
  bool operator ==(Object other) =>
      other is PendingUpload &&
      other.deviceName == deviceName &&
      other.cycle == cycle;

  @override
  int get hashCode => Object.hash(deviceName, cycle);

  @override
  String toString() => '$deviceName#$cycle';
}

/// Smart sync service — downloads only changed files, uploads on connectivity.
///
/// Download: for each device, checks Firebase Storage metadata of the latest
/// cycle. Downloads only when remote is newer than local.
///
/// Upload: maintains a queue of pending uploads in SharedPreferences.
/// Flushes the queue whenever connectivity is available.
/// Resolves the on-disk path for a (deviceName, cycle) CSV. Injectable so
/// tests can swap [CsvUtils.getLocalFilePath] for a stub that points at a
/// real tmp file (or returns null).
typedef LocalPathResolver = Future<String?> Function(
  String deviceName,
  int cycle,
);

class SyncService {
  SyncService({
    required StorageService storage,
    required FirestoreService firestore,
    required SharedPreferences prefs,
    LocalPathResolver? localPathResolver,
  })  : _storage = storage,
        _firestore = firestore,
        _prefs = prefs,
        _resolveLocalPath = localPathResolver ?? CsvUtils.getLocalFilePath;

  final StorageService _storage;
  final FirestoreService _firestore;
  final SharedPreferences _prefs;
  final LocalPathResolver _resolveLocalPath;

  static const _pendingUploadsKey = 'pendingUploads';

  bool _isSyncing = false;

  // -------------------------------------------------------------------------
  // Upload queue
  // -------------------------------------------------------------------------

  /// Loads the pending-upload list. Tolerates and migrates the legacy
  /// `Map<String, bool>` encoding (key was `"${deviceName}_${cycle}"`) by
  /// best-effort splitting on the last `_`. Unparseable legacy keys are
  /// dropped.
  List<PendingUpload> _getPendingUploads() {
    final raw = _prefs.getString(_pendingUploadsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(PendingUpload.fromJson)
            .toList();
      }
      if (decoded is Map) {
        // Legacy "${deviceName}_${cycle}" => bool encoding. Migrate.
        final migrated = <PendingUpload>[];
        decoded.forEach((key, value) {
          if (value != true) return;
          final parsed = _parseLegacyKey(key.toString());
          if (parsed == null) {
            appLogger.w('Sync: Dropping unparseable legacy key "$key"');
            return;
          }
          migrated.add(parsed);
        });
        return migrated;
      }
    } on Exception catch (e, s) {
      appLogger.e(
        'Sync: Failed to decode pending uploads',
        error: e,
        stackTrace: s,
      );
    }
    return [];
  }

  Future<void> _savePendingUploads(List<PendingUpload> uploads) async {
    await _prefs.setString(
      _pendingUploadsKey,
      jsonEncode(uploads.map((u) => u.toJson()).toList()),
    );
  }

  /// Number of files waiting to be uploaded.
  int get pendingUploadCount => _getPendingUploads().length;

  /// Whether a sync operation is currently running.
  bool get isSyncing => _isSyncing;

  /// Marks a device+cycle for upload. Triggers upload immediately if possible.
  Future<void> markForUpload(String deviceName, int cycle) async {
    final pending = _getPendingUploads();
    final entry = PendingUpload(deviceName: deviceName, cycle: cycle);
    if (!pending.contains(entry)) {
      pending.add(entry);
      await _savePendingUploads(pending);
      appLogger.i('Sync: Marked $deviceName cycle $cycle for upload');
    }
  }

  /// Legacy decoder for the old `"${deviceName}_${cycle}"` flat-key format.
  /// Used only during one-time migration from the [Map<String, bool>] shape.
  static PendingUpload? _parseLegacyKey(String key) {
    final lastUnderscore = key.lastIndexOf('_');
    if (lastUnderscore < 1) return null;
    final cycle = int.tryParse(key.substring(lastUnderscore + 1));
    if (cycle == null) return null;
    return PendingUpload(
      deviceName: key.substring(0, lastUnderscore),
      cycle: cycle,
    );
  }

  // -------------------------------------------------------------------------
  // Smart sync — called on connectivity restored / app resume / manual
  // -------------------------------------------------------------------------

  /// Runs a full sync cycle: upload pending files, then download changed ones.
  ///
  /// Returns `null` when the sync was skipped (already running or offline),
  /// so callers can distinguish "didn't run" from "ran and changed nothing".
  Future<SyncResult?> sync(List<Device> devices) async {
    if (_isSyncing) {
      appLogger.d('Sync: Already in progress, skipping');
      return null;
    }
    _isSyncing = true;

    // Skip entirely if offline.
    final connectivity = await Connectivity().checkConnectivity();
    if (connectivity.contains(ConnectivityResult.none)) {
      appLogger.d('Sync: Offline, skipping');
      _isSyncing = false;
      return null;
    }

    appLogger.i('Sync: Starting sync cycle');

    var uploaded = 0;
    var downloaded = 0;

    try {
      uploaded = await _uploadPending();
      downloaded = await _downloadChanged(devices);
    } on Exception catch (e, s) {
      appLogger.e('Sync: Error during sync cycle', error: e, stackTrace: s);
    } finally {
      _isSyncing = false;
      appLogger.i(
        'Sync: Cycle complete — '
        'uploaded $uploaded, downloaded $downloaded',
      );
    }

    return SyncResult(uploaded: uploaded, downloaded: downloaded);
  }

  // -------------------------------------------------------------------------
  // Upload — flush the pending queue
  // -------------------------------------------------------------------------

  @visibleForTesting
  Future<int> uploadPendingForTest() => _uploadPending();

  Future<int> _uploadPending() async {
    final pending = _getPendingUploads();
    if (pending.isEmpty) {
      appLogger.d('Sync: No pending uploads');
      return 0;
    }

    appLogger.i('Sync: Uploading ${pending.length} pending file(s)');

    final succeeded = <PendingUpload>{};

    await Future.wait<void>(
      pending.map((entry) async {
        try {
          final localPath =
              await _resolveLocalPath(entry.deviceName, entry.cycle);
          if (localPath == null || !File(localPath).existsSync()) {
            // Don't drop the entry — the file may reappear (e.g. storage
            // permission glitch, transient FS error). Try again next sync.
            appLogger.w(
              'Sync: Local file missing for $entry — keeping in queue',
            );
            return;
          }
          final ok = await _storage.uploadCsv(
            localPath,
            entry.deviceName,
            entry.cycle,
          );
          if (ok) succeeded.add(entry);
        } on Exception catch (e, s) {
          appLogger.e(
            'Sync: Upload failed for $entry',
            error: e,
            stackTrace: s,
          );
        }
      }),
    );

    // Re-read in case markForUpload ran concurrently; remove only the entries
    // we actually uploaded. Failed entries (including missing local files)
    // stay queued for the next attempt.
    final updated = _getPendingUploads()
        .where((e) => !succeeded.contains(e))
        .toList();
    await _savePendingUploads(updated);

    return succeeded.length;
  }

  // -------------------------------------------------------------------------
  // Download — only files that changed (latest cycle per device)
  // -------------------------------------------------------------------------

  Future<int> _downloadChanged(List<Device> devices) async {
    var downloadedCount = 0;

    await Future.wait(
      devices.map((device) async {
        try {
          final latestCycle =
              await _firestore.getLatestCycleNumber(device.name);
          if (latestCycle == null) return;

          final remoteTime =
              await _storage.getFileUpdatedTime(device.name, latestCycle);
          if (remoteTime == null) return; // no remote file yet

          final localTime = await CsvUtils.getLocalFileModifiedTime(
            device.name,
            latestCycle,
          );

          // Download if no local file or remote is newer.
          if (localTime == null || remoteTime.isAfter(localTime)) {
            final localPath =
                await CsvUtils.getLocalFilePath(device.name, latestCycle);
            if (localPath == null) return;

            final file = await _storage.downloadCsv(
              localPath,
              device.name,
              latestCycle,
            );
            if (file != null) {
              downloadedCount++;
              appLogger.d(
                'Sync: Downloaded ${device.name} cycle $latestCycle',
              );
            }
          }
        } on Exception catch (e, s) {
          appLogger.e(
            'Sync: Download check failed for ${device.name}',
            error: e,
            stackTrace: s,
          );
        }
      }),
    );

    return downloadedCount;
  }
}

/// Result of a sync cycle.
class SyncResult {
  const SyncResult({this.uploaded = 0, this.downloaded = 0});

  final int uploaded;
  final int downloaded;

  bool get hadChanges => uploaded > 0 || downloaded > 0;
}
