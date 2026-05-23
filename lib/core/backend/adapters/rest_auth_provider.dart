import 'package:terrasense/core/backend/ports/auth_provider.dart';

/// REST + JWT implementation of the [AuthProvider] port — STUB.
///
/// Exists to prove the port boundary holds: a second backend can be selected
/// via AppConstants.backend.auth = Backend.rest without touching any consumer.
/// To make it real:
///   1. Add an http client (e.g. `dio`) to pubspec.yaml.
///   2. Implement signInWithGoogle (POST the Google idToken to /auth/google),
///      signOut, currentUser, isLoggedIn, and an authStateChanges stream backed
///      by your token store (e.g. a StreamController fed on sign-in/out).
///   3. Map your user DTO into [AuthUser].
///
/// Kept as a pure stub (no http dependency) so the template analyzes cleanly.
class RestAuthProvider implements AuthProvider {
  static const _notImplemented =
      'RestAuthProvider not implemented — add an http client and implement '
      '(see file header)';

  @override
  AuthUser? get currentUser => throw UnimplementedError(_notImplemented);

  @override
  bool get isLoggedIn => throw UnimplementedError(_notImplemented);

  @override
  Stream<AuthUser?> get authStateChanges =>
      throw UnimplementedError(_notImplemented);

  @override
  Future<AuthUser?> signInWithGoogle() =>
      throw UnimplementedError(_notImplemented);

  @override
  Future<void> signOut() => throw UnimplementedError(_notImplemented);
}
