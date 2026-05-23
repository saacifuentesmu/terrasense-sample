import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:terrasense/features/sync/data/sync_service.dart';

import '../../../helpers/mock_services.dart';

void main() {
  late MockFileStore mockFileStore;
  late MockDataStore mockDataStore;
  late SharedPreferences prefs;
  late SyncService service;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    mockFileStore = MockFileStore();
    mockDataStore = MockDataStore();
    service = SyncService(
      fileStore: mockFileStore,
      dataStore: mockDataStore,
      prefs: prefs,
    );
  });

  group('markForUpload', () {
    test('increments pending upload count', () async {
      expect(service.pendingUploadCount, 0);

      await service.markForUpload('Iglú 1', 1314);
      expect(service.pendingUploadCount, 1);

      await service.markForUpload('Iglú 2', 1320);
      expect(service.pendingUploadCount, 2);
    });

    test('does not duplicate same device+cycle', () async {
      await service.markForUpload('Iglú 1', 1314);
      await service.markForUpload('Iglú 1', 1314);
      expect(service.pendingUploadCount, 1);
    });

    test('persists pending uploads across instances', () async {
      await service.markForUpload('Iglú 1', 1314);

      final service2 = SyncService(
        fileStore: mockFileStore,
        dataStore: mockDataStore,
        prefs: prefs,
      );
      expect(service2.pendingUploadCount, 1);
    });

    test(
      'handles device names containing _<digits> without collision',
      () async {
        // Device name + cycle must round-trip distinctly even when the name
        // ends in `_<digits>` (`"Sensor_3" + 12` vs `"Sensor" + 3_12`).
        await service.markForUpload('Sensor_3', 12);
        await service.markForUpload('Sensor', 3);
        expect(service.pendingUploadCount, 2);
      },
    );

    test('migrates legacy Map<String,bool> encoding on read', () async {
      // Seed prefs with the old format. The service should read it, recover
      // the (deviceName, cycle) pairs by splitting on the last _, and
      // re-persist as the new list shape on the next write.
      SharedPreferences.setMockInitialValues({
        'pendingUploads': jsonEncode({
          'Iglú 1_1314': true,
          'Iglú 2_1320': true,
          'noUnderscoreKey': true, // unparseable → dropped
        }),
      });
      final prefs2 = await SharedPreferences.getInstance();
      final migrated = SyncService(
        fileStore: mockFileStore,
        dataStore: mockDataStore,
        prefs: prefs2,
      );
      expect(migrated.pendingUploadCount, 2);

      // After a write, the on-disk shape should be the new list format.
      await migrated.markForUpload('Iglú 3', 1330);
      final raw = prefs2.getString('pendingUploads');
      expect(raw, isNotNull);
      final decoded = jsonDecode(raw!);
      expect(decoded, isA<List<dynamic>>());
      expect((decoded as List).length, 3);
    });
  });

  group('isSyncing', () {
    test('starts as false', () {
      expect(service.isSyncing, isFalse);
    });
  });

  group('SyncResult', () {
    test('hadChanges is true when uploads > 0', () {
      const result = SyncResult(uploaded: 1);
      expect(result.hadChanges, isTrue);
    });

    test('hadChanges is true when downloads > 0', () {
      const result = SyncResult(downloaded: 1);
      expect(result.hadChanges, isTrue);
    });

    test('hadChanges is false when both are 0', () {
      const result = SyncResult();
      expect(result.hadChanges, isFalse);
    });
  });

  group('_uploadPending', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('sync_service_test_');
    });

    tearDown(() async {
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    /// Builds a service with an injected resolver that maps each
    /// (deviceName, cycle) to a path inside [tempDir]. The file is
    /// created on disk so File.existsSync() succeeds.
    Future<SyncService> buildServiceWithFiles(
      List<(String, int)> entries, {
      bool createFiles = true,
    }) async {
      for (final (name, cycle) in entries) {
        if (createFiles) {
          File(
            '${tempDir.path}/${name}_$cycle.csv',
          ).writeAsStringSync('header\nrow');
        }
      }
      return SyncService(
        fileStore: mockFileStore,
        dataStore: mockDataStore,
        prefs: prefs,
        localPathResolver: (name, cycle) async =>
            '${tempDir.path}/${name}_$cycle.csv',
      );
    }

    test('removes successful uploads from queue, keeps failures', () async {
      final svc = await buildServiceWithFiles([
        ('Iglú 1', 1314),
        ('Iglú 2', 1320),
      ]);
      await svc.markForUpload('Iglú 1', 1314);
      await svc.markForUpload('Iglú 2', 1320);
      expect(svc.pendingUploadCount, 2);

      // Iglú 1 succeeds, Iglú 2 fails.
      when(
        () => mockFileStore.uploadCsv(any(), 'Iglú 1', 1314),
      ).thenAnswer((_) async => true);
      when(
        () => mockFileStore.uploadCsv(any(), 'Iglú 2', 1320),
      ).thenAnswer((_) async => false);

      final uploaded = await svc.uploadPendingForTest();
      expect(uploaded, 1);
      expect(svc.pendingUploadCount, 1);

      // Verify the retained entry is the failed one.
      final raw = prefs.getString('pendingUploads')!;
      final decoded = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      expect(decoded, hasLength(1));
      expect(decoded.first['deviceName'], 'Iglú 2');
      expect(decoded.first['cycle'], 1320);
    });

    test('retains queue entry when local file is missing', () async {
      // Intentionally do NOT create the file on disk. The entry must stay
      // queued so a transient FS error doesn't silently drop pending uploads.
      final svc = await buildServiceWithFiles([
        ('Iglú 1', 1314),
      ], createFiles: false);
      await svc.markForUpload('Iglú 1', 1314);
      expect(svc.pendingUploadCount, 1);

      final uploaded = await svc.uploadPendingForTest();
      expect(uploaded, 0);
      expect(svc.pendingUploadCount, 1);
      verifyNever(() => mockFileStore.uploadCsv(any(), any(), any()));
    });

    test('retains queue entry when uploadCsv throws', () async {
      final svc = await buildServiceWithFiles([('Iglú 1', 1314)]);
      await svc.markForUpload('Iglú 1', 1314);

      when(
        () => mockFileStore.uploadCsv(any(), any(), any()),
      ).thenThrow(Exception('network error'));

      final uploaded = await svc.uploadPendingForTest();
      expect(uploaded, 0);
      expect(svc.pendingUploadCount, 1);
    });
  });
}
