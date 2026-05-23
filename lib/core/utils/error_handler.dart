import 'package:flutter/material.dart';
import 'package:terrasense/core/extensions/build_context_x.dart';
import 'package:terrasense/core/utils/app_logger.dart';

abstract final class ErrorHandler {
  /// Extracts a human-readable message from any error type.
  static String message(Object error) {
    if (error is Exception) {
      return error.toString().replaceFirst('Exception: ', '');
    }
    return error.toString();
  }

  /// Logs the error and shows a [SnackBar] on the nearest [ScaffoldMessenger].
  static void showSnackBar(BuildContext context, Object error) {
    appLogger.e('Error', error: error);
    final l = context.l10n;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message(error)),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: l.dismiss,
          onPressed: () =>
              ScaffoldMessenger.of(context).hideCurrentSnackBar(),
        ),
      ),
    );
  }

  /// Logs the error and shows an [AlertDialog].
  ///
  /// Pass [title] to override the localized "Error" default.
  static Future<void> showDialog(
    BuildContext context,
    Object error, {
    String? title,
    VoidCallback? onRetry,
  }) async {
    final l = context.l10n;
    final resolvedTitle = title ?? l.error;
    appLogger.e(resolvedTitle, error: error);
    await showAdaptiveDialog<void>(
      context: context,
      builder: (_) => AlertDialog.adaptive(
        title: Text(resolvedTitle),
        content: Text(message(error)),
        actions: [
          if (onRetry != null)
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onRetry();
              },
              child: Text(l.retry),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.ok),
          ),
        ],
      ),
    );
  }
}
