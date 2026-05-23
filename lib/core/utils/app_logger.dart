import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Project-wide logger.
///
/// `.e()` is the only level that forwards to Sentry — warnings stay local
/// because they cover *expected* recoverable conditions (offline, file
/// missing, etc.) that would otherwise drown out real signal. If you want
/// Sentry to know about something, log it at `.e()` and include the error +
/// stack trace.
final AppLogger appLogger = AppLogger._();

class AppLogger {
  AppLogger._()
      : _logger = Logger(
          printer: PrettyPrinter(
            methodCount: 0,
            errorMethodCount: 5,
            lineLength: 80,
          ),
          level: kReleaseMode ? Level.warning : Level.info,
        );

  final Logger _logger;

  void d(dynamic message, {Object? error, StackTrace? stackTrace}) {
    _logger.d(message, error: error, stackTrace: stackTrace);
  }

  void i(dynamic message, {Object? error, StackTrace? stackTrace}) {
    _logger.i(message, error: error, stackTrace: stackTrace);
  }

  void w(dynamic message, {Object? error, StackTrace? stackTrace}) {
    _logger.w(message, error: error, stackTrace: stackTrace);
  }

  /// Logs at error level AND forwards to Sentry.
  ///
  /// If [error] is provided, it's the exception sent to Sentry. Otherwise
  /// the [message] is sent as a message-only event. Either way the call
  /// site doesn't need to know about Sentry — every `appLogger.e(...)` in
  /// the codebase gets coverage automatically.
  ///
  /// Fire-and-forget — never throws back to the caller; if Sentry itself
  /// fails, that's logged locally and ignored.
  void e(dynamic message, {Object? error, StackTrace? stackTrace}) {
    _logger.e(message, error: error, stackTrace: stackTrace);

    // Don't await — Sentry batches transport internally.
    if (error != null) {
      Sentry.captureException(
        error,
        stackTrace: stackTrace,
        // Attach the human-readable context message as a hint so it's
        // visible alongside the exception in the Sentry UI.
        hint: Hint.withMap({'log_message': message?.toString() ?? ''}),
      ).catchError((Object _) => const SentryId.empty());
    } else {
      Sentry.captureMessage(
        message?.toString() ?? '<no message>',
        level: SentryLevel.error,
      ).catchError((Object _) => const SentryId.empty());
    }
  }
}
