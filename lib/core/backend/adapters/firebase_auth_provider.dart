import 'package:cloud_firestore/cloud_firestore.dart';
// Hide firebase_auth's own `AuthProvider` so our port name resolves here.
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:terrasense/core/backend/ports/auth_provider.dart';
import 'package:terrasense/core/constants/app_constants.dart';
import 'package:terrasense/core/utils/app_logger.dart';

/// Firebase implementation of the [AuthProvider] port.
///
/// This is the template's default backend. All Firebase-specific knowledge
/// (FirebaseAuth, Google credential exchange, Firestore authorization check)
/// lives behind the port, so consumers never import firebase_auth.
class FirebaseAuthProvider implements AuthProvider {
  FirebaseAuthProvider({
    FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
    FirebaseFirestore? firestore,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn(),
       _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  final FirebaseFirestore _firestore;

  static AuthUser? _toAuthUser(User? user) {
    if (user == null) return null;
    return AuthUser(
      id: user.uid,
      email: user.email,
      displayName: user.displayName,
    );
  }

  @override
  AuthUser? get currentUser => _toAuthUser(_auth.currentUser);

  @override
  bool get isLoggedIn => _auth.currentUser != null;

  @override
  Stream<AuthUser?> get authStateChanges =>
      _auth.authStateChanges().map(_toAuthUser);

  @override
  Future<AuthUser?> signInWithGoogle() async {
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

      return _toAuthUser(user);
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
      appLogger.e('Error during Google sign-in', error: e, stackTrace: s);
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

  @override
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
