import 'dart:io';

import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:terrasense/core/constants/app_constants.dart';
import 'package:terrasense/core/utils/app_logger.dart';

class CsvUtils {
  /// Standard CSV headers — order must match CsvRow.toList().
  static const List<String> headers = AppConstants.csvHeaders;

  static const _eol = '\r\n';
  static const _converter = ListToCsvConverter();

  /// Returns the local file path for a device + cycle CSV.
  static Future<String?> getLocalFilePath(
    String deviceName,
    int cycle,
  ) async {
    try {
      final dir = await getExternalStorageDirectory();
      if (dir == null) {
        appLogger.w('CSV: External storage directory is null');
        return null;
      }
      return '${dir.path}/${AppConstants.csvFileName(deviceName, cycle)}';
    } on Exception catch (e, s) {
      appLogger.e(
        'CSV: Error getting storage path',
        error: e,
        stackTrace: s,
      );
      return null;
    }
  }

  /// Last modified time of the local CSV file.
  static Future<DateTime?> getLocalFileModifiedTime(
    String deviceName,
    int cycle,
  ) async {
    final path = await getLocalFilePath(deviceName, cycle);
    if (path == null) return null;
    final file = File(path);
    try {
      if (file.existsSync()) return file.lastModifiedSync();
      return null;
    } on Exception catch (e, s) {
      appLogger.e(
        'CSV: Error getting modified time for $path',
        error: e,
        stackTrace: s,
      );
      return null;
    }
  }

  /// Appends a row to the CSV, creating the file with headers if
  /// it doesn't exist.
  static Future<void> appendRow(
    String deviceName,
    int cycle,
    List<String> dataRow,
  ) async {
    final path = await getLocalFilePath(deviceName, cycle);
    if (path == null) {
      throw Exception('Failed to get storage path for CSV.');
    }

    final file = File(path);
    final exists = file.existsSync();
    final buf = StringBuffer();

    if (!exists) {
      file.parent.createSync(recursive: true);
      buf
        ..write(_converter.convert([headers]))
        ..write(_eol);
    }

    // Pad or truncate row to match header count.
    final row = List<String>.of(dataRow);
    while (row.length < headers.length) {
      row.add('');
    }
    if (row.length > headers.length) {
      row.removeRange(headers.length, row.length);
    }

    buf
      ..write(_converter.convert([row]))
      ..write(_eol);

    await file.writeAsString(
      buf.toString(),
      mode: exists ? FileMode.append : FileMode.write,
      flush: true,
    );
    appLogger.d('CSV: Wrote row to $path');
  }

  /// Creates an empty CSV with headers if it doesn't exist.
  static Future<void> createWithHeaders(
    String deviceName,
    int cycle,
  ) async {
    final path = await getLocalFilePath(deviceName, cycle);
    if (path == null) {
      throw Exception('Failed to get storage path for CSV.');
    }

    final file = File(path);
    if (file.existsSync()) return;

    file.parent.createSync(recursive: true);
    final csv = '${_converter.convert([headers])}$_eol';
    await file.writeAsString(csv, flush: true);
    appLogger.i('CSV: Created file with headers at $path');
  }

  /// Reads all rows from the CSV (including header row).
  static Future<List<List<String>>> readAll(
    String deviceName,
    int cycle,
  ) async {
    final path = await getLocalFilePath(deviceName, cycle);
    if (path == null) return [];

    final file = File(path);
    if (!file.existsSync()) return [];

    try {
      final content = await file.readAsString();
      if (content.trim().isEmpty) return [headers];

      const parser = CsvToListConverter(shouldParseNumbers: false);
      return parser
          .convert(content)
          .map((row) => row.map((c) => c.toString()).toList())
          .toList();
    } on Exception catch (e, s) {
      appLogger.e(
        'CSV: Error reading $path',
        error: e,
        stackTrace: s,
      );
      return [];
    }
  }
}
