import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terrasense/features/devices/data/firestore_service.dart';
import 'package:terrasense/features/devices/models/cycle.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late FirestoreService service;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    service = FirestoreService(firestore: fakeFirestore);
  });

  group('getCycles', () {
    test('returns empty map when no document exists', () async {
      final result = await service.getCycles('Iglú 1');
      expect(result, isEmpty);
    });

    test('returns cycles from existing document', () async {
      await fakeFirestore.collection('igloos').doc('Iglú 1').set({
        'ciclos': {
          '1314': {
            'startDate': '2026-01-15T00:00:00.000',
            'bolsas': 750,
          },
          '1315': {
            'startDate': '2026-02-20T00:00:00.000',
            'bolsas': 800,
          },
        },
      });

      final result = await service.getCycles('Iglú 1');

      expect(result.length, 2);
      expect(result[1314]!.bags, 750);
      expect(result[1315]!.bags, 800);
      expect(result[1314]!.startDate, DateTime.parse('2026-01-15'));
    });

    test('skips entries with invalid cycle number', () async {
      await fakeFirestore.collection('igloos').doc('Iglú 1').set({
        'ciclos': {
          'abc': {
            'startDate': '2026-01-15T00:00:00.000',
            'bolsas': 750,
          },
          '1314': {
            'startDate': '2026-01-15T00:00:00.000',
            'bolsas': 750,
          },
        },
      });

      final result = await service.getCycles('Iglú 1');
      expect(result.length, 1);
      expect(result.containsKey(1314), isTrue);
    });

    test('skips entries with missing startDate', () async {
      await fakeFirestore.collection('igloos').doc('Iglú 1').set({
        'ciclos': {
          '1314': {'bolsas': 750},
        },
      });

      final result = await service.getCycles('Iglú 1');
      expect(result, isEmpty);
    });
  });

  group('createOrUpdateCycle', () {
    test('creates cycle and updates summary', () async {
      final cycle = Cycle(
        number: 1314,
        startDate: DateTime(2026, 1, 15),
        bags: 750,
      );

      final ok = await service.createOrUpdateCycle('Iglú 1', cycle);

      expect(ok, isTrue);

      // Verify main doc.
      final doc =
          await fakeFirestore.collection('igloos').doc('Iglú 1').get();
      final cycleData =
          (doc.data()!['ciclos'] as Map)['1314'] as Map<String, dynamic>;
      expect(cycleData['bolsas'], 750);

      // Verify summary doc.
      final summary =
          await fakeFirestore.collection('meta').doc('latest').get();
      final summaryData =
          summary.data()!['Iglú 1'] as Map<String, dynamic>;
      expect(summaryData['number'], 1314);
      expect(summaryData['bolsas'], 750);
    });

    test('merges with existing cycles', () async {
      await fakeFirestore.collection('igloos').doc('Iglú 1').set({
        'ciclos': {
          '1313': {
            'startDate': '2025-12-01T00:00:00.000',
            'bolsas': 700,
          },
        },
      });

      final cycle = Cycle(
        number: 1314,
        startDate: DateTime(2026, 1, 15),
        bags: 750,
      );

      await service.createOrUpdateCycle('Iglú 1', cycle);

      final doc =
          await fakeFirestore.collection('igloos').doc('Iglú 1').get();
      final cycles = doc.data()!['ciclos'] as Map;
      expect(cycles.length, 2);
      expect(cycles.containsKey('1313'), isTrue);
      expect(cycles.containsKey('1314'), isTrue);
    });
  });

  group('getLatestCycles', () {
    test('returns empty map when no summary exists', () async {
      final result = await service.getLatestCycles();
      expect(result, isEmpty);
    });

    test('returns latest cycles from summary doc', () async {
      await fakeFirestore.collection('meta').doc('latest').set({
        'Iglú 1': {
          'number': 1314,
          'startDate': '2026-01-15T00:00:00.000',
          'bolsas': 750,
        },
        'Iglú 2': {
          'number': 1320,
          'startDate': '2026-02-01T00:00:00.000',
          'bolsas': 800,
        },
      });

      final result = await service.getLatestCycles();

      expect(result.length, 2);
      expect(result['Iglú 1']!.number, 1314);
      expect(result['Iglú 2']!.number, 1320);
    });
  });

  group('getAvailableCycleNumbers', () {
    test('returns sorted descending cycle numbers', () async {
      await fakeFirestore.collection('igloos').doc('Iglú 1').set({
        'ciclos': {
          '1312': {
            'startDate': '2025-11-01T00:00:00.000',
            'bolsas': 600,
          },
          '1314': {
            'startDate': '2026-01-15T00:00:00.000',
            'bolsas': 750,
          },
          '1313': {
            'startDate': '2025-12-01T00:00:00.000',
            'bolsas': 700,
          },
        },
      });

      final numbers =
          await service.getAvailableCycleNumbers('Iglú 1');
      expect(numbers, [1314, 1313, 1312]);
    });
  });

  group('getLatestCycleNumber', () {
    test('returns null for empty device', () async {
      final result = await service.getLatestCycleNumber('Iglú 1');
      expect(result, isNull);
    });

    test('returns highest cycle number', () async {
      await fakeFirestore.collection('igloos').doc('Iglú 1').set({
        'ciclos': {
          '1312': {
            'startDate': '2025-11-01T00:00:00.000',
            'bolsas': 600,
          },
          '1314': {
            'startDate': '2026-01-15T00:00:00.000',
            'bolsas': 750,
          },
        },
      });

      final result = await service.getLatestCycleNumber('Iglú 1');
      expect(result, 1314);
    });
  });
}
