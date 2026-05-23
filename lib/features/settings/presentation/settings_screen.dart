import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrasense/core/constants/app_constants.dart';
import 'package:terrasense/core/extensions/extensions.dart';
import 'package:terrasense/core/theme/app_palette.dart';
import 'package:terrasense/core/theme/theme_providers.dart';
import 'package:terrasense/features/auth/providers/auth_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final current = ref.watch(paletteProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: ListView(
        children: [
          _SectionHeader(title: l.colorPalette),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              children: AppPalette.values.map((p) {
                final selected = p == current;
                return _PaletteDot(
                  palette: p,
                  selected: selected,
                  onTap: () => ref
                      .read(paletteProvider.notifier)
                      .select(p),
                );
              }).toList(),
            ),
          ),
          const Divider(),
          _SectionHeader(title: l.about),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text(AppConstants.appName),
            subtitle: Text(
              '${AppConstants.companyName} — ${AppConstants.appId}',
            ),
          ),
          const Divider(),
          _SectionHeader(title: l.account),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(l.logout),
            onTap: () async {
              final authService = ref.read(authServiceProvider);
              await authService.signOut();
            },
          ),
        ],
      ),
    );
  }
}

class _PaletteDot extends StatelessWidget {
  const _PaletteDot({
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final AppPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: palette.seed,
              shape: BoxShape.circle,
              border: selected
                  ? Border.all(
                      color: context.colorScheme.onSurface,
                      width: 3,
                    )
                  : null,
            ),
            child: selected
                ? Icon(
                    Icons.check,
                    color: ThemeData.estimateBrightnessForColor(
                              palette.seed,
                            ) ==
                            Brightness.dark
                        ? Colors.white
                        : Colors.black,
                    size: 20,
                  )
                : null,
          ),
          const SizedBox(height: 4),
          Text(
            palette.label,
            style: const TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: context.textTheme.titleSmall?.copyWith(
          color: context.colorScheme.primary,
        ),
      ),
    );
  }
}
