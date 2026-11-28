import 'dart:async';
import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_page_header.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth_guard.dart';
import 'package:layatanahi_mobile/layouts/notification_preferences_page.dart';
import 'package:layatanahi_mobile/layouts/notifications/notification_feed_list.dart';
import 'package:layatanahi_mobile/layouts/notifications/notification_filter_and_empty.dart';
import 'package:layatanahi_mobile/layouts/notifications/notification_permission_prompt.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/customer_deep_link_router.dart';
import 'package:layatanahi_mobile/services/customer_notification_i18n.dart';
import 'package:layatanahi_mobile/services/customer_notification_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Customer Notifications Inbox Layout backed by `/api/v1/customer/notifications/*`.
///
/// Features:
/// - Real-time feed from [CustomerNotificationService] (FCM + optional SSE)
/// - Localized `title`, `body`, and `section_key` with `:placeholder` interpolation
/// - Category filtering (`all`, `orders`, `delivery`, `payments`, `support`, `account`, `promotions`)
/// - Mark-one-read + Deep Link routing on tap, Mark-all-read, Delete one, Delete all read
/// - Header shortcut to [CustomerNotificationPreferencesPage]
class NotificationLayout extends StatefulWidget {
  /// Primary accent color for interactive actions and unread styling.
  final Color brandColor;

  /// Creates a [NotificationLayout].
  const NotificationLayout({
    super.key,
    this.brandColor = Colors.cyan,
  });

  @override
  State<NotificationLayout> createState() => _NotificationLayoutState();
}

class _NotificationLayoutState extends State<NotificationLayout>
    with WidgetsBindingObserver {
  static const List<String> _filters = [
    'all',
    ...CustomerNotificationI18n.customerCategories,
  ];

  String _selectedFilter = 'all';
  bool _wasLoggedIn = false;
  bool _hasNotificationPermission = true;
  AppCalendarType _lastCalendarType = AppController.instance.calendarType;
  Locale _lastLocale = AppController.instance.locale;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _wasLoggedIn = AppController.instance.isLoggedIn;
    _lastCalendarType = AppController.instance.calendarType;
    _lastLocale = AppController.instance.locale;
    AppController.instance.addListener(_onAuthChanged);
    if (_wasLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !AppController.instance.isLoggedIn) {
          return;
        }
        unawaited(_refreshPermissionStatus());
        unawaited(
          CustomerNotificationService.instance.fetchFeed(
            category: _selectedFilter == 'all' ? null : _selectedFilter,
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AppController.instance.removeListener(_onAuthChanged);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && AppController.instance.isLoggedIn) {
      unawaited(_refreshPermissionStatus());
    }
  }

  Future<void> _refreshPermissionStatus() async {
    if (!AppController.instance.isLoggedIn) return;
    final granted =
        await CustomerNotificationService.instance.hasNotificationPermission();
    if (!mounted || granted == _hasNotificationPermission) return;
    setState(() => _hasNotificationPermission = granted);
  }

  void _onAuthChanged() {
    final nowLoggedIn = AppController.instance.isLoggedIn;
    final calendarType = AppController.instance.calendarType;
    final locale = AppController.instance.locale;
    final calendarOrLocaleChanged =
        calendarType != _lastCalendarType || locale != _lastLocale;
    _lastCalendarType = calendarType;
    _lastLocale = locale;

    if (nowLoggedIn != _wasLoggedIn) {
      _wasLoggedIn = nowLoggedIn;
      if (nowLoggedIn && mounted) {
        unawaited(_refreshPermissionStatus());
        unawaited(
          CustomerNotificationService.instance.fetchFeed(
            category: _selectedFilter == 'all' ? null : _selectedFilter,
          ),
        );
      } else if (mounted) {
        setState(() => _hasNotificationPermission = true);
      }
      return;
    }

    if (calendarOrLocaleChanged && mounted) {
      setState(() {});
    }
  }

  Future<void> _refresh() async {
    if (!AppController.instance.isLoggedIn) {
      return;
    }
    await CustomerNotificationService.instance.fetchFeed(
      page: 1,
      category: _selectedFilter == 'all' ? null : _selectedFilter,
    );
  }

  Future<void> _markAllAsRead() async {
    final l10n = AppLocalizations.of(context);
    await CustomerNotificationService.instance.markAllAsRead();
    if (!mounted) {
      return;
    }
    AppToast.success(
      l10n?.allNotificationsMarkedRead ?? 'All notifications marked as read',
    );
  }

  Future<void> _deleteAllRead() async {
    await CustomerNotificationService.instance.deleteAllRead();
    if (!mounted) {
      return;
    }
    AppToast.info('Read notifications cleared.');
  }

  Future<void> _onNotificationTap(CustomerNotificationItem item) async {
    if (!item.isRead && item.id > 0) {
      unawaited(CustomerNotificationService.instance.markAsRead(item.id));
    }
    if (item.deepLink != null ||
        (item.actionUrl != null && item.actionUrl!.trim().isNotEmpty)) {
      await CustomerDeepLinkRouter.instance.handleNotificationTap(
        deepLink: item.deepLink,
        actionUrl: item.actionUrl,
      );
    }
  }

  void _openPreferences() {
    pushSignedIn<void>(
      context,
      CustomerNotificationPreferencesPage(brandColor: widget.brandColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = AppController.instance.locale;
    final hPadding =
        AppResponsive.horizontalPadding(context, defaultPadding: 16.0);

    return ListenableBuilder(
      listenable: Listenable.merge([
        AppController.instance,
        CustomerNotificationService.instance,
      ]),
      builder: (context, _) {
        final isLoggedIn = AppController.instance.isLoggedIn;
        final service = CustomerNotificationService.instance;
        final allItems = service.feed;
        final filtered = _selectedFilter == 'all'
            ? allItems
            : allItems
                .where(
                  (n) =>
                      n.category.toLowerCase() == _selectedFilter ||
                      n.section.toLowerCase() == _selectedFilter,
                )
                .toList();
        final unreadCount = service.unreadCount;
        final hasReadItems = allItems.any((n) => n.isRead);

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: SafeArea(
            child: Column(
              children: [
                AppPageHeader(
                  title: l10n?.notifications ?? 'Notifications',
                  brandColor: widget.brandColor,
                  padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 6.0),
                  actions: [
                    if (isLoggedIn && unreadCount > 0)
                      TextButton.icon(
                        onPressed: _markAllAsRead,
                        icon: Icon(
                          Icons.done_all_rounded,
                          size: 18,
                          color: widget.brandColor,
                        ),
                        label: Text(
                          l10n?.markRead ?? 'Mark read',
                          style: TextStyle(
                            color: widget.brandColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    if (isLoggedIn && hasReadItems)
                      IconButton(
                        tooltip: l10n?.componentsNotificationsDeleteAllRead ??
                            'Delete all read notifications',
                        onPressed: _deleteAllRead,
                        icon: Icon(
                          Icons.delete_sweep_outlined,
                          color: isDark
                              ? Colors.grey.shade300
                              : Colors.grey.shade700,
                        ),
                      ),
                    IconButton(
                      tooltip: l10n?.notificationSettings ??
                          'Notification Preferences',
                      onPressed: _openPreferences,
                      icon: Icon(
                        Icons.settings_outlined,
                        color: isDark
                            ? Colors.grey.shade300
                            : Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
                NotificationCategoryFilterBar(
                  filters: _filters,
                  selectedFilter: _selectedFilter,
                  horizontalPadding: hPadding,
                  brandColor: widget.brandColor,
                  locale: locale,
                  onSelected: (filter) {
                    setState(() => _selectedFilter = filter);
                    if (isLoggedIn) {
                      unawaited(
                        service.fetchFeed(
                          page: 1,
                          category: filter == 'all' ? null : filter,
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(height: 6),
                if (isLoggedIn && !_hasNotificationPermission)
                  Padding(
                    padding: EdgeInsets.fromLTRB(hPadding, 0, hPadding, 10),
                    child: NotificationPermissionBanner(
                      brandColor: widget.brandColor,
                      onPermissionUpdated: _refreshPermissionStatus,
                    ),
                  ),
                Expanded(
                  child: !isLoggedIn
                      ? NotificationSignedOutState(
                          horizontalPadding: hPadding,
                          brandColor: widget.brandColor,
                          onSignIn: () => requireSignIn(context),
                        )
                      : service.isLoadingFeed && filtered.isEmpty
                          ? const Center(child: CircularProgressIndicator())
                          : NotificationFeedList(
                              items: filtered,
                              selectedFilter: _selectedFilter,
                              locale: locale,
                              horizontalPadding: hPadding,
                              brandColor: widget.brandColor,
                              isDark: isDark,
                              service: service,
                              onRefresh: _refresh,
                              onTapItem: _onNotificationTap,
                            ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
