import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Enterprise-style user messages (no raw exceptions, no PHI in logs).
abstract final class CkmFeedback {
  static void showSuccess(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 4),
  }) {
    _show(
      context,
      message,
      backgroundColor: CKMColors.success,
      icon: Icons.check_circle_outline,
      duration: duration,
    );
  }

  static void showError(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 5),
  }) {
    _show(
      context,
      message,
      backgroundColor: CKMColors.destructive,
      icon: Icons.error_outline,
      duration: duration,
    );
  }

  static void showWarning(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 5),
  }) {
    _show(
      context,
      message,
      backgroundColor: CKMColors.warning,
      icon: Icons.warning_amber_outlined,
      duration: duration,
    );
  }

  static void showInfo(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 4),
  }) {
    _show(
      context,
      message,
      backgroundColor: CKMColors.primary,
      icon: Icons.info_outline,
      duration: duration,
    );
  }

  static void _show(
    BuildContext context,
    String message, {
    required Color backgroundColor,
    required IconData icon,
    required Duration duration,
  }) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Colors.white, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: backgroundColor,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          elevation: 10,
          duration: duration,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(CKMRadius.md),
          ),
        ),
      );
  }

  /// Maps thrown errors / HTTP failures to clinician-safe copy.
  static String mapApiError(Object? error, {String fallback = 'Request failed. Please try again.'}) {
    final raw = error?.toString().toLowerCase() ?? '';
    if (raw.contains('socket') ||
        raw.contains('network') ||
        raw.contains('connection') ||
        raw.contains('failed host lookup')) {
      return 'Unable to connect to server. Check your internet connection.';
    }
    if (raw.contains('timeout') || raw.contains('timed out')) {
      return 'The request timed out. Please retry in a moment.';
    }
    if (raw.contains('401') || raw.contains('unauthorized')) {
      return 'Your session has expired. Please sign in again.';
    }
    if (raw.contains('403') || raw.contains('forbidden')) {
      return 'You do not have permission to perform this action.';
    }
    if (raw.contains('404')) {
      return 'Patient data could not be found on the server.';
    }
    if (raw.contains('500') || raw.contains('502') || raw.contains('503')) {
      return 'Clinical service is temporarily unavailable. Please retry.';
    }
    if (error is Exception && error.toString().isNotEmpty) {
      final msg = error.toString().replaceFirst('Exception: ', '');
      if (msg.length < 120 && !msg.contains('Stack')) return msg;
    }
    return fallback;
  }

  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    bool destructive = false,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: destructive
                ? FilledButton.styleFrom(backgroundColor: CKMColors.destructive)
                : null,
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return ok == true;
  }
}
