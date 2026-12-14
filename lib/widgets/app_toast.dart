/// @docImport 'package:layatanahi_mobile/widgets/app_toast_host.dart';
library;

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/services/data_manager/tab_page_fetchers.dart';

export 'package:layatanahi_mobile/widgets/app_toast_host.dart';

/// Semantic toast role determining background color and icon.
enum ToastType {
  /// Confirmation message styled in green.
  success,

  /// Failure or warning message styled in red.
  error,

  /// Neutral informational message adapted to light or dark theme.
  info,
}

/// Immutable payload describing a queued toast banner.
class AppToastData {
  /// Monotonic identifier used to distinguish consecutive toasts.
  final int id;

  /// Message text displayed inside the toast banner.
  final String message;

  /// Visual style role for the toast banner.
  final ToastType type;

  /// Duration before the toast automatically dismisses.
  final Duration duration;

  /// Creates an [AppToastData] payload.
  const AppToastData({
    required this.id,
    required this.message,
    required this.type,
    required this.duration,
  });
}

/// Global top-sliding toast notification controller.
///
/// Slides in from the top of the screen and auto-dismisses after the
/// configured [AppToastData.duration]. Works anywhere without a [BuildContext]
/// through [toastNotifier] watched by [AppToastHost].
class AppToast {
  AppToast._();

  /// Global navigator key available for overlay coordination.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  /// Global notifier watched by [AppToastHost].
  static final ValueNotifier<AppToastData?> toastNotifier =
      ValueNotifier<AppToastData?>(null);

  /// Displays a toast banner with the given [message] and [type].
  static void show({
    required String message,
    ToastType type = ToastType.info,
    BuildContext? context,
    Duration duration = const Duration(seconds: 4),
  }) {
    final cleanMessage = message.trim();
    if (cleanMessage.isEmpty) return;

    toastNotifier.value = AppToastData(
      id: DateTime.now().microsecondsSinceEpoch,
      message: cleanMessage,
      type: type,
      duration: duration,
    );
  }

  /// Displays a green success toast for [message].
  static void success(
    String message, {
    BuildContext? context,
    Duration duration = const Duration(seconds: 4),
  }) {
    show(
      message: message,
      type: ToastType.success,
      context: context,
      duration: duration,
    );
  }

  /// Displays a red error toast for [message], sanitizing technical details
  /// when `APP_ENV` is not `development`.
  static void error(
    String message, {
    BuildContext? context,
    Duration duration = const Duration(seconds: 4),
  }) {
    show(
      message: sanitizeUserErrorMessage(
        message,
        fallback: defaultSafeUserErrorMessage,
      ),
      type: ToastType.error,
      context: context,
      duration: duration,
    );
  }

  /// Displays a theme-adaptive informational toast for [message].
  static void info(
    String message, {
    BuildContext? context,
    Duration duration = const Duration(seconds: 4),
  }) {
    show(
      message: message,
      type: ToastType.info,
      context: context,
      duration: duration,
    );
  }

  /// Parses an API [response] map and triggers the matching toast role.
  static void fromResponse(
    dynamic response, {
    BuildContext? context,
    Duration duration = const Duration(seconds: 4),
  }) {
    if (response == null) return;

    if (response is Map) {
      final message =
          (response['message'] ?? response['msg'] ?? '').toString().trim();
      if (message.isEmpty) return;

      final isSuccess =
          response['success'] == true || response['sucess'] == true;
      final isError = response['error'] == true;
      final isInfo = response['info'] == true;

      if (isError) {
        error(message, context: context, duration: duration);
      } else if (isSuccess) {
        success(message, context: context, duration: duration);
      } else if (isInfo) {
        info(message, context: context, duration: duration);
      } else {
        final status = response['status']?.toString().toLowerCase();
        if (status == 'success' || status == 'ok') {
          success(message, context: context, duration: duration);
        } else if (status == 'error' ||
            status == 'fail' ||
            status == 'failed') {
          error(message, context: context, duration: duration);
        } else {
          info(message, context: context, duration: duration);
        }
      }
    }
  }

  /// Dismisses any currently visible toast banner.
  static void dismiss() {
    toastNotifier.value = null;
  }
}
