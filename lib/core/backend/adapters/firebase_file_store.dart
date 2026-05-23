import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:terrasense/core/backend/ports/file_store.dart';
import 'package:terrasense/core/constants/app_constants.dart';
import 'package:terrasense/core/utils/app_logger.dart';

/// Firebase Storage adapter for [FileStore].
/// All firebase_storage imports are confined to this file.
class FirebaseFileStore implements FileStore {
  FirebaseFileStore({FirebaseStorage? storage})
    : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  String _remotePath(String deviceName, int cycle) =>
      AppConstants.storagePath(deviceName, cycle);

  @override
  Future<bool> uploadCsv(String localPath, String deviceName, int cycle) async {
    final file = File(localPath);
    if (!file.existsSync()) {
      appLogger.e('Storage: File $localPath does not exist');
      return false;
    }

    final path = _remotePath(deviceName, cycle);
    try {
      await _storage.ref(path).putFile(file);
      appLogger.i('Storage: Uploaded cycle $cycle ($deviceName)');
      return true;
    } on FirebaseException catch (e, s) {
      appLogger.e(
        'Storage: Upload failed for cycle $cycle ($deviceName)',
        error: e,
        stackTrace: s,
      );
      return false;
    }
  }

  @override
  Future<File?> downloadCsv(
    String localPath,
    String deviceName,
    int cycle,
  ) async {
    final path = _remotePath(deviceName, cycle);
    final file = File(localPath);

    try {
      await _storage.ref(path).writeToFile(file);
      appLogger.i('Storage: Downloaded cycle $cycle ($deviceName)');
      return file;
    } on FirebaseException catch (e, s) {
      if (e.code == 'object-not-found') {
        appLogger.d('Storage: File not found at $path');
      } else {
        appLogger.e(
          'Storage: Download failed for cycle $cycle ($deviceName)',
          error: e,
          stackTrace: s,
        );
      }
      return null;
    }
  }

  @override
  Future<DateTime?> getFileUpdatedTime(String deviceName, int cycle) async {
    final path = _remotePath(deviceName, cycle);
    try {
      final metadata = await _storage.ref(path).getMetadata();
      return metadata.updated;
    } on FirebaseException catch (e, s) {
      if (e.code != 'object-not-found') {
        appLogger.e(
          'Storage: Metadata error for cycle $cycle ($deviceName)',
          error: e,
          stackTrace: s,
        );
      }
      return null;
    }
  }
}
