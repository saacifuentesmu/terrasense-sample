import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrasense/core/backend/adapters/firebase_auth_provider.dart';
import 'package:terrasense/core/backend/adapters/rest_auth_provider.dart';
import 'package:terrasense/core/backend/ports/auth_provider.dart';
import 'package:terrasense/core/constants/app_constants.dart';

/// Composition root: selects backend adapters from [AppConstants.backend] and
/// exposes them to consumers as the port interface. This is the ONLY place that
/// knows which concrete backend is wired. Screens, router, and providers depend
/// on [AuthProvider], never on a specific adapter.
///
/// In tests, override this provider with a fake AuthProvider via ProviderScope.
final authProvider = Provider<AuthProvider>((ref) {
  switch (AppConstants.backend.auth) {
    case Backend.firebase:
      return FirebaseAuthProvider();
    case Backend.rest:
      return RestAuthProvider();
  }
});

/// Streams the current auth state (sign-in / sign-out).
/// Emits null when signed out, an [AuthUser] when signed in.
final authStateProvider = StreamProvider<AuthUser?>((ref) {
  return ref.watch(authProvider).authStateChanges;
});
