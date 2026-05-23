import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:terrasense/features/auth/providers/auth_providers.dart';
import 'package:terrasense/features/devices/data/firestore_service.dart';
import 'package:terrasense/features/devices/providers/device_providers.dart';

class _MockUser extends Mock implements User {}

void main() {
  group('allDevicesLatestCycleProvider', () {
    /// Builds a container with an authenticated user and a firestore-backed
    /// FirestoreService. The auth override emits a single non-null user and
    /// then the stream closes — this transitions [authStateProvider] from
    /// AsyncLoading → AsyncData<User?> once and stays there.
    ProviderContainer makeAuthenticatedContainer(
      FakeFirebaseFirestore fake,
    ) {
      return ProviderContainer(
        overrides: [
          firestoreServiceProvider.overrideWithValue(
            FirestoreService(firestore: fake),
          ),
          authStateProvider.overrideWith(
            (ref) => Stream<User?>.fromIterable([_MockUser()]),
          ),
        ],
      );
    }

    test('returns summary directly when meta/latest is populated', () async {
      final fake = FakeFirebaseFirestore();
      await fake.collection('meta').doc('latest').set({
        'Iglú 1': {
          'number': 1314,
          'startDate': '2026-01-15T00:00:00.000',
          'bolsas': 750,
        },
      });

      final container = makeAuthenticatedContainer(fake);
      addTearDown(container.dispose);

      // Wait for the auth stream to emit, then read the provider — at this
      // point the watch-driven re-eval has settled.
      await container.read(authStateProvider.future);
      final result =
          await container.read(allDevicesLatestCycleProvider.future);

      expect(result.keys, contains('Iglú 1'));
      expect(result['Iglú 1']!.number, 1314);
      expect(result['Iglú 1']!.bags, 750);
    });

    test(
        'falls back to per-device reads and seeds meta/latest when summary '
        'is empty', () async {
      final fake = FakeFirebaseFirestore();
      // No meta/latest doc. Seed one device with cycles directly.
      await fake.collection('igloos').doc('Iglú 1').set({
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

      final container = makeAuthenticatedContainer(fake);
      addTearDown(container.dispose);

      await container.read(authStateProvider.future);
      final result =
          await container.read(allDevicesLatestCycleProvider.future);

      // Picked the latest cycle (1315) from the per-device fallback.
      expect(result['Iglú 1']!.number, 1315);
      expect(result['Iglú 1']!.bags, 800);

      // Side effect: meta/latest was seeded so the next call hits the fast
      // path.
      final summaryDoc =
          await fake.collection('meta').doc('latest').get();
      expect(summaryDoc.exists, isTrue);
      final summary = summaryDoc.data()!;
      expect(summary['Iglú 1'], isNotNull);
      expect((summary['Iglú 1']! as Map)['number'], 1315);
    });
  });
}
