import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrasense/core/extensions/extensions.dart';
import 'package:terrasense/features/sync/providers/sync_providers.dart';

/// Small icon button for the AppBar that shows sync status.
///
/// - Spinning icon while syncing
/// - Badge with pending count when uploads are queued
/// - Tap to trigger a manual sync
class SyncStatusIcon extends ConsumerWidget {
  const SyncStatusIcon({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncState = ref.watch(syncStateProvider);

    return IconButton(
      tooltip: _tooltip(context, syncState),
      onPressed: syncState.isSyncing
          ? null
          : () => ref.read(syncStateProvider.notifier).sync(force: true),
      icon: Badge(
        isLabelVisible: syncState.pendingUploads > 0,
        label: Text('${syncState.pendingUploads}'),
        child: syncState.isSyncing
            ? const _SpinningIcon()
            : const Icon(Icons.cloud_done_outlined),
      ),
    );
  }

  String _tooltip(BuildContext context, SyncState state) {
    final l = context.l10n;
    if (state.isSyncing) return l.syncing;
    if (state.pendingUploads > 0) {
      return l.pendingUploadsCount(state.pendingUploads);
    }
    if (state.lastSyncTime != null) {
      final ago = DateTime.now().difference(state.lastSyncTime!);
      if (ago.inMinutes < 1) return l.syncedJustNow;
      return l.syncedMinAgo(ago.inMinutes);
    }
    return l.tapToSync;
  }
}

class _SpinningIcon extends StatefulWidget {
  const _SpinningIcon();

  @override
  State<_SpinningIcon> createState() => _SpinningIconState();
}

class _SpinningIconState extends State<_SpinningIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: const Icon(Icons.sync),
    );
  }
}
