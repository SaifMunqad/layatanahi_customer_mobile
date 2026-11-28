import 'dart:async';

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';

/// Auto-hiding connection banner displayed at the top of the Home screen.
///
/// Displays a localized connection-failed notice when backend synchronization
/// errors occur and automatically dismisses after five seconds.
class ConnectionFailedBanner extends StatefulWidget {
  /// Accent color reserved for future banner styling.
  final Color brandColor;

  /// Creates a [ConnectionFailedBanner].
  const ConnectionFailedBanner({super.key, required this.brandColor});

  @override
  State<ConnectionFailedBanner> createState() => _ConnectionFailedBannerState();
}

class _ConnectionFailedBannerState extends State<ConnectionFailedBanner> {
  Timer? _hideTimer;
  bool _isVisible = false;
  String? _lastReportedError;

  @override
  void initState() {
    super.initState();
    AppDataManager.instance.addListener(_checkState);
    _checkState();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    AppDataManager.instance.removeListener(_checkState);
    super.dispose();
  }

  void _checkState() {
    final dm = AppDataManager.instance;
    if (!dm.isLoading && dm.syncError != null) {
      if (dm.syncError != _lastReportedError) {
        _lastReportedError = dm.syncError;
        _show();
      }
    } else if (dm.syncError == null) {
      _lastReportedError = null;
      if (_isVisible && mounted) {
        setState(() => _isVisible = false);
      }
    }
  }

  void _show() {
    _hideTimer?.cancel();
    if (mounted) setState(() => _isVisible = true);
    _hideTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) setState(() => _isVisible = false);
    });
  }

  String _localizedTitle(Locale locale) {
    if (locale.languageCode == 'fa') return 'اتصال ناموفق بود';
    if (locale.languageCode == 'ps') return 'اریکه ونشوه';
    return 'Connection failed';
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final locale = Localizations.localeOf(context);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Container(
        key: const ValueKey('connection_failed_banner'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        color: isDark
            ? Colors.red.shade900.withValues(alpha: 0.25)
            : Colors.red.shade50,
        child: Row(
          children: [
            Icon(Icons.wifi_off_rounded, size: 16, color: Colors.red.shade700),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _localizedTitle(locale),
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.red.shade200 : Colors.red.shade900,
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                _hideTimer?.cancel();
                setState(() => _isVisible = false);
              },
              child: Icon(
                Icons.close_rounded,
                size: 16,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
