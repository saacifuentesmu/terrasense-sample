/// Backend-neutral auth contract (a "port" in ports-and-adapters).
///
/// Screens, the router, and providers depend on THIS interface, never on
/// FirebaseAuth, a REST client, or any vendor SDK. Each backend (Firebase,
/// REST, Cognito, ...) ships an adapter that implements it. Swapping backends =
/// swapping the adapter selected in core/backend/backend_providers.dart, with
/// no change to consumers.
///
/// MUST NOT import firebase_auth or any vendor SDK.
library;

/// Vendor-neutral representation of an authenticated user.
///
/// Adapters map their native user (Firebase `User`, a REST DTO, ...) into this.
class AuthUser {
  const AuthUser({required this.id, this.email, this.displayName});

  final String id;
  final String? email;
  final String? displayName;
}

/// Thrown when a user authenticates successfully but is not authorized to use
/// the app (e.g. backend access rules deny them). Adapters sign the user out
/// before throwing.
class UnauthorizedUserException implements Exception {
  const UnauthorizedUserException(this.email);
  final String? email;

  @override
  String toString() => 'UnauthorizedUserException: $email';
}

abstract interface class AuthProvider {
  /// The currently signed-in user, or null.
  AuthUser? get currentUser;

  /// Whether a user is currently signed in.
  bool get isLoggedIn;

  /// Emits on sign-in / sign-out. Drives the router's auth-aware redirects.
  Stream<AuthUser?> get authStateChanges;

  /// Federated Google sign-in. Resolves to null when the user cancels.
  /// Throws [UnauthorizedUserException] if authenticated but not authorized.
  Future<AuthUser?> signInWithGoogle();

  /// Clear the session locally and remotely where applicable.
  Future<void> signOut();
}
