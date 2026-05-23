import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:terrasense/core/extensions/extensions.dart';
import 'package:terrasense/core/l10n/app_localizations.dart';
import 'package:terrasense/features/auth/providers/auth_providers.dart';
import 'package:terrasense/features/devices/models/cycle.dart';
import 'package:terrasense/features/devices/providers/device_providers.dart';
import 'package:terrasense/features/sync/presentation/sync_status_icon.dart';

class DeviceListScreen extends ConsumerWidget {
  const DeviceListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devices = ref.watch(deviceListProvider);
    final allCyclesAsync = ref.watch(allDevicesLatestCycleProvider);
    final l = context.l10n;

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: Image.asset('assets/images/icon.png'),
        ),
        title: Text(l.appTitle),
        actions: [
          const SyncStatusIcon(),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: l.settings,
            onPressed: () => context.push('/settings'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: l.logout,
            onPressed: () async {
              await ref.read(authProvider).signOut();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Await the new fetch so the spinner stays visible until data lands.
          ref.invalidate(allDevicesLatestCycleProvider);
          await ref.read(allDevicesLatestCycleProvider.future);
        },
        child: allCyclesAsync.when(
          // AlwaysScrollable so the pull gesture works even when the list is
          // shorter than the viewport (RefreshIndicator needs a scrollable).
          data: (allCycles) => ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: devices.length,
            itemBuilder: (context, index) {
              final device = devices[index];
              final latest = allCycles[device.name];
              return _DeviceCard(
                deviceName: device.name,
                deviceId: device.id,
                latestCycle: latest,
              );
            },
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          // Scrollable so pull-to-refresh still works from the error state.
          error: (_, __) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.7,
                child: Center(child: Text(l.errorLoadingCycles)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({
    required this.deviceName,
    required this.deviceId,
    this.latestCycle,
  });

  final String deviceName;
  final String deviceId;
  final Cycle? latestCycle;

  String _titleLine() {
    if (latestCycle != null) {
      return '$deviceName [${latestCycle!.number}]';
    }
    return deviceName;
  }

  String _subtitleLine(AppLocalizations l) {
    if (latestCycle != null) {
      final date = DateFormat('yyyy-MM-dd').format(latestCycle!.startDate);
      return '$date (${latestCycle!.bags} ${l.bags.toLowerCase()})';
    }
    return l.noCycles;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: ListTile(
        dense: true,
        visualDensity: VisualDensity.compact,
        title: Text(
          _titleLine(),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        subtitle: Text(_subtitleLine(l), style: const TextStyle(fontSize: 12)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton(
              onPressed: () =>
                  context.push('/devices/$deviceId', extra: deviceName),
              child: Text(l.enter),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: latestCycle != null
                  ? () => context.push(
                      '/devices/$deviceId/read',
                      extra: deviceName,
                    )
                  : null,
              child: Text(l.read),
            ),
          ],
        ),
      ),
    );
  }
}
