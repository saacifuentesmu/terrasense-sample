import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mocktail/mocktail.dart';
import 'package:terrasense/features/auth/data/auth_service.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}

class _MockGoogleSignIn extends Mock implements GoogleSignIn {}

/// These tests cover the Firestore-authorization branch of [AuthService] —
/// the slice that decides whether an authenticated Google user is allowed
/// to use the app.
///
/// The full `signInWithGoogle()` path can't be driven in tests without
/// stubbing FirebaseAuth + GoogleSignIn (heavy mocks, brittle). The
/// authorization check itself is the unique product logic, and it's now
/// exposed via [AuthService.verifyFirestoreAccess].
void main() {
  group('UnauthorizedUserException', () {
    test('toString includes the email', () {
      const e = UnauthorizedUserException('bad@example.com');
      expect(e.toString(), contains('bad@example.com'));
    });
  });

  group('verifyFirestoreAccess', () {
    test('returns true when the meta/latest doc is readable', () async {
      final fake = FakeFirebaseFirestore();
      final service = AuthService(
        firestore: fake,
        auth: _MockFirebaseAuth(),
        googleSignIn: _MockGoogleSignIn(),
      );

      expect(await service.verifyFirestoreAccess(), isTrue);
    });

    // Note: we deliberately do NOT test the "permission-denied → false"
    // path here. Production catches `FirebaseException(code:
    // 'permission-denied')`, but fake_cloud_firestore throws a generic
    // `Exception` when its security rules deny a read — a test built on that
    // would exercise the wrong branch and give false confidence. The
    // permission-denied path needs an integration test against a real (or
    // emulated) Firestore.
  });
}
