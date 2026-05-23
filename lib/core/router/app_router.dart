import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:terrasense/features/auth/presentation/login_screen.dart';
import 'package:terrasense/features/devices/presentation/data_read_screen.dart';
import 'package:terrasense/features/devices/presentation/device_detail_screen.dart';
import 'package:terrasense/features/devices/presentation/device_list_screen.dart';
import 'package:terrasense/features/settings/presentation/settings_screen.dart';

/// Converts a [Stream] into a [ChangeNotifier] so GoRouter can listen
/// for auth state changes without being recreated.
class _StreamNotifier extends ChangeNotifier {
  _StreamNotifier(Stream<dynamic> stream) {
    stream.listen((_) => notifyListeners());
  }
}

abstract final class AppRouter {
  static final _authNotifier = _StreamNotifier(
    FirebaseAuth.instance.authStateChanges(),
  );

  static final routerConfig = GoRouter(
    // Start on /devices if already authenticated (cached session),
    // otherwise /login. The redirect guard handles sign-out.
    initialLocation: FirebaseAuth.instance.currentUser != null
        ? '/devices'
        : '/login',
    refreshListenable: _authNotifier,
    redirect: (context, state) {
      final isLoggedIn = FirebaseAuth.instance.currentUser != null;
      final isOnLogin = state.matchedLocation == '/login';

      // Only guard: kick unauthenticated users to login.
      // Navigation from login → devices is handled manually by LoginScreen
      // after sign-in + verification completes.
      if (!isLoggedIn && !isOnLogin) return '/login';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/devices',
        name: 'devices',
        builder: (context, state) => const DeviceListScreen(),
        routes: [
          GoRoute(
            path: ':deviceId',
            name: 'deviceDetail',
            builder: (context, state) => DeviceDetailScreen(
              deviceId: state.pathParameters['deviceId']!,
            ),
            routes: [
              GoRoute(
                path: 'read',
                name: 'deviceRead',
                builder: (context, state) => DataReadScreen(
                  deviceId: state.pathParameters['deviceId']!,
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.error}'),
      ),
    ),
  );
}
