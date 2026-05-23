import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class Env {
  static String get firebaseApiKey => _require('FIREBASE_API_KEY');
  static String get firebaseProjectId => _require('FIREBASE_PROJECT_ID');

  static String get environment => dotenv.env['ENV'] ?? 'development';
  static bool get isDev => environment == 'development';

  /// Sentry DSN. Empty when not configured — Sentry init is skipped in
  /// that case so the app boots cleanly without telemetry.
  static String get sentryDsn => dotenv.env['SENTRY_DSN'] ?? '';

  /// Fraction of transactions to capture (0.0–1.0). Defaults to 0 in prod;
  /// raise via `.env` when actively investigating performance.
  static double get sentryTracesSampleRate {
    final raw = dotenv.env['SENTRY_TRACES_SAMPLE_RATE'];
    return double.tryParse(raw ?? '') ?? 0.0;
  }

  static String _require(String key) {
    final value = dotenv.env[key];
    if (value == null || value.isEmpty) {
      throw StateError(
        '$key not found in .env file. '
        'Ensure your .env file is properly configured.',
      );
    }
    return value;
  }

  /// Call at startup to validate all required env vars exist.
  static void validateRequired() {
    final required = ['FIREBASE_API_KEY', 'FIREBASE_PROJECT_ID'];
    final missing = required.where(
      (key) => dotenv.env[key] == null || dotenv.env[key]!.isEmpty,
    );
    if (missing.isNotEmpty) {
      throw StateError(
        'Missing required environment variables: ${missing.join(', ')}. '
        'Check your .env file.',
      );
    }
  }
}
