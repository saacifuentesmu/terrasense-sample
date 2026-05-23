import 'dart:async';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:terrasense/app.dart';
import 'package:terrasense/core/config/env.dart';
import 'package:terrasense/core/utils/app_logger.dart';
import 'package:terrasense/features/sync/providers/sync_providers.dart';
import 'package:terrasense/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();

  // Idempotent: on Android the firebase_core plugin may auto-create the
  // [DEFAULT] app from the native google-services.json before main() runs.
  // The Dart-side Firebase.apps list doesn't always reflect that yet, so we
  // also catch [core/duplicate-app] and reuse the existing app.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    appLogger.i('Firebase initialized');
  } on FirebaseException catch (e) {
    if (e.code == 'duplicate-app') {
      Firebase.app();
      appLogger.i('Firebase already initialized — reusing [DEFAULT] app');
    } else {
      rethrow;
    }
  }

  try {
    await FirebaseAppCheck.instance.activate(
      androidProvider: kDebugMode
          ? AndroidProvider.debug
          : AndroidProvider.playIntegrity,
      appleProvider: kDebugMode
          ? AppleProvider.debug
          : AppleProvider.deviceCheck,
    );
    appLogger.i('App Check activated');
  } on Exception catch (e) {
    appLogger.e('App Check activation failed', error: e);
  }

  // Eagerly resolve SharedPreferences so SyncService can be constructed
  // synchronously from the provider scope.
  final prefs = await SharedPreferences.getInstance();

  // Sentry installs its own FlutterError.onError + PlatformDispatcher.onError
  // inside init(). We re-install the Crashlytics hooks afterwards in a way
  // that forwards to Sentry, so both backends see every error.
  Future<void> launch() async {
    runApp(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const App(),
      ),
    );
  }

  final dsn = Env.sentryDsn;
  if (dsn.isEmpty || kDebugMode) {
    if (dsn.isEmpty) {
      appLogger.i('Sentry: SENTRY_DSN not set — telemetry disabled');
    } else {
      appLogger.i('Sentry: debug build — telemetry disabled');
    }
    _installCrashlyticsHandlers();
    await launch();
    return;
  }

  await SentryFlutter.init(
    (options) {
      options
        ..dsn = dsn
        ..environment = Env.environment
        ..tracesSampleRate = Env.sentryTracesSampleRate
        ..attachScreenshot = false;
    },
    appRunner: () async {
      _installCrashlyticsHandlers(forwardToSentry: true);
      await launch();
    },
  );
}

/// Wires the two global error hooks to Crashlytics (and optionally Sentry).
///
/// Skipped entirely in debug builds — local stack traces are more useful in
/// the console than uploaded to either backend.
void _installCrashlyticsHandlers({bool forwardToSentry = false}) {
  if (kDebugMode) return;

  final priorOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    if (forwardToSentry) {
      // Sentry already installed its handler — chain to it.
      priorOnError?.call(details);
    }
  };

  final priorPlatformOnError = PlatformDispatcher.instance.onError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    if (forwardToSentry) {
      priorPlatformOnError?.call(error, stack);
    }
    return true;
  };
}
