import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrasense/core/utils/app_logger.dart';
import 'package:terrasense/features/sync/providers/connectivity_provider.dart';
import 'package:terrasense/features/sync/providers/sync_providers.dart';

/// Invisible widget that sits near the top of the widget tree.
///
/// It listens for two triggers and kicks off a sync cycle:
///   1. Connectivity restored (wifi/mobile detected after being offline).
///   2. App resumed from background (operator walks back to main building).
///
/// Also runs an initial sync on first build.
class SyncController extends ConsumerStatefulWidget {
  const SyncController({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<SyncController> createState() => _SyncControllerState();
}

class _SyncControllerState extends ConsumerState<SyncController>
    with WidgetsBindingObserver {
  bool _wasOffline = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  bool get _isAuthenticated =>
      FirebaseAuth.instance.currentUser != null;

  Future<void> _init() async {
    // SyncService is eagerly constructed with a resolved SharedPreferences
    // (overridden in main.dart), so no async init step is needed here.
    ref.read(syncStateProvider.notifier).refreshPendingCount();
    _initialized = true;

    // Trigger the initial sync once the first frame has rendered, rather
    // than a fixed delay. Avoids racing the UI on slower devices and
    // wasted wait on faster ones.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isAuthenticated) {
        appLogger.d('Sync: Initial sync on startup');
        ref.read(syncStateProvider.notifier).sync();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // -----------------------------------------------------------------------
  // Trigger 2: App resumed from background
  // -----------------------------------------------------------------------

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _initialized &&
        _isAuthenticated) {
      appLogger.d('Sync: App resumed — triggering sync');
      ref.read(syncStateProvider.notifier).sync();
    }
  }

  @override
  Widget build(BuildContext context) {
    // -----------------------------------------------------------------------
    // Trigger 1: Connectivity restored
    // -----------------------------------------------------------------------
    final hasConnectivity = ref.watch(hasConnectivityProvider);

    if (!hasConnectivity) {
      _wasOffline = true;
    } else if (_wasOffline && _initialized && _isAuthenticated) {
      _wasOffline = false;
      appLogger.d('Sync: Connectivity restored — triggering sync');
      // Use addPostFrameCallback to avoid triggering during build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(syncStateProvider.notifier).sync();
        }
      });
    }

    return widget.child;
  }
}
