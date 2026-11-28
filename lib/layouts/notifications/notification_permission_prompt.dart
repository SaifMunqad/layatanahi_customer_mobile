import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/customer_notification_service.dart';
import 'package:layatanahi_mobile/services/system_notification_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Displays an in-app pre-prompt ("soft ask") explaining why notifications
/// are useful before invoking the native OS notification permission dialog.
///
/// Only runs when a user is signed in (`AppController.instance.isLoggedIn`).
/// Returns `true` if OS notification permission was granted, `false` otherwise.
Future<bool> showNotificationPermissionSoftAskSheet(
  BuildContext context, {
  Color brandColor = Colors.cyan,
}) async {
  final service = CustomerNotificationService.instance;
  if (!AppController.instance.isLoggedIn || service.isSoftAskInFlight) {
    return false;
  }

  service.setSoftAskInFlight(true);
  try {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _NotificationSoftAskSheet(brandColor: brandColor),
    );
    if (result != true) {
      await service.markNotificationPermissionPromptHandled();
      return false;
    }
    return true;
  } finally {
    service.setSoftAskInFlight(false);
  }
}

class _NotificationSoftAskSheet extends StatefulWidget {
  final Color brandColor;

  const _NotificationSoftAskSheet({required this.brandColor});

  @override
  State<_NotificationSoftAskSheet> createState() =>
      _NotificationSoftAskSheetState();
}

class _NotificationSoftAskSheetState extends State<_NotificationSoftAskSheet> {
  bool _isRequesting = false;
  bool _permissionRestricted = false;

  Future<void> _onEnablePressed() async {
    if (_isRequesting) return;
    setState(() => _isRequesting = true);

    final granted = await CustomerNotificationService.instance
        .requestOsNotificationPermission();
    if (!mounted) return;

    if (granted) {
      final lang = AppController.instance.locale.languageCode;
      AppToast.success(_NotificationPermissionCopy.enabledToast(lang));
      Navigator.of(context).pop(true);
      return;
    }

    await CustomerNotificationService.instance
        .markNotificationPermissionPromptHandled();
    if (!mounted) return;
    setState(() {
      _isRequesting = false;
      _permissionRestricted = true;
    });
  }

  Future<void> _onOpenSettingsPressed() async {
    await SystemNotificationService.instance.openSystemNotificationSettings();
    if (!mounted) return;
    Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = AppController.instance.locale.languageCode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final brand = widget.brandColor;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: (_permissionRestricted ? Colors.orange : brand)
                      .withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _permissionRestricted
                      ? Icons.notifications_off_outlined
                      : Icons.notifications_active_outlined,
                  color: _permissionRestricted ? Colors.orange : brand,
                  size: 30,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _permissionRestricted
                  ? _NotificationPermissionCopy.restrictedTitle(lang)
                  : _NotificationPermissionCopy.sheetTitle(lang),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _permissionRestricted
                  ? _NotificationPermissionCopy.restrictedBody(lang)
                  : _NotificationPermissionCopy.sheetBody(lang),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.45,
                color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
              ),
            ),
            if (!_permissionRestricted) ...[
              const SizedBox(height: 16),
              _BenefitRow(
                icon: Icons.local_shipping_outlined,
                text: _NotificationPermissionCopy.benefitOrders(lang),
                brandColor: brand,
                isDark: isDark,
              ),
              const SizedBox(height: 8),
              _BenefitRow(
                icon: Icons.payments_outlined,
                text: _NotificationPermissionCopy.benefitPayments(lang),
                brandColor: brand,
                isDark: isDark,
              ),
              const SizedBox(height: 8),
              _BenefitRow(
                icon: Icons.support_agent_outlined,
                text: _NotificationPermissionCopy.benefitSupport(lang),
                brandColor: brand,
                isDark: isDark,
              ),
            ],
            const SizedBox(height: 20),
            if (_permissionRestricted)
              FilledButton.icon(
                key: const ValueKey('open_notification_settings_soft_ask_btn'),
                onPressed: _onOpenSettingsPressed,
                style: FilledButton.styleFrom(
                  backgroundColor: brand,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.settings_outlined),
                label: Text(
                  l10n?.openDeviceSettings ??
                      _NotificationPermissionCopy.openSettings(lang),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              )
            else
              FilledButton.icon(
                key: const ValueKey('enable_notifications_soft_ask_btn'),
                onPressed: _isRequesting ? null : _onEnablePressed,
                style: FilledButton.styleFrom(
                  backgroundColor: brand,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: _isRequesting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.notifications_active_rounded),
                label: Text(
                  _NotificationPermissionCopy.enableCta(lang),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            const SizedBox(height: 8),
            TextButton(
              key: const ValueKey('not_now_notifications_soft_ask_btn'),
              onPressed: _isRequesting
                  ? null
                  : () => Navigator.of(context).pop(false),
              child: Text(
                _NotificationPermissionCopy.notNowCta(lang),
                style: TextStyle(
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color brandColor;
  final bool isDark;

  const _BenefitRow({
    required this.icon,
    required this.text,
    required this.brandColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 19, color: brandColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

/// Inline banner shown in signed-in Notification screens when OS notification
/// permission is currently off, allowing the user to opt in without an
/// unsolicited system popup.
class NotificationPermissionBanner extends StatefulWidget {
  final Color brandColor;
  final VoidCallback? onPermissionUpdated;

  const NotificationPermissionBanner({
    super.key,
    required this.brandColor,
    this.onPermissionUpdated,
  });

  @override
  State<NotificationPermissionBanner> createState() =>
      _NotificationPermissionBannerState();
}

class _NotificationPermissionBannerState
    extends State<NotificationPermissionBanner> {
  bool _isRequesting = false;
  bool _needsSettings = false;

  Future<void> _onEnableTapped() async {
    if (_isRequesting) return;
    if (_needsSettings) {
      await SystemNotificationService.instance.openSystemNotificationSettings();
      return;
    }

    setState(() => _isRequesting = true);
    final granted = await CustomerNotificationService.instance
        .requestOsNotificationPermission();
    if (!mounted) return;

    if (granted) {
      final lang = AppController.instance.locale.languageCode;
      AppToast.success(_NotificationPermissionCopy.enabledToast(lang));
      setState(() {
        _isRequesting = false;
        _needsSettings = false;
      });
      widget.onPermissionUpdated?.call();
      return;
    }

    await CustomerNotificationService.instance
        .markNotificationPermissionPromptHandled();
    if (!mounted) return;
    setState(() {
      _isRequesting = false;
      _needsSettings = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = AppController.instance.locale.languageCode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = _needsSettings ? Colors.orange : widget.brandColor;

    return Container(
      key: const ValueKey('notification_permission_banner'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isDark ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            _needsSettings
                ? Icons.notifications_off_outlined
                : Icons.notifications_active_outlined,
            color: accent,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _needsSettings
                      ? _NotificationPermissionCopy.restrictedTitle(lang)
                      : _NotificationPermissionCopy.bannerTitle(lang),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _needsSettings
                      ? _NotificationPermissionCopy.restrictedBody(lang)
                      : _NotificationPermissionCopy.bannerBody(lang),
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 10),
                FilledButton.tonalIcon(
                  key: const ValueKey('enable_notifications_banner_btn'),
                  onPressed: _isRequesting ? null : _onEnableTapped,
                  style: FilledButton.styleFrom(
                    backgroundColor: accent.withValues(alpha: 0.18),
                    foregroundColor: accent,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    minimumSize: const Size(0, 36),
                  ),
                  icon: _isRequesting
                      ? SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: accent,
                          ),
                        )
                      : Icon(
                          _needsSettings
                              ? Icons.settings_outlined
                              : Icons.notifications_on_outlined,
                          size: 16,
                        ),
                  label: Text(
                    _needsSettings
                        ? (l10n?.openDeviceSettings ??
                            _NotificationPermissionCopy.openSettings(lang))
                        : _NotificationPermissionCopy.enableCta(lang),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                    ),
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

class _NotificationPermissionCopy {
  static String sheetTitle(String lang) {
    switch (lang) {
      case 'fa':
        return 'از وضعیت سفارش‌های خود باخبر بمانید';
      case 'ps':
        return 'د خپلو فرمایشونو له حاله خبر اوسئ';
      default:
        return 'Stay Updated on Your Orders';
    }
  }

  static String sheetBody(String lang) {
    switch (lang) {
      case 'fa':
        return 'برای دریافت به موقع وضعیت سفارش‌ها، پرداخت‌ها و پاسخ‌های پشتیبانی، اعلان‌ها را فعال کنید. هر زمان می‌توانید این تنظیم را تغییر دهید.';
      case 'ps':
        return 'د خپلو فرمایشونو د وضعیت، تادیو او د ملاتړ ځوابونو پر وخت ترلاسه کولو لپاره خبرتیاوې فعالې کړئ. تاسو دا ترتیب هر وخت بدلولی شئ.';
      default:
        return 'Enable notifications to get timely updates about your orders, payments, and support replies. You can change this anytime in settings.';
    }
  }

  static String benefitOrders(String lang) {
    switch (lang) {
      case 'fa':
        return 'ردیابی لحظه‌ای سفارش و ارسال بسته';
      case 'ps':
        return 'د فرمایش او تحویلۍ ژوندی تعقیب';
      default:
        return 'Live order & delivery tracking updates';
    }
  }

  static String benefitPayments(String lang) {
    switch (lang) {
      case 'fa':
        return 'تأییدیه پرداخت‌ها و رسیدهای حساب';
      case 'ps':
        return 'د تادیې تاییدونه او د حساب رسیدونه';
      default:
        return 'Payment confirmations and account alerts';
    }
  }

  static String benefitSupport(String lang) {
    switch (lang) {
      case 'fa':
        return 'پاسخ‌های فوری تیکت‌های پشتیبانی';
      case 'ps':
        return 'د ملاتړ ټیکټونو فوري ځوابونه';
      default:
        return 'Instant replies on your support tickets';
    }
  }

  static String enableCta(String lang) {
    switch (lang) {
      case 'fa':
        return 'فعال‌سازی اعلان‌ها';
      case 'ps':
        return 'خبرتیاوې فعالول';
      default:
        return 'Enable Notifications';
    }
  }

  static String notNowCta(String lang) {
    switch (lang) {
      case 'fa':
        return 'فعلاً نه';
      case 'ps':
        return 'اوس نه';
      default:
        return 'Not Now';
    }
  }

  static String restrictedTitle(String lang) {
    switch (lang) {
      case 'fa':
        return 'اعلان‌ها در تنظیمات دستگاه غیرفعال است';
      case 'ps':
        return 'خبرتیاوې د وسیلې په ترتیباتو کې بندې دي';
      default:
        return 'Notifications Are Off in Settings';
    }
  }

  static String restrictedBody(String lang) {
    switch (lang) {
      case 'fa':
        return 'برای دریافت هشدارهای فوری، اعلان‌های لایتناهی را از تنظیمات دستگاه فعال کنید.';
      case 'ps':
        return 'د فوري خبرتیاوو د ترلاسه کولو لپاره، د وسیلې له ترتیباتو څخه د لایتناهي خبرتیاوې فعالې کړئ.';
      default:
        return 'To receive push alerts for your orders and support replies, allow notifications in your device settings.';
    }
  }

  static String openSettings(String lang) {
    switch (lang) {
      case 'fa':
        return 'باز کردن تنظیمات دستگاه';
      case 'ps':
        return 'د وسیلې ترتیبات خلاصول';
      default:
        return 'Open Device Settings';
    }
  }

  static String bannerTitle(String lang) {
    switch (lang) {
      case 'fa':
        return 'اعلان‌های فوری غیرفعال است';
      case 'ps':
        return 'فوري خبرتیاوې غیرفعال دي';
      default:
        return 'Push Notifications Are Off';
    }
  }

  static String bannerBody(String lang) {
    switch (lang) {
      case 'fa':
        return 'برای دریافت اطلاع‌رسانی سفارش‌ها و پاسخ پشتیبانی، اعلان‌ها را فعال کنید.';
      case 'ps':
        return 'د فرمایشونو او ملاتړ ځوابونو د خبرتیا لپاره خبرتیاوې فعالې کړئ.';
      default:
        return 'Turn on notifications to receive order status, delivery, and support updates.';
    }
  }

  static String enabledToast(String lang) {
    switch (lang) {
      case 'fa':
        return 'اعلان‌ها با موفقیت فعال شد.';
      case 'ps':
        return 'خبرتیاوې په بریالیتوب سره فعالې شوې.';
      default:
        return 'Notifications enabled.';
    }
  }
}
