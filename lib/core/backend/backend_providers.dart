import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrasense/core/backend/adapters/firebase_auth_provider.dart';
import 'package:terrasense/core/backend/adapters/firebase_data_store.dart';
import 'package:terrasense/core/backend/adapters/firebase_file_store.dart';
import 'package:terrasense/core/backend/adapters/noop_device_pairing.dart';
import 'package:terrasense/core/backend/adapters/reactive_ble_device_pairing.dart';
import 'package:terrasense/core/backend/adapters/rest_auth_provider.dart';
import 'package:terrasense/core/backend/adapters/rest_data_store.dart';
import 'package:terrasense/core/backend/adapters/rest_file_store.dart';
import 'package:terrasense/core/backend/ports/auth_provider.dart';
import 'package:terrasense/core/backend/ports/data_store.dart';
import 'package:terrasense/core/backend/ports/device_pairing.dart';
import 'package:terrasense/core/backend/ports/file_store.dart';
import 'package:terrasense/core/constants/app_constants.dart';

/// Composition root: selects backend adapters from [AppConstants.backend] and
/// exposes them to consumers as the port interface. This is the ONLY place that
/// knows which concrete backend is wired. Screens, router, and providers depend
/// on the port type, never on a specific adapter.
///
/// In tests, override these providers with fakes via ProviderScope.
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

/// Structured-record store (cycles in this product).
final dataStoreProvider = Provider<DataStore>((ref) {
  switch (AppConstants.backend.data) {
    case Backend.firebase:
      return FirebaseDataStore();
    case Backend.rest:
      return RestDataStore();
  }
});

/// File blob store (cycle CSVs in this product).
final fileStoreProvider = Provider<FileStore>((ref) {
  switch (AppConstants.backend.files) {
    case Backend.firebase:
      return FirebaseFileStore();
    case Backend.rest:
      return RestFileStore();
  }
});

/// Device-pairing transport (BLE/Wi-Fi-direct/...).
///
/// Gated by `AppConstants.featureFlags.ble`: when off, returns a no-op
/// adapter so the product never registers BLE permissions or carries the
/// transport dependency. Flip the flag and swap to a real adapter when
/// adding pairing.
final devicePairingProvider = Provider<DevicePairing>((ref) {
  if (!AppConstants.featureFlags.ble) {
    return const NoopDevicePairing();
  }
  return ReactiveBleDevicePairing();
});
