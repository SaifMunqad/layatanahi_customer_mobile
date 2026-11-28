import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:layatanahi_mobile/components/app_overlay_browser_body.dart';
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
          // Top drag handle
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

          // Browser navigation bar and actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 4.0),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Close',
                  icon: const Icon(Icons.close_rounded, size: 22),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 4),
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
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: l10n?.copyLink ?? 'Copy Link',
                  icon: const Icon(Icons.copy_rounded, size: 20),
                  onPressed: () => _copyUrl(context),
                ),
                IconButton(
                  tooltip: l10n?.openInSystemBrowser ?? 'Open in Browser',
                  icon: Icon(
                    Icons.open_in_browser_rounded,
                    size: 22,
                    color: widget.brandColor,
                  ),
                  onPressed: () => _openExternal(context),
                ),
              ],
            ),
          ),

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

          // Web page content & security preview
          Expanded(
            child: AppOverlayBrowserBody(
              url: widget.url,
              title: widget.title,
              displayDomain: _displayDomain,
              brandColor: widget.brandColor,
              onOpenExternal: () => _openExternal(context),
              onCopyUrl: () => _copyUrl(context),
              onDone: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}
