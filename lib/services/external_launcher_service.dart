import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:layatanahi_mobile/components/app_overlay_browser.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';
import 'package:url_launcher/url_launcher.dart';

/// Centralized service handling external intents:
/// - Overlay Browser for web addresses
/// - Native Phone dialer integration with clipboard fallback
/// - Direct WhatsApp chat initiation with clipboard fallback
class ExternalLauncherService {
  ExternalLauncherService._();

  /// Opens the given website directly in the in-app overlay browser.
  static Future<void> openWebsite(
    BuildContext context,
    String url, {
    String? title,
    Color brandColor = Colors.cyan,
  }) async {
    final cleanUrl = _formatUrl(url);
    await AppOverlayBrowser.show(
      context,
      url: cleanUrl,
      title: title,
      brandColor: brandColor,
    );
  }

  /// Directly launches an external URL in the system browser, falling back to clipboard.
  static Future<void> launchExternalUrl(
    BuildContext context,
    String url,
  ) async {
    final l10n = AppLocalizations.of(context);
    final cleanUrl = _formatUrl(url);
    final uri = Uri.tryParse(cleanUrl);
    if (uri == null) {
      await _copyToClipboard(cleanUrl, l10n?.linkCopied ?? 'Link copied to clipboard');
      return;
    }

    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        await _copyToClipboard(cleanUrl, l10n?.linkCopied ?? 'Link copied to clipboard');
      }
    } catch (_) {
      await _copyToClipboard(cleanUrl, l10n?.linkCopied ?? 'Link copied to clipboard');
    }
  }

  /// Sends the user to their native phone dialer for the specified phone number.
  ///
  /// If dialer is not available (e.g. tablet, emulator, desktop), gracefully
  /// copies the phone number to clipboard and notifies the user.
  static Future<void> makePhoneCall(
    BuildContext context,
    String phoneNumber,
  ) async {
    final l10n = AppLocalizations.of(context);
    final cleanDigits = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    final uri = Uri.tryParse('tel:$cleanDigits');
    if (uri == null) {
      await _copyToClipboard(phoneNumber, l10n?.phoneCopied ?? 'Phone number copied to clipboard');
      return;
    }

    try {
      final canLaunch = await canLaunchUrl(uri);
      if (canLaunch) {
        final launched = await launchUrl(uri);
        if (!launched) {
          await _copyToClipboard(phoneNumber, l10n?.phoneCopied ?? 'Phone number copied to clipboard');
        }
      } else {
        await _copyToClipboard(phoneNumber, l10n?.phoneCopied ?? 'Phone number copied to clipboard');
      }
    } catch (_) {
      await _copyToClipboard(phoneNumber, l10n?.phoneCopied ?? 'Phone number copied to clipboard');
    }
  }

  /// Opens WhatsApp directly to start a chat with the specified number.
  ///
  /// If WhatsApp is not installed or the scheme cannot be launched,
  /// gracefully copies the WhatsApp number to clipboard and notifies the user.
  static Future<void> openWhatsApp(
    BuildContext context,
    String phoneNumber, {
    String? message,
  }) async {
    final l10n = AppLocalizations.of(context);
    // WhatsApp wa.me requires digits only (country code without '+' and no spaces)
    final cleanDigits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    final encodedMsg = message != null ? '?text=${Uri.encodeComponent(message)}' : '';
    final uri = Uri.tryParse('https://wa.me/$cleanDigits$encodedMsg');
    if (uri == null) {
      await _copyToClipboard(phoneNumber, l10n?.whatsAppCopied ?? 'WhatsApp number copied to clipboard');
      return;
    }

    try {
      final canLaunch = await canLaunchUrl(uri);
      if (canLaunch) {
        final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (!launched) {
          await _copyToClipboard(phoneNumber, l10n?.whatsAppCopied ?? 'WhatsApp number copied to clipboard');
        }
      } else {
        await _copyToClipboard(phoneNumber, l10n?.whatsAppCopied ?? 'WhatsApp number copied to clipboard');
      }
    } catch (_) {
      await _copyToClipboard(phoneNumber, l10n?.whatsAppCopied ?? 'WhatsApp number copied to clipboard');
    }
  }

  static String _formatUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return 'https://$trimmed';
  }

  static Future<void> _copyToClipboard(String text, String message) async {
    await Clipboard.setData(ClipboardData(text: text));
    AppToast.info(message);
  }
}
