import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';

/// Portal security badge and launch actions displayed inside the overlay browser.
class AppOverlayBrowserBody extends StatelessWidget {
  /// Normalized target URL shown in the portal card.
  final String url;

  /// Optional display title for the web destination.
  final String? title;

  /// Domain host extracted from [url].
  final String displayDomain;

  /// Accent color applied to icons and primary action controls.
  final Color brandColor;

  /// Callback invoked to open [url] in the system browser.
  final VoidCallback onOpenExternal;

  /// Callback invoked to copy [url] to the clipboard.
  final VoidCallback onCopyUrl;

  /// Callback invoked when the user confirms payment or closes the sheet.
  final VoidCallback onDone;

  /// Creates an [AppOverlayBrowserBody].
  const AppOverlayBrowserBody({
    super.key,
    required this.url,
    this.title,
    required this.displayDomain,
    required this.brandColor,
    required this.onOpenExternal,
    required this.onCopyUrl,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1B232D) : const Color(0xFFF7F9FB);
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;

    return ListView(
      padding: const EdgeInsets.all(20.0),
      children: [
        // SSL security badge pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF10B981).withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFF10B981).withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.verified_user_rounded,
                color: Color(0xFF10B981),
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n?.verifiedDomain ?? 'Verified Official Domain',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF10B981),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n?.secureConnection ??
                          'Secure 256-bit Encrypted Connection',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Official portal preview card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: brandColor.withValues(alpha: 0.15),
                child: Icon(
                  Icons.language_rounded,
                  size: 38,
                  color: brandColor,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title ?? displayDomain,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              SelectableText(
                url,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: brandColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),

              // Primary launch button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: brandColor,
                    foregroundColor: Colors.black,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: onOpenExternal,
                  icon: const Icon(Icons.open_in_browser_rounded, size: 20),
                  label: Text(
                    l10n?.openInSystemBrowser ?? 'Open in System Browser',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Completed payment / done button
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.15),
                    foregroundColor: const Color(0xFF10B981),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: onDone,
                  icon: const Icon(Icons.verified_rounded, size: 20),
                  label: const Text(
                    'I Have Paid • Verify Payment',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Secondary copy button
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isDark ? Colors.white : Colors.black87,
                    side: BorderSide(color: borderColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: onCopyUrl,
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: Text(
                    l10n?.copyLink ?? 'Copy Link',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
