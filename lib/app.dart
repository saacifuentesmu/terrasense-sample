import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:terrasense/core/backend/backend_providers.dart';
import 'package:terrasense/core/l10n/app_localizations.dart';
import 'package:terrasense/core/router/app_router.dart';
import 'package:terrasense/core/theme/app_theme.dart';
import 'package:terrasense/core/theme/theme_providers.dart';
import 'package:terrasense/features/sync/presentation/sync_controller.dart';

class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  // Built once against the auth port; not rebuilt when the palette changes.
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = AppRouter.create(ref.read(authProvider));
  }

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
            routerConfig: _router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          );
        },
      ),
    );
  }
}
