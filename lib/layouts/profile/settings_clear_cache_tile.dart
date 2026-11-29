import 'dart:async';

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/services/ai_chat_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/app_image_cache_service.dart';
import 'package:layatanahi_mobile/services/cache/app_cache_store.dart';
import 'package:layatanahi_mobile/services/customer_catalog_repository.dart';
import 'package:layatanahi_mobile/widgets/app_menu_tile.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Formats raw cache byte counts into readable `B`, `KB`, or `MB` strings.
String formatCacheByteSize(int bytes) {
  if (bytes <= 0) {
    return '0 B';
  }
  if (bytes < 1024) {
    return '$bytes B';
  }
  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// Computes total on-disk cache bytes across [AppCacheStore] (JSON) and
/// [AppImageCacheService] (cached images).
Future<int> computeTotalDiskCacheBytes() async {
  var jsonBytes = 0;
  try {
    if (!AppCacheStore.instance.isInitialized) {
      await AppCacheStore.instance.init();
    }
    jsonBytes = await AppCacheStore.instance.getTotalSizeBytes();
  } catch (_) {}

  var imageBytes = 0;
  try {
    imageBytes = await AppImageCacheService.instance.getCacheSizeBytes();
  } catch (_) {}

  return jsonBytes + imageBytes;
}

/// Settings tile showing total offline cache size and offering a confirmed
/// one-tap clear action without signing the user out or clearing their cart.
class SettingsClearCacheTile extends StatefulWidget {
  /// Primary brand accent color.
  final Color brandColor;

  /// Active application locale.
  final Locale currentLocale;

  /// Creates a [SettingsClearCacheTile].
  const SettingsClearCacheTile({
    super.key,
    required this.brandColor,
    required this.currentLocale,
  });

  @override
  State<SettingsClearCacheTile> createState() => _SettingsClearCacheTileState();
}

class _SettingsClearCacheTileState extends State<SettingsClearCacheTile> {
  int? _totalBytes;
  bool _isClearing = false;

  @override
  void initState() {
    super.initState();
    unawaited(_refreshCacheSize());
  }

  @override
  void didUpdateWidget(covariant SettingsClearCacheTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentLocale != widget.currentLocale) {
      unawaited(_refreshCacheSize());
    }
  }

  Future<void> _refreshCacheSize() async {
    final total = await computeTotalDiskCacheBytes();
    if (!mounted) {
      return;
    }
    setState(() => _totalBytes = total);
  }

  String _tr({
    required String en,
    required String fa,
    required String ps,
  }) {
    final code = widget.currentLocale.languageCode.trim().toLowerCase();
    if (code == 'fa') return fa;
    if (code == 'ps') return ps;
    return en;
  }

  String get _title => _tr(
    en: 'Clear Cache',
    fa: 'پاک‌سازی حافظه موقت',
    ps: 'د لنډمهاله حافظې پاکول',
  );

  String get _subtitle {
    final bytes = _totalBytes;
    if (bytes == null) {
      return _tr(
        en: 'Calculating offline cache size...',
        fa: 'در حال محاسبه حجم حافظه موقت...',
        ps: 'د لنډمهاله حافظې کچه حسابېږي...',
      );
    }
    if (bytes <= 0) {
      return _tr(
        en: 'No offline catalog or image cache stored',
        fa: 'داده یا تصویر موقت آفلاین ذخیره نشده است',
        ps: 'هیڅ آفلاین کتالوګ یا انځورونه نشته',
      );
    }
    final sizeStr = formatCacheByteSize(bytes);
    return _tr(
      en: '$sizeStr cached offline (catalog & images)',
      fa: '$sizeStr حافظه موقت آفلاین (کاتالوگ و تصاویر)',
      ps: '$sizeStr آفلاین لنډمهاله حافظه (کتالوګ او انځورونه)',
    );
  }

  Future<void> _confirmAndClear() async {
    if (_isClearing) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_title),
        content: Text(
          _tr(
            en: 'This will remove cached offline catalog data and images. Your signed-in account and shopping cart will remain untouched.',
            fa: 'این کار داده‌های کاتالوگ آفلاین و تصاویر ذخیره شده را پاک می‌کند. حساب کاربری و سبد خرید شما حفظ خواهند شد.',
            ps: 'دا به ذخیره شوي آفلاین کتالوګ ډاټا او انځورونه پاک کړي. ستاسو حساب او د پیرود کڅوړه به خوندي پاتې شي.',
          ),
        ),
        actions: [
          TextButton(
            key: const ValueKey('clear_cache_cancel_button'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              _tr(en: 'Cancel', fa: 'انصراف', ps: 'لغوه کول'),
            ),
          ),
          FilledButton(
            key: const ValueKey('clear_cache_confirm_button'),
            style: FilledButton.styleFrom(backgroundColor: widget.brandColor),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              _tr(en: 'Clear', fa: 'پاک کردن', ps: 'پاکول'),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }

    setState(() => _isClearing = true);
    try {
      CustomerCatalogRepository.instance.clearFilterOptionsCache();
      AiChatService.instance.clearCardCache();
      await AppDataManager.instance.clearAllCaches();
      if (!mounted) {
        return;
      }
      setState(() {
        _totalBytes = 0;
        _isClearing = false;
      });
      AppToast.success(
        _tr(
          en: 'Offline cache cleared.',
          fa: 'حافظه موقت آفلاین پاک شد.',
          ps: 'آفلاین لنډمهاله حافظه پاکه شوه.',
        ),
      );
      unawaited(_refreshCacheSize());
    } catch (_) {
      if (mounted) {
        setState(() => _isClearing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bytes = _totalBytes;

    final Widget? trailing;
    if (_isClearing) {
      trailing = SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: widget.brandColor,
        ),
      );
    } else if (bytes != null) {
      trailing = Container(
        key: const ValueKey('clear_cache_size_badge'),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: bytes > 0
              ? widget.brandColor.withValues(alpha: 0.14)
              : (isDark ? const Color(0xFF2C394A) : Colors.grey.shade200),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          formatCacheByteSize(bytes),
          style: TextStyle(
            color: bytes > 0
                ? widget.brandColor
                : (isDark ? Colors.grey.shade400 : Colors.grey.shade700),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    } else {
      trailing = null;
    }

    return AppMenuTile(
      key: const ValueKey('settings_clear_cache_tile'),
      icon: Icons.cleaning_services_outlined,
      title: _title,
      subtitle: _subtitle,
      brandColor: widget.brandColor,
      trailing: trailing,
      onTap: _confirmAndClear,
    );
  }
}
