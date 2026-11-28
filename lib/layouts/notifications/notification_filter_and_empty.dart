import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/services/customer_notification_i18n.dart';

/// Resolves the localized label for a notification category filter key.
String notificationFilterLabel(
  String filter,
  AppLocalizations? l10n,
  Locale locale,
) {
  if (filter == 'all') {
    return l10n?.filterAll ??
        CustomerNotificationI18n.translate(
          'components.notifications.categories.all',
          locale: locale,
        );
  }
  return CustomerNotificationI18n.categoryLabel(filter, locale: locale);
}

/// Horizontal category filter pill bar for the customer notifications inbox.
class NotificationCategoryFilterBar extends StatelessWidget {
  /// Available filter keys (e.g. `'all'`, `'orders'`, ...).
  final List<String> filters;

  /// Currently selected filter key.
  final String selectedFilter;

  /// Horizontal padding matching the parent list layout.
  final double horizontalPadding;

  /// Primary accent color for the active chip.
  final Color brandColor;

  /// Active app locale used to translate filter labels.
  final Locale locale;

  /// Callback invoked when the user chooses a category chip.
  final ValueChanged<String> onSelected;

  /// Creates a [NotificationCategoryFilterBar].
  const NotificationCategoryFilterBar({
    super.key,
    required this.filters,
    required this.selectedFilter,
    required this.horizontalPadding,
    required this.brandColor,
    required this.locale,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: 8.0,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((filter) {
            final isSelected = selectedFilter == filter;
            return Padding(
              padding: const EdgeInsetsDirectional.only(end: 8.0),
              child: ChoiceChip(
                label: Text(notificationFilterLabel(filter, l10n, locale)),
                selected: isSelected,
                showCheckmark: false,
                shape: const StadiumBorder(),
                selectedColor: brandColor.withValues(alpha: 0.18),
                labelStyle: TextStyle(
                  color: isSelected
                      ? brandColor
                      : (isDark ? Colors.grey.shade300 : Colors.grey.shade800),
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 13,
                ),
                side: BorderSide(
                  color: isSelected
                      ? brandColor
                      : (isDark
                          ? const Color(0xFF2C394A)
                          : Colors.grey.shade300),
                ),
                onSelected: (val) {
                  if (val) {
                    onSelected(filter);
                  }
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

/// Prompt displayed when the user opens Notifications while signed out.
class NotificationSignedOutState extends StatelessWidget {
  /// Padding around the prompt.
  final double horizontalPadding;

  /// Primary accent color for the Sign In button.
  final Color brandColor;

  /// Callback invoked when the user taps the Sign In button.
  final VoidCallback onSignIn;

  /// Creates a [NotificationSignedOutState].
  const NotificationSignedOutState({
    super.key,
    required this.horizontalPadding,
    required this.brandColor,
    required this.onSignIn,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(horizontalPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.notifications_none_rounded,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            Text(
              'Sign in to receive and view your live Layatanahi notifications.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: onSignIn,
              style: FilledButton.styleFrom(backgroundColor: brandColor),
              child: Text(l10n?.signInOrRegister ?? 'Sign In'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Empty-state list displayed inside a pull-to-refresh notifications feed.
class NotificationEmptyFeedState extends StatelessWidget {
  /// Padding around the empty-state view.
  final double horizontalPadding;

  /// Currently active filter key.
  final String selectedFilter;

  /// Active app locale.
  final Locale locale;

  /// Creates a [NotificationEmptyFeedState].
  const NotificationEmptyFeedState({
    super.key,
    required this.horizontalPadding,
    required this.selectedFilter,
    required this.locale,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: EdgeInsets.all(horizontalPadding),
      children: [
        const SizedBox(height: 80),
        Icon(
          Icons.notifications_off_outlined,
          size: 64,
          color: Colors.grey.shade400,
        ),
        const SizedBox(height: 12),
        Text(
          l10n?.noNotificationsInFilter(
                notificationFilterLabel(selectedFilter, l10n, locale),
              ) ??
              'No notifications yet.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}
