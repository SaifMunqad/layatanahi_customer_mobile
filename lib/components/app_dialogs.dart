import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';

/// Shows a standardized informational dialog with rounded corners and brand accent styling.
///
/// Consolidates duplicate dialog implementations across Profile, Settings, and other layouts.
Future<void> showAppInfoDialog(
  BuildContext context, {
  required String title,
  required String message,
  IconData icon = Icons.info_outline,
  Color brandColor = Colors.cyan,
  String? actionText,
  VoidCallback? onAction,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      final l10n = AppLocalizations.of(ctx);
      final resolvedAction = actionText ?? l10n?.ok ?? 'OK';

      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(icon, color: brandColor),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              if (onAction != null) onAction();
            },
            child: Text(resolvedAction, style: TextStyle(color: brandColor, fontWeight: FontWeight.bold)),
          ),
        ],
      );
    },
  );
}

/// Shows the dedicated support & help dialog.
Future<void> showAppSupportDialog(
  BuildContext context, {
  String? title,
  String? message,
  Color brandColor = Colors.cyan,
  String? closeText,
}) {
  final l10n = AppLocalizations.of(context);

  return showAppInfoDialog(
    context,
    title: title ?? l10n?.supportAndHelp ?? 'Support & Help',
    message: message ?? l10n?.supportDialogMessage ??
        'Need help with Layatanahi? Reach out to our 24/7 support team or email us at support@layatanahi.com',
    icon: Icons.headset_mic_rounded,
    brandColor: brandColor,
    actionText: closeText ?? l10n?.close ?? 'Close',
  );
}
