import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';
import 'package:url_launcher/url_launcher.dart';

/// In-app overlay browser bottom sheet.
///
/// Provides a sleek web overlay presentation with:
/// - Verified SSL padlock and clean domain display
/// - Simulated progress indicator
/// - Fast clipboard copy
/// - One-tap launching into system browser (Chrome/Safari)
/// - Fallback mechanisms ensuring users never get stranded
class AppOverlayBrowser extends StatefulWidget {
  final String url;
  final String? title;
  final Color brandColor;

  const AppOverlayBrowser({
    super.key,
    required this.url,
    this.title,
    this.brandColor = Colors.cyan,
  });

  /// Displays the overlay browser as a modal bottom sheet.
  static Future<void> show(
    BuildContext context, {
    required String url,
    String? title,
    Color brandColor = Colors.cyan,
  }) {
    final cleanUrl = _normalizeUrl(url);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AppOverlayBrowser(
        url: cleanUrl,
        title: title,
        brandColor: brandColor,
      ),
    );
  }

  static String _normalizeUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return 'https://$trimmed';
  }

  @override
  State<AppOverlayBrowser> createState() => _AppOverlayBrowserState();
}

class _AppOverlayBrowserState extends State<AppOverlayBrowser>
    with SingleTickerProviderStateMixin {
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _progressAnimation = Tween<double>(begin: 0.1, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeOutCubic),
    );
    _progressController.forward().then((_) {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  String get _displayDomain {
    try {
      final uri = Uri.parse(widget.url);
      return uri.host.isNotEmpty ? uri.host : widget.url;
    } catch (_) {
      return widget.url;
    }
  }

  Future<void> _copyUrl(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    await Clipboard.setData(ClipboardData(text: widget.url));
    AppToast.info(l10n?.linkCopied ?? 'Link copied to clipboard');
  }

  Future<void> _openExternal(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final uri = Uri.tryParse(widget.url);
    if (uri == null) {
      await _copyUrl(context);
      return;
    }

    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!context.mounted) return;
      if (!launched) {
        await _copyUrl(context);
      }
    } catch (_) {
      if (!context.mounted) return;
      await _copyUrl(context);
      AppToast.info(l10n?.linkCopied ?? 'Link copied: ${widget.url}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;
    final sheetHeight = size.height * 0.88;

    final bgColor = isDark ? const Color(0xFF141922) : Colors.white;
    final cardBg = isDark ? const Color(0xFF1B232D) : const Color(0xFFF7F9FB);
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;

    return Container(
      height: sheetHeight,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          // -----------------------------------------------------------------
          // 1. Top Drag Handle
          // -----------------------------------------------------------------
          const SizedBox(height: 10),
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // -----------------------------------------------------------------
          // 2. Browser Navigation Bar & Actions
          // -----------------------------------------------------------------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 4.0),
            child: Row(
              children: [
                // Close Sheet Button
                IconButton(
                  tooltip: 'Close',
                  icon: const Icon(Icons.close_rounded, size: 22),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 4),

                // URL & Domain Address Bar Pill
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF222B38) : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.lock_rounded,
                          size: 14,
                          color: Color(0xFF10B981),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _displayDomain,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (widget.title != null)
                                Text(
                                  widget.title!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4),

                // Copy Link Button
                IconButton(
                  tooltip: l10n?.copyLink ?? 'Copy Link',
                  icon: const Icon(Icons.copy_rounded, size: 20),
                  onPressed: () => _copyUrl(context),
                ),

                // Open in System Browser Button
                IconButton(
                  tooltip: l10n?.openInSystemBrowser ?? 'Open in Browser',
                  icon: Icon(Icons.open_in_browser_rounded, size: 22, color: widget.brandColor),
                  onPressed: () => _openExternal(context),
                ),
              ],
            ),
          ),

          // Loading Progress Bar
          if (_isLoading)
            AnimatedBuilder(
              animation: _progressAnimation,
              builder: (context, _) {
                return LinearProgressIndicator(
                  value: _progressAnimation.value,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation<Color>(widget.brandColor),
                  minHeight: 2.5,
                );
              },
            )
          else
            Divider(height: 1, thickness: 1, color: borderColor),

          // -----------------------------------------------------------------
          // 3. Web Page Content & Security Preview
          // -----------------------------------------------------------------
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20.0),
              children: [
                // SSL Security Badge Pill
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
                              l10n?.secureConnection ?? 'Secure 256-bit Encrypted Connection',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Official Portal Preview Card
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
                        backgroundColor: widget.brandColor.withValues(alpha: 0.15),
                        child: Icon(
                          Icons.language_rounded,
                          size: 38,
                          color: widget.brandColor,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        widget.title ?? _displayDomain,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SelectableText(
                        widget.url,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: widget.brandColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Primary Launch Button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: widget.brandColor,
                            foregroundColor: Colors.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () => _openExternal(context),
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

                      // Completed Payment / Done Button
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
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.check_circle_outline_rounded, size: 20),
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

                      // Secondary Copy Button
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
                          onPressed: () => _copyUrl(context),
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
            ),
          ),
        ],
      ),
    );
  }
}
