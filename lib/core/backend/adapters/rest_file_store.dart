import 'dart:io';

import 'package:terrasense/core/backend/ports/file_store.dart';

/// REST adapter stub for [FileStore].
///
/// Fully typed against the port so the composition root compiles when
/// `AppConstants.backend.files == Backend.rest`. Replace each method with a
/// real multipart upload / signed-URL download against your service.
class RestFileStore implements FileStore {
  @override
  Future<bool> uploadCsv(String localPath, String deviceName, int cycle) {
    throw UnimplementedError('RestFileStore.uploadCsv: not implemented');
  }

  @override
  Future<File?> downloadCsv(String localPath, String deviceName, int cycle) {
    throw UnimplementedError('RestFileStore.downloadCsv: not implemented');
  }

  @override
  Future<DateTime?> getFileUpdatedTime(String deviceName, int cycle) {
    throw UnimplementedError(
      'RestFileStore.getFileUpdatedTime: not implemented',
    );
  }
}
