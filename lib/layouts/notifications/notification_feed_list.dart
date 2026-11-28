import 'dart:async';
import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/layouts/notifications/notification_card.dart';
import 'package:layatanahi_mobile/layouts/notifications/notification_filter_and_empty.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/customer_notification_i18n.dart';
import 'package:layatanahi_mobile/services/customer_notification_service.dart';

/// Pull-to-refresh list of customer notifications supporting swipe-to-delete
/// and infinite-scroll pagination.
class NotificationFeedList extends StatelessWidget {
  /// Filtered notifications to render.
  final List<CustomerNotificationItem> items;

  /// Active category filter (`'all'` or a specific category).
  final String selectedFilter;

  /// Active app locale used for translating templates and timestamps.
  final Locale locale;

  /// Horizontal padding matching the parent layout.
  final double horizontalPadding;

  /// Primary accent color passed to notification cards.
  final Color brandColor;

  /// Whether the active theme uses dark brightness.
  final bool isDark;

  /// Notification service managing pagination and deletions.
  final CustomerNotificationService service;

  /// Pull-to-refresh callback.
  final Future<void> Function() onRefresh;

  /// Callback invoked when the user taps a notification item.
  final Future<void> Function(CustomerNotificationItem item) onTapItem;

  /// Creates a [NotificationFeedList].
  const NotificationFeedList({
    super.key,
    required this.items,
    required this.selectedFilter,
    required this.locale,
    required this.horizontalPadding,
    required this.brandColor,
    required this.isDark,
    required this.service,
    required this.onRefresh,
    required this.onTapItem,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: items.isEmpty
          ? NotificationEmptyFeedState(
              horizontalPadding: horizontalPadding,
              selectedFilter: selectedFilter,
              locale: locale,
            )
          : ListView.separated(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                8.0,
                horizontalPadding,
                100.0,
              ),
              itemCount: items.length + (service.hasMoreFeed ? 1 : 0),
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index >= items.length) {
                  if (!service.isLoadingMore) {
                    unawaited(
                      service.fetchFeed(
                        page: service.currentPage + 1,
                        category:
                            selectedFilter == 'all' ? null : selectedFilter,
                        append: true,
                      ),
                    );
                  }
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                }

                final item = items[index];
                final title = CustomerNotificationI18n.translate(
                  item.title,
                  locale: locale,
                  metadata: item.metadata,
                );
                final body = CustomerNotificationI18n.translate(
                  item.body,
                  locale: locale,
                  metadata: item.metadata,
                );
                final sectionLabel = item.sectionKey.isNotEmpty
                    ? CustomerNotificationI18n.translate(
                        item.sectionKey,
                        locale: locale,
                      )
                    : CustomerNotificationI18n.categoryLabel(
                        item.category,
                        locale: locale,
                      );

                return Dismissible(
                  key: ValueKey('cust_notif_${item.id}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: AlignmentDirectional.centerEnd,
                    padding: const EdgeInsetsDirectional.only(end: 20),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.white,
                    ),
                  ),
                  onDismissed: (_) => service.deleteNotification(item.id),
                  child: NotificationCard(
                    title: title,
                    body: body,
                    sectionLabel: sectionLabel,
                    timestamp:
                        (item.createdAt != null &&
                            item.createdAt!.trim().isNotEmpty)
                        ? AppDateFormatter.formatDateTime(
                            item.createdAt,
                            locale: locale,
                            relativeIfRecent: true,
                          )
                        : '',
                    icon: notificationIconForCategory(
                      item.category,
                      item.section,
                    ),
                    isRead: item.isRead,
                    brandColor: brandColor,
                    isDark: isDark,
                    onTap: () => onTapItem(item),
                    onDelete: () => service.deleteNotification(item.id),
                  ),
                );
              },
            ),
    );
  }
}
