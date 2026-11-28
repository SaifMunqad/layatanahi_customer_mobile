import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';
import 'package:url_launcher/url_launcher.dart';

/// Centralized service handling external intents:
/// - In-app browser popup (Chrome Custom Tabs / SFSafariViewController) for websites & payment portals
/// - Native Phone dialer integration with clipboard fallback
/// - Direct WhatsApp chat initiation with clipboard fallback
class ExternalLauncherService {
  ExternalLauncherService._();

  @visibleForTesting
  static Future<bool> Function(Uri uri, {LaunchMode mode})? launchUrlOverride;

  @visibleForTesting
  static Future<bool> Function(Uri uri)? canLaunchUrlOverride;

  static _OneShotResumeObserver? _activeResumeObserver;

  @visibleForTesting
  static void resetTestOverrides() {
    launchUrlOverride = null;
    canLaunchUrlOverride = null;
    _clearResumeObserver();
  }

  /// Opens [url] in the user's default browser as an in-app popup
  /// (Chrome Custom Tabs on Android, SFSafariViewController on iOS).
  ///
  /// Falls back to [LaunchMode.externalApplication] if the in-app browser
  /// view is unavailable, and finally copies the link to the clipboard.
  ///
  /// If [onReturned] is provided, it runs once when the user closes the
  /// browser popup and returns to the app.
  static Future<bool> openWebsite(
    BuildContext context,
    String url, {
    String? title,
    Color brandColor = Colors.cyan,
    FutureOr<void> Function()? onReturned,
  }) async {
    final l10n = AppLocalizations.of(context);
    final trimmed = url.trim();
    if (trimmed.isEmpty) return false;

    final cleanUrl = _formatUrl(trimmed);
    final uri = Uri.tryParse(cleanUrl);
    if (uri == null) {
      await _copyToClipboard(
        cleanUrl,
        l10n?.linkCopied ?? 'Link copied to clipboard',
      );
      return false;
    }

    _OneShotResumeObserver? observer;
    if (onReturned != null) {
      observer = _registerResumeObserver(onReturned);
    }

    var launched = false;
    try {
      launched = await _launch(uri, mode: LaunchMode.inAppBrowserView);
    } catch (_) {
      launched = false;
    }

    if (!launched) {
      try {
        launched = await _launch(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        launched = false;
      }
    }

    if (!launched) {
      if (observer != null) {
        _removeResumeObserver(observer);
      }
      await _copyToClipboard(
        cleanUrl,
        l10n?.linkCopied ?? 'Link copied to clipboard',
      );
      return false;
    }

    return true;
  }

  static _OneShotResumeObserver _registerResumeObserver(
    FutureOr<void> Function() onReturned,
  ) {
    _clearResumeObserver();
    final observer = _OneShotResumeObserver(
      onResumed: () {
        _activeResumeObserver = null;
        return onReturned();
      },
    );
    _activeResumeObserver = observer;
    WidgetsBinding.instance.addObserver(observer);
    return observer;
  }

  static void _removeResumeObserver(_OneShotResumeObserver observer) {
    WidgetsBinding.instance.removeObserver(observer);
    if (identical(_activeResumeObserver, observer)) {
      _activeResumeObserver = null;
    }
  }

  static void _clearResumeObserver() {
    final existing = _activeResumeObserver;
    if (existing != null) {
      WidgetsBinding.instance.removeObserver(existing);
      _activeResumeObserver = null;
    }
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
      final launched = await _launch(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        await _copyToClipboard(cleanUrl, l10n?.linkCopied ?? 'Link copied to clipboard');
      }
    } catch (_) {
      await _copyToClipboard(cleanUrl, l10n?.linkCopied ?? 'Link copied to clipboard');
    }
  }

  /// Normalizes a phone number for `tel:` dialer intents (digits and optional leading `+`).
  static String normalizeDialNumber(String raw) {
    final cleaned = raw.trim().replaceAll(RegExp(r'[^\d+]'), '');
    if (cleaned.isEmpty) return '';
    final normalized = cleaned.startsWith('+')
        ? '+${cleaned.substring(1).replaceAll('+', '')}'
        : cleaned.replaceAll('+', '');
    return normalized == '+' ? '' : normalized;
  }

  /// Normalizes a phone number for WhatsApp chat links (country code + digits, no `+` or `00`).
  static String normalizeWhatsAppDigits(String raw) {
    var digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('00') && digits.length > 2) {
      digits = digits.substring(2);
    }
    return digits;
  }

  /// Sends the user directly to their native phone dialer with [phoneNumber] typed in.
  ///
  /// If dialer is not available (e.g. tablet, emulator, desktop), gracefully
  /// copies the phone number to clipboard and notifies the user.
  static Future<void> makePhoneCall(
    BuildContext context,
    String phoneNumber,
  ) async {
    final l10n = AppLocalizations.of(context);
    final cleanDigits = normalizeDialNumber(phoneNumber);
    if (cleanDigits.isEmpty) {
      if (phoneNumber.trim().isNotEmpty) {
        await _copyToClipboard(
          phoneNumber.trim(),
          l10n?.phoneCopied ?? 'Phone number copied to clipboard',
        );
      }
      return;
    }

    final uri = Uri(scheme: 'tel', path: cleanDigits);

    try {
      final launched = await _launch(uri, mode: LaunchMode.externalApplication);
      if (launched) return;

      if (await _canLaunch(uri)) {
        final retried = await _launch(uri, mode: LaunchMode.platformDefault);
        if (retried) return;
      }
    } catch (_) {
      // Fall through to clipboard fallback
    }

    await _copyToClipboard(
      phoneNumber,
      l10n?.phoneCopied ?? 'Phone number copied to clipboard',
    );
  }

  /// Opens WhatsApp directly on the chat screen for [phoneNumber].
  ///
  /// Prefers the native `whatsapp://send?phone=...` deep link so WhatsApp opens
  /// directly into the chat screen without an intermediate browser hop, then
  /// falls back to `https://wa.me/...` and finally copies to clipboard if
  /// WhatsApp/browser is unavailable.
  static Future<void> openWhatsApp(
    BuildContext context,
    String phoneNumber, {
    String? message,
  }) async {
    final l10n = AppLocalizations.of(context);
    final cleanDigits = normalizeWhatsAppDigits(phoneNumber);
    if (cleanDigits.isEmpty) {
      if (phoneNumber.trim().isNotEmpty) {
        await _copyToClipboard(
          phoneNumber.trim(),
          l10n?.whatsAppCopied ?? 'WhatsApp number copied to clipboard',
        );
      }
      return;
    }

    final hasMsg = message != null && message.trim().isNotEmpty;
    final encodedMsg = hasMsg ? Uri.encodeComponent(message) : '';
    final whatsappUri = Uri.tryParse(
      'whatsapp://send?phone=$cleanDigits${hasMsg ? '&text=$encodedMsg' : ''}',
    );
    final waMeUri = Uri.tryParse(
      'https://wa.me/$cleanDigits${hasMsg ? '?text=$encodedMsg' : ''}',
    );

    if (whatsappUri != null) {
      try {
        final launchedDirect = await _launch(
          whatsappUri,
          mode: LaunchMode.externalApplication,
        );
        if (launchedDirect) return;
      } catch (_) {
        // Fall through to universal link fallback
      }
    }

    if (waMeUri != null) {
      try {
        final canLaunchWeb = await _canLaunch(waMeUri);
        if (canLaunchWeb) {
          final launchedWeb = await _launch(
            waMeUri,
            mode: LaunchMode.externalApplication,
          );
          if (launchedWeb) return;
        }
      } catch (_) {
        // Fall through to clipboard fallback
      }
    }

    await _copyToClipboard(
      phoneNumber,
      l10n?.whatsAppCopied ?? 'WhatsApp number copied to clipboard',
    );
  }

  static Future<bool> _launch(
    Uri uri, {
    LaunchMode mode = LaunchMode.externalApplication,
  }) {
    final override = launchUrlOverride;
    if (override != null) {
      return override(uri, mode: mode);
    }
    return launchUrl(
      uri,
      mode: mode,
      browserConfiguration: const BrowserConfiguration(showTitle: true),
    );
  }

  static Future<bool> _canLaunch(Uri uri) {
    final override = canLaunchUrlOverride;
    if (override != null) {
      return override(uri);
    }
    return canLaunchUrl(uri);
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

class _OneShotResumeObserver with WidgetsBindingObserver {
  final FutureOr<void> Function() onResumed;
  bool _didLeaveForeground = false;
  bool _completed = false;

  _OneShotResumeObserver({required this.onResumed});

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_completed) return;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _didLeaveForeground = true;
      return;
    }
    if (state == AppLifecycleState.resumed && _didLeaveForeground) {
      _completed = true;
      WidgetsBinding.instance.removeObserver(this);
      unawaited(Future<void>.sync(onResumed));
    }
  }
}
