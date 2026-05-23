import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:terrasense/core/constants/app_constants.dart';
import 'package:terrasense/core/utils/app_logger.dart';

/// Exception thrown when the user authenticates successfully but is not
/// authorized to access the app's Firestore data.
class UnauthorizedUserException implements Exception {
  const UnauthorizedUserException(this.email);
  final String? email;

  @override
  String toString() => 'UnauthorizedUserException: $email';
}

class AuthService {
  AuthService({
    FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn(),
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  final FirebaseFirestore _firestore;

  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => currentUser != null;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Signs in with Google and verifies the account has Firestore access.
  ///
  /// Throws [UnauthorizedUserException] if the user authenticates but
  /// Firestore denies access. In that case the user is automatically
  /// signed out.
  Future<User?> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        appLogger.i('Google sign-in aborted by user');
        return null;
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;
      appLogger.i('Signed in: ${user?.email}');

      // Verify the account is authorized by testing a Firestore read.
      if (user != null && !await verifyFirestoreAccess()) {
        appLogger.w('Auth: ${user.email} not authorized — signing out');
        await signOut();
        throw UnauthorizedUserException(user.email);
      }

      return user;
    } on UnauthorizedUserException {
      rethrow;
    } on FirebaseAuthException catch (e, s) {
      appLogger.e(
        'FirebaseAuthException during sign-in',
        error: e,
        stackTrace: s,
      );
      return null;
    } on Exception catch (e, s) {
      appLogger.e(
        'Error during Google sign-in',
        error: e,
        stackTrace: s,
      );
      return null;
    }
  }

  /// Attempts a lightweight Firestore read to confirm the user is authorized.
  ///
  /// Exposed for tests that exercise the unauthorized branch without driving
  /// the full Google Sign-In flow.
  @visibleForTesting
  Future<bool> verifyFirestoreAccess() async {
    try {
      await _firestore
          .collection(AppConstants.firestoreMetaCollection)
          .doc(AppConstants.firestoreLatestDoc)
          .get();
      return true;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') return false;
      // Other errors (network, etc.) — give benefit of the doubt.
      appLogger.w('Auth: Firestore verification inconclusive', error: e);
      return true;
    }
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
      appLogger.i('User signed out');
    } on Exception catch (e, s) {
      appLogger.e('Error during sign out', error: e, stackTrace: s);
    }
  }
}
