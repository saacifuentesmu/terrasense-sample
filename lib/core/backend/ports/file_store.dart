/// Backend-neutral file blob contract (a "port" in ports-and-adapters).
///
/// Used by the sync engine to push/pull CSV files. Each backend ships an
/// adapter (Firebase Storage, S3, Azure Blob, ...). Consumers depend on this
/// port — not firebase_storage — so swapping providers = swapping the adapter
/// selected in core/backend/backend_providers.dart.
///
/// Methods are domain-shaped (cycle CSVs for the TerraSense product). The
/// remote path is internal to the adapter (built from the same
/// `AppConstants.storagePath` pattern across backends so two adapters can
/// access the same bucket if needed).
///
/// MUST NOT import firebase_storage or any vendor SDK.
library;

import 'dart:io';

abstract interface class FileStore {
  /// Uploads the local CSV at [localPath] for the given device/cycle.
  /// Returns true on success, false on a known/handled failure.
  Future<bool> uploadCsv(String localPath, String deviceName, int cycle);

  /// Downloads the remote CSV for [deviceName] / [cycle] to [localPath].
  /// Returns the written [File] on success, null when the remote file is
  /// missing or the download failed.
  Future<File?> downloadCsv(String localPath, String deviceName, int cycle);

  /// Last-modified time of the remote CSV, or null if missing / unavailable.
  /// Used by the sync engine to decide whether to re-download.
  Future<DateTime?> getFileUpdatedTime(String deviceName, int cycle);
}
