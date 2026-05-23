import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrasense/core/l10n/app_localizations.dart';
import 'package:terrasense/core/router/app_router.dart';
import 'package:terrasense/core/theme/app_theme.dart';
import 'package:terrasense/core/theme/theme_providers.dart';
import 'package:terrasense/features/sync/presentation/sync_controller.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return SyncController(
      child: Consumer(
        builder: (context, ref, _) {
          final palette = ref.watch(paletteProvider);
          return MaterialApp.router(
            title: 'TerraSense',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(palette),
            darkTheme: AppTheme.dark(palette),
            routerConfig: AppRouter.routerConfig,
            localizationsDelegates:
                AppLocalizations.localizationsDelegates,
            supportedLocales:
                AppLocalizations.supportedLocales,
          );
        },
      ),
    );
  }
}
