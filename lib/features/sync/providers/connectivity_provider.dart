import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Streams the current connectivity status.
final connectivityProvider = StreamProvider<List<ConnectivityResult>>((ref) {
  return Connectivity().onConnectivityChanged;
});

/// Whether the device currently has network access (wifi or mobile).
final hasConnectivityProvider = Provider<bool>((ref) {
  final connectivity = ref.watch(connectivityProvider);
  return connectivity.when(
    data: (results) => results.any(
      (r) => r == ConnectivityResult.wifi || r == ConnectivityResult.mobile,
    ),
    loading: () => true, // assume connected until proven otherwise
    error: (_, __) => false,
  );
});
